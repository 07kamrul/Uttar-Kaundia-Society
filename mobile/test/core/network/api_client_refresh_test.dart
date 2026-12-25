import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/config/app_config.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';

/// Answers 200 only for [validToken]; every other call is an expired session.
class _TokenServer implements HttpClientAdapter {
  _TokenServer(this.validToken);

  String? validToken;
  final requests = <RequestOptions>[];
  final bodies = <String>[];

  @override
  Future<ResponseBody> fetch(
      RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final chunks = requestStream == null ? <Uint8List>[] : await requestStream.toList();
    bodies.add(utf8.decode(chunks.expand((c) => c).toList(), allowMalformed: true));
    final ok = validToken != null && options.headers['Authorization'] == 'Bearer $validToken';
    return ResponseBody.fromString(
      jsonEncode(ok ? {'ok': true} : {'detail': 'expired'}),
      ok ? 200 : 401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SlowServer implements HttpClientAdapter {
  _SlowServer(this.inner, this.whileInFlight);

  final HttpClientAdapter inner;
  final void Function() whileInFlight;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    final response = await inner.fetch(o, s, c);
    whileInFlight();
    return response;
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _TokenServer server;
  late String? token;
  late int refreshes;
  late int unauthorized;
  late int login;

  setUp(() {
    server = _TokenServer('new');
    token = 'old';
    refreshes = 0;
    unauthorized = 0;
    login = 0;
  });

  ApiClient client(Future<SessionRefresh> Function() refresh) => ApiClient(
        tokenProvider: () async => token,
        onUnauthorized: () => unauthorized++,
        loginId: () => login,
        refreshSession: () {
          refreshes++;
          return refresh();
        },
        dio: Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))..httpClientAdapter = server,
      );

  Future<SessionRefresh> renew() async {
    token = 'new';
    return SessionRefresh.renewed;
  }

  final isUnauthorized = isA<ApiException>().having((e) => e.isUnauthorized, 'isUnauthorized', true);

  test('renews an expired session and replays the request', () async {
    expect(await client(renew).getUri('/member/me'), {'ok': true});
    expect(server.requests, hasLength(2));
    expect(refreshes, 1);
    expect(unauthorized, 0);
  });

  test('a file that arrives after signing out is dropped', () async {
    token = 'new';
    final download = client(renew).downloadBytes('/member/id-card.pdf');
    login++;
    await expectLater(download, throwsA(isA<ApiException>()));
    expect(unauthorized, 0);
  });

  test('replays a multipart upload with the file intact', () async {
    final form = FormData.fromMap({'photo': MultipartFile.fromBytes(utf8.encode('IMAGE'), filename: 'a.jpg')});

    expect(await client(renew).postMultipart('/member/me/photo', form), {'ok': true});

    expect(server.bodies, hasLength(2));
    expect(server.bodies.last, contains('IMAGE'));
  });

  test('signs out when the refresh token is rejected', () async {
    await expectLater(client(() async => SessionRefresh.rejected).getUri('/x'), throwsA(isUnauthorized));
    expect(unauthorized, 1);
    expect(server.requests, hasLength(1));
  });

  test('keeps the session and reports a network error when renewal is unreachable', () async {
    await expectLater(client(() async => SessionRefresh.unavailable).getUri('/x'),
        throwsA(isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true)));
    expect(unauthorized, 0);
  });

  test('signs out without looping when the replay is refused too', () async {
    server.validToken = null;
    await expectLater(client(renew).getUri('/x'), throwsA(isUnauthorized));
    expect(refreshes, 1);
    expect(unauthorized, 1);
    expect(server.requests, hasLength(2));
  });

  test('only replays when another request already renewed the token', () async {
    final api = client(renew);
    final sent = Completer<void>();
    // The token changes between sending the request and handling its 401.
    server = _TokenServer('new');
    api.dio.httpClientAdapter = _SwapToken(server, () {
      token = 'new';
      if (!sent.isCompleted) sent.complete();
    });

    expect(await api.getUri('/x'), {'ok': true});
    expect(refreshes, 0);
  });

  for (final path in ['/login', '/refresh', '/logout']) {
    test('a 401 from $path never triggers a renewal', () async {
      await expectLater(client(renew).post(path, {}), throwsA(isUnauthorized));
      expect(refreshes, 0);
      expect(unauthorized, 0);
    });
  }

  test('a 401 from another host leaves the session alone', () async {
    await expectLater(client(renew).downloadBytes('https://elsewhere.example/a.pdf'), throwsA(isUnauthorized));
    expect(refreshes, 0);
    expect(unauthorized, 0);
    expect(server.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  group('when the account changes while a request is in flight', () {
    /// Changes the login while the server handles the request.
    ApiClient clientChangingLogin(String? nextToken) {
      final slow = _SlowServer(server, () {
        login++;
        token = nextToken;
      });
      return ApiClient(
        tokenProvider: () async => token,
        onUnauthorized: () => unauthorized++,
        loginId: () => login,
        refreshSession: () {
          refreshes++;
          return renew();
        },
        dio: Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))..httpClientAdapter = slow,
      );
    }

    test('the request is never replayed as the next account', () async {
      await expectLater(clientChangingLogin('new').post('/petitions', {'a': 1}), throwsA(isUnauthorized));
      expect(server.requests, hasLength(1));
      expect(refreshes, 0);
    });

    test('a late 401 after logout signs nobody out', () async {
      await expectLater(clientChangingLogin(null).getUri('/member/me'), throwsA(isUnauthorized));
      expect(unauthorized, 0);
      expect(refreshes, 0);
    });
  });

  test('a delete with a body renews the session like any other call', () async {
    expect(await client(renew).delete('/admin/assets/1', {'reason': 'x'}), {'ok': true});
    expect(server.bodies.last, contains('reason'));
  });

  test('a long upload may ask for more time than the usual minute', () async {
    token = 'new';
    final api = client(() async => throw StateError('not needed'));
    await api.postMultipart('/x', FormData(), sendTimeout: const Duration(minutes: 20));
    await api.postMultipart('/x', FormData());
    expect(server.requests.first.sendTimeout, const Duration(minutes: 20));
    expect(server.requests.last.sendTimeout, isNot(const Duration(minutes: 20)));
  });
}

class _SwapToken implements HttpClientAdapter {
  _SwapToken(this._inner, this._afterFetch);

  final HttpClientAdapter _inner;
  final void Function() _afterFetch;

  @override
  Future<ResponseBody> fetch(
      RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final response = await _inner.fetch(options, requestStream, cancelFuture);
    _afterFetch();
    return response;
  }

  @override
  void close({bool force = false}) => _inner.close(force: force);
}
