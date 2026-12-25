import 'dart:async';

import 'package:get_it/get_it.dart';

import '../auth/auth_repository.dart';
import '../feature_flags/feature_flags_repository.dart';
import '../helpline/helpline_repository.dart';
import '../feature_flags/feature_flags_service.dart';
import '../../features/dashboard/data/public_stats_repository.dart';
import '../auth/session.dart';
import '../accessibility/display_prefs.dart';
import '../network/api_client.dart';
import '../network/network_status.dart';
import '../storage/app_preferences.dart';
import '../storage/personal_data.dart';
import '../storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/media_token.dart';

final sl = GetIt.instance;

/// Holds the active session in memory after login; null when unauthenticated.
class SessionManager {
  Session? _session;

  Session? get session => _session;
  bool get isAuthenticated => _session != null;

  void set(Session session) => _session = session;

  void clear() => _session = null;
}

Future<void> configureDependencies() async {
  sl.registerLazySingleton<TokenStorage>(() => TokenStorage());
  final prefs = AppPreferences(await SharedPreferences.getInstance());
  sl.registerLazySingleton(() => prefs);
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton(() => DisplayPrefs(sl<AppPreferences>()));
  sl.registerLazySingleton(() => NetworkStatusCubit());

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      networkObserver: sl<NetworkStatusCubit>(),
      tokenProvider: () => sl<TokenStorage>().readAccess(),
      refreshSession: () => sl<AuthRepository>().refreshSession(),
      loginId: () => sl<AuthRepository>().loginId,
      onUnauthorized: () {
        sl<SessionManager>().clear();
        sl<TokenStorage>().clear();
        MediaTokenStore.clear();
        unawaited(clearSessionData());
        routerNotifier.notifyUnauthorized();
      },
    ),
  );

  sl.registerLazySingleton(
    () => AuthRepository(
      apiClient: sl<ApiClient>(),
      tokenStorage: sl<TokenStorage>(),
      onSessionRenewed: (session) => sl<SessionManager>().set(session),
      onLoggedOut: () => clearPersonalData(sl<AppPreferences>()),
      onSessionLost: clearSessionData,
      onLoggedIn: (session) => rememberAccount(sl<AppPreferences>(), session),
    ),
  );

  sl.registerLazySingleton<PublicStatsRepository>(
    () => PublicStatsRepositoryImpl(apiClient: sl<ApiClient>()),
  );

  sl.registerLazySingleton<FeatureFlagsRepository>(
    () => FeatureFlagsRepositoryImpl(apiClient: sl<ApiClient>()),
  );
  sl.registerLazySingleton(() => HelplineRepository(apiClient: sl<ApiClient>()));
  sl.registerLazySingleton<FeatureFlagsService>(
    () => FeatureFlagsService(sl<FeatureFlagsRepository>()),
  );
}

/// Bridge so the dio 401 interceptor can trigger a router redirect to /login
/// regardless of where the failure happened (mirrors Angular handleUnauthorized).
class RouterNotifierBridge {
  final _listeners = <void Function()>[];

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  void notifyUnauthorized() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }
}

final routerNotifier = RouterNotifierBridge();