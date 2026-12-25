import 'package:flutter/widgets.dart';

import '../../../core/format/bn_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/fund_controls_entities.dart';
import 'registers_strings.dart';

/// Fund controls text, copied from the Angular `fundControls.*`,
/// `auditReports.*` and `welfareFund.*` keys.
class FundStrings extends RegistersStrings {
  const FundStrings(super.l);

  factory FundStrings.of(BuildContext context) =>
      FundStrings(AppLocalizations.of(context));

  String get title => l.fundControlsTitle;
  String get subtitle => l.fundControlsSubtitle;

  String tab(FundSection s) => switch (s) {
        FundSection.incomePolicy => l.fundControlsTabIncomePolicy,
        FundSection.threshold => l.fundControlsTabThreshold,
        FundSection.signatories => l.fundControlsTabSignatories,
        FundSection.audit => l.fundControlsTabAudit,
        FundSection.welfare => l.fundControlsTabWelfare,
      };

  String reminderTitle(String fy) => l.fundControlsReminderTitle(bnNumber(fy, locale: l.localeName));
  String get reminderBody => l.fundControlsReminderBody;

  // Income policy
  String get incomeTitle => l.fundControlsIncomeTitle;
  String get incomeHint => l.fundControlsIncomeHint;
  String get needsJustification => l.fundControlsNeedsJustification;
  String get foreignTitle => l.fundControlsForeignTitle;
  String get foreignBody => l.fundControlsForeignBody;

  // Threshold
  String get thresholdTitle => l.fundControlsThresholdTitle;
  String get thresholdHint => l.fundControlsThresholdHint;
  String get defaultTag => l.fundControlsDefaultTag;
  String get newThreshold => l.fundControlsNewThreshold;
  String get thresholdSave => l.fundControlsThresholdSave;
  String get amountInvalid => l.fundControlsAmountInvalid;

  // Signatories
  String get sgTitle => l.fundControlsSgTitle;
  String get sgBankLetter => l.fundControlsSgBankLetter;
  String get sgAdd => l.fundControlsSgAdd;
  String get sgEmpty => l.fundControlsSgEmpty;
  String get sgMember => l.fundControlsSgMember;
  String get sgBank => l.fundControlsSgBank;
  String get sgBranch => l.fundControlsSgBranch;
  String get sgAccountName => l.fundControlsSgAccountName;
  String get sgValidity => l.fundControlsSgValidity;
  String get sgInactive => l.fundControlsSgInactive;
  String get sgAddTitle => l.fundControlsSgAddTitle;
  String get sgEditTitle => l.fundControlsSgEditTitle;
  String get sgLast4 => l.fundControlsSgLast4;
  String get sgLast4Hint => l.fundControlsSgLast4Hint;
  String get sgLast4Invalid => l.fundControlsSgLast4Invalid;
  String get sgScope => l.fundControlsSgScope;
  String get sgTermId => l.fundControlsSgTermId;
  String get sgValidFrom => l.fundControlsSgValidFrom;
  String get sgValidTo => l.fundControlsSgValidTo;
  String get sgMemberRequired => l.fundControlsSgMemberRequired;
  String get sgDeactivateReason => l.fundControlsSgDeactivateReason;

  // Audit
  String get auUploadTitle => l.fundControlsAuUploadTitle;
  String get auFiscalYear => l.fundControlsAuFiscalYear;
  String get auReportDate => l.fundControlsAuReportDate;
  String get auFile => l.fundControlsAuFile;
  String get auPickFile => l.fundControlsAuPickFile;
  String get auSummary => l.fundControlsAuSummary;
  String get auUpload => l.fundControlsAuUpload;
  String get auListTitle => l.fundControlsAuListTitle;
  String get auEmpty => l.fundControlsAuEmpty;
  String auFyLabel(String fy) => l.fundControlsAuFyLabel(bnNumber(fy, locale: l.localeName));
  String get auPublished => l.fundControlsAuPublished;
  String get auUnpublished => l.fundControlsAuUnpublished;
  String get auNoSummary => l.fundControlsAuNoSummary;
  String get auEditSummary => l.fundControlsAuEditSummary;
  String get auDownload => l.fundControlsAuDownload;
  String get auPublish => l.fundControlsAuPublish;

  // Welfare queue
  String get wfAdminTitle => l.fundControlsWfAdminTitle;
  String get wfNoAutoApproval => l.fundControlsWfNoAutoApproval;
  String get wfStatusLabel => l.fundControlsWfStatusLabel;
  String get wfAllStatuses => l.fundControlsWfAllStatuses;
  String get wfEmpty => l.fundControlsWfEmpty;
  String get wfStartReview => l.fundControlsWfStartReview;
  String get wfDecide => l.fundControlsWfDecide;
  String get wfDisburse => l.fundControlsWfDisburse;
  String wfDecideTitle(String no) => l.fundControlsWfDecideTitle(no);
  String wfRequested(String amount) => l.fundControlsWfRequested(amount);
  String wfApproved(String amount) => l.fundControlsWfApproved(amount);
  String get wfApprovedAmount => l.fundControlsWfApprovedAmount;
  String get wfCommitteeReason => l.fundControlsWfCommitteeReason;
  String get wfReasonRequired => l.fundControlsWfReasonRequired;
  String get wfAmountRequired => l.fundControlsWfAmountRequired;
  String get wfRequestedReason => l.fundControlsWfRequestedReason;

  String wfStatus(String s) => switch (s) {
        'submitted' => l.fundControlsWfStatusSubmitted,
        'under_review' => l.fundControlsWfStatusUnderReview,
        'approved' => l.commonStatusApproved,
        'rejected' => l.commonStatusRejected,
        'disbursed' => l.fundControlsWfStatusDisbursed,
        _ => '—',
      };

  String wfType(String s) => switch (s) {
        'medical' => l.fundControlsWfTypeMedical,
        'emergency' => l.fundControlsWfTypeEmergency,
        'education' => l.fundControlsWfTypeEducation,
        'other' => l.fundControlsWfTypeOther,
        _ => '—',
      };
}
