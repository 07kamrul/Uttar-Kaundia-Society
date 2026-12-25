import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/auth_repository.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/config/app_config.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/storage/token_storage.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}

class MockTokenStorage extends Mock implements TokenStorage {}

String _jwt(Map<String, dynamic> payload) {
  String enc(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'HS256'})}.${enc(payload)}.sig';
}

void main() {
  late MockApiClient api;
  late MockTokenStorage tokens;
  late AuthRepository repo;

  setUp(() {
    api = MockApiClient();
    tokens = MockTokenStorage();
    repo = AuthRepository(apiClient: api, tokenStorage: tokens);
    when(() => tokens.clear()).thenAnswer((_) async {});
    when(() => api.getUri('/media-token')).thenAnswer((_) async => {'media_token': 'm'});
  });

  test('jwtRole decodes role claim and rejects garbage', () {
    expect(jwtRole(_jwt({'role': 'treasurer'})), 'treasurer');
    expect(jwtRole('not-a-jwt'), isNull);
  });

  Map<String, dynamic> tokenResponse(String role, List<String> permissions, {bool mustChange = false}) => {
        'access_token': _jwt({'role': role}),
        'refresh_token': 'refresh-2',
        'role': role,
        'permissions': permissions,
        'must_change_password': mustChange,
      };

  void stubStored({String role = 'member', List<String> permissions = const ['profile.view_own']}) {
    when(() => tokens.readRefresh()).thenAnswer((_) async => 'refresh-1');
    when(() => tokens.readAccess()).thenAnswer((_) async => _jwt({'role': role}));
    when(() => tokens.readSessionMeta()).thenAnswer(
        (_) async => jsonEncode({'permissions': permissions, 'must_change_password': false}));
    when(() => tokens.write(access: any(named: 'access'), refresh: any(named: 'refresh')))
        .thenAnswer((_) async {});
    when(() => tokens.writeSessionMeta(any())).thenAnswer((_) async {});
  }

  When<Future<dynamic>> whenRefresh() => when(() => api.post('/refresh', {'refresh_token': 'refresh-1'}));

  group('restoreSession', () {
    test('returns null without a stored refresh token', () async {
      when(() => tokens.readRefresh()).thenAnswer((_) async => null);
      expect(await repo.restoreSession(), isNull);
    });

    test('renews the tokens and takes the role and permissions from the server', () async {
      stubStored();
      whenRefresh().thenAnswer((_) async => tokenResponse('treasurer', ['manage_finance']));

      final s = await repo.restoreSession();

      expect(s!.role, 'treasurer');
      expect(s.permissions, {'manage_finance'});
      verify(() => tokens.write(access: s.accessToken, refresh: 'refresh-2')).called(1);
      verify(() => api.getUri('/media-token')).called(1);
    });

    test('keeps a pending forced password change', () async {
      stubStored();
      whenRefresh().thenAnswer((_) async => tokenResponse('member', const [], mustChange: true));
      expect((await repo.restoreSession())!.mustChangePassword, isTrue);
    });

    test('a rejected refresh token clears storage', () async {
      stubStored();
      whenRefresh().thenThrow(const ApiException(type: ApiExceptionType.unauthorized));
      expect(await repo.restoreSession(), isNull);
      verify(() => tokens.clear()).called(1);
    });

    test('starting offline keeps the saved login', () async {
      stubStored();
      whenRefresh().thenThrow(const ApiException(type: ApiExceptionType.network));

      final s = await repo.restoreSession();

      expect(s!.role, 'member');
      expect(s.permissions, {'profile.view_own'});
      verifyNever(() => tokens.clear());
    });

    test('offline with unreadable stored data signs out', () async {
      stubStored();
      when(() => tokens.readAccess()).thenAnswer((_) async => 'garbage');
      whenRefresh().thenThrow(const ApiException(type: ApiExceptionType.network));
      expect(await repo.restoreSession(), isNull);
      verify(() => tokens.clear()).called(1);
    });
  });

  group('refreshSession', () {
    test('parallel callers share one request', () async {
      stubStored();
      whenRefresh().thenAnswer((_) async => tokenResponse('member', const []));
      final results = await Future.wait([repo.refreshSession(), repo.refreshSession()]);
      expect(results, [SessionRefresh.renewed, SessionRefresh.renewed]);
      verify(() => api.post('/refresh', any())).called(1);
    });

    test('publishes the renewed session', () async {
      stubStored();
      whenRefresh().thenAnswer((_) async => tokenResponse('member', ['neighbour.view']));
      final published = <Session>[];
      repo = AuthRepository(apiClient: api, tokenStorage: tokens, onSessionRenewed: published.add);
      await repo.refreshSession();
      expect(published.single.permissions, {'neighbour.view'});
    });

    test('distinguishes a rejected token from an unreachable server', () async {
      stubStored();
      whenRefresh().thenThrow(const ApiException(type: ApiExceptionType.unauthorized));
      expect(await repo.refreshSession(), SessionRefresh.rejected);
      whenRefresh().thenThrow(const ApiException(type: ApiExceptionType.server, statusCode: 503));
      expect(await repo.refreshSession(), SessionRefresh.unavailable);
    });

    test('a logout during the renewal is not undone', () async {
      stubStored();
      final answer = Completer<dynamic>();
      whenRefresh().thenAnswer((_) => answer.future);
      final pending = repo.refreshSession();
      await Future<void>.delayed(Duration.zero);
      await repo.logout();
      answer.complete(tokenResponse('member', const []));

      expect(await pending, SessionRefresh.unavailable);
      verifyNever(() => tokens.write(access: any(named: 'access'), refresh: any(named: 'refresh')));
    });
  });

  test('assertReleaseSafe rejects http/localhost, accepts https', () {
    expect(() => AppConfig.assertReleaseSafe(url: 'http://localhost:8000/api'), throwsStateError);
    expect(() => AppConfig.assertReleaseSafe(url: 'https://localhost/api'), throwsStateError);
    expect(() => AppConfig.assertReleaseSafe(url: 'http://api.example.com/api'), throwsStateError);
    AppConfig.assertReleaseSafe(url: 'https://api.example.com/api');
  });

  test('a non-JSON answer from /refresh (captive portal) keeps the saved login', () async {
    stubStored();
    whenRefresh().thenAnswer((_) async => '<html>wifi login</html>');
    final s = await repo.restoreSession();
    expect(s?.role, 'member');
    verifyNever(() => tokens.clear());
  });

  test('a logout while renewed tokens are being written leaves nothing stored', () async {
    stubStored();
    whenRefresh().thenAnswer((_) async => tokenResponse('member', ['profile.view_own']));
    final renewed = <Session>[];
    repo = AuthRepository(apiClient: api, tokenStorage: tokens, onSessionRenewed: renewed.add);
    final writing = Completer<void>();
    final steps = <String>[];
    when(() => tokens.write(access: any(named: 'access'), refresh: any(named: 'refresh'))).thenAnswer((_) async {
      await writing.future;
      steps.add('write');
    });
    when(() => tokens.clear()).thenAnswer((_) async => steps.add('clear'));

    final renewal = repo.refreshSession();
    await pumpEventQueue();
    final logout = repo.logout();
    writing.complete();
    await Future.wait([renewal, logout]);

    expect(steps.last, 'clear');
    expect(renewed, isEmpty);
  });
}
