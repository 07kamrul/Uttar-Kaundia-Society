import '../../../core/network/api_client.dart';
import '../../../core/payments/payment_account.dart';

export '../../../core/payments/payment_account.dart';

/// GET /public/registration-config (no auth): current consent version and the
/// society's payment accounts, shared with the member pay-dues dialog.
class RegistrationConfig {
  const RegistrationConfig({
    this.consentVersion = '',
    this.paymentAccounts = const [],
    this.loadFailed = false,
  });

  static const empty = RegistrationConfig();
  static const failed = RegistrationConfig(loadFailed: true);

  final String consentVersion;
  final List<PaymentAccount> paymentAccounts;

  /// The accounts are unknown (not: there are none), so payment waits for a retry.
  final bool loadFailed;

  factory RegistrationConfig.fromJson(Object? raw) {
    if (raw is! Map) return empty;
    return RegistrationConfig(
      consentVersion: (raw['consent_version'] ?? '').toString(),
      paymentAccounts: PaymentAccount.listFromApi(raw['payment_accounts']),
    );
  }
}

class RegistrationConfigRepository {
  RegistrationConfigRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// Never throws; see [RegistrationConfig.loadFailed].
  Future<RegistrationConfig> load() async {
    try {
      return RegistrationConfig.fromJson(await _apiClient.getUri('/public/registration-config'));
    } catch (_) {
      return RegistrationConfig.failed;
    }
  }
}
