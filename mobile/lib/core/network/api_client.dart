import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'network_status.dart';

/// Outcome of renewing the session with the refresh token.
enum SessionRefresh {
  /// New tokens are stored; the failed request can be replayed.
  renewed,

  /// The server refused the refresh token: the user must sign in again.
  rejected,

  /// The server could not be reached (or answered with an error): the saved
  /// login may still be good, so nobody is signed out.
  unavailable,
}

/// Thin dio wrapper: Bearer token attach, 401 -> renew the session once and
/// replay (mirrors Angular auth.interceptor.ts), error mapping to [ApiException].
class ApiClient {
  ApiClient({
    required TokenProvider tokenProvider,
    required void Function() onUnauthorized,
    Future<SessionRefresh> Function()? refreshSession,
    int Function()? loginId,
    Dio? dio,
    NetworkObserver? networkObserver,
  })  : _tokenProvider = tokenProvider,
        _onUnauthorized = onUnauthorized,
        _refreshSession = refreshSession,
        _loginId = loginId ?? _singleLogin {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 60),
            sendTimeout: const Duration(seconds: 60),
            validateStatus: (status) => status != null && status >= 200 && status < 300,
          ),
        )
      ..interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Absolute URLs (attachments, external links) may point off-origin;
          // never leak the session token to a host other than the API.
          if (options.uri.origin == _apiOrigin) {
            final token = await _tokenProvider();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
      ));
    // Offline / slow detection for the net_status_banner. Timing only: it
    // never changes a request or its result.
    if (networkObserver != null) {
      _dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          networkObserver.requestStarted(options);
          handler.next(options);
        },
        onResponse: (response, handler) {
          networkObserver.requestSucceeded(response.requestOptions);
          handler.next(response);
        },
        onError: (error, handler) {
          networkObserver.requestFailed(
            error.requestOptions,
            offline: error.type == DioExceptionType.connectionError ||
                error.type == DioExceptionType.connectionTimeout,
          );
          handler.next(error);
        },
      ));
    }
    if (kDebugMode && AppConfig.flavor == 'dev') {
      _dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          requestBody: false,
          responseBody: false,
          // Set-Cookie carries the refresh token.
          responseHeader: false,
        ),
      );
    }
  }

  final TokenProvider _tokenProvider;
  final void Function() _onUnauthorized;
  final Future<SessionRefresh> Function()? _refreshSession;

  /// Changes with every login and logout. An answer to a request sent under an
  /// earlier login must not renew, replay or end the current one.
  final int Function() _loginId;
  static int _singleLogin() => 0;
  late final Dio _dio;
  static final String _apiOrigin = Uri.parse(AppConfig.apiBaseUrl).origin;

  /// Login answers 401 for a wrong password, and a 401 from /refresh or /logout
  /// means there is no session: none of them may trigger a renewal.
  static final RegExp _sessionPath = RegExp(r'/(?:login|refresh|logout)$');

  Dio get dio => _dio;

  Future<dynamic> getUri(
    String path, {
    Map<String, dynamic>? query,
    ResponseType responseType = ResponseType.json,
  }) =>
      _send(() => _dio.get<dynamic>(
            path,
            queryParameters: query,
            options: Options(responseType: responseType),
          ));

  Future<dynamic> post(String path, dynamic body, {Map<String, dynamic>? query}) =>
      _send(() => _dio.post<dynamic>(path, data: body, queryParameters: query));

  Future<dynamic> put(String path, dynamic body, {Map<String, dynamic>? query}) =>
      _send(() => _dio.put<dynamic>(path, data: body, queryParameters: query));

  Future<dynamic> patch(String path, dynamic body) =>
      _send(() => _dio.patch<dynamic>(path, data: body));

  /// [body] mirrors Angular HttpClient.request('DELETE', {body}).
  Future<dynamic> delete(String path, [dynamic body]) =>
      _send(() => _dio.delete<dynamic>(path, data: body));

  /// Multipart upload mirroring the Angular FormData submissions. A sent form
  /// cannot be sent again, so each attempt gets its own copy.
  /// [sendTimeout] replaces the usual minute for files that may be large.
  Future<dynamic> postMultipart(String path, FormData formData, {Duration? sendTimeout}) => _send(() =>
      _dio.post<dynamic>(path, data: formData.clone(), options: Options(sendTimeout: sendTimeout)));

  Future<dynamic> putMultipart(String path, FormData formData) =>
      _send(() => _dio.put<dynamic>(path, data: formData.clone()));

  /// Blob download (PDFs, attachments).
  /// A file that arrives after signing out is dropped, not saved on the phone.
  Future<List<int>> downloadBytes(String path, {Map<String, dynamic>? query}) async {
    final login = _loginId();
    final bytes = await _send(() => _dio.get<List<int>>(
          path,
          queryParameters: query,
          options: Options(responseType: ResponseType.bytes),
        ));
    if (login != _loginId()) throw const ApiException(type: ApiExceptionType.unauthorized);
    return bytes ?? const [];
  }

  Future<T?> _send<T>(Future<Response<T>> Function() request) async {
    final login = _loginId();
    try {
      return (await request()).data;
    } catch (e) {
      final error = ApiException.fromDio(e);
      if (!error.isUnauthorized || !_mayRenew(e) || login != _loginId()) throw error;
      await _renewOrThrow(e, error, login);
      if (login != _loginId()) throw error;
      return _replay(request, login);
    }
  }

  /// Only our own API's 401s mean "session expired".
  bool _mayRenew(Object e) {
    if (e is! DioException) return false;
    final uri = e.requestOptions.uri;
    return uri.toString().startsWith('${_dio.options.baseUrl}/') && !_sessionPath.hasMatch(uri.path);
  }

  Future<void> _renewOrThrow(Object e, ApiException error, int login) async {
    // A parallel request may have renewed the token while this one was in flight.
    final sent = (e as DioException).requestOptions.headers['Authorization'];
    final current = await _tokenProvider();
    if (sent != null && current != null && sent != 'Bearer $current') return;

    switch (await (_refreshSession?.call() ?? Future.value(SessionRefresh.rejected))) {
      case SessionRefresh.renewed:
        return;
      case SessionRefresh.unavailable:
        throw const ApiException(type: ApiExceptionType.network);
      case SessionRefresh.rejected:
        if (login == _loginId()) _onUnauthorized();
        throw error;
    }
  }

  Future<T?> _replay<T>(Future<Response<T>> Function() request, int login) async {
    try {
      return (await request()).data;
    } catch (e) {
      final error = ApiException.fromDio(e);
      if (error.isUnauthorized && login == _loginId()) _onUnauthorized();
      throw error;
    }
  }
}

typedef TokenProvider = Future<String?> Function();
