import '../../../core/network/api_error_messages.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/payment_account_admin_entities.dart';

/// Schema errors arrive as `Value error, SOME_CODE` inside the 422 list.
final _schemaCode = RegExp(r'([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+)$');

String? _codeOf(ApiException error) =>
    error.errorCode ??
    [...error.fieldErrors.values, error.message ?? '']
        .map((text) => _schemaCode.firstMatch(text)?.group(1))
        .nonNulls
        .firstOrNull;

/// Plain message for a failed payment-account action; never the server text.
String paymentAccountErrorMessage(AppLocalizations l10n, Object error) {
  if (error is! ApiException) return apiErrorMessage(l10n, error);
  final code = _codeOf(error);
  if (code == null) return apiErrorMessage(l10n, error);
  final missing = _missingFieldLabel(l10n, code);
  if (missing != null) return '$missing: ${l10n.validationFieldRequired}';
  return _byCode(l10n, code) ?? apiErrorCodeMessage(l10n, code) ?? l10n.paymentAccountsErrorsSaveFailed;
}

String? _missingFieldLabel(AppLocalizations l10n, String code) => switch (code) {
      'LABEL_REQUIRED' => l10n.paymentAccountsFormLabel,
      'BRANCH_NAME_REQUIRED' => l10n.paymentAccountsFormBranchName,
      'ACCOUNT_NAME_REQUIRED' => l10n.paymentAccountsFormAccountName,
      'ACCOUNT_NUMBER_REQUIRED' => l10n.paymentAccountsFormAccountNumber,
      'ROUTING_NUMBER_REQUIRED' => l10n.paymentAccountsFormRoutingNumber,
      'MFS_NUMBER_REQUIRED' => l10n.paymentAccountsFormMfsNumber,
      _ => null,
    };

String? _byCode(AppLocalizations l10n, String code) => switch (code) {
      'PAYMENT_ACCOUNT_TYPE_INVALID' => l10n.paymentAccountsErrorsTypeInvalid,
      'BANK_NAME_REQUIRED' => l10n.paymentAccountsErrorsBankNameRequired,
      'ACCOUNT_NUMBER_INVALID' => l10n.paymentAccountsErrorsAccountNumberInvalid,
      'ROUTING_NUMBER_INVALID' => l10n.paymentAccountsErrorsRoutingNumberInvalid,
      'MFS_NUMBER_INVALID' => l10n.paymentAccountsErrorsMfsNumberInvalid,
      'DUPLICATE_ACCOUNT' => l10n.paymentAccountsErrorsDuplicate,
      _ => null,
    };

/// Text under a form field that breaks one of the account rules.
String paymentAccountProblemText(
  AppLocalizations l10n,
  PaymentAccountField field,
  PaymentAccountProblem problem,
) =>
    switch (problem) {
      PaymentAccountProblem.required when field == PaymentAccountField.bankName =>
        l10n.paymentAccountsErrorsBankNameRequired,
      PaymentAccountProblem.required => l10n.validationFieldRequired,
      PaymentAccountProblem.notDigits => l10n.paymentAccountsErrorsAccountNumberInvalid,
      PaymentAccountProblem.wrongLength => l10n.paymentAccountsErrorsAccountNumberLength,
      PaymentAccountProblem.invalidRouting => l10n.paymentAccountsErrorsRoutingNumberInvalid,
      PaymentAccountProblem.invalidMobile => l10n.paymentAccountsErrorsMfsNumberInvalid,
    };

String mfsProviderLabel(AppLocalizations l10n, MfsProvider provider) => switch (provider) {
      MfsProvider.bkash => l10n.paymentAccountsProvidersBkash,
      MfsProvider.nagad => l10n.paymentAccountsProvidersNagad,
      MfsProvider.rocket => l10n.paymentAccountsProvidersRocket,
      MfsProvider.upay => l10n.paymentAccountsProvidersUpay,
      MfsProvider.other => l10n.paymentAccountsProvidersOther,
    };

String mfsAccountKindLabel(AppLocalizations l10n, MfsAccountKind kind) => switch (kind) {
      MfsAccountKind.personal => l10n.paymentAccountsKindsPersonal,
      MfsAccountKind.agent => l10n.paymentAccountsKindsAgent,
      MfsAccountKind.merchant => l10n.paymentAccountsKindsMerchant,
    };

/// `Sonali Bank ••••9012` / `বিকাশ ••••1111`.
String paymentAccountIdentity(AppLocalizations l10n, AdminPaymentAccount account) {
  final name =
      account.isBank ? account.bankName : mfsProviderLabel(l10n, account.provider ?? MfsProvider.other);
  return '$name ${account.maskedNumber}'.trim();
}
