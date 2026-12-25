import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/registration/data/registration_config_repository.dart';

void main() {
  test('parses consent version and accounts; null number/account_name are blank', () {
    final c = RegistrationConfig.fromJson({
      'consent_version': '2026-10',
      'payment_accounts': [
        {'id': 11, 'type': 'mfs', 'method': 'bkash', 'label': 'bKash (Personal)', 'mfs_number': '01711111111', 'account_holder': null},
        {'id': 21, 'type': 'bank', 'method': 'bank', 'label': 'Some Bank, Savar branch', 'account_number': null, 'account_name': null},
      ],
    });
    expect(c.consentVersion, '2026-10');
    expect(c.paymentAccounts, hasLength(2));
    expect(c.paymentAccounts.first.number, '01711111111');
    expect(c.paymentAccounts.last.number, isEmpty);
    expect(c.paymentAccounts.last.label, 'Some Bank, Savar branch');
  });

  test('malformed body yields the empty config', () {
    expect(RegistrationConfig.fromJson('nope').paymentAccounts, isEmpty);
  });
}
