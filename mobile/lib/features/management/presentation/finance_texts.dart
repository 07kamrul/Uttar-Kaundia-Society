import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../registers/domain/fund_controls_entities.dart' show IncomeSource;
import '../domain/finance_entities.dart';

StatusKind financeStatusKind(FinanceStatus status) => switch (status) {
      FinanceStatus.approved => StatusKind.approved,
      FinanceStatus.pending => StatusKind.pending,
      FinanceStatus.rejected => StatusKind.rejected,
      _ => StatusKind.neutral,
    };

String financeStatusLabel(AppLocalizations l10n, FinanceStatus status) => switch (status) {
      FinanceStatus.approved => l10n.adminFinanceManagementStatusApproved,
      FinanceStatus.pending => l10n.adminFinanceManagementStatusPending,
      FinanceStatus.rejected => l10n.adminFinanceManagementStatusRejected,
      FinanceStatus.draft => l10n.adminFinanceManagementStatusDraft,
      FinanceStatus.unknown => '—',
    };

String financeTypeLabel(AppLocalizations l10n, FinanceType type) => switch (type) {
      FinanceType.income => l10n.adminFinanceManagementTypeIncome,
      FinanceType.expense => l10n.adminFinanceManagementTypeExpense,
      FinanceType.unknown => '—',
    };

String financeSourceLabel(AppLocalizations l10n, PaymentSourceType source) => switch (source) {
      PaymentSourceType.installment => l10n.adminFinanceManagementSourceInstallment,
      PaymentSourceType.picnicPayment => l10n.adminFinanceManagementSourcePicnicPayment,
      PaymentSourceType.costShare => l10n.adminFinanceManagementSourceCostShare,
      PaymentSourceType.unknown => '—',
    };

/// Name of an income source; a key the server no longer lists shows a dash.
String incomeSourceLabel(List<IncomeSource> sources, String key, String lang) {
  for (final source in sources) {
    if (source.key == key) return lang == 'bn' ? source.bn : source.en;
  }
  return '—';
}
