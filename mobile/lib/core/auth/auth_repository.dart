import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../network/api_exception.dart';
import '../storage/token_storage.dart';
import 'session.dart';
import '../network/media_token.dart';

/// DTO as returned by POST /login (snake_case on the wire).
class TokenResponseDto {
  const TokenResponseDto({
    required this.accessToken,
    this.refreshToken,
    this.role = 'member',
    this.permissions = const [],
    this.mustChangePassword = false,
  });

  factory TokenResponseDto.fromJson(Map<String, dynamic> json) => TokenResponseDto(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String?,
        role: (json['role'] as String?) ?? 'member',
        permissions:
            (json['permissions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
                const [],
        mustChangePassword: json['must_change_password'] == true || json['must_change_password'] == 1,
      );

  final String accessToken;
  final String? refreshToken;
  final String role;
  final List<String> permissions;
  final bool mustChangePassword;
}

/// Domain entity — camelCase.
class AuthResult {
  const AuthResult({
    required this.session,
    this.mustChangePassword = false,
  });

  final Session session;
  final bool mustChangePassword;
}

extension TokenResponseDtoX on TokenResponseDto {
  AuthResult toEntity() => AuthResult(
        session: Session(
          accessToken: accessToken,
          role: role,
          permissions: permissions.toSet(),
          mustChangePassword: mustChangePassword,
        ),
        mustChangePassword: mustChangePassword,
      );
}

/// Data source + repository in one: login / forgot / reset + persistence.
class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
    void Function(Session)? onSessionRenewed,
    Future<void> Function()? onLoggedOut,
    Future<void> Function()? onSessionLost,
    Future<void> Function(Session)? onLoggedIn,
  })  : _api = apiClient,
        _tokens = tokenStorage,
        _onSessionRenewed = onSessionRenewed,
        _onLoggedOut = onLoggedOut,
        _onSessionLost = onSessionLost,
        _onLoggedIn = onLoggedIn;

  final ApiClient _api;
  final TokenStorage _tokens;

  /// Receives the session (role, permissions) after every [refreshSession].
  final void Function(Session)? _onSessionRenewed;

  /// Removes what the person must not leave on the phone.
  final Future<void> Function()? _onLoggedOut;

  /// Removes the papers of a person whose saved login was refused at app start.
  final Future<void> Function()? _onSessionLost;

  final Future<void> Function(Session)? _onLoggedIn;

  /// In-flight renewal, shared so parallel 401s send one /refresh.
  Future<Session>? _pendingRenewal;

  /// Bumped by login and logout; a renewal that finishes afterwards is dropped.
  int _generation = 0;

  /// Identifies the current login; see [ApiClient].
  int get loginId => _generation;

  /// Storage writes run one after another, so a logout is never overwritten by
  /// a renewal that was still saving its tokens.
  Future<void> _lastWrite = Future.value();

  Future<void> _serialized(Future<void> Function() write) {
    final result = _lastWrite.then((_) => write());
    _lastWrite = result.catchError((_) {});
    return result;
  }

  Future<AuthResult> login(String identifier, String password) async {
    final data = await _api.post('/login', {
      'identifier': identifier,
      'password': password,
    }) as Map<String, dynamic>;
    final dto = TokenResponseDto.fromJson(data);
    _generation++;
    await _serialized(() => _store(dto));
    // File URLs are built from the media token; have it before pages load.
    await MediaTokenStore.start(_api);
    final result = dto.toEntity();
    await _onLoggedIn?.call(result.session);
    return result;
  }

  Future<void> forgotPassword(String identifier) =>
      _api.post('/forgot-password', {'identifier': identifier});

  Future<void> resetPassword(String token, String newPassword) => _api.post('/reset-password', {
        'token': token,
        'new_password': newPassword,
      });

  Future<void> _store(TokenResponseDto dto) async {
    await _tokens.write(access: dto.accessToken, refresh: dto.refreshToken);
    await _tokens.writeSessionMeta(jsonEncode({
      'permissions': dto.permissions,
      'must_change_password': dto.mustChangePassword,
    }));
  }

  /// Renews the session after a 401. Never throws.
  Future<SessionRefresh> refreshSession() async {
    final login = _generation;
    try {
      final session = await _renew();
      if (login != _generation) return SessionRefresh.unavailable;
      _onSessionRenewed?.call(session);
      return SessionRefresh.renewed;
    } on ApiException catch (e) {
      return e.isUnauthorized ? SessionRefresh.rejected : SessionRefresh.unavailable;
    } catch (_) {
      return SessionRefresh.unavailable;
    }
  }

  Future<Session> _renew() =>
      _pendingRenewal ??= _requestRenewal().whenComplete(() => _pendingRenewal = null);

  Future<Session> _requestRenewal() async {
    final generation = _generation;
    final refresh = await _tokens.readRefresh();
    if (refresh == null || refresh.isEmpty) {
      throw const ApiException(type: ApiExceptionType.unauthorized);
    }
    final data = await _api.post('/refresh', {'refresh_token': refresh}) as Map<String, dynamic>;
    final dto = TokenResponseDto.fromJson(data);
    await _serialized(() async {
      if (generation != _generation) throw StateError('session changed during renewal');
      await _store(dto);
    });
    return dto.toEntity().session;
  }

  /// Cold-start restore: renews the stored session, so role, permissions and a
  /// forced password change always come from the server. Offline (or while the
  /// server is down) the saved session is used; the API still checks every call.
  /// A refused token or unreadable data wipes storage -> login screen.
  Future<Session?> restoreSession() async {
    try {
      final refresh = await _tokens.readRefresh();
      if (refresh == null || refresh.isEmpty) return null;
      final session = await _renewOrSaved();
      await MediaTokenStore.start(_api);
      return session;
    } catch (_) {
      MediaTokenStore.clear();
      try {
        await _tokens.clear();
      } catch (_) {
        // Storage wipe failure must not block app start.
      }
      await _onSessionLost?.call();
      return null;
    }
  }

  Future<Session> _renewOrSaved() async {
    try {
      return await _renew();
    } catch (e) {
      // Offline, server error, or not our server at all (a captive portal).
      if (e is ApiException && e.isUnauthorized) rethrow;
      return _savedSession();
    }
  }

  Future<Session> _savedSession() async {
    final token = await _tokens.readAccess();
    final role = token == null ? null : jwtRole(token);
    if (token == null || role == null) throw const FormatException('token has no role claim');
    final meta = await _readMeta();
    return Session(
      accessToken: token,
      role: role,
      permissions: meta.permissions,
      mustChangePassword: meta.mustChangePassword,
    );
  }

  Future<({Set<String> permissions, bool mustChangePassword})> _readMeta() async {
    final raw = await _tokens.readSessionMeta();
    if (raw == null) throw StateError('no session metadata (pre-upgrade login)');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (
      permissions: (json['permissions'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toSet(),
      mustChangePassword: json['must_change_password'] == true,
    );
  }

  Future<String?> currentToken() => _tokens.readAccess();

  /// The tokens go first: a file that cannot be removed never keeps anyone
  /// signed in.
  Future<void> logout() async {
    _generation++;
    MediaTokenStore.clear();
    await _serialized(_tokens.clear);
    try {
      await _onLoggedOut?.call();
    } on FileSystemException catch (e) {
      debugPrint('Downloads could not be removed at sign-out: ${e.osError?.message}');
    }
  }
}

/// Reads the `role` claim from a JWT payload WITHOUT verifying the signature —
/// used only for client routing; the server enforces authorization.
String? jwtRole(String token) => jwtClaim(token, 'role');

/// Any text claim of a JWT payload, like [jwtRole].
String? jwtClaim(String token, String name) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final value = (jsonDecode(payload) as Map<String, dynamic>)[name];
    return value is String && value.isNotEmpty ? value : null;
  } catch (_) {
    return null;
  }
}
