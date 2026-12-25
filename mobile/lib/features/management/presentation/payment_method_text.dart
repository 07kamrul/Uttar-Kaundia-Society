import '../../../l10n/app_localizations.dart';
import '../domain/payment_method_code.dart';

/// How a payment was made, in words; anything unknown reads "other".
String paymentMethodText(AppLocalizations l10n, String? raw) => switch (paymentMethodCode(raw)) {
      '' => '—',
      'cash' => l10n.adminPaymentVerificationsMethodsCash,
      'bkash' => l10n.adminPaymentVerificationsMethodsBkash,
      'nagad' => l10n.adminPaymentVerificationsMethodsNagad,
      'rocket' => l10n.adminPaymentVerificationsMethodsRocket,
      'upay' => l10n.paymentAccountsProvidersUpay,
      'bank' => l10n.adminPaymentVerificationsMethodsBank,
      _ => l10n.adminPaymentVerificationsMethodsOther,
    };
