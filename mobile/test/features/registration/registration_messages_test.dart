import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/registration/domain/reg_flags.dart';
import 'package:kaundia_app/features/registration/domain/registration_validators.dart';
import 'package:kaundia_app/features/registration/presentation/widgets/registration_l10n.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/l10n/app_localizations_en.dart';

void main() {
  test('every wizard error has a message in both languages, with either layout', () {
    for (final l10n in [AppLocalizationsBn(), AppLocalizationsEn()]) {
      for (final kind in RegErrorKind.values) {
        for (final flags in const [RegFlags.off, RegFlags(simplifiedUi: true)]) {
          final error = RegError(
            kind,
            propertyIndex: 0,
            nomineeIndex: 0,
            docType: 'খতিয়ান/পর্চা',
            addressField: AddressField.house,
            isCurrentAddress: true,
          );
          expect(regErrorMessage(l10n, error, flags: flags).trim(), isNotEmpty, reason: '${l10n.localeName} $kind');
        }
      }
    }
  });

  test('a missing society account has its own message', () {
    final bn = AppLocalizationsBn();
    expect(regErrorMessage(bn, const RegError(RegErrorKind.paymentAccountRequired)), bn.paymentAccountsRequired);
  });
}
