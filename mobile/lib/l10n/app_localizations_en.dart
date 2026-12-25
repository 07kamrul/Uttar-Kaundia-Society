// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get adminAuditLogDetailsClose => 'Close';

  @override
  String get adminAuditLogDetailsTitle => 'Entry Details';

  @override
  String get adminAuditLogDetailsView => 'Details';

  @override
  String get adminAuditLogErrorsLoadFailed => 'Could not load the audit log.';

  @override
  String get adminAuditLogFiltersAction => 'Action';

  @override
  String get adminAuditLogFiltersActor => 'Admin';

  @override
  String get adminAuditLogFiltersAll => 'All';

  @override
  String get adminAuditLogFiltersDateFrom => 'From date';

  @override
  String get adminAuditLogFiltersDateTo => 'To date';

  @override
  String get adminAuditLogFiltersEntityType => 'Entity type';

  @override
  String get adminAuditLogNoEntries => 'No audit log entries yet.';

  @override
  String get adminAuditLogNoEntriesMatch =>
      'No entries match the selected filters.';

  @override
  String get adminAuditLogPaginationNext => 'Next';

  @override
  String get adminAuditLogPaginationPageSize => 'Per page';

  @override
  String get adminAuditLogPaginationPrev => 'Previous';

  @override
  String adminAuditLogPaginationRange(
      Object from_val, Object to_val, Object total) {
    return '$from_val–$to_val of $total';
  }

  @override
  String get adminAuditLogSubtitle =>
      'Who approved, rejected, or changed what, and when';

  @override
  String get adminAuditLogTableAction => 'Action';

  @override
  String get adminAuditLogTableActor => 'Admin';

  @override
  String get adminAuditLogTableDetail => 'Detail';

  @override
  String get adminAuditLogTableEntity => 'Entity';

  @override
  String get adminAuditLogTableTime => 'Time';

  @override
  String get adminAuditLogTitle => 'Audit Log';

  @override
  String get adminConfigListsActionsCancel => 'Cancel';

  @override
  String get adminConfigListsActionsEditLabel => 'Edit label';

  @override
  String get adminConfigListsActionsMoveDown => 'Move down';

  @override
  String get adminConfigListsActionsMoveUp => 'Move up';

  @override
  String get adminConfigListsActionsSave => 'Save';

  @override
  String get adminConfigListsActivate => 'Activate';

  @override
  String get adminConfigListsActive => 'Active';

  @override
  String get adminConfigListsAddItem => 'Add New Item';

  @override
  String get adminConfigListsCategoriesDocumentType => 'Document Types';

  @override
  String get adminConfigListsCategoriesEventCategory => 'Event Categories';

  @override
  String get adminConfigListsCategoriesFinanceExpenseCategory =>
      'Fund expense categories';

  @override
  String get adminConfigListsCategoriesFinanceIncomeCategory =>
      'Fund income categories';

  @override
  String get adminConfigListsCategoriesNoticeCategory => 'Notice Categories';

  @override
  String get adminConfigListsCategoriesPaymentAccount =>
      'Payment accounts (value = method, label = account details)';

  @override
  String get adminConfigListsCategoriesPropertyType => 'Property Types';

  @override
  String get adminConfigListsDeactivate => 'Deactivate';

  @override
  String get adminConfigListsErrorsLoadFailed =>
      'Could not load config list items.';

  @override
  String get adminConfigListsErrorsSaveFailed => 'Could not save the change.';

  @override
  String get adminConfigListsFormLabel => 'Label (optional)';

  @override
  String get adminConfigListsFormSubmit => 'Add Item';

  @override
  String get adminConfigListsFormValue => 'Value';

  @override
  String get adminConfigListsInactive => 'Inactive';

  @override
  String get adminConfigListsNoItems => 'No items in this category yet.';

  @override
  String get adminConfigListsSubtitle =>
      'Manage option lists used across the registration form and other screens';

  @override
  String get adminConfigListsTitle => 'Config Lists';

  @override
  String get adminEventsCreate => 'New Event';

  @override
  String get adminEventsCreateFirst => 'Create your first event';

  @override
  String get adminEventsDeleteModalConfirmLabel => 'Delete';

  @override
  String get adminEventsDeleteModalMessageSuffix =>
      'will be permanently deleted.';

  @override
  String get adminEventsDeleteModalTitle => 'Delete event';

  @override
  String get adminEventsEmptyHelper =>
      'Published and draft events will appear here.';

  @override
  String get adminEventsErrorsLoadFailed => 'Could not load events.';

  @override
  String get adminEventsErrorsSaveFailed => 'Could not save the event.';

  @override
  String get adminEventsFiltersAll => 'All';

  @override
  String get adminEventsFiltersAllCategories => 'All categories';

  @override
  String get adminEventsFiltersCategory => 'Category filter';

  @override
  String get adminEventsFiltersDraft => 'Drafts';

  @override
  String get adminEventsFiltersPublished => 'Published';

  @override
  String get adminEventsFormCategory => 'Category';

  @override
  String get adminEventsFormCreate => 'Create';

  @override
  String get adminEventsFormCreateTitle => 'New event';

  @override
  String get adminEventsFormDescription => 'Description';

  @override
  String get adminEventsFormEditTitle => 'Edit event';

  @override
  String get adminEventsFormEndAt => 'Ends';

  @override
  String get adminEventsFormEndBeforeStart =>
      'End must be after the start time.';

  @override
  String get adminEventsFormLocation => 'Location';

  @override
  String get adminEventsFormMembersOnly =>
      'Members only (hidden from the public feed)';

  @override
  String get adminEventsFormNoCategory => 'No category';

  @override
  String get adminEventsFormPublished => 'Published';

  @override
  String get adminEventsFormStartAt => 'Starts';

  @override
  String get adminEventsFormStartAtRequired =>
      'Start date and time are required.';

  @override
  String get adminEventsFormTitle => 'Title';

  @override
  String get adminEventsMembersOnlyBadge => 'Members only';

  @override
  String get adminEventsNoItems => 'No events yet.';

  @override
  String get adminEventsPublish => 'Publish';

  @override
  String get adminEventsStatusDraft => 'Draft';

  @override
  String get adminEventsStatusPublished => 'Published';

  @override
  String get adminEventsSubtitle =>
      'Schedule the council\'s programme and publish it';

  @override
  String get adminEventsTitle => 'Events';

  @override
  String get adminEventsUnpublish => 'Unpublish';

  @override
  String get adminFeeSettingsActive => 'Active';

  @override
  String get adminFeeSettingsAddVersion => 'Add New Version';

  @override
  String get adminFeeSettingsCalculatorFee => 'Monthly Fee';

  @override
  String get adminFeeSettingsCalculatorLandSize => 'Land Size (decimal)';

  @override
  String get adminFeeSettingsCalculatorTitle => 'Fee Calculator';

  @override
  String get adminFeeSettingsConfirmMessage =>
      'The current version will be deactivated from today. Save the new version?';

  @override
  String get adminFeeSettingsConfirmTitle => 'Confirm New Version';

  @override
  String get adminFeeSettingsErrorsLoadFailed => 'Could not load fee settings.';

  @override
  String get adminFeeSettingsErrorsLoadHistoryFailed =>
      'Could not load fee setting history.';

  @override
  String get adminFeeSettingsFormAdditionalRate =>
      'Additional Rate per Decimal';

  @override
  String get adminFeeSettingsFormAdditionalRateHint =>
      'Each additional decimal, or part of a decimal, is charged in full.';

  @override
  String get adminFeeSettingsFormBaseAmount => 'Base Amount';

  @override
  String get adminFeeSettingsFormBaseThreshold => 'Base Threshold (decimals)';

  @override
  String get adminFeeSettingsFormKey => 'Fee';

  @override
  String get adminFeeSettingsFormStartDate => 'Start Date (optional)';

  @override
  String get adminFeeSettingsFormStartDateHint =>
      'Leave empty to take effect from today';

  @override
  String get adminFeeSettingsFormSubmit => 'Save';

  @override
  String get adminFeeSettingsFormUnit => 'Unit';

  @override
  String get adminFeeSettingsFormValue => 'Value';

  @override
  String get adminFeeSettingsHideHistory => 'Hide History';

  @override
  String get adminFeeSettingsInactive => 'Inactive';

  @override
  String get adminFeeSettingsKeysAdmissionFee => 'Admission Fee';

  @override
  String get adminFeeSettingsKeysMonthlySubscription =>
      'Monthly Subscription Rate';

  @override
  String get adminFeeSettingsNoSettings => 'No fee settings configured yet.';

  @override
  String get adminFeeSettingsSubtitle =>
      'Manage versioned fee rates with effective date ranges';

  @override
  String get adminFeeSettingsTableStartDate => 'Start Date';

  @override
  String get adminFeeSettingsTableUnit => 'Unit';

  @override
  String adminFeeSettingsTieredSummary(
      Object base, Object rate, Object threshold) {
    return '$base Taka up to $threshold decimal + $rate Taka for each additional decimal (a partial decimal counts as a full one)';
  }

  @override
  String get adminFeeSettingsTitle => 'Fee Settings';

  @override
  String get adminFeeSettingsUnitsPercent => '%';

  @override
  String get adminFeeSettingsUnitsTaka => 'Taka';

  @override
  String get adminFeeSettingsViewHistory => 'View History';

  @override
  String get adminFinanceManagementActionsApprove => 'Approve';

  @override
  String get adminFinanceManagementActionsReject => 'Reject';

  @override
  String get adminFinanceManagementActionsReverse => 'Reverse';

  @override
  String get adminFinanceManagementActionsSaveDraft => 'Save draft';

  @override
  String get adminFinanceManagementActionsSavePending => 'Save & submit';

  @override
  String get adminFinanceManagementActionsSubmit => 'Submit for approval';

  @override
  String get adminFinanceManagementCreate => 'New transaction';

  @override
  String get adminFinanceManagementCreateTitle => 'Add a transaction';

  @override
  String get adminFinanceManagementEditTitle => 'Edit transaction';

  @override
  String get adminFinanceManagementErrorsAmountRequired =>
      'Enter an amount greater than zero.';

  @override
  String get adminFinanceManagementErrorsAttachmentFailed =>
      'Attachment upload failed.';

  @override
  String get adminFinanceManagementErrorsCategoryAddFailed =>
      'Could not add the category.';

  @override
  String get adminFinanceManagementErrorsCategoryRequired =>
      'Select a category.';

  @override
  String get adminFinanceManagementErrorsDescriptionRequired =>
      'Enter a description.';

  @override
  String get adminFinanceManagementErrorsLoadFailed =>
      'Could not load the list. Please retry.';

  @override
  String get adminFinanceManagementErrorsReasonRequired =>
      'A reason is required.';

  @override
  String get adminFinanceManagementFiltersAllCategories => 'All categories';

  @override
  String get adminFinanceManagementFiltersAllTypes => 'All types';

  @override
  String get adminFinanceManagementFiltersCategory => 'Category';

  @override
  String get adminFinanceManagementFiltersReset => 'Reset';

  @override
  String get adminFinanceManagementFiltersSearch =>
      'Search description/reference…';

  @override
  String get adminFinanceManagementFiltersType => 'Type';

  @override
  String get adminFinanceManagementFormAddCategory =>
      'Add new category (Enter)';

  @override
  String get adminFinanceManagementFormAmount => 'Amount';

  @override
  String get adminFinanceManagementFormAttachment => 'Attachment (image/PDF)';

  @override
  String get adminFinanceManagementFormCategory => 'Category';

  @override
  String get adminFinanceManagementFormDate => 'Date';

  @override
  String get adminFinanceManagementFormDescription => 'Description';

  @override
  String get adminFinanceManagementFormInternalNotes => 'Internal notes';

  @override
  String get adminFinanceManagementFormInternalNotesHint =>
      'Members never see these notes.';

  @override
  String get adminFinanceManagementFormReference => 'Reference no.';

  @override
  String get adminFinanceManagementFormReferenceAuto =>
      'Leave empty to auto-generate';

  @override
  String get adminFinanceManagementLedgerApprovedBy => 'Approved by';

  @override
  String adminFinanceManagementLedgerCount(Object count) {
    return '$count transactions';
  }

  @override
  String get adminFinanceManagementLedgerCreatedBy => 'Created by';

  @override
  String get adminFinanceManagementLedgerEditWindowClosed =>
      'Direct edits close 7 days after approval — create a reversal to correct it.';

  @override
  String get adminFinanceManagementLedgerEmpty => 'No transactions';

  @override
  String get adminFinanceManagementLedgerEmptyHint =>
      'Add the first entry with \'New transaction\'.';

  @override
  String get adminFinanceManagementLedgerInternalNotes =>
      'Internal notes (committee only)';

  @override
  String get adminFinanceManagementLedgerLinkedPayment => 'Linked payment';

  @override
  String adminFinanceManagementLedgerPage(Object page, Object total) {
    return 'Page $page of $total';
  }

  @override
  String get adminFinanceManagementLedgerReference => 'Reference';

  @override
  String get adminFinanceManagementLedgerRejectionReason => 'Rejection reason';

  @override
  String get adminFinanceManagementLedgerReversalOf =>
      'Reversal of transaction';

  @override
  String get adminFinanceManagementLedgerStatus => 'Status';

  @override
  String get adminFinanceManagementLedgerViewAttachment => 'View attachment';

  @override
  String get adminFinanceManagementModalsApproveConfirm => 'Approve';

  @override
  String get adminFinanceManagementModalsApproveTitle => 'Approve transaction';

  @override
  String get adminFinanceManagementModalsApproveTwoPerson =>
      'Two-person control: the creator cannot approve their own entry — another committee member approves.';

  @override
  String get adminFinanceManagementModalsDeleteConfirm => 'Delete';

  @override
  String get adminFinanceManagementModalsDeleteReason =>
      'Reason (kept in the audit log)';

  @override
  String get adminFinanceManagementModalsDeleteTitle => 'Delete transaction';

  @override
  String get adminFinanceManagementModalsRejectConfirm => 'Reject';

  @override
  String get adminFinanceManagementModalsRejectReason => 'Rejection reason';

  @override
  String get adminFinanceManagementModalsRejectTitle => 'Reject transaction';

  @override
  String get adminFinanceManagementModalsReverseConfirm => 'Create reversal';

  @override
  String get adminFinanceManagementModalsReverseReason => 'Correction reason';

  @override
  String get adminFinanceManagementModalsReverseTitle =>
      'Reversal (correction entry)';

  @override
  String get adminFinanceManagementNoticeAll => 'All time';

  @override
  String get adminFinanceManagementNoticeDone => 'Notice published ✓';

  @override
  String get adminFinanceManagementNoticeMonth => 'This month';

  @override
  String get adminFinanceManagementNoticePeriod => 'Report period';

  @override
  String get adminFinanceManagementNoticePublish => 'Publish report notice';

  @override
  String get adminFinanceManagementNoticeYear => 'This year';

  @override
  String get adminFinanceManagementOverviewBalance => 'Current balance';

  @override
  String get adminFinanceManagementOverviewMonthNet => 'This month\'s net';

  @override
  String get adminFinanceManagementOverviewNoRecent => 'No transactions yet.';

  @override
  String get adminFinanceManagementOverviewPending => 'Pending approvals';

  @override
  String get adminFinanceManagementOverviewRecent => 'Last 5 transactions';

  @override
  String get adminFinanceManagementPaymentLinkAllSources => 'All sources';

  @override
  String adminFinanceManagementPaymentLinkAlreadyLinked(
      Object id, Object source) {
    return 'Currently linked: $source #$id';
  }

  @override
  String get adminFinanceManagementPaymentLinkEmpty =>
      'No unlinked payments match this filter.';

  @override
  String get adminFinanceManagementPaymentLinkSearchPlaceholder =>
      'Search member name…';

  @override
  String get adminFinanceManagementPaymentLinkTitle =>
      'Link an existing payment (avoids double counting)';

  @override
  String get adminFinanceManagementSourceCostShare => 'Cost share';

  @override
  String get adminFinanceManagementSourceInstallment => 'Monthly subscription';

  @override
  String get adminFinanceManagementSourcePicnicPayment => 'Picnic fee';

  @override
  String get adminFinanceManagementStatusAll => 'All';

  @override
  String get adminFinanceManagementStatusApproved => 'Approved';

  @override
  String get adminFinanceManagementStatusDraft => 'Draft';

  @override
  String get adminFinanceManagementStatusPending => 'Pending';

  @override
  String get adminFinanceManagementStatusRejected => 'Rejected';

  @override
  String get adminFinanceManagementSubtitle =>
      'Record, edit and approve fund transactions';

  @override
  String get adminFinanceManagementTitle => 'Finance Management';

  @override
  String get adminFinanceManagementTypeExpense => 'Expense';

  @override
  String get adminFinanceManagementTypeIncome => 'Income';

  @override
  String get adminInstallmentsErrorsLoadInstallmentsFailed =>
      'Could not load installment data.';

  @override
  String get adminInstallmentsErrorsLoadMembersFailed =>
      'Could not load member list.';

  @override
  String get adminInstallmentsMarkPaidButton => 'Mark as Paid';

  @override
  String get adminInstallmentsNoInstallments =>
      'This member has no installments.';

  @override
  String get adminInstallmentsNoMembers => 'No members found.';

  @override
  String get adminInstallmentsPaid => 'Paid';

  @override
  String get adminInstallmentsPermissionRequired => 'Permission required';

  @override
  String get adminInstallmentsSelectMember => 'Select a member.';

  @override
  String get adminInstallmentsSubtitle =>
      'Select a member to view and update monthly installment status';

  @override
  String get adminInstallmentsTitle => 'Subscription Management';

  @override
  String get adminMemberDetailDue => 'Due';

  @override
  String get adminMemberDetailFAdmissionFee => 'Admission fee';

  @override
  String get adminMemberDetailFApprovedBy => 'Reviewed by';

  @override
  String get adminMemberDetailFContribution => 'Contribution status';

  @override
  String get adminMemberDetailFDag => 'Dag no. (CS / RS)';

  @override
  String get adminMemberDetailFDob => 'Date of birth';

  @override
  String get adminMemberDetailFDueTotal => 'Due total';

  @override
  String get adminMemberDetailFEmail => 'Email';

  @override
  String get adminMemberDetailFExtraHeads => 'Extra heads';

  @override
  String get adminMemberDetailFFatherOrHusband => 'Father\'s/husband\'s name';

  @override
  String get adminMemberDetailFGender => 'Gender';

  @override
  String get adminMemberDetailFHolding => 'Holding no.';

  @override
  String get adminMemberDetailFJoined => 'Applied on';

  @override
  String get adminMemberDetailFKhatian => 'Khatian no.';

  @override
  String get adminMemberDetailFLandSize => 'Land size (decimal)';

  @override
  String get adminMemberDetailFMemberId => 'Member ID';

  @override
  String get adminMemberDetailFMobile => 'Mobile';

  @override
  String get adminMemberDetailFMonthly => 'Monthly subscription';

  @override
  String get adminMemberDetailFMother => 'Mother\'s name';

  @override
  String get adminMemberDetailFMyShare => 'My share (decimal)';

  @override
  String get adminMemberDetailFName => 'Full name';

  @override
  String get adminMemberDetailFNid => 'NID / birth certificate';

  @override
  String get adminMemberDetailFOccupation => 'Occupation';

  @override
  String get adminMemberDetailFOwnership => 'Ownership';

  @override
  String get adminMemberDetailFPaidOn => 'Paid on';

  @override
  String get adminMemberDetailFPaidTotal => 'Paid total';

  @override
  String get adminMemberDetailFPermanentAddress => 'Permanent address';

  @override
  String get adminMemberDetailFPresentAddress => 'Present address';

  @override
  String get adminMemberDetailFReceiptNo => 'Receipt no.';

  @override
  String get adminMemberDetailFRejectionReason => 'Rejection reason';

  @override
  String get adminMemberDetailFReviewedAt => 'Reviewed on';

  @override
  String get adminMemberDetailFUpdated => 'Last updated';

  @override
  String get adminMemberDetailFUrgentContact => 'Emergency contact';

  @override
  String get adminMemberDetailFullyPaid => 'Fully Paid';

  @override
  String get adminMemberDetailLoadFailed => 'Could not load member details.';

  @override
  String get adminMemberDetailMemberPhoto => 'Member photo';

  @override
  String get adminMemberDetailMonthsOverdue => 'months overdue';

  @override
  String get adminMemberDetailNoAudit => 'No audit entries.';

  @override
  String get adminMemberDetailNoInstallments => 'No installments yet.';

  @override
  String get adminMemberDetailNoNominees => 'No nominees.';

  @override
  String get adminMemberDetailNoPicnic => 'No picnic payments.';

  @override
  String get adminMemberDetailNoProperties => 'No properties.';

  @override
  String get adminMemberDetailOpenInstallments => 'Manage installments';

  @override
  String get adminMemberDetailPaid => 'Paid';

  @override
  String get adminMemberDetailReceiptPhoto => 'Payment receipt';

  @override
  String get adminMemberDetailSectionsAudit => 'Audit trail';

  @override
  String get adminMemberDetailSectionsContact => 'Contact';

  @override
  String get adminMemberDetailSectionsDocuments => 'Documents';

  @override
  String get adminMemberDetailSectionsFees => 'Fees & subscription';

  @override
  String get adminMemberDetailSectionsIdentity => 'Identity';

  @override
  String get adminMemberDetailSectionsInstallments => 'Installments';

  @override
  String get adminMemberDetailSectionsMembership => 'Membership status';

  @override
  String get adminMemberDetailSectionsNominees => 'Nominees';

  @override
  String get adminMemberDetailSectionsPicnic => 'Picnic payments';

  @override
  String get adminMemberDetailSectionsProperty => 'Property';

  @override
  String get adminMemberDetailSignature => 'Signature';

  @override
  String get adminMemberDetailTitle => 'Member Details';

  @override
  String get adminMembersListDeleteMemberTitle => 'Delete member';

  @override
  String get adminMembersListDeleteModalConfirmLabel => 'Delete';

  @override
  String get adminMembersListDeleteModalMessageSuffix =>
      '\'s member record will be permanently deleted. This action cannot be undone.';

  @override
  String get adminMembersListDeleteModalTitle => 'Delete Record?';

  @override
  String get adminMembersListErrorsLoadFailed => 'Could not load member list.';

  @override
  String get adminMembersListFullyPaid => 'Fully Paid';

  @override
  String get adminMembersListNoMembers => 'No members found.';

  @override
  String get adminMembersListResetModalConfirmLabel => 'Reset & Email';

  @override
  String get adminMembersListResetModalMessageSuffix =>
      '\'s login password will be reset, and the new password will be emailed to the member\'s registered email address.';

  @override
  String adminMembersListResetModalSuccessMessage(Object name) {
    return 'Password reset successfully. A new password has been emailed to $name\'s registered email address.';
  }

  @override
  String get adminMembersListResetModalSuccessNoEmail =>
      'Password reset successfully, but the email could not be sent. Please share this temporary password with the member directly:';

  @override
  String get adminMembersListResetModalTitle => 'Reset Password?';

  @override
  String get adminMembersListResetPasswordTitle =>
      'Reset password and email new credentials';

  @override
  String get adminMembersListSubtitle =>
      'View members\' information and subscription status';

  @override
  String get adminMembersListTableHeadersContributionStatus =>
      'Contribution Status';

  @override
  String get adminMembersListTableHeadersMobile => 'Mobile';

  @override
  String get adminMembersListTitle => 'All Members';

  @override
  String get adminMembersListViewDetailsTitle => 'View member details';

  @override
  String get adminNoticesCreate => 'New Notice';

  @override
  String get adminNoticesCreateFirst => 'Create your first notice';

  @override
  String get adminNoticesDeleteModalConfirmLabel => 'Delete';

  @override
  String get adminNoticesDeleteModalMessageSuffix =>
      'will be permanently deleted.';

  @override
  String get adminNoticesDeleteModalTitle => 'Delete notice';

  @override
  String get adminNoticesEmptyHelper =>
      'Published and draft notices will appear here.';

  @override
  String get adminNoticesErrorsLoadFailed => 'Could not load notices.';

  @override
  String get adminNoticesErrorsSaveFailed => 'Could not save the notice.';

  @override
  String get adminNoticesFiltersAll => 'All';

  @override
  String get adminNoticesFiltersAllCategories => 'All categories';

  @override
  String get adminNoticesFiltersCategory => 'Category filter';

  @override
  String get adminNoticesFiltersDraft => 'Drafts';

  @override
  String get adminNoticesFiltersPublished => 'Published';

  @override
  String get adminNoticesFormBody => 'Body';

  @override
  String get adminNoticesFormCategory => 'Category';

  @override
  String get adminNoticesFormCreate => 'Create';

  @override
  String get adminNoticesFormCreateTitle => 'New notice';

  @override
  String get adminNoticesFormEditTitle => 'Edit notice';

  @override
  String get adminNoticesFormMembersOnly =>
      'Members only (hidden from the public feed)';

  @override
  String get adminNoticesFormNoCategory => 'No category';

  @override
  String get adminNoticesFormPublishAt => 'Publish at';

  @override
  String get adminNoticesFormPublishAtHint =>
      'Optional. A scheduled notice stays hidden until this time passes.';

  @override
  String get adminNoticesFormPublished => 'Published';

  @override
  String get adminNoticesFormTitle => 'Title';

  @override
  String get adminNoticesMembersOnlyBadge => 'Members only';

  @override
  String get adminNoticesNoItems => 'No notices yet.';

  @override
  String get adminNoticesPublish => 'Publish';

  @override
  String get adminNoticesStatusDraft => 'Draft';

  @override
  String get adminNoticesStatusPublished => 'Published';

  @override
  String get adminNoticesStatusScheduled => 'Scheduled';

  @override
  String get adminNoticesSubtitle =>
      'Write and publish bulletins to members and visitors';

  @override
  String get adminNoticesTitle => 'Notices';

  @override
  String get adminNoticesUnpublish => 'Unpublish';

  @override
  String get adminPaymentVerificationsApprove => 'Approve';

  @override
  String get adminPaymentVerificationsLoadError => 'Failed to load payments.';

  @override
  String get adminPaymentVerificationsMethod => 'Method';

  @override
  String get adminPaymentVerificationsPaidOn => 'Paid on';

  @override
  String get adminPaymentVerificationsReason => 'Reason shown to the member';

  @override
  String get adminPaymentVerificationsReasonPlaceholder =>
      'e.g. Transaction ID not found in bKash statement';

  @override
  String get adminPaymentVerificationsReject => 'Reject';

  @override
  String get adminPaymentVerificationsRejectTitle => 'Reject payment';

  @override
  String get adminPaymentVerificationsSender => 'Paid from';

  @override
  String get adminPaymentVerificationsSubtitle =>
      'Verify installment payments submitted by members against your account statement.';

  @override
  String get adminPaymentVerificationsTitle => 'Payment Verifications';

  @override
  String get adminPaymentVerificationsViewProof => 'View receipt';

  @override
  String get adminPicnicPaymentsDateFrom => 'From';

  @override
  String get adminPicnicPaymentsDateTo => 'To';

  @override
  String get adminPicnicPaymentsHeadsColumn => 'Additional Heads';

  @override
  String get adminPicnicPaymentsReceiptColumn => 'Receipt No';

  @override
  String get adminPropertyRequestsActionsAdd => 'Add';

  @override
  String get adminPropertyRequestsActionsDelete => 'Delete';

  @override
  String get adminPropertyRequestsActionsEdit => 'Edit';

  @override
  String get adminPropertyRequestsApproveButton => 'Approve';

  @override
  String get adminPropertyRequestsApproveModalConfirmLabel => 'Approve';

  @override
  String get adminPropertyRequestsApproveModalMessageSuffix =>
      'will be applied to the member\'s records.';

  @override
  String get adminPropertyRequestsApproveModalTitle => 'Approve request';

  @override
  String get adminPropertyRequestsCancelButton => 'Cancel';

  @override
  String get adminPropertyRequestsCancelModalConfirmLabel => 'Cancel request';

  @override
  String get adminPropertyRequestsCancelModalMessageSuffix =>
      'will be cancelled.';

  @override
  String get adminPropertyRequestsCancelModalPlaceholder =>
      'Enter the reason for cancelling...';

  @override
  String get adminPropertyRequestsCancelModalTitle => 'Cancel request';

  @override
  String get adminPropertyRequestsCancelReasonLabel => 'Cancel reason';

  @override
  String get adminPropertyRequestsDeleteRequestNote =>
      'This member requested deletion of this property.';

  @override
  String get adminPropertyRequestsErrorsLoadFailed => 'Could not load list.';

  @override
  String get adminPropertyRequestsErrorsReasonRequired =>
      'A reason is required to cancel.';

  @override
  String get adminPropertyRequestsNoRequests => 'No property requests found';

  @override
  String get adminPropertyRequestsStatusLabelsAll => 'All';

  @override
  String get adminPropertyRequestsStatusLabelsApproved => 'Approved';

  @override
  String get adminPropertyRequestsStatusLabelsCancelled => 'Cancelled';

  @override
  String get adminPropertyRequestsStatusLabelsPending => 'Pending';

  @override
  String get adminPropertyRequestsSubtitle =>
      'Review member requests to add, edit, or delete properties';

  @override
  String get adminPropertyRequestsTableHeadersAction => 'Action';

  @override
  String get adminPropertyRequestsTableHeadersDate => 'Submitted';

  @override
  String get adminPropertyRequestsTableHeadersProperty => 'Property';

  @override
  String get adminPropertyRequestsTableHeadersReference => 'Reference';

  @override
  String get adminPropertyRequestsTitle => 'Property Requests';

  @override
  String get adminRoadmapAdd => 'New item';

  @override
  String get adminRoadmapAddHere => 'Add';

  @override
  String get adminRoadmapArchiveButton => 'Archive cycle';

  @override
  String get adminRoadmapArchiveConfirm => 'Archive';

  @override
  String adminRoadmapArchiveCycleSummary(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String adminRoadmapArchiveDone(Object n) {
    return '$n items archived.';
  }

  @override
  String get adminRoadmapArchiveEmpty => 'No cycles archived yet.';

  @override
  String get adminRoadmapArchiveHistory => 'Archived cycles';

  @override
  String get adminRoadmapArchiveMessage =>
      'Archived items leave the member page but stay in the history.';

  @override
  String get adminRoadmapArchiveOnlyDone =>
      'Archive completed items only (the rest carry over)';

  @override
  String get adminRoadmapArchiveTitle => 'Archive roadmap cycle';

  @override
  String get adminRoadmapDeleteTitle => 'Delete this roadmap item?';

  @override
  String get adminRoadmapErrorsGeneric =>
      'The action could not be completed. Please try again.';

  @override
  String get adminRoadmapErrorsTextRequired => 'Describe the plan.';

  @override
  String get adminRoadmapFormCreateTitle => 'Add roadmap item';

  @override
  String get adminRoadmapFormEditTitle => 'Edit roadmap item';

  @override
  String get adminRoadmapFormMoveHint =>
      'On save the item moves to the end of the selected timeframe.';

  @override
  String get adminRoadmapFormNote => 'Update / note (optional)';

  @override
  String get adminRoadmapFormNotePlaceholder =>
      'e.g. Sand filling has started, expected to finish by November';

  @override
  String get adminRoadmapFormOwner => 'Responsible (optional)';

  @override
  String get adminRoadmapFormOwnerPlaceholder => 'e.g. General Secretary';

  @override
  String get adminRoadmapFormStatus => 'Status';

  @override
  String get adminRoadmapFormTargetDate => 'Target date (optional)';

  @override
  String get adminRoadmapFormText => 'Plan';

  @override
  String get adminRoadmapFormTimeframe => 'Timeframe';

  @override
  String get adminRoadmapMoveDown => 'Move down';

  @override
  String get adminRoadmapMoveUp => 'Move up';

  @override
  String get adminRoadmapNotifyOnDone =>
      'Notify members when an item is completed';

  @override
  String adminRoadmapOverall(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String get adminRoadmapStatusAria => 'Change status';

  @override
  String get adminRoadmapSubtitle =>
      'Add, edit and update progress on short, mid and long term plans. Every change is recorded in the audit log.';

  @override
  String get adminRoadmapTitle => 'Roadmap Management';

  @override
  String get adminRoadmapViewAsMember => 'Member view';

  @override
  String get adminRoleManagementCreateAdminEmailLabel => 'Email';

  @override
  String get adminRoleManagementCreateAdminNameLabel => 'Name';

  @override
  String get adminRoleManagementCreateAdminNamePlaceholder => 'Full name';

  @override
  String get adminRoleManagementCreateAdminPasswordLabel => 'Password';

  @override
  String get adminRoleManagementCreateAdminRoleLabel => 'Role';

  @override
  String get adminRoleManagementCreateAdminSubmitButton =>
      'Create Administrator';

  @override
  String get adminRoleManagementCreateAdminSubtitle =>
      'Create a new administrator account with an email and password.';

  @override
  String get adminRoleManagementCreateAdminSuccessPrefix =>
      'New administrator created:';

  @override
  String get adminRoleManagementCreateAdminTitle => 'Create New Administrator';

  @override
  String get adminRoleManagementErrorsAssignRoleFailed =>
      'Could not assign role.';

  @override
  String get adminRoleManagementErrorsCreateUserFailed =>
      'Could not create new administrator.';

  @override
  String get adminRoleManagementErrorsLoadOverridesFailed =>
      'Could not load individual permissions.';

  @override
  String get adminRoleManagementErrorsLoadPermissionsFailed =>
      'Could not load permission list.';

  @override
  String get adminRoleManagementErrorsLoadRolesFailed =>
      'Could not load role list.';

  @override
  String get adminRoleManagementErrorsLoadUsersFailed =>
      'Could not load user list.';

  @override
  String get adminRoleManagementErrorsSaveChangeFailed =>
      'Could not save the change.';

  @override
  String get adminRoleManagementErrorsSaveOverridesFailed =>
      'Could not save individual permissions.';

  @override
  String get adminRoleManagementTitle => 'Role & Permission Management';

  @override
  String get adminRoleManagementUserOverridesApplyButton => 'Apply';

  @override
  String get adminRoleManagementUserOverridesAssignRoleLabel => 'Assign Role';

  @override
  String get adminRoleManagementUserOverridesGrantOption => 'Grant Extra';

  @override
  String get adminRoleManagementUserOverridesNoOverrides =>
      'This user has no individual permissions.';

  @override
  String get adminRoleManagementUserOverridesPermissionLabel => 'Permission';

  @override
  String get adminRoleManagementUserOverridesRevokeOption => 'Revoke';

  @override
  String get adminRoleManagementUserOverridesSaveRoleButton => 'Save Role';

  @override
  String get adminRoleManagementUserOverridesSubtitle =>
      'Grant or revoke additional permissions for a specific user, outside their role\'s defaults.';

  @override
  String get adminRoleManagementUserOverridesTitle => 'User-Specific Overrides';

  @override
  String get adminRoleManagementUserOverridesUserLabel => 'User';

  @override
  String get adminSocietyCostsCreate => 'New Cost';

  @override
  String get adminSocietyCostsCreateTitle => 'Record a society cost';

  @override
  String get adminSocietyCostsDeleteMessage =>
      'This will delete the cost and its split. This cannot be undone.';

  @override
  String get adminSocietyCostsDeleteTitle => 'Delete cost';

  @override
  String get adminSocietyCostsEditTitle => 'Edit cost';

  @override
  String get adminSocietyCostsEmptyState => 'No costs recorded yet';

  @override
  String get adminSocietyCostsErrorsAmountRequired =>
      'Enter an amount greater than zero.';

  @override
  String get adminSocietyCostsErrorsDateRequired =>
      'The incurred date is required.';

  @override
  String get adminSocietyCostsErrorsLoadFailed =>
      'Could not load society costs. Please try again.';

  @override
  String get adminSocietyCostsErrorsPaymentFailed =>
      'Could not record the payment. Please try again.';

  @override
  String get adminSocietyCostsErrorsReceiptUploadFailed =>
      'The cost was saved, but the receipt upload failed. Try uploading it again from Edit.';

  @override
  String get adminSocietyCostsErrorsSaveFailed =>
      'Could not save the cost. Please try again.';

  @override
  String get adminSocietyCostsErrorsSplitPreviewFailed =>
      'Could not compute the split preview.';

  @override
  String get adminSocietyCostsErrorsTitleRequired => 'A title is required.';

  @override
  String get adminSocietyCostsExportCsv => 'Export CSV';

  @override
  String get adminSocietyCostsFiltersAll => 'All';

  @override
  String get adminSocietyCostsFiltersAllCategories => 'All categories';

  @override
  String get adminSocietyCostsFiltersAllSources => 'All sources';

  @override
  String get adminSocietyCostsFiltersBilled => 'Billing status';

  @override
  String get adminSocietyCostsFiltersBilledOnly => 'Billed to members';

  @override
  String get adminSocietyCostsFiltersCategory => 'Category';

  @override
  String get adminSocietyCostsFiltersReset => 'Reset';

  @override
  String get adminSocietyCostsFiltersSearch => 'Search';

  @override
  String get adminSocietyCostsFiltersSearchPlaceholder => 'Search by title…';

  @override
  String get adminSocietyCostsFiltersSource => 'Payment source';

  @override
  String get adminSocietyCostsFiltersUnbilledOnly => 'Not billed';

  @override
  String get adminSocietyCostsFormAmount => 'Amount (৳)';

  @override
  String get adminSocietyCostsFormCategory => 'Category';

  @override
  String get adminSocietyCostsFormDate => 'Incurred date';

  @override
  String get adminSocietyCostsFormDescription => 'Description';

  @override
  String get adminSocietyCostsFormNoCategory => 'No category';

  @override
  String get adminSocietyCostsFormNotes => 'Notes';

  @override
  String get adminSocietyCostsFormReceipt => 'Receipt (image/PDF)';

  @override
  String get adminSocietyCostsFormSource => 'Paid from';

  @override
  String get adminSocietyCostsFormTitle => 'Title';

  @override
  String get adminSocietyCostsNotBilled => 'Not billed';

  @override
  String get adminSocietyCostsPaymentAmount => 'Amount paid now (৳)';

  @override
  String get adminSocietyCostsPaymentRemaining => 'remaining';

  @override
  String get adminSocietyCostsPaymentTitle => 'Record payment';

  @override
  String get adminSocietyCostsRecordPayment => 'Record payment';

  @override
  String get adminSocietyCostsShareStatusPaid => 'Paid';

  @override
  String get adminSocietyCostsShareStatusPartial => 'Partial';

  @override
  String get adminSocietyCostsShareStatusUnpaid => 'Unpaid';

  @override
  String get adminSocietyCostsSourceMemberBilled => 'Member billed';

  @override
  String get adminSocietyCostsSourceSocietyFund => 'Society fund';

  @override
  String get adminSocietyCostsSplitConfirm => 'Confirm split';

  @override
  String get adminSocietyCostsSplitMismatchWarning =>
      'The amounts do not add up to the cost total. Adjust them, or confirm the override to save anyway.';

  @override
  String get adminSocietyCostsSplitNoMembers =>
      'No active members to split across.';

  @override
  String get adminSocietyCostsSplitRunningTotal => 'Running total';

  @override
  String adminSocietyCostsSplitSummaryLine(Object method, Object total) {
    return 'Splitting $total across active members ($method)';
  }

  @override
  String get adminSocietyCostsSplitTitle => 'Split cost';

  @override
  String get adminSocietyCostsSplitAction => 'Split';

  @override
  String get adminSocietyCostsSplitMethodByLandQuantity => 'By land quantity';

  @override
  String get adminSocietyCostsSplitMethodEqual => 'Equal split';

  @override
  String get adminSocietyCostsSplitMethodManual => 'Manual';

  @override
  String get adminSocietyCostsSubtitle =>
      'Record every society expense, optionally split it among members';

  @override
  String get adminSocietyCostsSummaryOutstanding => 'Outstanding member dues';

  @override
  String get adminSocietyCostsSummarySocietyFund => 'Paid from society fund';

  @override
  String get adminSocietyCostsSummaryTotal => 'Total costs';

  @override
  String get adminSocietyCostsTableAmount => 'Amount';

  @override
  String get adminSocietyCostsTableCategory => 'Category';

  @override
  String get adminSocietyCostsTableDate => 'Date';

  @override
  String get adminSocietyCostsTableSource => 'Source';

  @override
  String get adminSocietyCostsTableSplit => 'Split';

  @override
  String get adminSocietyCostsTableTitle => 'Title';

  @override
  String get adminSocietyCostsTitle => 'Society Costs';

  @override
  String get adminSocietyCostsViewReceipt => 'View receipt';

  @override
  String get adminStatusLabelsAll => 'All';

  @override
  String get adminStatusLabelsApproved => 'Approved';

  @override
  String get adminStatusLabelsPending => 'Pending';

  @override
  String get adminStatusLabelsRejected => 'Rejected';

  @override
  String get adminSubmissionDetailApplicableDocs => 'Applicable Documents';

  @override
  String get adminSubmissionDetailApproveButton => 'Approve';

  @override
  String get adminSubmissionDetailApproveModalTitle => 'Approve Application';

  @override
  String get adminSubmissionDetailAttachments => 'Attachments';

  @override
  String get adminSubmissionDetailCurrentAddress => 'Current Address';

  @override
  String get adminSubmissionDetailErrorsDownloadFailed =>
      'Download failed. The file may be missing on the server.';

  @override
  String get adminSubmissionDetailErrorsLoadFailed =>
      'Could not load application details.';

  @override
  String get adminSubmissionDetailErrorsRejectEmailFailed =>
      'Rejected, but the applicant could not be notified by email.';

  @override
  String get adminSubmissionDetailFieldLabelsDagNoCs => 'Dag No. (CS)';

  @override
  String get adminSubmissionDetailFieldLabelsDagNoRs => 'Dag No. (RS)';

  @override
  String get adminSubmissionDetailFieldLabelsHoldingNumber => 'Holding No.';

  @override
  String get adminSubmissionDetailFieldLabelsKhatianNo => 'Khatian No.';

  @override
  String get adminSubmissionDetailFieldLabelsLandQuantity =>
      'Total Land Quantity (Decimal)';

  @override
  String get adminSubmissionDetailFieldLabelsMyShareQuantity =>
      'My Share Quantity (Decimal)';

  @override
  String get adminSubmissionDetailFieldLabelsNid => 'NID';

  @override
  String get adminSubmissionDetailFieldLabelsOwnership => 'Ownership';

  @override
  String get adminSubmissionDetailFieldLabelsPercentage => 'Percentage';

  @override
  String get adminSubmissionDetailFieldLabelsType => 'Type';

  @override
  String get adminSubmissionDetailFieldsAddress => 'Address';

  @override
  String get adminSubmissionDetailFieldsAdmissionFee => 'Admission Fee';

  @override
  String get adminSubmissionDetailFieldsDob => 'Date of Birth';

  @override
  String get adminSubmissionDetailFieldsEmail => 'Email';

  @override
  String get adminSubmissionDetailFieldsFatherOrHusband => 'Father/Husband';

  @override
  String get adminSubmissionDetailFieldsGender => 'Gender';

  @override
  String get adminSubmissionDetailFieldsMemberPhoto => 'Member Photo';

  @override
  String get adminSubmissionDetailFieldsMemberSignature => 'Member Signature';

  @override
  String get adminSubmissionDetailFieldsMobile => 'Mobile';

  @override
  String get adminSubmissionDetailFieldsMother => 'Mother';

  @override
  String get adminSubmissionDetailFieldsName => 'Name';

  @override
  String get adminSubmissionDetailFieldsNationality => 'Nationality';

  @override
  String get adminSubmissionDetailFieldsOccupation => 'Occupation';

  @override
  String get adminSubmissionDetailFieldsPaymentMethod => 'Payment Method';

  @override
  String get adminSubmissionDetailFieldsReceiptNo => 'Receipt No.';

  @override
  String get adminSubmissionDetailFieldsReceiptPhoto => 'Receipt Photo';

  @override
  String get adminSubmissionDetailFieldsRejectionReason => 'Rejection Reason';

  @override
  String get adminSubmissionDetailFieldsRelation => 'Relation';

  @override
  String get adminSubmissionDetailFieldsSubscription => 'Subscription';

  @override
  String get adminSubmissionDetailFileMissing =>
      'The file is missing on the server. Please upload it again.';

  @override
  String get adminSubmissionDetailJointOwnerCountLabel => 'Joint Owner Count';

  @override
  String get adminSubmissionDetailNoApplicableDocs => 'No documents attached.';

  @override
  String get adminSubmissionDetailNoAttachment => 'Not attached';

  @override
  String get adminSubmissionDetailNoNominees =>
      'No nominee information provided.';

  @override
  String get adminSubmissionDetailNoProperties =>
      'No property information provided.';

  @override
  String adminSubmissionDetailNomineeCount(Object count) {
    return '$count total';
  }

  @override
  String get adminSubmissionDetailNominees => 'Nominees';

  @override
  String get adminSubmissionDetailNotNotified =>
      'The applicant has not been notified by email.';

  @override
  String get adminSubmissionDetailNotProvided => 'Not provided';

  @override
  String get adminSubmissionDetailPaymentSummary => 'Payment & Status';

  @override
  String get adminSubmissionDetailPermanentAddress => 'Permanent Address';

  @override
  String get adminSubmissionDetailPersonalInfo => 'Personal Information';

  @override
  String get adminSubmissionDetailProperties => 'Properties';

  @override
  String get adminSubmissionDetailPropertyCardTitle => 'Property';

  @override
  String adminSubmissionDetailPropertyCount(Object count) {
    return '$count total';
  }

  @override
  String get adminSubmissionDetailRejectModalPlaceholder =>
      'e.g., required documents are missing...';

  @override
  String get adminSubmissionDetailReplaceFile => 'Replace file';

  @override
  String get adminSubmissionDetailResendButton => 'Resend notification';

  @override
  String adminSubmissionDetailShareTotal(Object value) {
    return 'Total share: $value%';
  }

  @override
  String adminSubmissionDetailShareWarning(Object value) {
    return 'Total share is $value% — must equal 100%';
  }

  @override
  String get adminSubmissionDetailTitle => 'Application Details';

  @override
  String get adminSubmissionDetailUploadAgain => 'Upload again';

  @override
  String get adminSubmissionDetailUrgentContact => 'Emergency Contact';

  @override
  String get adminSubmissionDetailView => 'View';

  @override
  String get adminSubmissionsListAllOption => 'All';

  @override
  String get adminSubmissionsListDetailsLink => 'Details';

  @override
  String get adminSubmissionsListErrorsLoadFailed => 'Could not load list.';

  @override
  String get adminSubmissionsListFilterLabel => 'Filter by Status';

  @override
  String get adminSubmissionsListNoSubmissions => 'No applications found';

  @override
  String get adminSubmissionsListSubtitle =>
      'Review new membership applications';

  @override
  String get adminSubmissionsListTableHeadersDate => 'Date';

  @override
  String get adminSubmissionsListTableHeadersMobile => 'Mobile';

  @override
  String get adminSubmissionsListTitle => 'Applications';

  @override
  String get authForgotPasswordBackToLogin => 'Back to Login';

  @override
  String get authForgotPasswordErrorsRequestFailed =>
      'Could not send the reset request. Please try again.';

  @override
  String get authForgotPasswordIdentifierLabel =>
      'Member ID / Username / Email';

  @override
  String get authForgotPasswordIdentifierRequiredError =>
      'Member ID / username / email is required';

  @override
  String get authForgotPasswordSendingButton => 'Sending...';

  @override
  String get authForgotPasswordSentMessage =>
      'If an account exists for that identifier, a password reset link has been sent to its registered email address. Please check your inbox (and spam folder). The link expires in 30 minutes.';

  @override
  String get authForgotPasswordSubmitButton => 'Send Reset Link';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your member ID, username or registered email address and we will email you a password reset link.';

  @override
  String get authForgotPasswordTitle => 'Forgot Password';

  @override
  String get authLoginBackToHome => 'Back to Home';

  @override
  String get authLoginForgotPasswordLink => 'Forgot password?';

  @override
  String get authLoginHidePassword => 'Hide password';

  @override
  String get authLoginIdentifierLabel => 'Username / Email / Member ID';

  @override
  String get authLoginIdentifierRequiredError =>
      'Username / email / member ID is required';

  @override
  String get authLoginLoggingInButton => 'Logging in...';

  @override
  String get authLoginLoginFailedError =>
      'Login failed. Information is incorrect.';

  @override
  String get authLoginLogoAlt =>
      'Uttar Kaundia Abashon Malik Kalyan Society Logo';

  @override
  String get authLoginNotAMemberYet => 'Not a member yet?';

  @override
  String get authLoginPasswordLabel => 'Password';

  @override
  String get authLoginPasswordRequiredError => 'Password is required';

  @override
  String get authLoginRegisterButton => 'Register as a New Member';

  @override
  String get authLoginShowPassword => 'Show password';

  @override
  String get authLoginSubmitButton => 'Enter';

  @override
  String get authLoginSubtitle => 'Enter as a member or administrator';

  @override
  String get authLoginTitle => 'Log In';

  @override
  String get authResetPasswordConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get authResetPasswordErrorsResetFailed =>
      'Could not reset the password. Please try again.';

  @override
  String get authResetPasswordInvalidTokenError =>
      'This reset link is invalid or has expired. Please request a new one.';

  @override
  String get authResetPasswordMismatchError => 'Passwords do not match';

  @override
  String get authResetPasswordMissingTokenError =>
      'This reset link is invalid. Please request a new password reset email.';

  @override
  String get authResetPasswordNewPasswordLabel => 'New Password';

  @override
  String get authResetPasswordPasswordHint =>
      'Password must be at least 8 characters and include a number.';

  @override
  String get authResetPasswordPasswordRequiredError => 'Password is required';

  @override
  String get authResetPasswordResettingButton => 'Resetting...';

  @override
  String get authResetPasswordSubmitButton => 'Reset Password';

  @override
  String get authResetPasswordSubtitle =>
      'Choose a strong new password for your account.';

  @override
  String get authResetPasswordSuccessMessage =>
      'Your password has been reset successfully. You can now log in with your new password.';

  @override
  String get authResetPasswordTitle => 'Set a New Password';

  @override
  String get authResetPasswordWeakPasswordError =>
      'Password must be at least 8 characters and include a number.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirmModalCancelButton => 'Cancel';

  @override
  String get commonConfirmModalConfirmButton => 'Confirm';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonMonthsApril => 'April';

  @override
  String get commonMonthsAugust => 'August';

  @override
  String get commonMonthsDecember => 'December';

  @override
  String get commonMonthsFebruary => 'February';

  @override
  String get commonMonthsJanuary => 'January';

  @override
  String get commonMonthsJuly => 'July';

  @override
  String get commonMonthsJune => 'June';

  @override
  String get commonMonthsMarch => 'March';

  @override
  String get commonMonthsMay => 'May';

  @override
  String get commonMonthsNovember => 'November';

  @override
  String get commonMonthsOctober => 'October';

  @override
  String get commonMonthsSeptember => 'September';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get eventsBackToList => 'All events';

  @override
  String get eventsDetailEndsAt => 'Ends';

  @override
  String get eventsDetailLocation => 'Location';

  @override
  String get eventsDetailStartsAt => 'Starts';

  @override
  String get eventsErrorsLoadFailed => 'Could not load events.';

  @override
  String get eventsNoPast => 'No past events.';

  @override
  String get eventsNoUpcoming => 'No upcoming events.';

  @override
  String get eventsNotFound => 'This event is no longer available.';

  @override
  String get eventsPast => 'Past';

  @override
  String get eventsSubtitle =>
      'Meetings, programmes and gatherings of the council';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsUpcoming => 'Upcoming';

  @override
  String get forbiddenBackToDashboard => 'Back to Dashboard';

  @override
  String get forbiddenMessage =>
      'You don\'t have permission to view this page.';

  @override
  String get forbiddenTitle => 'Access Denied';

  @override
  String get homeHeroApplicationReviewLabel => 'Pending Applications';

  @override
  String get homeHeroApplyButton => 'Apply for Membership';

  @override
  String get homeHeroEyebrow => 'Member Management Portal';

  @override
  String get homeHeroLoginButton => 'Already a member? Log in';

  @override
  String get homeHeroMemberIdLabel => 'Registered Members';

  @override
  String get homeHeroMonthlySubscriptionLabel => 'Monthly Subscription';

  @override
  String get homeHeroStatCardTitle => 'Right Now';

  @override
  String get homeHeroSubtitle =>
      'From membership applications to monthly subscription payments — the whole process is now online. No hassle of paper applications, no need to visit the office repeatedly.';

  @override
  String get homeHeroTitle => 'Uttar Kaundia<br />Abashon Malik Kalyan Society';

  @override
  String get homeStepsApplyDesc =>
      'Fill out the step-by-step form including personal information, address, land details, and payment information.';

  @override
  String get homeStepsApplyTitle => 'Apply';

  @override
  String get homeStepsMemberIdDesc =>
      'After approval, a member ID is automatically generated and login information is issued.';

  @override
  String get homeStepsMemberIdTitle => 'Member ID & Login';

  @override
  String get homeStepsReviewDesc =>
      'The executive committee and administration verify each application and approve or reject it.';

  @override
  String get homeStepsReviewTitle => 'Committee Review';

  @override
  String get memberChangePasswordChangeFailedError =>
      'Failed to change password.';

  @override
  String get memberChangePasswordConfirmPasswordLabel => 'Confirm New Password';

  @override
  String get memberChangePasswordCurrentPasswordLabel => 'Current Password';

  @override
  String get memberChangePasswordCurrentPasswordRequiredError =>
      'Current password is required.';

  @override
  String get memberChangePasswordNewPasswordLabel => 'New Password';

  @override
  String get memberChangePasswordPasswordMismatchError =>
      'Passwords do not match.';

  @override
  String get memberChangePasswordPasswordPolicyError =>
      'Password must be at least 8 characters and include a number.';

  @override
  String get memberChangePasswordSameAsCurrentError =>
      'New password must be different from the current password.';

  @override
  String get memberChangePasswordSaveButton => 'Save Change';

  @override
  String get memberChangePasswordSavingButton => 'Saving...';

  @override
  String get memberChangePasswordSuccessMessage =>
      'Password changed successfully.';

  @override
  String get memberChangePasswordTitle => 'Change Password';

  @override
  String get memberCostSharesEmptyHint =>
      'Costs split among members will appear here.';

  @override
  String get memberCostSharesEmptyState => 'You have no outstanding dues';

  @override
  String get memberCostSharesLoadError =>
      'Could not load your cost shares. Please try again.';

  @override
  String get memberCostSharesStatusPaid => 'Paid';

  @override
  String get memberCostSharesStatusPartial => 'Partial';

  @override
  String get memberCostSharesStatusUnpaid => 'Unpaid';

  @override
  String get memberCostSharesSubtitle =>
      'Costs the society split to your account';

  @override
  String get memberCostSharesTableCost => 'Cost';

  @override
  String get memberCostSharesTableDate => 'Date';

  @override
  String get memberCostSharesTableDue => 'Due';

  @override
  String get memberCostSharesTablePaid => 'Paid';

  @override
  String get memberCostSharesTitle => 'Cost Shares';

  @override
  String get memberCostSharesTotalOutstanding => 'Total outstanding';

  @override
  String get memberFundTransparencyChartsEmpty =>
      'Not enough data for a chart yet.';

  @override
  String get memberFundTransparencyChartsExpenseDonut => 'Expenses by category';

  @override
  String get memberFundTransparencyChartsTrend => 'Income vs expense trend';

  @override
  String get memberFundTransparencyCurrentBalance => 'Current Balance';

  @override
  String get memberFundTransparencyDownloadPdf => 'Download report (PDF)';

  @override
  String get memberFundTransparencyEmptyHint =>
      'Once the committee records and approves transactions, all income and expenses will appear here.';

  @override
  String get memberFundTransparencyEmptyTitle =>
      'No transactions published yet';

  @override
  String get memberFundTransparencyErrorsLoadFailed =>
      'Could not load the data. Please retry.';

  @override
  String get memberFundTransparencyErrorsPdfFailed =>
      'Could not generate the report. Try again shortly.';

  @override
  String get memberFundTransparencyExpenseBreakdown => 'Expenses by category';

  @override
  String get memberFundTransparencyExpenseBreakdownEmpty =>
      'No expenses in this period.';

  @override
  String get memberFundTransparencyFiltersAllCategories => 'All categories';

  @override
  String get memberFundTransparencyFiltersAllTypes => 'All types';

  @override
  String get memberFundTransparencyFiltersApprovedBy => 'Approved by';

  @override
  String get memberFundTransparencyFiltersCategory => 'Category';

  @override
  String get memberFundTransparencyFiltersClearAll => '✕ Clear all';

  @override
  String get memberFundTransparencyFiltersDateRange => 'Date range';

  @override
  String get memberFundTransparencyFiltersMax => 'Max';

  @override
  String get memberFundTransparencyFiltersMin => 'Min';

  @override
  String get memberFundTransparencyFiltersReference => 'Reference no.';

  @override
  String get memberFundTransparencyFiltersSearch => 'Search';

  @override
  String get memberFundTransparencyFiltersSearchPlaceholder =>
      'Search description or reference…';

  @override
  String get memberFundTransparencyFiltersType => 'Type';

  @override
  String memberFundTransparencyFlagsSpike(Object category, Object pct) {
    return '$category spending is $pct higher than the previous period';
  }

  @override
  String memberFundTransparencyFlagsTopCategories(Object categories) {
    return 'Biggest expenses: $categories';
  }

  @override
  String get memberFundTransparencyIncomeBreakdown => 'Collections by category';

  @override
  String get memberFundTransparencyIncomeBreakdownEmpty =>
      'No income in this period.';

  @override
  String get memberFundTransparencyLastUpdated => 'Last updated';

  @override
  String get memberFundTransparencyLedgerApprovedBy => 'Approved by';

  @override
  String get memberFundTransparencyLedgerCategory => 'Category';

  @override
  String memberFundTransparencyLedgerCount(Object count) {
    return '$count transactions';
  }

  @override
  String get memberFundTransparencyLedgerEmpty => 'No transactions found';

  @override
  String get memberFundTransparencyLedgerEmptyHint =>
      'Try changing the filters.';

  @override
  String memberFundTransparencyLedgerPage(Object page, Object total) {
    return 'Page $page of $total';
  }

  @override
  String get memberFundTransparencyLedgerReference => 'Reference';

  @override
  String get memberFundTransparencyLedgerReversalOf =>
      'Reversal of transaction';

  @override
  String get memberFundTransparencyLedgerType => 'Type';

  @override
  String get memberFundTransparencyLedgerViewAttachment => 'View attachment';

  @override
  String get memberFundTransparencyNetSaved => 'Net Saved';

  @override
  String get memberFundTransparencyPeriodAll => 'All time';

  @override
  String get memberFundTransparencyPeriodCustom => 'Custom range';

  @override
  String get memberFundTransparencyPeriodMonth => 'This month';

  @override
  String get memberFundTransparencyPeriodYear => 'This year';

  @override
  String get memberFundTransparencySubtitle =>
      'Every taka in and out of the society fund — open to every member';

  @override
  String memberFundTransparencySummaryLine(
      Object expense, Object income, Object net) {
    return 'This period: income $income, expense $expense, net $net.';
  }

  @override
  String get memberFundTransparencyTitle => 'Fund Transparency';

  @override
  String get memberFundTransparencyTopTag => 'Top';

  @override
  String get memberFundTransparencyTotalExpense => 'Total Expense';

  @override
  String get memberFundTransparencyTotalIncome => 'Total Income';

  @override
  String get memberFundTransparencyTypeExpense => 'Expense';

  @override
  String get memberFundTransparencyTypeIncome => 'Income';

  @override
  String get memberInstallmentsEmptyFiltered =>
      'No payments found for this year.';

  @override
  String get memberInstallmentsEmptyState => 'No installments found';

  @override
  String get memberInstallmentsFilterAll => 'All Years';

  @override
  String get memberInstallmentsLoadError => 'Failed to load installment list.';

  @override
  String get memberInstallmentsPaidAtColumn => 'Paid On';

  @override
  String get memberInstallmentsPaymentNotice =>
      'Subscription payments are made directly at the office (cash/bKash/bank); the administration updates it here.';

  @override
  String get memberInstallmentsStatusDue => 'Due';

  @override
  String get memberInstallmentsStatusPaid => 'Paid';

  @override
  String get memberInstallmentsSubtitle =>
      'Your monthly subscription payments at a glance.';

  @override
  String get memberInstallmentsSummaryDue => 'Outstanding';

  @override
  String get memberInstallmentsSummaryPaid => 'Total Paid';

  @override
  String get memberInstallmentsSummaryPayments => 'Payments Made';

  @override
  String get memberInstallmentsTitle => 'Subscription History';

  @override
  String get memberPayDuesBack => 'Back';

  @override
  String memberPayDuesBannerTitle(Object count) {
    return 'You have $count month(s) outstanding';
  }

  @override
  String get memberPayDuesClose => 'Close';

  @override
  String get memberPayDuesContinue => 'Continue';

  @override
  String get memberPayDuesHistoryTitle => 'Recent online payments';

  @override
  String get memberPayDuesKeepReceipt =>
      'Keep the transaction ID from your SMS/receipt — you will need it next.';

  @override
  String get memberPayDuesMethodHint =>
      'Choose how you will pay, then send the exact amount to this account.';

  @override
  String get memberPayDuesNote => 'Note (optional)';

  @override
  String get memberPayDuesNotice =>
      'Pay online with “Pay dues”. Each payment is verified by the committee before it is marked paid.';

  @override
  String get memberPayDuesPaidOn => 'Payment date';

  @override
  String get memberPayDuesPayNow => 'Pay dues';

  @override
  String get memberPayDuesPaymentStatusApproved => 'Verified';

  @override
  String get memberPayDuesPaymentStatusPending => 'Pending verification';

  @override
  String get memberPayDuesPaymentStatusRejected => 'Rejected';

  @override
  String get memberPayDuesProof => 'Receipt / screenshot (optional)';

  @override
  String get memberPayDuesProofHint => 'JPG, PNG or PDF, up to 5 MB.';

  @override
  String get memberPayDuesProofSizeError => 'File must be 5 MB or smaller.';

  @override
  String get memberPayDuesRejectedReason => 'Reason';

  @override
  String get memberPayDuesSelectAll => 'Select all';

  @override
  String get memberPayDuesSelectHint =>
      'Oldest dues are pre-selected. Untick any month you are not paying now.';

  @override
  String get memberPayDuesSendTo => 'Send to';

  @override
  String get memberPayDuesSenderAccount => 'Paid from (your number / account)';

  @override
  String get memberPayDuesStatusPending => 'Verifying';

  @override
  String get memberPayDuesSubmit => 'Submit for verification';

  @override
  String get memberPayDuesSubmitError =>
      'Could not submit the payment. Please try again.';

  @override
  String get memberPayDuesSubmitted =>
      'Payment submitted! The committee will verify it shortly and you will be notified by email.';

  @override
  String get memberPayDuesSubmitting => 'Submitting...';

  @override
  String get memberPayDuesTitle => 'Pay monthly dues';

  @override
  String memberPayDuesTotalLabel(Object count) {
    return 'Total for $count month(s)';
  }

  @override
  String get memberPayDuesTransactionRef => 'Transaction ID';

  @override
  String get memberPayDuesTransactionRefError =>
      'Enter a valid transaction ID (4–64 letters/numbers).';

  @override
  String get memberPayDuesTransactionRefPlaceholder => 'e.g. 9KX7AB12CD';

  @override
  String get memberPicnicAccessDenied =>
      'You do not have access to picnic payments.';

  @override
  String get memberPicnicAdditionalHeads => 'Additional heads';

  @override
  String memberPicnicAdditionalHeadsHint(Object max) {
    return '0 to $max (spouse, children, guests)';
  }

  @override
  String get memberPicnicAdditionalHeadsLabel => 'Additional Heads';

  @override
  String get memberPicnicDateLabel => 'Payment Date';

  @override
  String get memberPicnicFeeLoadFailed =>
      'Picnic fee rates could not be loaded.';

  @override
  String memberPicnicHeadNameLabel(Object n) {
    return 'Head $n Name';
  }

  @override
  String memberPicnicHeadRelationLabel(Object n) {
    return 'Head $n Relation';
  }

  @override
  String get memberPicnicHistoryLoadFailed => 'Could not load payment history.';

  @override
  String get memberPicnicMemberHead => 'Member head';

  @override
  String get memberPicnicMethodLabel => 'Payment Method';

  @override
  String get memberPicnicNotConfigured =>
      'Picnic fee has not been set up yet. Please contact the committee.';

  @override
  String get memberPicnicReceiptColumn => 'Receipt No';

  @override
  String get memberPicnicReceiptNoLabel => 'Receipt No';

  @override
  String get memberPicnicRelationsChild => 'Child';

  @override
  String get memberPicnicRelationsGuest => 'Guest';

  @override
  String get memberPicnicRelationsSpouse => 'Spouse';

  @override
  String get memberPicnicRetry => 'Retry';

  @override
  String get memberPicnicSaving => 'Saving…';

  @override
  String get memberPicnicSubmit => 'Confirm Payment';

  @override
  String get memberPicnicTotal => 'Total';

  @override
  String get memberProfileAddressLabel => 'Address';

  @override
  String get memberProfileAddressTitle => 'Address';

  @override
  String get memberProfileAdmissionFeeLabel => 'Admission Fee';

  @override
  String get memberProfileCancelButton => 'Cancel';

  @override
  String get memberProfileChangePhotoButton => 'Change Photo';

  @override
  String get memberProfileCoOwnerLabel => 'Co-owner';

  @override
  String get memberProfileContactTitle => 'Contact';

  @override
  String get memberProfileCurrentAddressLabel => 'Current';

  @override
  String get memberProfileDagNoCsLabel => 'Dag No (CS)';

  @override
  String get memberProfileDagNoRsLabel => 'Dag No (RS)';

  @override
  String get memberProfileDistrictLabel => 'District';

  @override
  String get memberProfileDivisionLabel => 'Division';

  @override
  String get memberProfileDobLabel => 'Date of Birth';

  @override
  String get memberProfileDocumentLabel => 'Document';

  @override
  String get memberProfileDownloadFailed =>
      'Download failed. Please try again.';

  @override
  String get memberProfileEditButton => 'Edit Profile';

  @override
  String get memberProfileEditTitle => 'Edit Profile';

  @override
  String get memberProfileEmailLabel => 'Email';

  @override
  String get memberProfileFatherOrHusbandLabel => 'Father/Husband';

  @override
  String get memberProfileGenderLabel => 'Gender';

  @override
  String get memberProfileHoldingNumberLabel => 'Holding Number';

  @override
  String get memberProfileHouseLabel => 'House';

  @override
  String get memberProfileKhatianLabel => 'Khatian';

  @override
  String get memberProfileLandQuantityLabel => 'Land Quantity';

  @override
  String get memberProfileLoadError => 'Failed to load profile.';

  @override
  String get memberProfileMobileLabel => 'Mobile';

  @override
  String get memberProfileMotherLabel => 'Mother';

  @override
  String get memberProfileMyShareQuantityLabel => 'My Share';

  @override
  String get memberProfileNameLabel => 'Name';

  @override
  String get memberProfileNationalityLabel => 'Nationality';

  @override
  String get memberProfileNidLabel => 'NID';

  @override
  String get memberProfileNoPropertyInfo => 'No property information provided.';

  @override
  String get memberProfileNomineesTitle => 'Nominees';

  @override
  String get memberProfileOccupationLabel => 'Occupation';

  @override
  String get memberProfileOwnershipLabel => 'Ownership';

  @override
  String get memberProfilePaymentMethodLabel => 'Payment Method';

  @override
  String get memberProfilePaymentTitle => 'Registration Payment';

  @override
  String get memberProfilePendingReviewNotice =>
      'Your membership is currently under review due to a recent profile update. Approved status will resume once reviewed.';

  @override
  String get memberProfilePermanentAddressLabel => 'Permanent';

  @override
  String get memberProfilePersonalInfoTitle => 'Personal Information';

  @override
  String get memberProfilePhotoLabel => 'Member photo';

  @override
  String get memberProfilePhotoUploadError =>
      'Failed to upload the photo. Please try again.';

  @override
  String get memberProfilePostOfficeLabel => 'Post Office';

  @override
  String get memberProfilePropertyItemLabel => 'Property';

  @override
  String get memberProfilePropertyTitle => 'Property';

  @override
  String get memberProfileReceiptNoLabel => 'Receipt No';

  @override
  String get memberProfileReceiptPhotoLabel => 'Payment Receipt';

  @override
  String get memberProfileRelationLabel => 'Relation';

  @override
  String get memberProfileRemovePhotoButton => 'Remove';

  @override
  String get memberProfileRequeueWarning =>
      'Changing this information will send your membership back for review by the management committee.';

  @override
  String get memberProfileRoadLabel => 'Road';

  @override
  String get memberProfileSaveButton => 'Save Changes';

  @override
  String get memberProfileSaveError => 'Failed to save profile changes.';

  @override
  String get memberProfileStatusApproved => 'Approved';

  @override
  String get memberProfileStatusPending => 'Under Review';

  @override
  String get memberProfileStatusRejected => 'Rejected';

  @override
  String get memberProfileSubmissionDateLabel => 'Registration Date';

  @override
  String get memberProfileSubscriptionLabel => 'Subscription';

  @override
  String get memberProfileTitle => 'Profile';

  @override
  String get memberProfileUpazilaLabel => 'Upazila';

  @override
  String get memberProfileUrgentContactTitle => 'Urgent Contact';

  @override
  String get memberProfileViewFile => 'View file';

  @override
  String get memberPropertyRequestsActionsAdd => 'Add';

  @override
  String get memberPropertyRequestsActionsDelete => 'Delete';

  @override
  String get memberPropertyRequestsActionsEdit => 'Edit';

  @override
  String get memberPropertyRequestsAddButton => 'Add property';

  @override
  String get memberPropertyRequestsAddDocButton => 'Add document';

  @override
  String get memberPropertyRequestsAddTitle => 'Request property addition';

  @override
  String get memberPropertyRequestsDocDropped => 'Removed';

  @override
  String get memberPropertyRequestsDocIncomplete =>
      'Select a document type and attach a file.';

  @override
  String get memberPropertyRequestsDocKept => 'Kept';

  @override
  String get memberPropertyRequestsEditTitle => 'Request property edit';

  @override
  String get memberPropertyRequestsErrorsLoadFailed =>
      'Could not load property requests.';

  @override
  String get memberPropertyRequestsErrorsPropertyNotFound =>
      'The requested property was not found.';

  @override
  String get memberPropertyRequestsErrorsSubmitFailed =>
      'Could not send the request. Please try again.';

  @override
  String get memberPropertyRequestsErrorsWithdrawFailed =>
      'Could not withdraw the request.';

  @override
  String get memberPropertyRequestsExistingDocsLabel => 'Existing documents';

  @override
  String get memberPropertyRequestsFormSubtitle =>
      'Submit your change for admin review.';

  @override
  String get memberPropertyRequestsListTitle => 'Property requests';

  @override
  String get memberPropertyRequestsNewDocsLabel => 'Add new documents';

  @override
  String get memberPropertyRequestsNoExistingDocs =>
      'This property has no existing documents.';

  @override
  String get memberPropertyRequestsNoRequests => 'No property requests yet.';

  @override
  String get memberPropertyRequestsPropertySectionTitle => 'Property details';

  @override
  String get memberPropertyRequestsStatusLabelsApproved => 'Approved';

  @override
  String get memberPropertyRequestsStatusLabelsCancelled => 'Cancelled';

  @override
  String get memberPropertyRequestsStatusLabelsPending => 'Pending';

  @override
  String get memberPropertyRequestsSubmitButton => 'Send request';

  @override
  String get memberPropertyRequestsSuccessSent =>
      'Your request has been sent for review.';

  @override
  String get memberPropertyRequestsWithdrawButton => 'Withdraw';

  @override
  String get memberPropertyRequestsWithdrawModalConfirmLabel =>
      'Withdraw request';

  @override
  String get memberPropertyRequestsWithdrawModalMessage =>
      'Your pending request will be cancelled. This cannot be undone.';

  @override
  String get memberPropertyRequestsWithdrawModalTitle => 'Withdraw request';

  @override
  String get memberPropertyRequestsWithdrawnSuccess =>
      'The request has been withdrawn.';

  @override
  String get memberRoadmapActionsImage => 'Image for sharing';

  @override
  String get memberRoadmapActionsPdf => 'A4 print / PDF';

  @override
  String get memberRoadmapActionsSlides => 'View as slides';

  @override
  String memberRoadmapCompletedOn(Object date) {
    return 'Completed $date';
  }

  @override
  String get memberRoadmapEmpty =>
      'No plans have been added to this timeframe yet.';

  @override
  String get memberRoadmapEmptyFiltered => 'No items match this filter.';

  @override
  String get memberRoadmapExportError =>
      'Could not prepare the download. Please try again.';

  @override
  String get memberRoadmapFilterAll => 'All';

  @override
  String get memberRoadmapFilterDone => 'Done';

  @override
  String get memberRoadmapFilterInProgress => 'In progress';

  @override
  String get memberRoadmapFilterPlanned => 'Planned';

  @override
  String get memberRoadmapFocusNow => 'Current focus';

  @override
  String memberRoadmapLastUpdated(Object date) {
    return 'Last updated: $date';
  }

  @override
  String get memberRoadmapLoadError =>
      'Could not load the roadmap. Please try again.';

  @override
  String get memberRoadmapOverallProgress => 'Overall progress';

  @override
  String memberRoadmapProgressShort(Object done, Object pct, Object total) {
    return '$done/$total done — $pct%';
  }

  @override
  String get memberRoadmapSlidesNext => 'Next slide';

  @override
  String get memberRoadmapSlidesPrev => 'Previous slide';

  @override
  String get memberRoadmapStatusDone => 'Done';

  @override
  String get memberRoadmapStatusInProgress => 'In progress';

  @override
  String get memberRoadmapStatusPlanned => 'Planned';

  @override
  String get memberRoadmapSubtitle =>
      'Where we are, where we are going, and how we get there.';

  @override
  String memberRoadmapTarget(Object date) {
    return 'Target: $date';
  }

  @override
  String get memberRoadmapTitle => 'Our Roadmap';

  @override
  String get memberRoadmapWeAreHere => 'We are here';

  @override
  String memberRoadmapWhereSummary(Object done, Object total) {
    return '$done of $total planned items are done.';
  }

  @override
  String get navAdmin => 'Admin';

  @override
  String get navAuditLog => 'Audit Log';

  @override
  String get navChangePassword => 'Change Password';

  @override
  String get navConfigLists => 'Config Lists';

  @override
  String get navCostShares => 'Cost Shares';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navEvents => 'Events';

  @override
  String get navEventsManagement => 'Manage Events';

  @override
  String get navFeeSettings => 'Fee Settings';

  @override
  String get navFinanceManagement => 'Finance Management';

  @override
  String get navFundTransparency => 'Fund Transparency';

  @override
  String get navInstallments => 'Installments';

  @override
  String get navLogin => 'Login';

  @override
  String get navLogout => 'Logout';

  @override
  String get navMembersList => 'Members List';

  @override
  String get navNotices => 'Notices';

  @override
  String get navNoticesManagement => 'Manage Notices';

  @override
  String get navPaymentVerifications => 'Payment Verifications';

  @override
  String get navProfile => 'Profile';

  @override
  String get navPropertyRequests => 'Property Requests';

  @override
  String get navRegister => 'Register';

  @override
  String get navResolutionBook => 'Resolution Book';

  @override
  String get navRoadmap => 'Our Roadmap';

  @override
  String get navRoadmapManagement => 'Roadmap Management';

  @override
  String get navRolesPermissions => 'Roles & Permissions';

  @override
  String get navSocietyCosts => 'Society Costs';

  @override
  String get navSubmissions => 'Submissions';

  @override
  String get noticesBackToList => 'All notices';

  @override
  String get noticesEmpty => 'No notices have been published yet.';

  @override
  String get noticesErrorsLoadFailed => 'Could not load notices.';

  @override
  String get noticesNotFound => 'This notice is no longer available.';

  @override
  String get noticesSubtitle =>
      'Announcements from the Uttar Kaundia Abashon Malik Kalyan Society';

  @override
  String get noticesTitle => 'Notices';

  @override
  String get passwordfieldHide => 'Hide password';

  @override
  String get passwordfieldShow => 'Show password';

  @override
  String get rbActionsAddMeeting => 'New Meeting';

  @override
  String get rbActionsEdit => 'Edit';

  @override
  String get rbActionsPdf => 'Download PDF';

  @override
  String get rbAttendanceAbsent => 'Absent';

  @override
  String get rbAttendancePresent => 'Present';

  @override
  String get rbDetailAgenda => 'Agenda';

  @override
  String get rbDetailAttendanceTitle => 'Attendance';

  @override
  String get rbDetailChair => 'Chair';

  @override
  String rbDetailCreatedBy(Object name) {
    return 'Recorded by $name';
  }

  @override
  String rbDetailLastUpdated(Object date) {
    return 'last updated $date';
  }

  @override
  String get rbDetailNextMeeting => 'Next meeting';

  @override
  String get rbDetailNoAttendance => 'Attendance has not been recorded.';

  @override
  String get rbDetailNoResolutions => 'No resolutions recorded.';

  @override
  String get rbDetailNoSummary => 'No summary recorded.';

  @override
  String get rbDetailNotSet => 'Not set';

  @override
  String rbDetailResolutionNo(Object no) {
    return 'Resolution-$no';
  }

  @override
  String get rbDetailSummary => 'Summary of discussion';

  @override
  String get rbExportError => 'Could not generate the PDF. Please try again.';

  @override
  String get rbFiltersAllStatuses => 'All statuses';

  @override
  String get rbFiltersAllTypes => 'All types';

  @override
  String get rbFiltersApply => 'Search';

  @override
  String get rbFiltersClear => 'Clear';

  @override
  String get rbFiltersDateFrom => 'Date from';

  @override
  String get rbFiltersDateTo => 'Date to';

  @override
  String get rbFiltersSearchPlaceholder =>
      'Search by meeting no, subject or chairperson…';

  @override
  String get rbFiltersStatus => 'Status';

  @override
  String get rbFiltersType => 'Meeting type';

  @override
  String get rbFormAddResolution => 'Add resolution';

  @override
  String get rbFormAgenda => 'Agenda';

  @override
  String get rbFormAgendaSummary => 'Agenda & summary';

  @override
  String get rbFormAssignee => 'Assigned to (optional)';

  @override
  String get rbFormAssigneePlaceholder => 'No one';

  @override
  String get rbFormAttachments => 'Recordings & attachments (optional)';

  @override
  String get rbFormAttendance => 'Attendance';

  @override
  String get rbFormAttendancePlaceholder => 'Select members…';

  @override
  String get rbFormAutoNo => 'auto-suggested';

  @override
  String get rbFormChairperson => 'Chairperson';

  @override
  String get rbFormChairpersonPlaceholder => 'Select a member…';

  @override
  String get rbFormDate => 'Date';

  @override
  String get rbFormDecision => 'Decision';

  @override
  String get rbFormDropzone =>
      'Tap to add files — video, audio, photo or chat log';

  @override
  String get rbFormDropzoneHint => 'Maximum 100 MB per file';

  @override
  String get rbFormDueDate => 'Due date (optional)';

  @override
  String get rbFormDuplicateNo =>
      'This meeting number is already in use. Please choose another.';

  @override
  String get rbFormEditTitle => 'Edit Meeting';

  @override
  String get rbFormFileTooLarge => 'A file exceeds the 100 MB limit.';

  @override
  String get rbFormMarkAllPresent => 'Mark all present';

  @override
  String get rbFormMeetingInfo => 'Meeting information';

  @override
  String get rbFormMeetingNo => 'Meeting no';

  @override
  String get rbFormNextMeeting => 'Next meeting date (optional)';

  @override
  String get rbFormNotify => 'Publish a notice for members';

  @override
  String rbFormPresentCount(Object present, Object total) {
    return '$present/$total present';
  }

  @override
  String get rbFormRemoveFile => 'Remove';

  @override
  String get rbFormRemoveResolution => 'Remove';

  @override
  String get rbFormResolutions => 'Resolutions';

  @override
  String get rbFormSave => 'Save changes';

  @override
  String get rbFormStatus => 'Status';

  @override
  String get rbFormSubmit => 'Save meeting record';

  @override
  String get rbFormSaved => 'Meeting record saved.';

  @override
  String get rbFormIncomplete =>
      'Fill in the date, chairperson, agenda and every decision.';

  @override
  String get rbFormSubtitle =>
      'Meeting, attendance and resolutions are saved together in one submission.';

  @override
  String get rbFormSummary => 'Summary of discussion';

  @override
  String get rbFormTask => 'Task (optional)';

  @override
  String get rbFormTime => 'Time';

  @override
  String get rbFormTitle => 'New Meeting Record';

  @override
  String get rbFormType => 'Meeting type';

  @override
  String rbFormVotesExceedInline(Object present) {
    return 'Total votes of a resolution cannot exceed members present ($present).';
  }

  @override
  String rbListAttendance(Object present, Object total) {
    return '$present/$total present';
  }

  @override
  String get rbListEmpty => 'No meeting records yet.';

  @override
  String get rbListEmptyFiltered => 'No meetings matched your search.';

  @override
  String rbListResolutions(Object count) {
    return '$count resolutions';
  }

  @override
  String get rbListTitle => 'Recent meetings';

  @override
  String get rbLoadError => 'Could not load data. Please try again.';

  @override
  String get rbNavNext => 'Next';

  @override
  String get rbNavPrevious => 'Previous';

  @override
  String get rbRecordingsDownload => 'Download';

  @override
  String get rbRecordingsDownloadError => 'Download failed.';

  @override
  String get rbRecordingsEmpty => 'No recordings or attachments yet.';

  @override
  String get rbRecordingsTitle => 'Recordings & attachments';

  @override
  String get rbRecordingTypeVideo => 'Video';

  @override
  String get rbRecordingTypeAudio => 'Audio';

  @override
  String get rbRecordingTypeScreenshot => 'Screenshot';

  @override
  String get rbRecordingTypeChatLog => 'Chat Log';

  @override
  String get rbRecordingsUpload => 'Upload file';

  @override
  String get rbRecordingsUploadError =>
      'Upload failed. Check the file type and size.';

  @override
  String get rbResolutionDone => 'Done';

  @override
  String get rbResolutionInProgress => 'In Progress';

  @override
  String get rbResolutionPending => 'Pending';

  @override
  String get rbStatusCancelled => 'Cancelled';

  @override
  String get rbStatusCompleted => 'Completed';

  @override
  String get rbStatusScheduled => 'Scheduled';

  @override
  String get rbSubtitle =>
      'Meeting records, decisions and attendance — all in one place';

  @override
  String get rbSummaryAvgAttendance => 'Average attendance';

  @override
  String get rbSummaryOpenActions => 'Pending action items';

  @override
  String get rbSummaryThisYear => 'Meetings this year';

  @override
  String get rbSummaryTotalMeetings => 'Total meetings';

  @override
  String get rbTabsAttendance => 'Attendance';

  @override
  String get rbTabsOverview => 'Overview';

  @override
  String get rbTabsRecordings => 'Recordings';

  @override
  String get rbTabsResolutions => 'Resolutions';

  @override
  String get rbTitle => 'Resolution Book';

  @override
  String get rbTypeOffline => 'Offline';

  @override
  String get rbTypeOnline => 'Online';

  @override
  String get rbUpcomingLabel => 'Next meeting';

  @override
  String get rbVoteAgainst => 'Against';

  @override
  String get rbVoteFor => 'For';

  @override
  String get rbVoteNeutral => 'Neutral';

  @override
  String get registrationAddressInfoCurrentAddressTitle => 'Current Address';

  @override
  String get registrationAddressInfoDistrictLabel => 'District';

  @override
  String get registrationAddressInfoDistrictRequired => 'District is required';

  @override
  String get registrationAddressInfoDivisionLabel => 'Division';

  @override
  String get registrationAddressInfoDivisionRequired => 'Division is required';

  @override
  String get registrationAddressInfoHouseLabel => 'House/Holding No.';

  @override
  String get registrationAddressInfoHouseRequired =>
      'House/Holding No. is required';

  @override
  String get registrationAddressInfoPermanentAddressTitle =>
      'Permanent Address';

  @override
  String get registrationAddressInfoPostOfficeLabel => 'Post Office';

  @override
  String get registrationAddressInfoPostOfficeRequired =>
      'Post office is required';

  @override
  String get registrationAddressInfoRoadLabel => 'Road/Village';

  @override
  String get registrationAddressInfoRoadRequired => 'Road/Village is required';

  @override
  String get registrationAddressInfoSameAsCurrentLabel =>
      'Same as current address';

  @override
  String get registrationAddressInfoSelectPlaceholder => 'Select';

  @override
  String get registrationAddressInfoUpazilaLabel => 'Upazila/Thana';

  @override
  String get registrationAddressInfoUpazilaRequired =>
      'Upazila/Thana is required';

  @override
  String get registrationConfirmationMessage =>
      'Your application has been submitted successfully. Please wait for verification and approval.';

  @override
  String get registrationConfirmationOkButton => 'OK';

  @override
  String get registrationConfirmationReferenceLabel => 'Application no:';

  @override
  String get registrationConfirmationTitle => 'Submission Successful!';

  @override
  String get registrationDeclarationConsentLabel =>
      'I agree to all the terms and conditions.';

  @override
  String get registrationDeclarationConsentRequired =>
      'Consent to the declaration is required';

  @override
  String get registrationDeclarationText =>
      'I pledge to abide by the constitution, rules, discipline, and decisions of the Uttar Kaundia Abashon Malik Kalyan Society, and I will not participate in any activity contrary to the organization\'s purpose and interests. I will responsibly cooperate with the organization\'s decisions regarding members\' rights, property security, mutual cooperation, social welfare, and local development. The above information is correct to the best of my knowledge and belief.';

  @override
  String get registrationDeclarationTitle => 'Declaration';

  @override
  String get registrationDraftDiscardDraft => 'Discard and start fresh';

  @override
  String get registrationDraftDraftRestoredToast =>
      'Your previous incomplete form was restored';

  @override
  String get registrationDraftDraftSaved => 'Draft saved';

  @override
  String get registrationDraftReattachFilesNotice =>
      'Please re-attach any files from the restored draft';

  @override
  String get registrationHeaderFormBadge =>
      'Member Registration & Ownership Information Form';

  @override
  String get registrationHeaderLoginLink => 'Login';

  @override
  String get registrationHeaderLogoAlt => 'Organization logo';

  @override
  String get registrationHeaderOrgLocation =>
      'Uttar Kaundia, Savar, Dhaka. | Established: 2026';

  @override
  String get registrationHeaderOrgName =>
      'Uttar Kaundia Abashon Malik Kalyan Society';

  @override
  String get registrationHeaderOrgSubtitle =>
      '(A united non-political housing organization for all land, house, and flat owners)';

  @override
  String get registrationHeaderStepperAriaLabel => 'Registration steps';

  @override
  String get registrationHeaderSubmissionDateLabel => 'Registration Date';

  @override
  String get registrationMemberInfoClearPhotoButton => 'Remove';

  @override
  String get registrationMemberInfoDobLabel => 'Date of Birth';

  @override
  String get registrationMemberInfoEmailLabel => 'Email';

  @override
  String get registrationMemberInfoFatherOrHusbandLabel => 'Father/Husband';

  @override
  String get registrationMemberInfoFullNameLabel => 'Full Name';

  @override
  String get registrationMemberInfoGenderFemale => 'Female';

  @override
  String get registrationMemberInfoGenderLabel => 'Gender';

  @override
  String get registrationMemberInfoGenderMale => 'Male';

  @override
  String get registrationMemberInfoMemberPhotoRequired =>
      'Member\'s photo is required';

  @override
  String get registrationMemberInfoMobileLabel => 'Mobile (WhatsApp)';

  @override
  String get registrationMemberInfoMotherLabel => 'Mother';

  @override
  String get registrationMemberInfoNationalityLabel => 'Nationality';

  @override
  String get registrationMemberInfoNidLabel => 'NID No.';

  @override
  String get registrationMemberInfoNidPlaceholder => '10-17 digits';

  @override
  String get registrationMemberInfoOccupationLabel => 'Occupation';

  @override
  String get registrationMemberInfoPhotoAlt => 'Member\'s photo';

  @override
  String get registrationMemberInfoPhotoPlaceholder => 'Member\'s photo';

  @override
  String get registrationNavNext => 'Next';

  @override
  String get registrationNavPrevious => 'Previous';

  @override
  String get registrationNavSubmit => 'Submit Form';

  @override
  String get registrationNavSubmitting => 'Submitting...';

  @override
  String get registrationNomineeAddMore => 'Add another nominee';

  @override
  String get registrationNomineeAddressLabel => 'Address';

  @override
  String get registrationNomineeMobileLabel => 'Mobile';

  @override
  String get registrationNomineeNameLabel => 'Name';

  @override
  String registrationNomineeNomineeNumberTitle(Object number) {
    return 'Nominee $number';
  }

  @override
  String get registrationNomineeRelationLabel => 'Father/Husband / Relation';

  @override
  String get registrationNomineeRemove => 'Remove';

  @override
  String get registrationNomineeSameAsUrgentContactLabel =>
      'Use the same information as urgent contact';

  @override
  String get registrationPaymentAdmissionFeeHint =>
      'Current admission fee — set by the organization, not editable here';

  @override
  String get registrationPaymentAdmissionFeeLabel => 'Admission Fee (Taka)';

  @override
  String get registrationPaymentAdmissionFeeLoadFailed =>
      'Could not load the current admission fee. Please retry.';

  @override
  String get registrationPaymentAdmissionFeeLoading =>
      'Loading current admission fee…';

  @override
  String get registrationPaymentAdmissionFeeRequired =>
      'Admission fee is required';

  @override
  String get registrationPaymentAdmissionFeeRetry => 'Retry';

  @override
  String get registrationPaymentAttachReceipt => 'Attach receipt image';

  @override
  String registrationPaymentFileSizeError(Object maxMb) {
    return 'File size must not exceed $maxMb MB';
  }

  @override
  String get registrationPaymentFileTypeError =>
      'Only JPG, PNG, or PDF files are accepted';

  @override
  String registrationPaymentMaxFileSizeHint(Object maxMb) {
    return 'Max $maxMb MB (JPG/PNG/PDF)';
  }

  @override
  String get registrationPaymentMethodLabel => 'Method';

  @override
  String get registrationPaymentPaymentMethodRequired =>
      'Payment method is required';

  @override
  String get registrationPaymentReceiptImageLabel => 'Money Receipt Image';

  @override
  String get registrationPaymentReceiptNoLabel => 'Receipt No./Transaction ID';

  @override
  String get registrationPaymentRemoveFile => 'Remove';

  @override
  String get registrationPaymentRoutingNumberLabel => 'Routing Number';

  @override
  String registrationPaymentSubscriptionBaseSummary(Object amount) {
    return 'Base: $amount Tk';
  }

  @override
  String registrationPaymentSubscriptionExtraSummary(
      Object amount, Object extra) {
    return '+ extra $extra decimal(s) (a partial decimal counts as a full one) = $amount Tk';
  }

  @override
  String get registrationPaymentSubscriptionHint =>
      'Set by the organization, not editable here';

  @override
  String get registrationPaymentSubscriptionLabel => 'Subscription (Taka)';

  @override
  String get registrationPaymentSubscriptionLoadFailed =>
      'Could not calculate the subscription amount. Please retry.';

  @override
  String get registrationPaymentSubscriptionLoading =>
      'Calculating the subscription amount…';

  @override
  String get registrationPaymentSubscriptionRequired =>
      'Subscription is required';

  @override
  String get registrationPaymentSubscriptionRetry => 'Retry';

  @override
  String registrationPaymentTotalAmountSummary(Object amount) {
    return '= Total $amount Tk';
  }

  @override
  String get registrationPropertyApplicableDocsLabel => 'Applicable Documents';

  @override
  String get registrationPropertyAttachFileButton => 'Attach file';

  @override
  String get registrationPropertyCountLabel => 'Number of Properties';

  @override
  String get registrationPropertyDagNoCsRequired => 'CS dag no. is required';

  @override
  String get registrationPropertyDagNoLabel => 'Dag No.';

  @override
  String get registrationPropertyDagNoRsRequired => 'RS dag no. is required';

  @override
  String get registrationPropertyDocFileMissing =>
      'A file must be attached for this document';

  @override
  String registrationPropertyDocFileSizeError(Object maxMb) {
    return 'File size must not exceed $maxMb MB';
  }

  @override
  String get registrationPropertyDocFileTypeError =>
      'Only JPG, PNG, or PDF files are accepted';

  @override
  String get registrationPropertyHoldingNumberLabel => 'Holding Number';

  @override
  String get registrationPropertyItemTitle => 'Property';

  @override
  String get registrationPropertyJointOwnerCountLabel => 'Joint Owner Count';

  @override
  String get registrationPropertyJointOwnerCountRequired =>
      'Joint owner count is required';

  @override
  String get registrationPropertyKhatianNoLabel => 'Khatian No.';

  @override
  String get registrationPropertyKhatianNoRequired => 'Khatian No. is required';

  @override
  String get registrationPropertyLandQuantityInvalid =>
      'Total land quantity must be greater than zero';

  @override
  String get registrationPropertyLandQuantityLabel =>
      'Total Land Quantity (Decimal):';

  @override
  String get registrationPropertyLandQuantityPlaceholder => 'e.g., 2.5';

  @override
  String get registrationPropertyLandQuantityRequired =>
      'Total land quantity is required';

  @override
  String registrationPropertyMaxFileSizeNote(Object maxMb) {
    return 'Max $maxMb MB (JPG/PNG/PDF)';
  }

  @override
  String get registrationPropertyMyShareQuantityInvalid =>
      'My share quantity must be greater than zero';

  @override
  String get registrationPropertyMyShareQuantityLabel =>
      'My Share Quantity (Decimal):';

  @override
  String get registrationPropertyMyShareQuantityPlaceholder => 'e.g., 1.25';

  @override
  String get registrationPropertyMyShareQuantityRequired =>
      'My share quantity is required';

  @override
  String get registrationPropertyOwnershipLabel => 'Ownership';

  @override
  String get registrationPropertyOwnershipRequired => 'Ownership is required';

  @override
  String get registrationPropertyRemoveFileButton => 'Remove';

  @override
  String get registrationPropertyTypeLabel => 'Property Type';

  @override
  String get registrationPropertyTypeOtherPlaceholder => 'Enter details';

  @override
  String get registrationPropertyTypeRequired => 'Property type is required';

  @override
  String get registrationReviewDeclarationAccepted => 'Consent has been given';

  @override
  String get registrationReviewDeclarationNotAccepted =>
      'Consent has not been given';

  @override
  String get registrationReviewDeclarationTitle => 'Declaration';

  @override
  String get registrationReviewEdit => 'Edit';

  @override
  String get registrationReviewFatherOrHusbandLabel => 'Father/Husband';

  @override
  String get registrationReviewIntro =>
      'Please verify the information below before submitting.';

  @override
  String get registrationReviewMemberInfoTitle => 'Member Information';

  @override
  String get registrationReviewMethodLabel => 'Method';

  @override
  String get registrationReviewMobileLabel => 'Mobile';

  @override
  String get registrationReviewNameLabel => 'Name';

  @override
  String registrationReviewNomineeCountSummary(Object count) {
    return '$count';
  }

  @override
  String get registrationReviewPaymentInfoTitle => 'Payment Information';

  @override
  String get registrationReviewPropertyInfoTitle => 'Property Information';

  @override
  String registrationReviewTotalPropertiesSummary(Object count) {
    return 'Total properties: $count';
  }

  @override
  String get registrationReviewUrgentContactAndNomineeTitle =>
      'Urgent Contact & Nominee';

  @override
  String get registrationReviewUrgentContactLabel => 'Urgent Contact';

  @override
  String get registrationSignatureSectionTitle => 'Signature';

  @override
  String get registrationSignatureHint =>
      'Draw your signature in the box below';

  @override
  String get registrationSignatureClearButton => 'Clear';

  @override
  String get registrationSignatureSaveButton => 'Save signature';

  @override
  String get registrationSignatureSavedButton => 'Signature saved';

  @override
  String get registrationStepShortLabelsMemberInfo => 'Member';

  @override
  String get registrationStepShortLabelsNominee => 'Nominee';

  @override
  String get registrationStepShortLabelsPayment => 'Payment';

  @override
  String get registrationStepShortLabelsProperty => 'Property';

  @override
  String get registrationStepShortLabelsReview => 'Review';

  @override
  String get registrationStepShortLabelsSignature => 'Signature';

  @override
  String get registrationStepTitlesAddressInfo => '2. Address Information';

  @override
  String get registrationStepTitlesDeclarationAndSignature =>
      'Declaration & Signature';

  @override
  String get registrationStepTitlesMemberInfo =>
      '1. Member\'s Personal Information';

  @override
  String get registrationStepTitlesNominee => '5. Nominee';

  @override
  String get registrationStepTitlesPayment => 'Payment Information';

  @override
  String get registrationStepTitlesProperty =>
      '3. Housing / Property Ownership Information';

  @override
  String get registrationStepTitlesUrgentContact => '4. Urgent Contact';

  @override
  String get registrationSubmitDuplicateApproved =>
      'You are already registered as a member. Please login.';

  @override
  String get registrationSubmitDuplicatePending =>
      'Your application is pending. Please wait for confirmation.';

  @override
  String get registrationSubmitDuplicateTitle => 'Application Already Exists';

  @override
  String registrationSubmitErrorCode(Object status) {
    return 'code $status';
  }

  @override
  String get registrationSubmitFeeNotConfigured =>
      'Admission fee has not been set yet. Please contact the office.';

  @override
  String get registrationSubmitFieldsAdmissionFee => 'Admission fee';

  @override
  String get registrationSubmitFieldsCurrentAddress => 'Current address';

  @override
  String get registrationSubmitFieldsDob => 'Date of birth';

  @override
  String get registrationSubmitFieldsEmail => 'Email';

  @override
  String get registrationSubmitFieldsFatherOrHusband => 'Father/Husband';

  @override
  String get registrationSubmitFieldsFullName => 'Full name';

  @override
  String get registrationSubmitFieldsGender => 'Gender';

  @override
  String get registrationSubmitFieldsMemberSignature => 'Member signature';

  @override
  String get registrationSubmitFieldsMobile => 'Mobile';

  @override
  String get registrationSubmitFieldsMother => 'Mother\'s name';

  @override
  String get registrationSubmitFieldsNationality => 'Nationality';

  @override
  String get registrationSubmitFieldsNid => 'NID number';

  @override
  String get registrationSubmitFieldsNominees => 'Nominee';

  @override
  String get registrationSubmitFieldsOccupation => 'Occupation';

  @override
  String get registrationSubmitFieldsPaymentMethod => 'Payment method';

  @override
  String get registrationSubmitFieldsPermanentAddress => 'Permanent address';

  @override
  String get registrationSubmitFieldsProperties => 'Property';

  @override
  String get registrationSubmitFieldsReceiptNo => 'Receipt no';

  @override
  String get registrationSubmitFieldsSubmissionDate => 'Registration date';

  @override
  String get registrationSubmitFieldsSubscription => 'Subscription';

  @override
  String get registrationSubmitFieldsUrgentContactAddress =>
      'Urgent contact address';

  @override
  String get registrationSubmitFieldsUrgentContactMobile =>
      'Urgent contact mobile';

  @override
  String get registrationSubmitFieldsUrgentContactName => 'Urgent contact name';

  @override
  String get registrationSubmitFieldsUrgentContactRelation =>
      'Urgent contact relation';

  @override
  String get registrationSubmitFileTooLarge =>
      'An uploaded photo or file is too large. Please use a smaller file (max 10 MB).';

  @override
  String get registrationSubmitGenericError => 'There was a problem submitting';

  @override
  String get registrationSubmitInvalidData =>
      'Some information or uploaded files are invalid. Please check and try again.';

  @override
  String get registrationSubmitInvalidShareQuantity =>
      'Land share quantity is invalid. Please check the property step.';

  @override
  String get registrationSubmitNetworkError =>
      'Network issue. Please try again.';

  @override
  String get registrationSubmitReasonsInvalid => 'the value is invalid';

  @override
  String get registrationSubmitReasonsRequired => 'this field is required';

  @override
  String get registrationSubmitServerError =>
      'Server problem. Please try again in a few minutes.';

  @override
  String get registrationUrgentContactAddressLabel => 'Address';

  @override
  String get registrationUrgentContactMobileLabel => 'Mobile';

  @override
  String get registrationUrgentContactNameLabel => 'Name';

  @override
  String get registrationUrgentContactRelationLabel => 'Relation';

  @override
  String get registrationValidationApplicableDocsRequired =>
      'Please select applicable documents';

  @override
  String get registrationValidationCurrentAddressLabel => 'Current Address';

  @override
  String get registrationValidationDobRequired => 'Date of birth is required';

  @override
  String registrationValidationDocFileRequired(Object docType) {
    return 'A file must be attached for \"$docType\"';
  }

  @override
  String get registrationValidationEmailInvalid => 'Email is invalid';

  @override
  String get registrationValidationFatherOrHusbandRequired =>
      'Father/Husband is required';

  @override
  String get registrationValidationFullNameRequired => 'Full name is required';

  @override
  String get registrationValidationGenderRequired => 'Please select gender';

  @override
  String get registrationValidationJointOwnerCountRequired =>
      'Joint owner count is required';

  @override
  String get registrationValidationLandQuantityInvalid =>
      'Total land quantity must be greater than zero';

  @override
  String get registrationValidationLandQuantityRequired =>
      'Total land quantity is required';

  @override
  String get registrationValidationMobileInvalid =>
      'This number is not correct. Choose the country and enter the full number.';

  @override
  String get registrationValidationMobileRequired => 'Mobile is required';

  @override
  String get registrationValidationMotherRequired =>
      'Mother\'s name is required';

  @override
  String get registrationValidationMyShareQuantityExceedsTotal =>
      'My share quantity cannot exceed total land quantity';

  @override
  String get registrationValidationMyShareQuantityInvalid =>
      'My share quantity must be greater than zero';

  @override
  String get registrationValidationMyShareQuantityRequired =>
      'My share quantity is required';

  @override
  String get registrationValidationNameRequired => 'Name is required';

  @override
  String get registrationValidationNidInvalid =>
      'National ID must have 10, 13 or 17 digits';

  @override
  String registrationValidationNomineeLabel(Object number) {
    return 'Nominee #$number';
  }

  @override
  String get registrationValidationOwnershipRequired => 'Ownership is required';

  @override
  String get registrationValidationPermanentAddressLabel => 'Permanent Address';

  @override
  String get registrationValidationPropertyCountRequired =>
      'Please select the number of properties';

  @override
  String registrationValidationPropertyLabel(Object number) {
    return 'Property #$number';
  }

  @override
  String get registrationValidationPropertyTypeRequired =>
      'Property type is required';

  @override
  String get registrationValidationUrgentContactLabel => 'Urgent Contact';

  @override
  String get brandOrgName => 'Uttar Kaundia Abashon Malik Kalyan Society';

  @override
  String get commonLogout => 'Log out';

  @override
  String get commonLanguage => 'Language';

  @override
  String get commonTheme => 'Theme';

  @override
  String get commonStatusPending => 'Pending';

  @override
  String get commonStatusApproved => 'Approved';

  @override
  String get commonStatusRejected => 'Rejected';

  @override
  String get commonNoData => 'No data found';

  @override
  String get commonNetworkError => 'Network error — please retry';

  @override
  String get commonServerError => 'Server error — please try again later';

  @override
  String get commonConfirmAction => 'Confirm';

  @override
  String get superadminTabsRoles => 'Roles';

  @override
  String get superadminTabsUsers => 'Users';

  @override
  String get superadminRolesEmpty => 'No roles found.';

  @override
  String get superadminUsersEmpty => 'No administrators yet.';

  @override
  String get superadminRoleAdministrator => 'Administrator';

  @override
  String get superadminRoleExecutiveCommittee => 'Executive Committee';

  @override
  String get superadminRoleSuperAdmin => 'Super Admin';

  @override
  String get superadminAuditClearFilters => 'Clear filters';

  @override
  String get memberProfileCurrentHouseLabel => 'Current house';

  @override
  String get memberProfileCurrentRoadLabel => 'Current road';

  @override
  String get memberProfileCurrentPostOfficeLabel => 'Current post office';

  @override
  String get memberProfileCurrentUpazilaLabel => 'Current upazila';

  @override
  String get memberProfileCurrentDistrictLabel => 'Current district';

  @override
  String get memberProfileCurrentDivisionLabel => 'Current division';

  @override
  String get memberProfileUrgentNameLabel => 'Contact name';

  @override
  String get memberProfileUrgentMobileLabel => 'Contact mobile';

  @override
  String get memberProfileMobileInvalid =>
      'This number is not correct. Choose the country and enter the full number.';

  @override
  String get memberProfilePropertyTypesLabel => 'Property type';

  @override
  String get attachmentViewerMissing => 'The file is missing on the server.';

  @override
  String get attachmentViewerDownloadFailed =>
      'Download failed. Please try again.';

  @override
  String get attachmentViewerDownloadStarted => 'Download started.';

  @override
  String get attachmentViewerPreviewUnavailable =>
      'This file type cannot be previewed in the app.';

  @override
  String get attachmentViewerDownloadOpen => 'Download & open';

  @override
  String get memberFundTransparencyFiltersDateFrom => 'From date';

  @override
  String get memberFundTransparencyFiltersDateTo => 'To date';

  @override
  String get adminRoadmapStatusPlanned => 'Planned';

  @override
  String get adminRoadmapStatusInProgress => 'In progress';

  @override
  String get adminRoadmapStatusDone => 'Done';

  @override
  String get adminPropertyRequestsPayloadCoOwners => 'Co-owners';

  @override
  String get adminPropertyRequestsPayloadDocs => 'Documents';

  @override
  String get adminSocietyCostsSummaryMemberBilled => 'Member billed';

  @override
  String get adminFinanceManagementFiltersApply => 'Apply';

  @override
  String get navNeighbours => 'Neighbours';

  @override
  String get memberNeighboursTitle => 'Neighbour plot owners';

  @override
  String memberNeighboursSubtitle(Object count) {
    return 'Reach the owners on your dag and the $count nearest dags';
  }

  @override
  String get memberNeighboursPrivacyNote =>
      'This information is only for contacting your neighbours — please don\'t share it.';

  @override
  String get memberNeighboursDagTypeLabel => 'Dag type';

  @override
  String get memberNeighboursDagTypeRs => 'RS dag';

  @override
  String get memberNeighboursDagTypeCs => 'CS dag';

  @override
  String get memberNeighboursOwnDag => 'Your dag';

  @override
  String get memberNeighboursTableMobile => 'Mobile number';

  @override
  String get memberNeighboursTableLandQuantity => 'Land quantity';

  @override
  String get memberNeighboursTableRsDag => 'RS dag';

  @override
  String get memberNeighboursTableCsDag => 'CS dag';

  @override
  String get memberNeighboursPositionSameDag => 'On your dag';

  @override
  String get memberNeighboursPositionAdjacent => 'Adjacent dag';

  @override
  String get memberNeighboursPositionNear => 'Nearby dag';

  @override
  String memberNeighboursLandUnit(Object value) {
    return '$value decimal';
  }

  @override
  String get memberNeighboursCall => 'Call';

  @override
  String memberNeighboursCallAria(Object name) {
    return 'Call $name';
  }

  @override
  String get memberNeighboursWhatsapp => 'WhatsApp';

  @override
  String memberNeighboursWhatsappAria(Object name) {
    return 'Message $name on WhatsApp';
  }

  @override
  String get memberNeighboursContactHidden => 'Number kept private';

  @override
  String get memberNeighboursEmptyState =>
      'No registered members were found around your dag';

  @override
  String get memberNeighboursEmptyHint =>
      'Neighbours will appear here as more members register.';

  @override
  String get memberNeighboursNoProperties =>
      'No property is recorded on your profile.';

  @override
  String memberNeighboursNoDag(Object type) {
    return 'This property has no $type number — try the other dag type.';
  }

  @override
  String get memberNeighboursLoadError =>
      'Could not load neighbour information.';

  @override
  String get memberNeighboursRateLimited =>
      'Too many lookups. Please try again in a little while.';

  @override
  String get memberNeighboursApprovedOnly =>
      'Only approved members can view neighbour information.';

  @override
  String get memberNeighboursDialerUnavailable =>
      'Calling isn\'t available on this device.';

  @override
  String get memberNeighboursWhatsappUnavailable =>
      'WhatsApp couldn\'t be opened.';

  @override
  String get memberProfileNeighbourDirectoryLabel =>
      'Show my mobile number to neighbours';

  @override
  String get memberProfileNeighbourDirectoryHint =>
      'When off, neighbours see only your name, land quantity and dags.';

  @override
  String get navPlotMap => 'Plot Boundary Map';

  @override
  String get boundaryDisclaimer =>
      'This is a member-marked approximate boundary; it is not a substitute for an official survey or legal documents.';

  @override
  String get boundaryStatusPendingReview => 'Pending review';

  @override
  String get boundaryStatusApproved => 'Approved';

  @override
  String get boundaryStatusRejected => 'Rejected';

  @override
  String get boundaryStatusDisputed => 'Disputed';

  @override
  String get boundaryStatusMine => 'My boundary';

  @override
  String get boundaryOwnerTitle => 'Owner details';

  @override
  String get boundaryOwnerContactHidden => 'Contact hidden';

  @override
  String get boundaryCall => 'Call';

  @override
  String get boundaryWhatsapp => 'WhatsApp';

  @override
  String get boundaryRsDag => 'RS dag';

  @override
  String get boundaryCsDag => 'CS dag';

  @override
  String get boundaryLandQuantity => 'Land quantity';

  @override
  String get boundaryAreaLabel => 'Area';

  @override
  String boundaryAreaValues(Object sqm, Object shotangsho) {
    return '$sqm m² · $shotangsho shotangsho';
  }

  @override
  String get boundaryAreaEstimateTag => 'estimate';

  @override
  String get boundaryOwnerLoadError => 'Could not load the owner details.';

  @override
  String get boundaryLoadError => 'Could not load the map data.';

  @override
  String get boundarySearchDagHint => 'Search by dag number';

  @override
  String get boundaryMyLocation => 'My location';

  @override
  String get boundaryLayerStreet => 'Street';

  @override
  String get boundaryLayerSatellite => 'Satellite';

  @override
  String get boundaryReport => 'Report a problem';

  @override
  String get boundaryReportNoteHint => 'Describe the problem';

  @override
  String get boundaryReportSubmit => 'Send report';

  @override
  String get boundaryReportSent => 'Report received.';

  @override
  String get boundaryReportError => 'Could not send the report.';

  @override
  String get boundaryEditorTitle => 'Draw boundary';

  @override
  String get boundaryEditorAddHint =>
      'Tap the map to add points; drag a point to move it.';

  @override
  String get boundaryEditorUndo => 'Undo';

  @override
  String get boundaryEditorClear => 'Clear';

  @override
  String get boundaryEditorSave => 'Submit';

  @override
  String get boundaryEditorPropertyLabel => 'Your plot';

  @override
  String get boundaryEditorNoProperty =>
      'None of your plots are without a boundary.';

  @override
  String boundaryEditorVertices(Object count) {
    return 'Points: $count';
  }

  @override
  String get boundarySaveSuccess =>
      'Boundary submitted; it is now pending review.';

  @override
  String get boundaryErrorTooFewPoints => 'At least 3 points are required.';

  @override
  String get boundaryErrorSelfIntersecting =>
      'The boundary line crosses itself.';

  @override
  String get boundaryErrorOutsideSociety =>
      'The boundary goes outside the society area.';

  @override
  String get boundaryErrorZeroArea =>
      'The area is nearly zero; spread the points out.';

  @override
  String get boundaryErrorTooManyVertices => 'Too many points.';

  @override
  String get boundaryErrorInvalidGeometry => 'The boundary shape is invalid.';

  @override
  String get boundaryErrorNotYourProperty =>
      'You cannot draw a boundary for someone else\'s plot.';

  @override
  String get boundaryErrorBoundaryExists => 'This plot already has a boundary.';

  @override
  String get boundaryErrorRateLimited =>
      'Too many attempts; please try again later.';

  @override
  String get boundaryErrorNotApproved => 'This boundary is not approved yet.';

  @override
  String get boundaryErrorGeneric => 'Could not save the boundary.';

  @override
  String get boundaryMobile => 'Mobile';

  @override
  String get plotMapLocationError => 'Could not determine your location.';

  @override
  String get plotMapOutsideSociety =>
      'You are outside the Uttar Kaundia area — showing the society map instead.';

  @override
  String get plotMapLegend => 'Legend';

  @override
  String get plotMapStatusDraft => 'Draft';

  @override
  String get plotMapStatusApproved => 'Approved';

  @override
  String get plotMapStatusMine => 'Mine';

  @override
  String get plotMapStatusRejected => 'Rejected';

  @override
  String get plotMapStatusDisputed => 'Disputed';

  @override
  String get plotMapStatusPending => 'Waiting for approval';

  @override
  String get plotMapStatusSuperseded => 'Superseded';

  @override
  String get plotMapStatusWithdrawn => 'Withdrawn';

  @override
  String get plotMapStatusDeleted => 'Deleted';

  @override
  String get plotMapDetailsLandQuantity => 'Declared land';

  @override
  String get plotMapDetailsArea => 'Computed area';

  @override
  String get plotMapDetailsShotangsho => 'শতাংশ';

  @override
  String get plotMapOwnerRateLimited =>
      'Too many lookups - please wait a moment and try again.';

  @override
  String get plotMapOwnerNotApproved =>
      'This boundary is not approved yet, so owner details are unavailable.';

  @override
  String get plotMapOwnerLoadError => 'Could not load owner details.';

  @override
  String get plotMapDrawOpen => 'Draw boundary';

  @override
  String get plotMapDrawTitle => 'Draw your plot boundary';

  @override
  String get plotMapDrawPickHint =>
      'Choose one of your properties that has no boundary yet, then draw its outline on the map.';

  @override
  String get plotMapDrawNoProperties =>
      'None of your properties is available for drawing - either all have boundaries already or no property is registered.';

  @override
  String get plotMapDrawStart => 'Draw on map';

  @override
  String get plotMapDrawMyBoundaries => 'My boundaries';

  @override
  String get plotMapDrawEdit => 'Edit';

  @override
  String get plotMapDrawErrorsGeneric =>
      'Could not save the boundary. Please try again.';

  @override
  String get plotMapDrawWithdraw => 'Withdraw submission';

  @override
  String get plotMapDrawWithdrawTitle => 'Withdraw submission?';

  @override
  String get plotMapDrawWithdrawMessage =>
      'Your pending submission will be marked withdrawn. Any approved shape stays live.';

  @override
  String get plotMapDrawReplaceTitle => 'Replace pending submission?';

  @override
  String get plotMapDrawReplaceMessage =>
      'A submission is already awaiting review. Saving now replaces it with this shape.';

  @override
  String get plotMapValidationAreaMismatch =>
      'The drawn area differs a lot from your declared land quantity.';

  @override
  String get plotMapValidationArea => 'Drawn area';

  @override
  String get plotMapValidationOk => 'The outline looks valid.';

  @override
  String get plotMapViewsTitle => 'Map views';

  @override
  String get plotMapViewsBoundaries => 'My plot boundary map';

  @override
  String get plotMapViewsBoundariesHint => 'Member-marked boundaries';

  @override
  String get plotMapViewsBds => 'BDS dag map';

  @override
  String get plotMapViewsBdsHint => 'Official mouza plot map';

  @override
  String get plotMapViewsRajuk => 'RAJUK masterplan (DAP)';

  @override
  String get plotMapViewsRajukHint => 'DAP RS plots of Uttar Kaundia';

  @override
  String get plotMapViewsLoading => 'Loading official map data…';

  @override
  String get plotMapViewsLoadError =>
      'Could not load the official map data. Please try again later.';

  @override
  String get plotMapViewsPartialData =>
      'Not all plots could be loaded for this view — zoom in to load the rest.';

  @override
  String get plotMapViewsBdsSearchPlaceholder => 'Search by BDS dag number';

  @override
  String get plotMapViewsRsSearchPlaceholder => 'Search by RS dag number';

  @override
  String get plotMapViewsDagNotFound => 'No plot found with this dag number.';

  @override
  String get plotMapViewsMouzaLabel => 'Mouza: Uttar Kaundia';

  @override
  String get plotMapViewsThanaLabel => 'Savar Upazila, Dhaka';

  @override
  String get plotMapViewsRsPlotNo => 'RS Plot No';

  @override
  String get plotMapViewsRsJlNo => 'RS JL No';

  @override
  String get plotMapViewsStreetView => 'Google Street View';

  @override
  String get plotMapTimelineSubmitted => 'Submitted';

  @override
  String get plotMapTimelineUnderReview => 'Under review';

  @override
  String get plotMapTimelineApproved => 'Approved';

  @override
  String get plotMapTimelinePendingHint =>
      'Others will see this after the admin verifies it.';

  @override
  String get plotMapTimelineRejectionNote => 'Admin\'s note';

  @override
  String get plotMapDrawLoadError =>
      'Could not load your plots and boundaries.';

  @override
  String get plotMapSearchClear => 'Clear search';

  @override
  String dagInfoTitle(String dag) {
    return 'Plot/Dag No. $dag details';
  }

  @override
  String get dagInfoLandHeading => 'Land Information';

  @override
  String get dagInfoKhatianHeading => 'Khatian Information';

  @override
  String get dagInfoPlotNo => 'Plot/Dag No.';

  @override
  String get dagInfoSurveyType => 'Survey Type';

  @override
  String get dagInfoSurveyBds => 'BDS';

  @override
  String get dagInfoMouza => 'Mouza';

  @override
  String get dagInfoTotalLand => 'Total Land';

  @override
  String get dagInfoUnitAcre => 'acre';

  @override
  String dagInfoShatangsho(String value) {
    return '≈ $value decimal';
  }

  @override
  String get dagInfoKhatianNo => 'Khatian No.';

  @override
  String get dagInfoOwnerName => 'Owner Name';

  @override
  String get dagInfoCurrentStage => 'Current Stage';

  @override
  String get dagInfoStageObjection => 'Objection stage';

  @override
  String get dagInfoStageAppeal => 'Appeal stage';

  @override
  String get dagInfoNoKhatian =>
      'No khatian information was found for this dag';

  @override
  String dagInfoSource(String source, String date) {
    return 'Source: $source · Collected: $date';
  }

  @override
  String get dagInfoClose => 'Close';

  @override
  String get dagInfoCloseSemantics => 'Close dag details';

  @override
  String get dagInfoRetry => 'Retry';

  @override
  String get dagInfoRetrySemantics => 'Retry loading dag details';

  @override
  String get dagInfoFailure =>
      'Could not load the dag details. Please try again.';

  @override
  String get dagInfoNotFound => 'No official record was found for this dag.';

  @override
  String get dagInfoRateLimited =>
      'Too many requests. Please wait a moment and try again.';

  @override
  String get validationFieldRequired => 'This field is required.';

  @override
  String get validationMobileRequired =>
      'Enter a mobile number, for example 017XXXXXXXX.';

  @override
  String get validationMobileInvalid =>
      'The mobile number must be 11 digits, for example 017XXXXXXXX. Please check it and type it again.';

  @override
  String get validationNidRequired => 'Enter your national ID number.';

  @override
  String get validationNidInvalid =>
      'The national ID number must be 10, 13 or 17 digits. Please check the number on your card and type it again.';

  @override
  String get apiErrorOffline =>
      'No internet connection. Check your connection and try again.';

  @override
  String get apiErrorSessionExpired =>
      'Your login has expired. Please log in again.';

  @override
  String get apiErrorForbidden =>
      'You do not have permission to do this. Contact an administrator if you need access.';

  @override
  String get apiErrorNotFound =>
      'We could not find what you were looking for. Refresh the page and try again.';

  @override
  String get apiErrorConflict =>
      'This information already exists or was changed by someone else. Refresh the page and look again.';

  @override
  String get apiErrorFileTooLarge =>
      'The file is too big. Choose a smaller file or photo (maximum 5 MB).';

  @override
  String get apiErrorInvalidInput =>
      'Some of the information is wrong. Please check it and try again.';

  @override
  String get apiErrorTooManyRequests =>
      'Too many attempts. Please wait a little and try again.';

  @override
  String get apiErrorServer =>
      'Something went wrong on our server. Please try again in a little while.';

  @override
  String get apiErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get phoneFieldSearchCountry => 'Search by country name or code';

  @override
  String get phoneFieldNoCountry => 'No country found';

  @override
  String get phoneFieldSectionFrequent => 'Frequently used countries';

  @override
  String get phoneFieldSectionAll => 'All countries';

  @override
  String phoneFieldCountrySemantics(Object country, Object dialCode) {
    return 'Country: $country, code $dialCode. Tap to change';
  }

  @override
  String get phoneFieldInvalid =>
      'This number is not valid. Check the country and the digits and type it again, or enter the full number starting with +.';

  @override
  String get phoneFieldPossibleWarning =>
      'This number does not match a known number range. If it is correct you can continue; otherwise please double-check it.';

  @override
  String get phoneDisplayCall => 'Call';

  @override
  String get phoneDisplayWhatsapp => 'WhatsApp';

  @override
  String get phoneDisplayCopy => 'Copy number';

  @override
  String get phoneDisplayCopied => 'Copied';

  @override
  String get phoneDisplayOpenFailed => 'Could not open the dialer or WhatsApp.';

  @override
  String phoneDisplayCallAria(Object number) {
    return 'Call $number';
  }

  @override
  String phoneDisplayWhatsappAria(Object number) {
    return 'Message $number on WhatsApp';
  }

  @override
  String get regStepWord => 'Step';

  @override
  String get regOptionalSuffix => '(optional)';

  @override
  String get regNationalityOtherCheckbox => 'I am a citizen of another country';

  @override
  String get regWhatsappSwitch => 'This number has WhatsApp';

  @override
  String get regNidHint => '10, 13 or 17 digits';

  @override
  String get regValidationEmailRequired => 'Enter your email';

  @override
  String get regValidationNidRequired => 'Enter your NID number';

  @override
  String get regValidationNidInvalidSimple =>
      'The NID number must be 10, 13 or 17 digits';

  @override
  String get regDobDay => 'Day';

  @override
  String get regDobMonth => 'Month';

  @override
  String get regDobYear => 'Year';

  @override
  String get regAbroadSwitch => 'I live abroad';

  @override
  String get regAbroadCountry => 'Country';

  @override
  String get regAbroadCountryPick => 'Choose a country';

  @override
  String get regAbroadCity => 'City';

  @override
  String get regAbroadAddressText => 'Address (write in full)';

  @override
  String get regAbroadPermanentNote =>
      'Your permanent address must be in Bangladesh.';

  @override
  String get regValidationAbroadCountry => 'Choose a country (not Bangladesh)';

  @override
  String get regValidationAbroadCity => 'Enter the city';

  @override
  String get regValidationAbroadAddress => 'Enter your address abroad';

  @override
  String get regAddProperty => '+ Add another property';

  @override
  String get regRemoveProperty => 'Remove this property';

  @override
  String get regDagUnknownCheckbox =>
      'I don\'t know the dag — the office will help';

  @override
  String get regDagHelpLink => 'Where do I find my dag?';

  @override
  String get regDagHelpIntro =>
      'Look at your khatian or porcha (land paper). It shows the khatian number and the dag numbers. The older survey number is the CS dag and the later one is the RS dag.';

  @override
  String get regDagHelpSchemaTitle => 'Sample khatian (for illustration only)';

  @override
  String get regDagHelpKhatian => 'Khatian no.';

  @override
  String get regDagHelpCs => 'CS dag';

  @override
  String get regDagHelpRs => 'RS dag';

  @override
  String get regDagHelpTip =>
      'If you cannot find it, tick \"I don\'t know the dag\". The office will check your paper and fill it in.';

  @override
  String get regDagHelpClose => 'Got it';

  @override
  String get regDagExample => 'e.g. 2214';

  @override
  String get regProofTitle => 'Property proof (at least one)';

  @override
  String get regProofHelp =>
      'Give any one of: khatian, namjari, tax receipt or inheritance certificate. A photo or PDF is fine.';

  @override
  String get regProofAttach => 'Attach a file or photo';

  @override
  String get regValidationProofRequired => 'Attach at least one proof';

  @override
  String get regPayCash => 'Cash';

  @override
  String get regPayBkash => 'bKash';

  @override
  String get regPayNagad => 'Nagad';

  @override
  String get regPayRocket => 'Rocket';

  @override
  String get regPayBank => 'Bank';

  @override
  String get regPayOther => 'Other';

  @override
  String get regPayAccountTitle => 'Send the money to this account';

  @override
  String get regPayAccountName => 'Account name';

  @override
  String get regPayAccountNumber => 'Number';

  @override
  String get regPayCopy => 'Copy';

  @override
  String get regPayCopied => 'Copied';

  @override
  String get regPayRefTrx => 'Transaction ID (TrxID)';

  @override
  String get regPayRefReceipt => 'Receipt number';

  @override
  String get regPayScreenshot => 'Upload a screenshot of the payment';

  @override
  String get regPayAbroadNote =>
      'If you live abroad, a relative in Bangladesh can pay on your behalf. Give the transaction ID or receipt number and a screenshot.';

  @override
  String get regConsentLabel => 'I agree to the constitution and terms';

  @override
  String get regSignatureOptional => 'Signature (optional)';

  @override
  String get regSignatureOptionalHint =>
      'You can submit without a signature. Your photo is enough.';

  @override
  String get regDraftSaved =>
      'Your information is saved. You can come back later and finish.';

  @override
  String get regReviewChange => 'Change';

  @override
  String get regReviewWhatsapp => 'WhatsApp';

  @override
  String get regReviewYes => 'Yes';

  @override
  String get regReviewNo => 'No';

  @override
  String get regReviewDagUnknown => 'Dag not known — the office will help';

  @override
  String get regReviewAbroadAddress => 'Address abroad';

  @override
  String get regSuccessTitle => 'Application submitted';

  @override
  String get regSuccessLine2 => 'The office will check your information';

  @override
  String get regSuccessLine3 => 'You will be told within about 20 working days';

  @override
  String get regSuccessReference => 'Your reference number';

  @override
  String get regSuccessCopyRef => 'Copy';

  @override
  String get regSuccessHome => 'Go to the home page';

  @override
  String get apiErrorPhotoRequired =>
      'A member photo is required. Add a photo and try again.';

  @override
  String get apiErrorPropertyProofRequired =>
      'Attach at least one proof for every property.';

  @override
  String get apiErrorDagRequired =>
      'Fill in the dag number first, then you can approve.';

  @override
  String get registrationSubmitPhotoRequired =>
      'A photo is required. Add your photo in step 1.';

  @override
  String get registrationSubmitProofRequired =>
      'Add at least one document photo for every property.';

  @override
  String get adminNeedsDagBadge => 'Dag needed';

  @override
  String get adminDagFillButton => 'Fill in the dag';

  @override
  String get adminDagFillTitle => 'Enter the dag number';

  @override
  String get adminDagFillHint => 'Enter at least one dag number.';

  @override
  String get adminDagCsLabel => 'CS dag';

  @override
  String get adminDagRsLabel => 'RS dag';

  @override
  String get adminDagSave => 'Save';

  @override
  String get adminPhotoUploadButton => 'Upload the member photo';

  @override
  String get regPickCamera => 'Take a photo';

  @override
  String get regPickFile => 'Choose from gallery or files';

  @override
  String get apiErrorAbroadAddressRequired =>
      'Enter your address abroad (country, city and address).';

  @override
  String get mpayTitle => 'Payments';

  @override
  String get mpayMyDue => 'My dues';

  @override
  String get mpayPaid => 'Paid';

  @override
  String get mpayVerifying => 'Under verification';

  @override
  String get mpayPayNow => 'Make a payment';

  @override
  String get mpayForWhat => 'What are you paying for?';

  @override
  String get mpayHow => 'How did you pay?';

  @override
  String get mpaySubmit => 'Submit';

  @override
  String get mpayNext => 'Next';

  @override
  String get mpayBack => 'Back';

  @override
  String get mpayTotal => 'Total';

  @override
  String get mpayEmpty => 'No dues right now';

  @override
  String get mpayHistoryEmpty => 'No payments yet';

  @override
  String get mpayHistoryTitle => 'Payment history';

  @override
  String get mpayLoadMore => 'Show more';

  @override
  String get mpayStatusPending => 'Under verification';

  @override
  String get mpayStatusApproved => 'Approved';

  @override
  String mpayStatusRejected(String reason) {
    return 'Rejected — reason: $reason';
  }

  @override
  String get mpayStatusRecorded => 'Recorded';

  @override
  String get mpayKindAll => 'All';

  @override
  String get mpayKindInstallment => 'Installment';

  @override
  String get mpayKindOtherFee => 'Other fees';

  @override
  String get mpayKindCostShare => 'Cost share';

  @override
  String get mpayPaidOn => 'Payment date';

  @override
  String get mpayFeeAmount => 'Amount (৳)';

  @override
  String get mpayPicnicExtra => 'Extra people';

  @override
  String get mpayRefRequired =>
      'Enter the transaction ID or receipt number (at least 4 characters)';

  @override
  String get mpayProofTooLarge => 'The file must not exceed 5 MB';

  @override
  String get mpaySubmitted => 'Payment submitted. Waiting for verification.';

  @override
  String mpayPartial(String ok, String total) {
    return '$ok of $total submitted';
  }

  @override
  String get mpayRetryRest => 'Retry the rest';

  @override
  String get navAreaHome => 'Home';

  @override
  String get navAreaPayments => 'Payments';

  @override
  String get navAreaLand => 'My land';

  @override
  String get navAreaOrganisation => 'Organisation';

  @override
  String get navAreaProfile => 'My profile';

  @override
  String get navPropertyRequest => 'Property request';

  @override
  String get helpFab => 'Need help?';

  @override
  String get helpCall => 'Call';

  @override
  String get helpWhatsapp => 'WhatsApp';

  @override
  String helpHours(String hours) {
    return 'Hours: $hours';
  }

  @override
  String get homeMyStatus => 'My status';

  @override
  String get homeNextStep => 'Next step';

  @override
  String get homeLatestNotice => 'Latest notice';

  @override
  String get homeNextEvent => 'Next event';

  @override
  String get homeStatusPending => 'The office is checking your application';

  @override
  String get homeStatusNeedsDag => 'Give your dag number to the office';

  @override
  String homeStatusDues(String amount) {
    return '$amount due — make a payment';
  }

  @override
  String get homeStatusAllGood => 'Everything is in order';

  @override
  String get homeNoNotice => 'No notices right now';

  @override
  String get homeNoEvent => 'No event planned';

  @override
  String get homeCardError => 'Could not load';

  @override
  String get profileDisplay => 'Display';

  @override
  String get apiErrorShareNotFound => 'This cost share was not found.';

  @override
  String get apiErrorShareAlreadyPaid => 'This cost share is already paid.';

  @override
  String get apiErrorDuplicateTransactionRef =>
      'This transaction ID or receipt number was already used.';

  @override
  String get apiErrorAmountExceedsRemaining =>
      'The amount is more than what is left to pay.';

  @override
  String get apiErrorFeatureDisabled =>
      'This feature is not available right now.';

  @override
  String get apiErrorInvalidBdMobile =>
      'Enter a valid Bangladeshi mobile number.';

  @override
  String get mpayStatusRejectedShort => 'Rejected';

  @override
  String get mapWizardMoreLayers => 'More layers';

  @override
  String get mapWizardLayersTitle => 'Map layers';

  @override
  String get mapWizardLayerMine => 'My land';

  @override
  String get mapWizardLayerBds => 'Government mouza map (BDS)';

  @override
  String get mapWizardLayerRajuk => 'RAJUK RS plots';

  @override
  String get mapWizardLayerSatellite => 'Satellite';

  @override
  String get mapWizardShowMap => 'Show the map';

  @override
  String get mapWizardShowMapHint => 'Uses internet data';

  @override
  String get mapWizardLegendApproved => 'Approved';

  @override
  String get mapWizardLegendMine => 'Mine';

  @override
  String get mapWizardLegendPending => 'Waiting';

  @override
  String get mapWizardDisputeNote => '⚠ Under dispute';

  @override
  String get mapWizardShortNotice =>
      'This is an approximate boundary — not a substitute for the government survey or the deed.';

  @override
  String get mapWizardNoticeMore => 'Details';

  @override
  String get mapWizardHelpTooltip => 'Help';

  @override
  String get mapWizardTourAgain => 'Show the tour again';

  @override
  String get mapWizardTourSkip => 'Skip';

  @override
  String get mapWizardTourNext => 'Next';

  @override
  String get mapWizardTourDone => 'Got it';

  @override
  String mapWizardTourCounter(String n, String total) {
    return '$n of $total';
  }

  @override
  String get mapWizardTourLayers =>
      'Tap here for the government mouza map, RAJUK plots and satellite.';

  @override
  String get mapWizardTourLegend =>
      'Colours are explained here: green approved, blue yours, amber waiting.';

  @override
  String get mapWizardTourDraw => 'Tap here to draw your plot boundary.';

  @override
  String get mapWizardTourHelp =>
      'Need help? Tap ? — you can replay this tour from there.';

  @override
  String mapWizardStepHeader(String n, String title) {
    return 'Step $n of 3 — $title';
  }

  @override
  String get mapWizardStepFind => 'Find your plot';

  @override
  String get mapWizardStepAdjust => 'Set the boundary';

  @override
  String get mapWizardStepSubmit => 'Submit';

  @override
  String get mapWizardSearching => 'Looking for the plot…';

  @override
  String get mapWizardNoDagOnPlot =>
      'This property has no RS dag number. Search another plot or draw it yourself.';

  @override
  String get mapWizardFoundOne => 'The plot is marked on the map.';

  @override
  String mapWizardFoundMany(String count) {
    return '$count plots found — choose yours.';
  }

  @override
  String get mapWizardLookupFailed =>
      'Could not look up the plot. Try again or draw it yourself.';

  @override
  String mapWizardCandidate(String dag, String sheet) {
    return 'RS plot $dag · sheet $sheet';
  }

  @override
  String mapWizardCandidateNoSheet(String dag) {
    return 'RS plot $dag';
  }

  @override
  String get mapWizardThisIsMine => 'This is my plot';

  @override
  String get mapWizardOtherDag => 'Search another plot';

  @override
  String get mapWizardNotFoundDraw => 'Can\'t find it — draw it myself';

  @override
  String get mapWizardDagFieldLabel => 'RS dag number';

  @override
  String get mapWizardSearchButton => 'Search';

  @override
  String get mapWizardStartFromDag => 'Start from the plot';

  @override
  String get mapWizardDrawMyself => 'Draw it myself';

  @override
  String get mapWizardUndoText => 'Undo one step';

  @override
  String get mapWizardRedoText => 'Redo';

  @override
  String get mapWizardClearAll => 'Clear all and start again';

  @override
  String get mapWizardNext => 'Next';

  @override
  String get mapWizardBack => 'Back';

  @override
  String mapWizardDeclaredLand(String amount) {
    return 'Declared land: $amount shotangsho';
  }

  @override
  String get mapWizardSummaryProperty => 'Property';

  @override
  String get mapWizardSummaryDag => 'Dag';

  @override
  String get mapWizardSummaryArea => 'Drawn area';

  @override
  String get mapWizardSummaryMatch => 'Match with the RS plot';

  @override
  String mapWizardMatchValue(String pct, String dag) {
    return '$pct% (RS plot $dag)';
  }

  @override
  String get mapWizardMatchLow => 'Low match — the office will check.';

  @override
  String get mapWizardNoMatch => 'There is no RS plot to compare with.';

  @override
  String get todayTitle => 'Today\'s work';

  @override
  String get todayEmpty => 'Nothing is waiting today';

  @override
  String get todayLoadError => 'Could not load';

  @override
  String get todayRegistrations => 'New registrations';

  @override
  String get todayMembershipApplications => 'Membership applications';

  @override
  String get todayNeedsDag => 'Plot number needed';

  @override
  String get todayPaymentVerifications => 'Payments to verify';

  @override
  String get todayComplaints => 'Complaints';

  @override
  String get todayOverdue => 'Overdue';

  @override
  String get todayDueSoon => 'Due soon';

  @override
  String get todayPropertyRequests => 'Property requests';

  @override
  String get todayBoundaries => 'Boundaries to check';

  @override
  String get todayCommitteeTerms => 'Committee terms ending';

  @override
  String get todayPhoneFixes => 'Phone numbers to fix';

  @override
  String get adminSearchHint => 'Name / mobile / member ID';

  @override
  String get bulkSelectRow => 'Select';

  @override
  String bulkSelectedBar(String count, String total) {
    return '$count selected · total $total';
  }

  @override
  String get bulkApproveAction => 'Approve selected';

  @override
  String bulkConfirmTitle(String count, String total) {
    return 'Approve $count payments, total $total?';
  }

  @override
  String get bulkConfirmYes => 'Confirm';

  @override
  String bulkResultAllOk(String ok) {
    return '$ok approved';
  }

  @override
  String bulkResultPartial(String ok, String failed, String reasons) {
    return '$ok approved, $failed not done — reason: $reasons';
  }

  @override
  String get bulkStale => 'The list has changed, please look again';

  @override
  String get bulkFailNoLongerDue => 'no longer due';

  @override
  String get bulkFailAlreadyReviewed => 'already reviewed';

  @override
  String get bulkFailNotFound => 'not found';

  @override
  String get bulkFailOther => 'could not be approved';

  @override
  String get reasonPickerLabel => 'Pick a reason or write one';

  @override
  String get adminGroupApplications => 'Applications and members';

  @override
  String get adminGroupMoney => 'Money';

  @override
  String get adminGroupOrganisation => 'Organisation';

  @override
  String get adminGroupSettings => 'Settings';

  @override
  String get adminGroupAdvanced => 'Advanced';

  @override
  String get authLoginIdentifierLabelV2 => 'Mobile / email / member ID';

  @override
  String get authLoginIdentifierHelperV2 =>
      'For a foreign number, include + and the country code';

  @override
  String get authLoginFailedV2 =>
      'The mobile / email / member ID or the password is not correct';

  @override
  String get authLoginTooManyAttempts =>
      'Too many attempts. Try again in 15 minutes';

  @override
  String get apiErrorLoginAmbiguous =>
      'More than one account uses this — log in with your email or member ID';

  @override
  String get apiErrorPasswordTooShort =>
      'The password must be at least 8 characters';

  @override
  String get apiErrorPasswordTooCommon =>
      'This password is too common, choose another one';

  @override
  String get apiErrorPasswordBreached =>
      'This password has appeared in a data breach, choose a different one';

  @override
  String get apiErrorPasswordSameAsCurrent =>
      'The new password cannot be the same as the old one';

  @override
  String get settingsDataSaver => 'Data saver';

  @override
  String get settingsDataSaverHint =>
      'Pictures and maps load only when you ask';

  @override
  String get netOffline => 'No internet connection — try again when it is back';

  @override
  String get netSlow => 'The internet is slow — please wait a little';

  @override
  String get netReconnected => 'Connected again';

  @override
  String plainConfirmYes(String action) {
    return 'Yes, $action';
  }

  @override
  String get plainConfirmNo => 'No, go back';

  @override
  String get tapToLoadImage => 'Show picture';

  @override
  String get regHelpTooltip => 'Help with this step';

  @override
  String get regHelpStep1 =>
      'Write your name, date of birth and mobile number correctly. Match your national ID.';

  @override
  String get regHelpStep3 =>
      'Give the name, relation and mobile number of the person who should take over your membership.';

  @override
  String get regHelpStep4 =>
      'After paying the admission fee, choose how you paid and write the transaction ID or receipt number.';

  @override
  String get regHelpStep5 => 'Read the declaration, tick the box and sign.';

  @override
  String get regHelpStep6 =>
      'Check everything once more. Go back to fix mistakes, then submit.';

  @override
  String get navElections => 'Elections';

  @override
  String get navWelfareFund => 'Welfare Fund';

  @override
  String get navComplaints => 'Complaints';

  @override
  String get navLandProtection => 'Land protection complaint';

  @override
  String get navServiceStandard => 'Service Standards';

  @override
  String get navEmergencyHelp => 'Emergency Safe Steps';

  @override
  String get navPetitions => 'Petitions';

  @override
  String get navAmendments => 'Amendments';

  @override
  String get helpDeskTile => 'Help desk (emergency safety steps)';

  @override
  String get govErrVoteForbidden =>
      'You are not eligible to vote in this election. Talk to the committee if you think this is wrong.';

  @override
  String get govErrVoteConflict =>
      'Your vote was not taken. Voting is closed, or you already voted for this post. Reopen the page to check.';

  @override
  String get govErrNominateForbidden =>
      'You are not eligible to stand in this election. Talk to the committee if you think this is wrong.';

  @override
  String get govErrNominateConflict =>
      'Your nomination was not taken. Nominations are closed, or you already nominated for this post.';

  @override
  String get govErrSignForbidden =>
      'Only eligible members can sign. Ask the committee if your membership qualifies.';

  @override
  String get govErrSignConflict =>
      'Not signed. You already signed, or this petition no longer takes signatures.';

  @override
  String get govErrSignNotFound =>
      'No petition has this ID. Check the ID and try again.';

  @override
  String get govErrPetitionForbidden =>
      'Only eligible members can file a petition. Talk to the committee if you think this is wrong.';

  @override
  String get govErrWelfareConflict =>
      'You already have an application in progress. Apply again after it is decided.';

  @override
  String get govErrLandMissing =>
      'Some required fields are empty. Fill them all and submit again.';

  @override
  String get govErrWithdrawConflict =>
      'This proposal can no longer be withdrawn. Reopen the page to see its status.';

  @override
  String get govEmergencySubtitle =>
      'In danger, safety comes first and paperwork after.';

  @override
  String get govEmergencyContacts => 'Emergency numbers';

  @override
  String get govEmergencyCall => 'Call';

  @override
  String get govEmergencyStepsTitle => 'What to do now';

  @override
  String get govEmergencyStep1 =>
      'Move yourself and your family to safety. Call 999 if needed.';

  @override
  String get govEmergencyStep2 => 'For women and children, call 109.';

  @override
  String get govEmergencyStep3 =>
      'Keep photos, videos and the names of witnesses.';

  @override
  String get govEmergencyStep4 => 'Keep your dag and khatian papers at hand.';

  @override
  String get govEmergencyStep5 =>
      'Once you are safe, give the society a written complaint.';

  @override
  String get govEmergencyFileLand => 'File a land protection complaint';

  @override
  String get govEmergencyFileComplaint => 'File a general complaint';

  @override
  String get govComplaintsTitle => 'Complaints';

  @override
  String get govComplaintsSubtitle =>
      'Send a complaint and follow it. Acknowledged in 3 working days, first update in 15.';

  @override
  String get govComplaintsNewTitle => 'New complaint';

  @override
  String get govComplaintsCategory => 'Type';

  @override
  String get govComplaintsSubject => 'Subject';

  @override
  String get govComplaintsDetails => 'Details';

  @override
  String get govComplaintsSubmit => 'Submit complaint';

  @override
  String get govComplaintsSuccess => 'Your complaint was submitted.';

  @override
  String get govComplaintsMine => 'My complaints';

  @override
  String get govComplaintsEmpty => 'You have not made any complaint yet.';

  @override
  String get govComplaintsSlaAck => 'Acknowledgement time';

  @override
  String get govComplaintsSlaUpdate => 'First update time';

  @override
  String get govComplaintsResolution => 'Resolution';

  @override
  String get govComplaintsLandLink => 'Land protection form (Annex 3)';

  @override
  String get govComplaintsEmergencyLink => 'Emergency safety steps';

  @override
  String get govFieldRequired => 'Please fill this field.';

  @override
  String get govComplaintStatus_submitted => 'Submitted';

  @override
  String get govComplaintStatus_acknowledged => 'Acknowledged';

  @override
  String get govComplaintStatus_investigating => 'Under investigation';

  @override
  String get govComplaintStatus_resolved => 'Resolved';

  @override
  String get govComplaintStatus_rejected => 'Rejected';

  @override
  String get govComplaintStatus_closed => 'Closed';

  @override
  String get govComplaintStatusOther => 'Other status';

  @override
  String get govComplaintEvent_submitted => 'Complaint submitted';

  @override
  String get govComplaintEvent_acknowledged => 'Acknowledged';

  @override
  String get govComplaintEvent_assigned => 'Assigned';

  @override
  String get govComplaintEvent_updated => 'Update';

  @override
  String get govComplaintEvent_resolved => 'Resolved';

  @override
  String get govComplaintEvent_closed => 'Closed';

  @override
  String get govComplaintEvent_rejected => 'Rejected';

  @override
  String get govComplaintEventOther => 'Update';

  @override
  String get govSla_met => 'On time';

  @override
  String get govSla_on_track => 'On track';

  @override
  String get govSla_due_soon => 'Due soon';

  @override
  String get govSla_overdue => 'Overdue';

  @override
  String govSlaDays(String state, String days) {
    return '$state ($days)';
  }

  @override
  String get govLandTitle => 'Land protection complaint (Annex 3)';

  @override
  String get govLandSubtitle => 'Fill this form for land grabbing or threats.';

  @override
  String get govLandEmergencyTitle => 'If you are in danger, call first';

  @override
  String get govLandSectionComplainant => 'Complainant';

  @override
  String get govLandName => 'Name';

  @override
  String get govLandContact => 'Phone or address';

  @override
  String get govLandSectionLand => 'Land details';

  @override
  String get govLandLocation => 'Location of the land';

  @override
  String get govLandDagNo => 'Dag number';

  @override
  String get govLandKhatianNo => 'Khatian number';

  @override
  String get govLandSectionIncident => 'What happened';

  @override
  String get govLandAccused => 'Accused party';

  @override
  String get govLandIncidentDate => 'Date of the incident';

  @override
  String get govLandIncidentDesc => 'Describe what happened';

  @override
  String get govLandDanger => 'I am in danger right now or do not feel safe';

  @override
  String get govLandSectionEvidence => 'Evidence';

  @override
  String get govLandEvidenceFile => 'Evidence file (optional)';

  @override
  String get govLandPickFile => 'Choose a file';

  @override
  String get govLandSectionConsent => 'Signature and consent';

  @override
  String get govLandSignatureName => 'Your name as signature';

  @override
  String get govLandSignatureDate => 'Date';

  @override
  String get govLandDisclaimer =>
      'I understand this is not a substitute for a GD or court case.';

  @override
  String get govLandConsent => 'I confirm the information given is correct.';

  @override
  String get govLandSubmit => 'Submit form';

  @override
  String get govStandardTitle => 'Service standard';

  @override
  String get govStandardSubtitle =>
      'The time the committee promises, and how it is going.';

  @override
  String govStandardTarget(String target) {
    return 'Target: $target';
  }

  @override
  String get govStandardMet => 'Done on time';

  @override
  String govStandardAvgDays(String days) {
    return 'Average working days: $days';
  }

  @override
  String get govStandardNoLive => 'Not enough data for this service yet.';

  @override
  String get govElectionsTitle => 'Elections';

  @override
  String get govElectionsSubtitle =>
      'Stand as a candidate, vote in secret, see the result.';

  @override
  String get govElectionsEmpty => 'No election has been announced yet.';

  @override
  String get govElectionsEligibleYes =>
      'You can vote and stand in this election.';

  @override
  String get govElectionsEligibleNo =>
      'You are not eligible. Only approved general and founder members are.';

  @override
  String get govElectionsEligibleNoSnapshot =>
      'You were not on the voter list when it was closed, so you cannot vote this time.';

  @override
  String govElectionsNominationWindow(String start, String end) {
    return 'Nominations: $start to $end';
  }

  @override
  String govElectionsVotingWindow(String start, String end) {
    return 'Voting: $start to $end';
  }

  @override
  String get govElectionsNominateTitle => 'Stand as a candidate';

  @override
  String get govElectionsNominateHint =>
      'You can nominate once for each post during the nomination period.';

  @override
  String get govElectionsPost => 'Post';

  @override
  String get govElectionsStatement =>
      'Your statement as a candidate (optional)';

  @override
  String get govElectionsNominateSubmit => 'Submit nomination';

  @override
  String get govElectionsNominateDone => 'Nomination submitted.';

  @override
  String get govElectionsVoteTitle => 'Secret vote';

  @override
  String get govElectionsVoteHint =>
      'Choose one candidate for each post. Your vote stays secret.';

  @override
  String get govElectionsNoCandidates =>
      'There are no approved candidates yet.';

  @override
  String get govElectionsVoted => 'Voted';

  @override
  String get govElectionsAlreadyVoted => 'You have voted for this post.';

  @override
  String get govElectionsCastVote => 'Cast vote';

  @override
  String get govElectionsVoteConfirm =>
      'You cannot change your vote afterwards. Cast it?';

  @override
  String get govElectionsVoteDone => 'Your vote was recorded.';

  @override
  String get govElectionsResults => 'Results';

  @override
  String govElectionsVotesTotal(String total) {
    return 'Total votes: $total';
  }

  @override
  String govElectionsVotes(String count) {
    return '$count votes';
  }

  @override
  String get govElectionsMyNominations => 'Your nominations';

  @override
  String get govElectionStatus_nominations_open => 'Nominations open';

  @override
  String get govElectionStatus_nominations_closed => 'Nominations closed';

  @override
  String get govElectionStatus_voting => 'Voting open';

  @override
  String get govElectionStatus_tabulated => 'Counted';

  @override
  String get govElectionStatus_confirmed => 'Result final';

  @override
  String get govElectionStatusOther => 'Other status';

  @override
  String get govNomination_pending => 'Pending';

  @override
  String get govNomination_approved => 'Approved';

  @override
  String get govNomination_rejected => 'Rejected';

  @override
  String get govPetitionsTitle => 'Special meeting petition';

  @override
  String get govPetitionsSubtitle =>
      'Eligible members can collect signatures and ask for a special meeting.';

  @override
  String govPetitionsThreshold(String percent) {
    return 'Signatures of at least $percent% of eligible members are needed.';
  }

  @override
  String govPetitionsResponseDays(String days) {
    return 'The committee replies within $days days.';
  }

  @override
  String get govPetitionsCreateTitle => 'New petition';

  @override
  String get govPetitionsTitleField => 'Petition title';

  @override
  String get govPetitionsJustification => 'Why this meeting is needed';

  @override
  String get govPetitionsCreate => 'Submit petition';

  @override
  String get govPetitionsCreateDone => 'Petition submitted.';

  @override
  String get govPetitionsSignTitle => 'Sign a petition';

  @override
  String get govPetitionsSignHint =>
      'Type the petition ID to sign it. The person who filed it can share the ID.';

  @override
  String get govPetitionsId => 'Petition ID';

  @override
  String get govPetitionsSign => 'Sign';

  @override
  String get govPetitionsSignDone => 'Signed.';

  @override
  String get govPetitionsMine => 'My petitions';

  @override
  String get govPetitionsSigned => 'Petitions you signed';

  @override
  String get govPetitionsEmpty => 'You have not filed any petition yet.';

  @override
  String govPetitionsSignatures(String count, String required) {
    return 'Signatures $count/$required';
  }

  @override
  String govPetitionsResponseDue(String date) {
    return 'Reply due $date';
  }

  @override
  String get govPetitionsCommitteeResponse => 'Committee reply';

  @override
  String get govPetitionStatus_submitted => 'Submitted';

  @override
  String get govPetitionStatus_under_review => 'Under review';

  @override
  String get govPetitionStatus_responded => 'Replied';

  @override
  String get govPetitionStatus_scheduled => 'Meeting called';

  @override
  String get govPetitionStatus_rejected => 'Rejected';

  @override
  String get govPetitionStatusOther => 'Other status';

  @override
  String get govWelfareTitle => 'Member welfare fund';

  @override
  String get govWelfareSubtitle =>
      'You can ask the welfare fund for help in hard times.';

  @override
  String get govWelfareApplyTitle => 'New application';

  @override
  String get govWelfareApplyHint =>
      'Only one application can run at a time. The committee decides each one; nothing is approved automatically.';

  @override
  String get govWelfareType => 'Type of help';

  @override
  String get govWelfareAmount => 'Amount needed (Taka)';

  @override
  String get govWelfareReason => 'Why you need it';

  @override
  String get govWelfareApply => 'Submit application';

  @override
  String get govWelfareApplyDone => 'Application submitted.';

  @override
  String get govWelfareMine => 'My applications';

  @override
  String get govWelfareEmpty => 'You have no applications.';

  @override
  String govWelfareRequested(String amount) {
    return 'Requested: $amount';
  }

  @override
  String govWelfareApproved(String amount) {
    return 'Approved: $amount';
  }

  @override
  String get govWelfareCommitteeReason => 'Committee reason';

  @override
  String get govWelfareAmountInvalid => 'The amount must be more than 0.';

  @override
  String get govWelfareType_medical => 'Medical';

  @override
  String get govWelfareType_emergency => 'Emergency';

  @override
  String get govWelfareType_education => 'Education';

  @override
  String get govWelfareType_other => 'Other';

  @override
  String get govWelfareStatus_submitted => 'Submitted';

  @override
  String get govWelfareStatus_under_review => 'Under review';

  @override
  String get govWelfareStatus_approved => 'Approved';

  @override
  String get govWelfareStatus_rejected => 'Rejected';

  @override
  String get govWelfareStatus_disbursed => 'Paid out';

  @override
  String get govWelfareStatusOther => 'Other status';

  @override
  String get govAmendTitle => 'Constitution amendments';

  @override
  String get govAmendSubtitle =>
      'Propose a change to the constitution and see its versions.';

  @override
  String get govAmendProposeTitle => 'Propose an amendment';

  @override
  String get govAmendProposeHint =>
      'The proposal goes to the committee. It is decided at a meeting called with notice.';

  @override
  String get govAmendTitleField => 'Title';

  @override
  String get govAmendRationale => 'Why this change';

  @override
  String get govAmendText => 'Proposed text';

  @override
  String get govAmendDissolution =>
      'This is a proposal to dissolve the society';

  @override
  String get govAmendDissolutionNotice =>
      'Dissolution is done by hand with legal advice. This app never dissolves the society by itself.';

  @override
  String get govAmendSubmit => 'Submit proposal';

  @override
  String get govAmendSubmitDone => 'Proposal submitted.';

  @override
  String get govAmendMine => 'My proposals';

  @override
  String get govAmendEmpty => 'You have no proposals.';

  @override
  String get govAmendDissolutionTag => 'Dissolution';

  @override
  String govAmendAdoptedAs(String version) {
    return 'Adopted as version $version';
  }

  @override
  String get govAmendDecisionNote => 'Decision note';

  @override
  String get govAmendWithdraw => 'Withdraw';

  @override
  String get govAmendWithdrawConfirm =>
      'A withdrawn proposal cannot be brought back. Withdraw it?';

  @override
  String get govAmendWithdrawDone => 'Proposal withdrawn.';

  @override
  String get govAmendVersionsTitle => 'Constitution versions';

  @override
  String get govAmendVersionsHint =>
      'Each adopted amendment adds a new version. Old versions never change.';

  @override
  String get govAmendNoVersions => 'There are no versions yet.';

  @override
  String govAmendVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get govAmendCurrent => 'Current';

  @override
  String get govAmendViewText => 'Read the full text';

  @override
  String get govAmendStatus_draft => 'Draft';

  @override
  String get govAmendStatus_submitted => 'Submitted';

  @override
  String get govAmendStatus_scheduled => 'Scheduled for a meeting';

  @override
  String get govAmendStatus_adopted => 'Adopted';

  @override
  String get govAmendStatus_rejected => 'Rejected';

  @override
  String get govAmendStatus_withdrawn => 'Withdrawn';

  @override
  String get govAmendStatusOther => 'Other status';

  @override
  String get apiErrorReferenceRequired =>
      'A transaction ID is required for mobile payments. Enter it and try again.';

  @override
  String get navApplications => 'Applications';

  @override
  String get navNoticesEvents => 'Notices and events';

  @override
  String get navPhoneFixes => 'Fix phone numbers';

  @override
  String get navCacheStats => 'Cache stats';

  @override
  String get adminApplicationsTabRegistrations => 'New registrations';

  @override
  String get adminApplicationsTabMembership => 'Membership applications';

  @override
  String get noticesEventsTabNotices => 'Notices';

  @override
  String get noticesEventsTabEvents => 'Events';

  @override
  String get maEmpty => 'There are no applications in this list.';

  @override
  String get maLoadError => 'Could not load the applications. Try again.';

  @override
  String get maRejectTitle => 'Reject this application?';

  @override
  String get phoneFixesTitle => 'Fix phone numbers';

  @override
  String get phoneFixesSubtitle => 'Correct the old wrong numbers here.';

  @override
  String get phoneFixesLoadError => 'Could not load the list. Try again.';

  @override
  String get phoneFixesRaw => 'Previously written';

  @override
  String get phoneFixesSave => 'Fix number';

  @override
  String get phoneFixesEmpty => 'No numbers need fixing';

  @override
  String get phoneFixFieldMemberMobile => 'Mobile';

  @override
  String get phoneFixFieldMemberUrgent => 'Emergency contact mobile';

  @override
  String get phoneFixFieldNomineeMobile => 'Nominee mobile';

  @override
  String get phoneFixFieldCoOwnerPhone => 'Co-owner phone';

  @override
  String get phoneFixFieldApplicationMobile => 'Application mobile';

  @override
  String get apiErrorPhoneDuplicate =>
      'Another member already uses this number.';

  @override
  String get apiErrorPhoneFixAlreadyResolved =>
      'This number was already fixed.';

  @override
  String get apiErrorPhoneFixNotFound =>
      'This number is no longer in the list.';

  @override
  String get apiErrorPhoneFixTargetNotFound =>
      'The record this number belongs to no longer exists.';

  @override
  String get cacheStatsTitle => 'Cache stats';

  @override
  String get cacheStatsSubtitle =>
      'View only. Nothing can be cleared from here.';

  @override
  String get cacheStatsRefresh => 'Refresh';

  @override
  String get cacheStatsLoadError => 'Could not load the stats. Try again.';

  @override
  String get cacheStatsOn => 'Cache is on';

  @override
  String get cacheStatsOff => 'Cache is off';

  @override
  String get cacheStatsEntries => 'Entries / max';

  @override
  String get cacheStatsTtl => 'TTL (seconds)';

  @override
  String get cacheStatsHitRatio => 'Hit ratio';

  @override
  String get cacheStatsInvalidations => 'Invalidations';

  @override
  String get feeWizardTitle => 'Start a new rate';

  @override
  String get feeWizardStepFee => 'Which fee rate to change?';

  @override
  String get feeWizardNewAmount => 'New amount';

  @override
  String get feeWizardStepDate => 'Effective from';

  @override
  String get feeWizardDateHint =>
      'Pick a date from today up to one year ahead.';

  @override
  String get feeWizardConfirmTitle => 'Confirm';

  @override
  String feeWizardConfirmText(String oldValue, String newValue, String date) {
    return 'Old $oldValue → new $newValue, effective $date';
  }

  @override
  String get feeWizardNext => 'Next';

  @override
  String get feeWizardBack => 'Back';

  @override
  String get feeWizardConfirm => 'Confirm';

  @override
  String get feeWizardBlocked => 'A new rate is already scheduled';

  @override
  String get feeWizardDone => 'The new rate has been set';

  @override
  String get feeWizardAdvanced => 'Advanced';

  @override
  String get apiErrorFeeAlreadyPaid => 'This fee has already been paid.';

  @override
  String get apiErrorAlreadyReviewed => 'This payment was already reviewed.';

  @override
  String get apiErrorNotPending =>
      'This payment is no longer waiting for review.';

  @override
  String get applicationFieldsPersonalInfo => 'Personal information';

  @override
  String get applicationFieldsPhoto => 'Photo';

  @override
  String get applicationFieldsNid => 'NID';

  @override
  String get applicationFieldsContact => 'Mobile & email';

  @override
  String get applicationFieldsAddress => 'Address';

  @override
  String get applicationFieldsProperties => 'Land details';

  @override
  String get applicationFieldsDocuments => 'Documents';

  @override
  String get applicationFieldsNominees => 'Nominee';

  @override
  String get applicationFieldsUrgentContact => 'Emergency contact';

  @override
  String get applicationFieldsPayment => 'Payment';

  @override
  String get applicationFieldsSignature => 'Signature';

  @override
  String get applicationDecisionRejected => 'Returned for correction';

  @override
  String get applicationDecisionApproved => 'Approved';

  @override
  String get applicationPickerLegend => 'What must the applicant correct?';

  @override
  String get applicationPickerHint =>
      'Optional. Ticked sections are highlighted for the applicant and listed in the e-mail.';

  @override
  String get applicationTimelineTitle => 'Review history';

  @override
  String get applicationTimelineEmpty => 'No review yet.';

  @override
  String applicationTimelineRound(Object n) {
    return 'Round $n';
  }

  @override
  String get applicationStatusKicker => 'Membership application';

  @override
  String get applicationStatusLoadFailed =>
      'Your application could not be loaded. Check your connection and try again.';

  @override
  String get applicationStatusPending => 'Under review';

  @override
  String get applicationStatusRejected => 'Needs correction';

  @override
  String get applicationStatusApproved => 'Approved';

  @override
  String get applicationStatusReasonLabel => 'Reason';

  @override
  String get applicationStatusNeedsCorrection =>
      'Your application needs a few corrections';

  @override
  String get applicationStatusCorrectCta => 'Correct and resubmit';

  @override
  String get applicationStatusUnderReviewTitle =>
      'Your corrected application is under review';

  @override
  String get applicationStatusUnderReviewBody =>
      'The committee will review it again. You will get an e-mail with the decision; once approved you will receive your member ID.';

  @override
  String get applicationStatusResubmittedNotice =>
      'Thank you! Your corrected application has been sent for review.';

  @override
  String get applicationStatusChangePassword => 'Change password';

  @override
  String get applicationStatusLogout => 'Log out';

  @override
  String get applicationStatusReviewingTitle =>
      'Your application is under review';

  @override
  String get applicationStatusReviewingBody =>
      'The committee is checking your application. The decision will be emailed to you; once approved you will get a member ID.';

  @override
  String applicationStatusSubmittedOn(Object date) {
    return 'Submitted: $date';
  }

  @override
  String applicationEditBannerTitle(Object n) {
    return 'Correction round $n — please fix the items below';
  }

  @override
  String get applicationEditFixThese => 'Please correct:';

  @override
  String get applicationEditStepHint =>
      'Steps marked in red contain items to fix. Review every step, then confirm the declaration and resubmit.';

  @override
  String get applicationEditResubmit => 'Save & resubmit';

  @override
  String get applicationEditResubmitting => 'Resubmitting…';

  @override
  String get applicationEditLoadFailed =>
      'Your application could not be loaded. Please go back and try again.';

  @override
  String get applicationEditDuplicate =>
      'This NID, mobile number or e-mail is already used by another application. Please check it.';

  @override
  String get applicationEditLocked =>
      'This application is already under review and can no longer be changed.';

  @override
  String get applicationAdminHistoryTitle => 'Review history';

  @override
  String get applicationAdminHistoryLoadFailed =>
      'Review history could not be loaded.';

  @override
  String applicationAdminResubmittedTimes(Object n) {
    return 'Resubmitted ×$n';
  }

  @override
  String get applicationAdminResendLogin => 'Resend login e-mail';

  @override
  String get applicationAdminResendingLogin => 'Sending…';

  @override
  String get applicationAdminLoginResent =>
      'Login e-mail sent with a new temporary password.';

  @override
  String get applicationAdminLoginResendFailed =>
      'The e-mail could not be sent. Try again later.';

  @override
  String get applicationAdminResendLoginHint =>
      'Creates a new temporary password and e-mails it with the rejection reason and the website link.';

  @override
  String get applicationHistorySubmitted => 'Submitted';

  @override
  String get applicationHistoryReturned => 'Returned for correction';

  @override
  String get applicationHistoryResubmitted => 'Resubmitted';

  @override
  String get applicationHistoryApproved => 'Approved';

  @override
  String get applicationHistoryUpcoming => 'Not yet';

  @override
  String get applicationHelpTitle => 'Questions?';

  @override
  String get applicationHelpBody => 'Call the office and we will help.';

  @override
  String get paymentAccountsTitle => 'Payment Accounts';

  @override
  String get paymentAccountsSubtitle =>
      'Society bank accounts and mobile-banking numbers members pay into';

  @override
  String get paymentAccountsNew => 'New Account';

  @override
  String get paymentAccountsEmpty =>
      'No accounts yet. Add one so members can pay.';

  @override
  String get paymentAccountsTypeTabsAll => 'All';

  @override
  String get paymentAccountsTypeTabsBank => 'Bank';

  @override
  String get paymentAccountsTypeTabsMfs => 'Mobile Banking';

  @override
  String get paymentAccountsStatusFiltersAll => 'All';

  @override
  String get paymentAccountsStatusFiltersActive => 'Active';

  @override
  String get paymentAccountsStatusFiltersInactive => 'Inactive';

  @override
  String get paymentAccountsStatusActive => 'Active';

  @override
  String get paymentAccountsStatusInactive => 'Inactive';

  @override
  String get paymentAccountsActionsActivate => 'Activate';

  @override
  String get paymentAccountsActionsDeactivate => 'Deactivate';

  @override
  String get paymentAccountsProvidersBkash => 'bKash';

  @override
  String get paymentAccountsProvidersNagad => 'Nagad';

  @override
  String get paymentAccountsProvidersRocket => 'Rocket';

  @override
  String get paymentAccountsProvidersUpay => 'upay';

  @override
  String get paymentAccountsProvidersOther => 'Other';

  @override
  String get paymentAccountsKindsPersonal => 'Personal';

  @override
  String get paymentAccountsKindsAgent => 'Agent';

  @override
  String get paymentAccountsKindsMerchant => 'Merchant';

  @override
  String get paymentAccountsLoadFailed => 'Could not load payment accounts.';

  @override
  String get paymentAccountsRequired =>
      'Please select which society account you paid into.';

  @override
  String get paymentAccountsConfirmActivateTitle => 'Activate account';

  @override
  String get paymentAccountsConfirmDeactivateTitle => 'Deactivate account';

  @override
  String paymentAccountsConfirmActivateMessage(Object label) {
    return 'Make “$label” available to members for new payments?';
  }

  @override
  String paymentAccountsConfirmDeactivateMessage(Object label) {
    return 'Hide “$label” from all payment screens? Payment history keeps its record.';
  }

  @override
  String paymentAccountsConfirmDeactivateLastWarning(Object label) {
    return '“$label” is the last active account of its type. Deactivating it removes that payment option for everyone. Continue?';
  }

  @override
  String get paymentAccountsFormCreateTitle => 'New payment account';

  @override
  String get paymentAccountsFormEditTitle => 'Edit payment account';

  @override
  String get paymentAccountsFormType => 'Account type';

  @override
  String get paymentAccountsFormLabel => 'Display name';

  @override
  String get paymentAccountsFormBankName => 'Bank name';

  @override
  String get paymentAccountsFormBranchName => 'Branch';

  @override
  String get paymentAccountsFormAccountName => 'Account holder name';

  @override
  String get paymentAccountsFormAccountNumber => 'Account number';

  @override
  String get paymentAccountsFormRoutingNumber => 'Routing number (9 digits)';

  @override
  String get paymentAccountsFormProvider => 'Provider';

  @override
  String get paymentAccountsFormMfsNumber => 'Mobile banking number';

  @override
  String get paymentAccountsFormMfsNumberHint => '11 digits, e.g. 01712345678';

  @override
  String get paymentAccountsFormAccountKind => 'Account type (MFS)';

  @override
  String get paymentAccountsFormAccountHolder => 'Account holder (optional)';

  @override
  String get paymentAccountsFormInstructions =>
      'Instructions for payers (optional)';

  @override
  String get paymentAccountsFormQrImage => 'QR image (optional)';

  @override
  String get paymentAccountsErrorsLoadFailed =>
      'Could not load payment accounts.';

  @override
  String get paymentAccountsErrorsSaveFailed => 'Could not save the account.';

  @override
  String get paymentAccountsErrorsTypeInvalid => 'Invalid account type.';

  @override
  String get paymentAccountsErrorsBankNameRequired =>
      'Bank name is required for a bank account.';

  @override
  String get paymentAccountsErrorsAccountNumberInvalid =>
      'Account number must contain digits only.';

  @override
  String get paymentAccountsErrorsRoutingNumberInvalid =>
      'Routing number must be exactly 9 digits.';

  @override
  String get paymentAccountsErrorsMfsNumberInvalid =>
      'Enter a valid Bangladeshi mobile number (e.g. 01712345678).';

  @override
  String get paymentAccountsErrorsDuplicate =>
      'An active account with these details already exists.';

  @override
  String get paymentAccountsErrorsNotFound => 'This account no longer exists.';

  @override
  String get paymentAccountsErrorsTypeMismatch =>
      'The account does not match the selected payment method.';

  @override
  String get paymentAccountsErrorsInactive =>
      'This account is currently inactive.';

  @override
  String get registrationSimplifiedPaymentNoAccountsNote =>
      'Bank and mobile payment details are not set up yet. Please pay in cash or contact the office.';

  @override
  String get registrationSimplifiedPaymentMethodsMfs => 'MFS';

  @override
  String get rbDetailNoticePublished => 'Notice published';

  @override
  String get rbDetailQuorumTitle => 'Quorum';

  @override
  String rbDetailQuorumRecorded(Object present, Object required) {
    return 'Recorded quorum: present $present, required $required';
  }

  @override
  String rbDetailQuorumCurrent(Object present, Object required) {
    return 'Present now $present, quorum requires $required';
  }

  @override
  String get rbDetailBelowQuorum =>
      'Warning: attendance is below quorum - completing requires an acknowledgement.';

  @override
  String get rbDetailAcknowledgeNoQuorum =>
      'I acknowledge completing below quorum';

  @override
  String get rbDetailCompleteMeeting => 'Complete meeting';

  @override
  String get rbDetailNoticeTitle => 'Sitting notice';

  @override
  String get rbDetailNoticeRule =>
      'AGM sittings need at least 15 days notice, emergency sittings at least 3 days.';

  @override
  String get rbDetailNoticeOverride =>
      'Publish anyway despite the short notice';

  @override
  String get rbDetailOverrideAuditWarning =>
      'The notice-period override will be permanently audit-logged.';

  @override
  String get rbDetailPublishNotice => 'Publish notice';

  @override
  String get rbDetailCastingVoteRecorded => 'Casting vote recorded';

  @override
  String get rbDetailOpenChoices => 'Open vote: per-member results';

  @override
  String get rbDetailQuorumAcknowledged => 'Completed without quorum';

  @override
  String get rbDetailNoticeTooLate =>
      'It is too late for a regular notice. Tick the box below to publish it anyway.';

  @override
  String get rbDetailNoticeNeedsStart =>
      'Set the scheduled start time first, then publish the notice.';

  @override
  String get rbDetailSecretWarning =>
      'Switching to a secret vote permanently deletes the list of who voted for what.';

  @override
  String get rbFormCouncilType => 'Council type';

  @override
  String get rbFormScheduledStart => 'Scheduled start';

  @override
  String get rbFormScheduledStartHint =>
      'Used for notice publishing and the notice-period check.';

  @override
  String get rbFormNoticeAgm =>
      'An AGM notice must be published at least 15 days ahead.';

  @override
  String get rbFormNoticeEmergency =>
      'An emergency sitting notice must be published at least 3 days ahead.';

  @override
  String get rbFormNoticeLocked =>
      'The notice is already published, so the sitting type and start time can no longer change.';

  @override
  String get rbFormPickMembersDone => 'Done';

  @override
  String get rbFormPickMembersEmpty => 'No members found.';

  @override
  String get rbFormPickMembersSearch => 'Type a name or member number';

  @override
  String get rbFormQuorumShortfall => 'Attendance does not meet the quorum.';

  @override
  String get rbFormQuorumRejected =>
      'Quorum not met - acknowledging is required to submit.';

  @override
  String get rbFormAcknowledgeNoQuorum =>
      'I acknowledge completing this meeting below quorum (a permanent warning will remain)';

  @override
  String get rbFormVoteMode => 'Vote mode';

  @override
  String get rbFormCastingVote => 'Chair\'s casting vote';

  @override
  String get rbFormCastingVoteHint =>
      'A tied vote needs an explicit casting vote to be marked done.';

  @override
  String get rbFormCastingNote => 'Casting note (optional)';

  @override
  String get rbCouncilTypeExecutive => 'Executive';

  @override
  String get rbCouncilTypeStanding => 'Standing';

  @override
  String get rbCouncilTypeAgm => 'AGM';

  @override
  String get rbCouncilTypeEmergency => 'Emergency';

  @override
  String get rbVoteModePlain => 'Plain (recorded tally)';

  @override
  String get rbVoteModeOpen => 'Open';

  @override
  String get rbVoteModeSecret => 'Secret';

  @override
  String get rbCastingVoteNone => 'None';

  @override
  String get rbCastingVoteFor => 'For';

  @override
  String get rbCastingVoteAgainst => 'Against';

  @override
  String get rbCastingVoteNeutral => 'Neutral';

  @override
  String get rbChoiceFor => 'For';

  @override
  String get rbChoiceAgainst => 'Against';

  @override
  String get rbChoiceNeutral => 'Neutral';

  @override
  String get navFeesManagement => 'Fee Payments';

  @override
  String get navPaymentAccounts => 'Payment Accounts';

  @override
  String get navPlotBoundaries => 'Plot Boundaries';

  @override
  String get navMembership => 'Membership & Applications';

  @override
  String get navMembershipReview => 'Membership Review';

  @override
  String get navMembershipGovernance => 'Membership Governance';

  @override
  String get navComplaintsAdmin => 'Complaints Admin';

  @override
  String get navCommitteeRegistry => 'Elected Committee';

  @override
  String get navElectionsAdmin => 'Elections Admin';

  @override
  String get navFundControls => 'Fund Controls';

  @override
  String get navAmendmentsAdmin => 'Amendment Tracker';

  @override
  String get navAssetRegister => 'Asset Register';

  @override
  String get navWelfareActivities => 'Welfare Activities';

  @override
  String get navNewPropertyRequest => 'New property request';

  @override
  String get navMeetingDecisions => 'Meeting decisions';

  @override
  String get navAccounts => 'Income and expenses';

  @override
  String get navOurPlan => 'Our plan';

  @override
  String get navComplaintsHelp => 'Complaints / help';

  @override
  String get navMyMembership => 'My membership';

  @override
  String get navLanguage => 'Language';

  @override
  String get navLoginReadiness => 'Login readiness';

  @override
  String get navDescRoles => 'Decide who can do what';

  @override
  String get navDescConfigLists => 'Preset lists, including reject reasons';

  @override
  String get navDescAuditLog => 'The record of who changed what';

  @override
  String get navDescAmendments => 'Old versions of the constitution';

  @override
  String get navDescCacheStats => 'What the cache holds — read only';

  @override
  String get navDescLoginReadiness =>
      'Checks to run before phone login goes on';

  @override
  String get loginReadinessTitle => 'Login readiness';

  @override
  String get loginReadinessSubtitle =>
      'Clear these up before switching on login by phone number. Nothing can be changed here.';

  @override
  String get loginReadinessRefresh => 'Check again';

  @override
  String get loginReadinessLoadError =>
      'Could not load the readiness report. Please try again.';

  @override
  String get loginReadinessOn => 'Login by phone is on.';

  @override
  String get loginReadinessOff => 'Login by phone is off.';

  @override
  String get loginReadinessWithLogin => 'Members with a login';

  @override
  String get loginReadinessOpenFixes => 'Phone numbers still to fix';

  @override
  String get loginReadinessClear =>
      'All clear. Login by phone can be switched on.';

  @override
  String get loginReadinessSharedMobiles =>
      'Mobile numbers shared by several members';

  @override
  String get loginReadinessSharedEmails =>
      'E-mail addresses shared by several members';

  @override
  String get loginReadinessUnreadable => 'Numbers that cannot be read';

  @override
  String get loginReadinessHasLogin => 'Has a login';

  @override
  String get loginReadinessBlocking => 'Blocks login';

  @override
  String get adminSubmissionDetailFieldsPaymentAccount => 'Account';

  @override
  String get adminSubmissionDetailReturnButton => 'Return for correction';

  @override
  String get adminSubmissionDetailFeeTotal => 'Total';

  @override
  String get adminSubmissionDetailApproveSummaryOutcome =>
      'Approving will create a new member ID and login details.';

  @override
  String get adminSubmissionDetailApproveSummaryConfirm => 'Confirm';

  @override
  String get adminSubmissionDetailReturnModalTitle => 'Return for correction';

  @override
  String adminSubmissionDetailReturnModalMessage(Object name) {
    return '$name\'s application will be returned for correction. The reason is shown to the applicant and kept in the audit log.';
  }

  @override
  String get adminSubmissionDetailReturnModalConfirm => 'Send back';

  @override
  String get adminSubmissionDetailReturnModalReasonRequired =>
      'A reason is required to send it back.';

  @override
  String get adminRoleManagementRolesSuperAdmin => 'Super Admin';

  @override
  String get adminRoleManagementRolesAdministrator => 'Administrator';

  @override
  String get adminRoleManagementRolesExecutiveCommittee =>
      'Executive Committee';

  @override
  String get adminRoleManagementRolesMember => 'Member';

  @override
  String get adminRoleManagementCategoriesAccess => 'Users & Access';

  @override
  String get adminRoleManagementCategoriesMembers => 'Members & Membership';

  @override
  String get adminRoleManagementCategoriesProperties => 'Properties & Land';

  @override
  String get adminRoleManagementCategoriesFeesFinance => 'Fees & Finance';

  @override
  String get adminRoleManagementCategoriesComplaints => 'Complaints & Requests';

  @override
  String get adminRoleManagementCategoriesContent => 'Content & Communication';

  @override
  String get adminRoleManagementCategoriesReports => 'Reports';

  @override
  String get adminRoleManagementCategoriesSelfService => 'Member Self-Service';

  @override
  String get adminRoleManagementCategoriesOther => 'Other';

  @override
  String get adminRoleManagementSearchPlaceholder => 'Search permissions…';

  @override
  String adminRoleManagementEnabledCount(Object total, Object enabled) {
    return '$enabled of $total permissions enabled';
  }

  @override
  String get adminRoleManagementNoSearchResults =>
      'No permissions match your search.';

  @override
  String get adminRoleManagementSuperAdminNote =>
      'Super Admin always has every permission — this role cannot be edited.';

  @override
  String get adminRoleManagementPageSubtitle => 'Decide who can do what';

  @override
  String get adminRoleManagementRoleListLabel => 'Roles';

  @override
  String adminRoleManagementRoleListMemberCount(Object count) {
    return '$count people';
  }

  @override
  String get adminRoleManagementRoleListLocked => 'Locked';

  @override
  String get adminRoleManagementGroupAllOn => 'Turn all on';

  @override
  String adminRoleManagementOverrideRoleNow(Object role) {
    return 'Current role: $role';
  }

  @override
  String adminRoleManagementUnsavedCount(Object count) {
    return '$count unsaved changes';
  }

  @override
  String get adminRoleManagementUnsavedSave => 'Save';

  @override
  String get adminRoleManagementUnsavedCancel => 'Cancel';

  @override
  String get adminRoleManagementConfirmTitle => 'Save these changes?';

  @override
  String get adminRoleManagementConfirmMessage =>
      'The changes below take effect immediately.';

  @override
  String get adminRoleManagementConfirmEnabled => 'On';

  @override
  String get adminRoleManagementConfirmDisabled => 'Off';

  @override
  String get adminRoleManagementSaved => 'Changes saved.';

  @override
  String adminMembersListTotal(Object count) {
    return 'Total $count';
  }

  @override
  String adminMembersListDueMonths(Object count) {
    return '$count months due';
  }

  @override
  String get adminMembersListFiltersLabel => 'Filter members';

  @override
  String get adminMembersListFiltersAll => 'All';

  @override
  String get adminMembersListFiltersHasDues => 'Has dues';

  @override
  String adminMembersListPaginationRange(
      Object start, Object end, Object total) {
    return '$start–$end of $total';
  }

  @override
  String get adminFeeSettingsKeysPicnicFee => 'Picnic Fee';

  @override
  String get adminFeeSettingsFormHeadFee => 'Head Fee';

  @override
  String get adminFeeSettingsFormAdditionalHeadFee => 'Additional Head Fee';

  @override
  String get adminFeeSettingsFormAdditionalHeadFeeHint =>
      'Charged for each additional head (spouse, children, guests).';

  @override
  String get adminFeeSettingsFormBoundsHint =>
      'Leave empty when there is no minimum.';

  @override
  String get adminFeeSettingsTableTitle => 'Configured Fees';

  @override
  String get adminFeeSettingsTableEdit => 'Edit';

  @override
  String get adminFeeSettingsTableSearchPlaceholder => 'Search by name or key…';

  @override
  String get adminFeeSettingsCalculatorAdditionalHeads => 'Additional Heads';

  @override
  String get adminFeeSettingsCalculatorAmount => 'Amount';

  @override
  String get adminFeeSettingsNewFeeButton => '+ New Fee Type';

  @override
  String get adminFeeSettingsNewFeeTitle => 'New Fee Type';

  @override
  String get adminFeeSettingsNewFeeSubtitle =>
      'Define how the fee is calculated and grouped.';

  @override
  String get adminFeeSettingsNewFeeLabelBn => 'Label (Bangla)';

  @override
  String get adminFeeSettingsNewFeeLabelEn => 'Label (English)';

  @override
  String get adminFeeSettingsNewFeeKey => 'Key';

  @override
  String get adminFeeSettingsNewFeeKeyHint =>
      'Unique identifier, auto-filled from the English label. Lowercase letters, digits and underscores only.';

  @override
  String get adminFeeSettingsNewFeeKeyTaken =>
      'A fee type with this key already exists.';

  @override
  String get adminFeeSettingsNewFeeKeyInvalid =>
      'Key must start with a letter and use only lowercase letters, digits and underscores.';

  @override
  String get adminFeeSettingsNewFeeCalcType => 'Calculation Type';

  @override
  String get adminFeeSettingsNewFeeGroup => 'Fee Group';

  @override
  String get adminFeeSettingsNewFeeRecurring => 'Recurring';

  @override
  String get adminFeeSettingsNewFeePayOnce => 'Pay once';

  @override
  String get adminFeeSettingsNewFeeSubmit => 'Create Fee Type';

  @override
  String get adminFeeSettingsEditFeeTitle => 'Edit Fee Type';

  @override
  String get adminFeeSettingsEditFeeSubmit => 'Save Changes';

  @override
  String get adminFeeSettingsCalcTypesFixed => 'Fixed amount';

  @override
  String get adminFeeSettingsCalcTypesTiered => 'Tiered by land size';

  @override
  String get adminFeeSettingsCalcTypesHeadAdditional =>
      'Head + additional head';

  @override
  String get adminFeeSettingsCalcTypesVariable => 'Variable amount';

  @override
  String get adminFeeSettingsCalcTypesFixedHint =>
      'A single amount per member.';

  @override
  String get adminFeeSettingsCalcTypesTieredHint =>
      'Base amount up to a threshold, plus a rate per additional decimal - like the monthly subscription.';

  @override
  String get adminFeeSettingsCalcTypesHeadAdditionalHint =>
      'A per-head fee with a separate rate for additional heads - like the picnic fee.';

  @override
  String get adminFeeSettingsCalcTypesVariableHint =>
      'Members enter the amount themselves (e.g. donation); you may set optional minimum/maximum bounds.';

  @override
  String get adminFeeSettingsGroupsInstallment => 'Installment fees';

  @override
  String get adminFeeSettingsGroupsOther => 'Other fees';

  @override
  String adminFeeSettingsFixedSummary(Object value) {
    return 'Fixed: ৳$value';
  }

  @override
  String adminFeeSettingsHeadSummary(Object head, Object additional) {
    return 'Head: $head, Additional: $additional';
  }

  @override
  String adminFeeSettingsVariableRange(Object min, Object max) {
    return 'Variable amount (৳$min – ৳$max)';
  }

  @override
  String adminFeeSettingsVariableMin(Object min) {
    return 'Variable amount (min ৳$min)';
  }

  @override
  String adminFeeSettingsVariableMax(Object max) {
    return 'Variable amount (max ৳$max)';
  }

  @override
  String get adminFeeSettingsNoVersion => 'No version';

  @override
  String get adminFeeSettingsVersionSaved => 'New fee version saved.';

  @override
  String get adminFeeSettingsFeeTypeCreated =>
      'New fee type created - set its first version below.';

  @override
  String get adminFeeSettingsFeeTypeUpdated => 'Fee type updated.';

  @override
  String get adminFeeSettingsFeeActivated => 'Fee type activated.';

  @override
  String get adminFeeSettingsFeeDeactivated => 'Fee type deactivated.';

  @override
  String get adminFeeSettingsDeactivateConfirmTitle => 'Deactivate Fee Type';

  @override
  String adminFeeSettingsDeactivateConfirmMessage(Object count) {
    return 'This fee type has $count recorded payment(s). Deactivating it hides it from member payment pages, but its history is preserved. Continue?';
  }

  @override
  String get adminFeeSettingsDeactivateConfirmButton => 'Deactivate';

  @override
  String get adminFeeSettingsCalcMin => 'Minimum (optional)';

  @override
  String get adminFeeSettingsCalcMax => 'Maximum (optional)';

  @override
  String get adminFeeSettingsCalcButton => 'Calculate';

  @override
  String get adminFeeSettingsCalcUnavailable =>
      'This fee has no active version to calculate with yet.';

  @override
  String adminFeeSettingsWizardStep(Object current, Object total) {
    return 'Step $current of $total';
  }

  @override
  String get adminFeeSettingsWizardNoFees =>
      'There is no active fee whose rate can be changed here.';

  @override
  String get adminFeeSettingsWizardOtherHint =>
      'To change a tiered, per-head or variable fee, use “More options” below.';

  @override
  String adminFeeSettingsWizardCurrent(Object amount, Object date) {
    return 'Current rate: $amount (since $date)';
  }

  @override
  String get adminFeeSettingsWizardNoCurrent => 'This fee has no rate yet.';

  @override
  String adminFeeSettingsWizardScheduled(Object amount, Object date) {
    return 'A new rate is already scheduled: $amount, effective $date. You can change it again after it starts.';
  }

  @override
  String get adminFeeSettingsWizardSame =>
      'The new rate is the same as the current rate. Enter a different amount.';

  @override
  String get adminFeeSettingsWizardDateLabel => 'Effective date';

  @override
  String adminFeeSettingsWizardSummaryNoOld(Object newValue, Object date) {
    return 'New $newValue, effective $date';
  }

  @override
  String adminFeeSettingsWizardDone(Object date) {
    return 'The new rate is saved. It takes effect on $date.';
  }

  @override
  String get adminFeeSettingsWizardAgain => 'Change another rate';

  @override
  String get adminFeeSettingsWizardHistoryError => 'Could not load the rates.';

  @override
  String get adminFeeSettingsWizardRetry => 'Try again';

  @override
  String get adminFeeSettingsWizardAdvancedHint =>
      'Tiered and per-head fees and all the older tools are here.';

  @override
  String get adminFeeSettingsStatsActiveFees => 'Active fee heads';

  @override
  String get adminFinanceManagementFormSubtitle =>
      'The transaction enters the ledger after approval.';

  @override
  String get adminFinanceManagementOverviewTitle => 'This month\'s finances';

  @override
  String get adminFinanceManagementOverviewMonthIncome => 'Income this month';

  @override
  String get adminFinanceManagementOverviewMonthExpense => 'Expense this month';

  @override
  String get adminFinanceManagementOverviewDeficit => 'Deficit';

  @override
  String get adminFinanceManagementOverviewViewPending => 'View';

  @override
  String get adminFinanceManagementOverviewLoadFailed =>
      'Couldn\'t load the finance summary. Please try again.';

  @override
  String get adminFinanceManagementLedgerSecondApprover => 'Second approver';

  @override
  String get adminFinanceManagementLedgerIncomeSource => 'Income source';

  @override
  String get adminFinanceManagementLedgerForeignFunding => 'Foreign funding';

  @override
  String get adminFinanceManagementFormSectionDocs => 'Reference & attachment';

  @override
  String get adminFinanceManagementFormSectionIncome => 'Income classification';

  @override
  String get adminFinanceManagementActionsAwaitingSecondary =>
      'Awaiting second approval';

  @override
  String get adminFinanceManagementActionsSecondaryApprove => 'Second approval';

  @override
  String get adminFinanceManagementModalsApproveReceiptRequired =>
      'This expense has no receipt/voucher attached — upload one before approving.';

  @override
  String get adminFinanceManagementErrorsJustificationRequired =>
      'The \'Other\' income source requires a written justification.';

  @override
  String get adminFinanceManagementErrorsGovRefRequired =>
      'Foreign funding requires a government approval reference.';

  @override
  String get adminFinanceManagementIncomeSourceLabel => 'Income source';

  @override
  String get adminFinanceManagementIncomeSourceUnspecified => 'Unspecified';

  @override
  String get adminFinanceManagementIncomeSourceJustification =>
      'Income-source justification (required)';

  @override
  String get adminFinanceManagementIncomeSourceForeign => 'Foreign funding';

  @override
  String get adminFinanceManagementIncomeSourceGovRef =>
      'Government approval reference';

  @override
  String get adminFinanceManagementTopDuesTitle => 'Highest dues';

  @override
  String get adminFinanceManagementTopDuesNone => 'No one has dues.';

  @override
  String get adminPaymentVerificationsAccount => 'Account';

  @override
  String get adminPaymentVerificationsKindInstallment => 'Installments';

  @override
  String get adminPaymentVerificationsKindCostShare => 'Cost shares';

  @override
  String get adminPaymentVerificationsKindOtherFee => 'Other fees';

  @override
  String get adminPaymentVerificationsCostTitle => 'Cost';

  @override
  String get adminPaymentVerificationsRemaining => 'Remaining';

  @override
  String get adminPaymentVerificationsSearchPlaceholder =>
      'Name / member ID / TrxID';

  @override
  String get adminPaymentVerificationsStatusLabel => 'Status';

  @override
  String get adminPaymentVerificationsMethodAll => 'All methods';

  @override
  String get adminPaymentVerificationsMethodsBkash => 'bKash';

  @override
  String get adminPaymentVerificationsMethodsNagad => 'Nagad';

  @override
  String get adminPaymentVerificationsMethodsRocket => 'Rocket';

  @override
  String get adminPaymentVerificationsMethodsBank => 'Bank';

  @override
  String get adminPaymentVerificationsMethodsCash => 'Cash';

  @override
  String get adminPaymentVerificationsMethodsOther => 'Other';

  @override
  String get adminPaymentVerificationsTrxId => 'TrxID';

  @override
  String get adminPaymentVerificationsSubmittedOn => 'Submitted on';

  @override
  String get adminPaymentVerificationsProof => 'Proof';

  @override
  String get adminPaymentVerificationsNoProof => 'No proof';

  @override
  String get adminPaymentVerificationsCopyTrx => 'Copy TrxID';

  @override
  String get adminPaymentVerificationsCopied => 'TrxID copied';

  @override
  String get adminPaymentVerificationsCopyFailed =>
      'Couldn\'t copy — select and copy it yourself';

  @override
  String get adminPaymentVerificationsEmptyQueue => 'Nothing to verify';

  @override
  String get adminPaymentVerificationsEmptyStatus =>
      'No payments with this status';

  @override
  String get adminPaymentVerificationsNoMatch =>
      'No payments match the search or filters.';

  @override
  String get adminPaymentVerificationsClearFilters => 'Clear filters';

  @override
  String get adminPaymentVerificationsReview => 'Review';

  @override
  String get adminPaymentVerificationsDetails => 'Details';

  @override
  String get adminPaymentVerificationsClearSelection => 'Clear selection';

  @override
  String get adminPaymentVerificationsAcceptAction => 'Accept';

  @override
  String get adminPaymentVerificationsRejectAction => 'Reject';

  @override
  String get adminPaymentVerificationsRejectConfirm => 'Reject with reason';

  @override
  String get adminPaymentVerificationsDrawerTitle => 'Payment verification';

  @override
  String get adminPaymentVerificationsDrawerProof => 'Payment proof';

  @override
  String get adminPaymentVerificationsDrawerProofAlt =>
      'Payment screenshot submitted by the member';

  @override
  String get adminPaymentVerificationsDrawerNoProof =>
      'The member did not upload any proof';

  @override
  String get adminPaymentVerificationsDrawerZoomIn => 'Zoom in';

  @override
  String get adminPaymentVerificationsDrawerZoomOut => 'Zoom out';

  @override
  String get adminPaymentVerificationsDrawerRotate => 'Rotate';

  @override
  String get adminPaymentVerificationsDrawerItems => 'Paying for';

  @override
  String get adminPaymentVerificationsDrawerMemberNote => 'Member\'s note';

  @override
  String get adminPaymentVerificationsDrawerReasonRequired =>
      'A reason is required to reject — the member will see it.';

  @override
  String get adminPaymentVerificationsChecklistTitle =>
      'Check against statement';

  @override
  String get adminPaymentVerificationsChecklistAidNote =>
      'A checklist aid for you only — it is not saved anywhere.';

  @override
  String get adminPaymentVerificationsChecklistAmount => 'Amount matches';

  @override
  String get adminPaymentVerificationsChecklistTrx =>
      'TrxID found in statement';

  @override
  String get adminPaymentVerificationsChecklistDate => 'Date is correct';

  @override
  String get adminFeesManagementTitle => 'Fee Payments';

  @override
  String get adminFeesManagementSubtitle =>
      'All member-recorded fee payments (installment, picnic, extra and more) in one ledger.';

  @override
  String get adminFeesManagementLoadError =>
      'Could not load fee payments. Please try again.';

  @override
  String get adminFeesManagementFeeTypeFilter => 'Fee type';

  @override
  String get adminFeesManagementAllTypes => 'All fee types';

  @override
  String get adminFeesManagementDateRange => 'Date range';

  @override
  String get adminFeesManagementApply => 'Apply';

  @override
  String get adminFeesManagementReset => 'Reset';

  @override
  String get adminFeesManagementTotalCollected => 'Total collected';

  @override
  String get adminFeesManagementCount => 'Payments';

  @override
  String get adminFeesManagementDateColumn => 'Date';

  @override
  String get adminFeesManagementMethodColumn => 'Method';

  @override
  String get adminFeesManagementReceiptColumn => 'Receipt no.';

  @override
  String get adminFeesManagementNoteColumn => 'Note';

  @override
  String get adminFeesManagementEmptyState =>
      'No fee payments found for this filter.';

  @override
  String get adminFeesManagementMemberFilter => 'Member ID';

  @override
  String get adminHelplineTitle => 'Helpline';

  @override
  String get adminHelplineHint =>
      'Members see these numbers on the help button. Leave both empty to hide the button.';

  @override
  String get adminHelplinePhone => 'Phone number';

  @override
  String get adminHelplineWhatsapp => 'WhatsApp number';

  @override
  String get adminHelplineHours => 'Available hours';

  @override
  String get adminHelplineSave => 'Save';

  @override
  String get adminHelplineSaved => 'Saved';

  @override
  String get adminHelplineLoadError => 'Could not load the helpline.';

  @override
  String get idCardButton => 'ID Card';

  @override
  String get idCardTitle => 'Member ID Card';

  @override
  String get idCardSocietyName => 'Uttar Kaundia Society';

  @override
  String get idCardSocietyOrg => 'Uttar Kaundia Abashon Malik Kalyan Society';

  @override
  String get idCardCardTitleEn => 'Member ID Card';

  @override
  String get idCardFooter => 'Member ID Card · 2026';

  @override
  String get idCardVerify => 'Verifiable via QR code';

  @override
  String get idCardFront => 'Front';

  @override
  String get idCardBack => 'Back';

  @override
  String get idCardBackTitle => 'Member ID Card';

  @override
  String get idCardDob => 'Date of Birth';

  @override
  String get idCardMobile => 'Mobile';

  @override
  String get idCardAddress => 'Address';

  @override
  String get idCardSectionPersonal => 'Personal';

  @override
  String get idCardFather => 'Father/Husband';

  @override
  String get idCardNid => 'NID';

  @override
  String get idCardSectionContact => 'Contact';

  @override
  String get idCardEmergency => 'Emergency';

  @override
  String get idCardSectionMembership => 'Membership';

  @override
  String get idCardIssuedOn => 'Issued on';

  @override
  String get idCardReceiptNo => 'Receipt No.';

  @override
  String get idCardTerms =>
      'This card is the property of Uttar Kaundia Abashon Malik Kalyan Society. It must be shown on request and returned upon termination of membership. Report loss to the authority immediately.';

  @override
  String get idCardAuthority => 'Authority';

  @override
  String get idCardDownload => 'Download Card (PNG)';

  @override
  String get idCardPreparing => 'Preparing...';

  @override
  String get idCardDownloadError =>
      'Could not generate the card. Please try again.';

  @override
  String get idCardLoadError => 'Could not load profile data.';

  @override
  String get idCardStatusApproved => 'Member';

  @override
  String get idCardStatusApplicant => 'Applicant';

  @override
  String get idCardStatusPending => 'Pending';

  @override
  String get idCardStatusRejected => 'Rejected';

  @override
  String get idCardFlipHint => 'Tap the card to see the other side';

  @override
  String get idCardQrAlt => 'Verification QR code';

  @override
  String get membershipGovTitle => 'Membership & Applications';

  @override
  String get membershipGovSubtitle =>
      'Your applications, appeals, fee waivers and notices — all in one place.';

  @override
  String get membershipGovMyApplications => 'My applications';

  @override
  String get membershipGovMyAppeals => 'My appeals';

  @override
  String get membershipGovMyWaivers => 'My waiver requests';

  @override
  String get membershipGovSubmittedAt => 'Submitted';

  @override
  String get membershipGovRejectionReason => 'Rejection reason';

  @override
  String get membershipGovAppealThis => 'Appeal this decision';

  @override
  String get membershipGovActionNo => 'Action';

  @override
  String get membershipGovTabsApplications => 'Applications';

  @override
  String get membershipGovTabsAppeals => 'Appeals';

  @override
  String get membershipGovTabsWaivers => 'Waivers';

  @override
  String get membershipGovTabsNotices => 'Notices';

  @override
  String get membershipGovApplyTitle => 'New application';

  @override
  String get membershipGovApplyFullName => 'Full name';

  @override
  String get membershipGovApplyFatherName => 'Father\'s/husband\'s name';

  @override
  String get membershipGovApplyMotherName => 'Mother\'s name';

  @override
  String get membershipGovApplyMobile => 'Mobile';

  @override
  String get membershipGovApplyEmail => 'Email';

  @override
  String get membershipGovApplyOwnershipType => 'Ownership type';

  @override
  String get membershipGovApplyAddress => 'Address (house/road)';

  @override
  String get membershipGovApplyNidDoc => 'NID document (image/PDF)';

  @override
  String get membershipGovApplyOwnershipDoc => 'Ownership document (image/PDF)';

  @override
  String get membershipGovApplyConsent =>
      'I confirm the information is accurate and I agree to abide by the society constitution.';

  @override
  String get membershipGovApplySubmit => 'Submit application';

  @override
  String get membershipGovApplySuccess => 'Application submitted successfully.';

  @override
  String get membershipGovApplyDocumentsNotSent =>
      'Your application was submitted, but the documents were not sent. Do not apply again; just resend the documents.';

  @override
  String get membershipGovApplyResendDocuments => 'Resend documents';

  @override
  String get membershipGovOwnershipOwner => 'Owner';

  @override
  String get membershipGovOwnershipCoOwner => 'Co-owner';

  @override
  String get membershipGovOwnershipInheritance => 'Inheritance';

  @override
  String get membershipGovOwnershipPurchased => 'Purchased';

  @override
  String get membershipGovOwnershipOther => 'Other';

  @override
  String get membershipGovStatusesReceived => 'Received';

  @override
  String get membershipGovStatusesUnderReview => 'Under review';

  @override
  String get membershipGovStatusesApproved => 'Approved';

  @override
  String get membershipGovStatusesRejected => 'Rejected';

  @override
  String get membershipGovStatusesDecided => 'Decided';

  @override
  String get membershipGovAppealStatusesSubmitted => 'Submitted';

  @override
  String get membershipGovAppealStatusesUnderReview => 'Under review';

  @override
  String get membershipGovAppealStatusesUpheld => 'Upheld';

  @override
  String get membershipGovAppealStatusesOverturned => 'Overturned';

  @override
  String get membershipGovWaiverStatusesPending => 'Pending';

  @override
  String get membershipGovWaiverStatusesApproved => 'Approved';

  @override
  String get membershipGovWaiverStatusesRejected => 'Rejected';

  @override
  String get membershipGovActionStatusesDraft => 'Draft';

  @override
  String get membershipGovActionStatusesNoticed => 'Noticed';

  @override
  String get membershipGovActionStatusesAwaitingResponse => 'Awaiting response';

  @override
  String get membershipGovActionStatusesDecided => 'Decided';

  @override
  String get membershipGovActionStatusesCancelled => 'Cancelled';

  @override
  String get membershipGovEventsSubmitted => 'Submitted';

  @override
  String get membershipGovEventsMembershipApplicationStartReview =>
      'Review started';

  @override
  String get membershipGovEventsReviewedApproved => 'Approved';

  @override
  String get membershipGovEventsReviewedRejected => 'Rejected';

  @override
  String get membershipGovAppealsFile => 'File an appeal';

  @override
  String get membershipGovAppealsTarget => 'Decision to appeal';

  @override
  String get membershipGovAppealsSelectTarget => 'Select a decision';

  @override
  String get membershipGovAppealsGrounds => 'Grounds';

  @override
  String get membershipGovAppealsWindowNote =>
      'An appeal must be filed within 30 days of the decision.';

  @override
  String get membershipGovAppealsWindow => 'Window expires';

  @override
  String get membershipGovAppealsDecision => 'Decision';

  @override
  String get membershipGovAppealsReviewer => 'Reviewer';

  @override
  String get membershipGovAppealsSubmit => 'Submit appeal';

  @override
  String get membershipGovAppealsWindowClosed =>
      'The appeal window has closed.';

  @override
  String get membershipGovWaiversApply => 'Apply for waiver or installment';

  @override
  String get membershipGovWaiversType => 'Type';

  @override
  String get membershipGovWaiversTypewaiver => 'Waiver';

  @override
  String get membershipGovWaiversTypeinstallment => 'Installment';

  @override
  String get membershipGovWaiversReason => 'Reason (required)';

  @override
  String get membershipGovWaiversMonths => 'Months';

  @override
  String get membershipGovWaiversNote => 'Committee note';

  @override
  String get membershipGovWaiversSubmit => 'Submit';

  @override
  String get membershipGovWaiversReasonRequired => 'A reason is required.';

  @override
  String get membershipGovNoticesTitle => 'Suspension/termination notices';

  @override
  String get membershipGovNoticesTypesuspend => 'Suspension';

  @override
  String get membershipGovNoticesTypeterminate => 'Termination';

  @override
  String get membershipGovNoticesReason => 'Reason';

  @override
  String get membershipGovNoticesDeadline => 'Response deadline';

  @override
  String get membershipGovNoticesRespond => 'Your response';

  @override
  String get membershipGovNoticesSendResponse => 'Send response';

  @override
  String get membershipGovNoticesResponseClosed =>
      'The response period has ended or this notice no longer accepts a response.';

  @override
  String get membershipGovEmptyApplications =>
      'No applications yet. Apply using the form above.';

  @override
  String get membershipGovEmptyAppeals => 'No appeals yet.';

  @override
  String get membershipGovEmptyWaivers => 'No waiver requests yet.';

  @override
  String get membershipGovEmptyNotices => 'No notices against you.';

  @override
  String get complaintsModuleSlaAck => 'Ack deadline';

  @override
  String get complaintsModuleSlaUpdate => 'Update deadline';

  @override
  String get complaintsModuleResolution => 'Resolution';

  @override
  String get complaintsModuleDownloadFormCopy => 'Download form copy (PDF)';

  @override
  String get complaintsModuleNewCategory => 'Category';

  @override
  String get membershipReviewTitle => 'Membership Applications Review';

  @override
  String get membershipReviewNo => 'Application no.';

  @override
  String get membershipReviewDetails => 'Details';

  @override
  String get membershipReviewFather => 'Father';

  @override
  String get membershipReviewMother => 'Mother';

  @override
  String get membershipReviewEmail => 'Email';

  @override
  String get membershipReviewOwnership => 'Ownership';

  @override
  String get membershipReviewStartReview => 'Start review';

  @override
  String get membershipReviewApprove => 'Approve';

  @override
  String get membershipReviewReject => 'Reject';

  @override
  String get membershipReviewConfirmReject => 'Confirm rejection';

  @override
  String get membershipReviewRejectReason => 'Rejection reason (required)';

  @override
  String get membershipReviewPdf => 'Letter (PDF)';

  @override
  String get membershipReviewEmpty => 'No applications in this list.';

  @override
  String get membershipReviewFiltersReceived => 'New';

  @override
  String get membershipReviewFiltersUnderReview => 'Under review';

  @override
  String get membershipReviewFiltersApproved => 'Approved';

  @override
  String get membershipReviewFiltersRejected => 'Rejected';

  @override
  String get membershipReviewFiltersAll => 'All';

  @override
  String get membershipGovernanceTitle => 'Membership Governance';

  @override
  String get membershipGovernanceSubtitle =>
      'Waivers, suspension, appeals, data corrections and arrears — every member-governance duty in one place.';

  @override
  String get membershipGovernanceMemberId => 'Member ID';

  @override
  String get membershipGovernanceApprove => 'Approve';

  @override
  String get membershipGovernanceReject => 'Reject';

  @override
  String get membershipGovernanceTabsWaivers => 'Waivers';

  @override
  String get membershipGovernanceTabsActions => 'Suspension/Termination';

  @override
  String get membershipGovernanceTabsAppeals => 'Appeals';

  @override
  String get membershipGovernanceTabsCorrections => 'Data corrections';

  @override
  String get membershipGovernanceTabsArrears => 'Arrears';

  @override
  String get membershipGovernanceWaiversTitle =>
      'Waiver / installment requests';

  @override
  String get membershipGovernanceWaiversSub =>
      'Review members\' waiver and installment requests and decide.';

  @override
  String get membershipGovernanceWaiversMonthsShort => 'months';

  @override
  String get membershipGovernanceActionsTitle =>
      'Suspension / termination workflow';

  @override
  String get membershipGovernanceActionsIssueNotice => 'Issue written notice';

  @override
  String get membershipGovernanceActionsNoticeSub =>
      'The first step of suspension/termination — send the member a written notice.';

  @override
  String get membershipGovernanceActionsNoticeSuccess =>
      'Notice sent successfully.';

  @override
  String get membershipGovernanceActionsListSub =>
      'Cases moving from written notice to final decision.';

  @override
  String get membershipGovernanceActionsSuspendConfirm =>
      'Confirm suspension for this member? Once the decision takes effect, the member can file an appeal.';

  @override
  String get membershipGovernanceActionsReason => 'Reason';

  @override
  String get membershipGovernanceActionsSendNotice => 'Send notice';

  @override
  String get membershipGovernanceActionsConfirmSuspend => 'Confirm suspension';

  @override
  String get membershipGovernanceActionsDrop => 'Drop';

  @override
  String get membershipGovernanceActionsMarkNoticed => 'Mark noticed';

  @override
  String get membershipGovernanceActionsCancel => 'Cancel';

  @override
  String get membershipGovernanceAppealsTitle => 'Appeals';

  @override
  String get membershipGovernanceAppealsSub =>
      'Assign a reviewer to each appeal and track decision status.';

  @override
  String get membershipGovernanceAppealsFiledAt => 'Filed on';

  @override
  String get membershipGovernanceAppealsReviewerRule =>
      'Rule: the original decision-maker cannot review the appeal (also enforced server-side).';

  @override
  String get membershipGovernanceAppealsReviewerId => 'Reviewer ID';

  @override
  String get membershipGovernanceAppealsAssign => 'Assign';

  @override
  String get membershipGovernanceCorrectionsTitle => 'Data correction requests';

  @override
  String get membershipGovernanceCorrectionsSub =>
      'Verify members\' data-correction requests, then apply or reject.';

  @override
  String get membershipGovernanceCorrectionsField => 'Field';

  @override
  String get membershipGovernanceCorrectionsApply => 'Apply';

  @override
  String get membershipGovernanceArrearsTitle => 'Subscription arrears';

  @override
  String get membershipGovernanceArrearsSub =>
      'Members\' current subscription payment status and totals.';

  @override
  String get membershipGovernanceArrearsMonths => 'Months';

  @override
  String get membershipGovernanceArrearsExpected => 'Expected';

  @override
  String get membershipGovernanceArrearsPaid => 'Paid';

  @override
  String get membershipGovernanceArrearsDue => 'Due';

  @override
  String get membershipGovernanceArrearsTotalExpected => 'Total expected';

  @override
  String get membershipGovernanceArrearsTotalPaid => 'Total paid';

  @override
  String get membershipGovernanceArrearsTotalDue => 'Total due';

  @override
  String get membershipGovernanceEmptyWaivers => 'No requests.';

  @override
  String get membershipGovernanceEmptyActions => 'No actions.';

  @override
  String get membershipGovernanceEmptyAppeals => 'No appeals.';

  @override
  String get membershipGovernanceEmptyCorrections => 'No requests.';

  @override
  String get membershipGovernanceEmptyArrears => 'No data.';

  @override
  String get complaintsAdminTitle => 'Complaints Admin';

  @override
  String get complaintsAdminSubtitle =>
      'Receive, assign and resolve member complaints — with SLA deadlines.';

  @override
  String complaintsAdminOverdueNotice(Object count) {
    return '$count complaint(s) past the SLA deadline — action needed.';
  }

  @override
  String get complaintsAdminAssignee => 'Assignee';

  @override
  String get complaintsAdminAssigneeId => 'Assignee ID (not the accused)';

  @override
  String get complaintsAdminAssign => 'Assign';

  @override
  String get complaintsAdminAcknowledge => 'Acknowledge';

  @override
  String get complaintsAdminWork => 'Work';

  @override
  String get complaintsAdminUpdateNote => 'Update note';

  @override
  String get complaintsAdminSendUpdate => 'Send update';

  @override
  String get complaintsAdminResolve => 'Resolve';

  @override
  String get complaintsAdminClose => 'Close';

  @override
  String get complaintsAdminDownloadEvidence => 'Download evidence';

  @override
  String get complaintsAdminEmpty => 'No complaints in this list.';

  @override
  String get complaintsAdminDetailsTitle => 'Complaint details & actions';

  @override
  String get complaintsAdminMetaSubmitted => 'Submitted';

  @override
  String get complaintsAdminMetaAcknowledged => 'Acknowledged';

  @override
  String get complaintsAdminFiltersSubmitted => 'New';

  @override
  String get complaintsAdminFiltersAcknowledged => 'Acknowledged';

  @override
  String get complaintsAdminFiltersInvestigating => 'Investigating';

  @override
  String get complaintsAdminFiltersResolved => 'Resolved';

  @override
  String get complaintsAdminFiltersClosed => 'Closed';

  @override
  String get complaintsAdminFiltersAll => 'All';

  @override
  String get myDataTitle => 'View my data / request correction';

  @override
  String get myDataDocuments => 'My uploaded documents';

  @override
  String get myDataNoDocuments => 'No documents uploaded.';

  @override
  String get myDataDocKindsPhoto => 'Member photo';

  @override
  String get myDataDocKindsReceipt => 'Payment receipt';

  @override
  String get myDataDocKindsNid => 'National ID';

  @override
  String get myDataDocKindsOwnership => 'Ownership paper';

  @override
  String get myDataDownloadError => 'Download failed.';

  @override
  String get myDataRequestCorrection => 'Request a correction';

  @override
  String get myDataField => 'Field (e.g. mobile)';

  @override
  String get myDataRequestedValue => 'Correct value';

  @override
  String get myDataReason => 'Reason';

  @override
  String get myDataSubmit => 'Send request';

  @override
  String get myDataSubmitSuccess =>
      'Your correction request has been submitted — the committee will review it soon.';

  @override
  String get myDataMyRequests => 'My requests';

  @override
  String get myDataNoRequests => 'No correction requests.';

  @override
  String get myDataStatusesPending => 'Pending';

  @override
  String get myDataStatusesApplied => 'Applied';

  @override
  String get myDataStatusesRejected => 'Rejected';

  @override
  String get electionsAdminTitle => 'Election management';

  @override
  String get electionsAdminSubtitle =>
      'Schedules, nominations, voting and results.';

  @override
  String get electionsAdminCreateSub =>
      'Set the election title and schedule the nomination and voting windows.';

  @override
  String get electionsAdminCreated => 'Election created successfully.';

  @override
  String get electionsAdminProcessLabel => 'Election stages';

  @override
  String get electionsAdminLeading => 'Leading';

  @override
  String electionsAdminListSub(Object count) {
    return '$count election(s) in total';
  }

  @override
  String get electionsAdminCreateTitle => 'New election';

  @override
  String get electionsAdminElectionTitle => 'Election title';

  @override
  String get electionsAdminWindowOrderHint =>
      'Keep the order: nomination end <= voting start <= voting end.';

  @override
  String get electionsAdminCreate => 'Create election';

  @override
  String get electionsAdminListTitle => 'All elections';

  @override
  String get electionsAdminEmpty => 'No elections have been created yet.';

  @override
  String get electionsAdminManage => 'Manage';

  @override
  String electionsAdminEligibleVoters(Object count) {
    return 'Eligible members in the frozen voter list: $count';
  }

  @override
  String get electionsAdminOpenNominations => 'Open nominations';

  @override
  String get electionsAdminCloseNominations => 'Close nominations';

  @override
  String get electionsAdminCloseNominationsHint =>
      'Closing nominations freezes the voter list - it can no longer change.';

  @override
  String get electionsAdminOpenVoting => 'Open voting';

  @override
  String get electionsAdminOpenVotingHint =>
      'At least one approved candidate is required.';

  @override
  String get electionsAdminTabulate => 'Tabulate votes';

  @override
  String get electionsAdminConfirmResults => 'Confirm results';

  @override
  String electionsAdminConfirmedAt(Object date) {
    return 'Confirmed at: $date';
  }

  @override
  String get electionsAdminCancelledNote => 'This election was cancelled.';

  @override
  String get electionsAdminResultSheet => 'Result sheet (PDF)';

  @override
  String get electionsAdminCancel => 'Cancel';

  @override
  String get electionsAdminNominationsTitle => 'Nominations';

  @override
  String get electionsAdminApprove => 'Approve';

  @override
  String get electionsAdminReject => 'Reject';

  @override
  String get electionsAdminCountsTitle => 'Per-post vote counts';

  @override
  String get electionsAdminComplaintsTitle => 'Election complaints';

  @override
  String get electionsAdminEmptyComplaints => 'No election complaints.';

  @override
  String get electionsAdminComplaintSubject => 'Subject';

  @override
  String get electionsAdminAgainst => 'Against';

  @override
  String get electionsAdminResolution => 'Resolution';

  @override
  String get electionsAdminResolve => 'Resolve';

  @override
  String get electionsAdminPost => 'Post';

  @override
  String get electionsAdminFreezeWarning =>
      'Closing nominations freezes the voter list from currently eligible members, permanently. Continue?';

  @override
  String get electionsAdminConfirmWarning =>
      'Confirming writes the winners into the committee registry and publishes a public notice. Continue?';

  @override
  String get electionsAdminCancelWarning =>
      'A cancelled election cannot be resumed. Continue?';

  @override
  String get electionsAdminPdfError => 'Failed to download the result sheet.';

  @override
  String get electionsMemberComplaintTitle => 'Election complaint';

  @override
  String get electionsMemberAgainstOptional => 'Against (optional)';

  @override
  String get electionsMemberComplaintDetails => 'Details';

  @override
  String get electionsMemberFileComplaint => 'File complaint';

  @override
  String get electionsMemberComplaintFiled => 'The complaint has been filed.';

  @override
  String get electionsWindowsNominationStart => 'Nominations open';

  @override
  String get electionsWindowsNominationEnd => 'Nominations close';

  @override
  String get electionsWindowsVotingStart => 'Voting opens';

  @override
  String get electionsWindowsVotingEnd => 'Voting closes';

  @override
  String get electionsStatusesDraft => 'Draft';

  @override
  String get electionsStatusesCancelled => 'Cancelled';

  @override
  String get electionsPostsPresident => 'President';

  @override
  String get electionsPostsVicePresident => 'Vice President';

  @override
  String get electionsPostsGeneralSecretary => 'General Secretary';

  @override
  String get electionsPostsJointSecretary => 'Joint Secretary';

  @override
  String get electionsPostsOrganizingSecretary => 'Organizing Secretary';

  @override
  String get electionsPostsTreasurer => 'Treasurer';

  @override
  String get electionsPostsSportsCultureSecretary =>
      'Sports & Cultural Secretary';

  @override
  String get electionsPostsReligionWelfareSecretary =>
      'Religious & Social Welfare Secretary';

  @override
  String get electionsPostsPublicitySecretary => 'Publicity Secretary';

  @override
  String get electionsPostsExecutiveMember => 'Executive Member';

  @override
  String get electionsPostsStandingCouncilMember => 'Standing Council Member';

  @override
  String get amendmentsAdminTitle => 'Constitution Amendment Tracker';

  @override
  String get amendmentsAdminSubtitle =>
      'Proposal → properly-noticed meeting → vote → new version.';

  @override
  String get amendmentsProposedText => 'Proposed text';

  @override
  String get amendmentsDissolutionNotice =>
      'The dissolution process will be completed manually with legal advice; this system never dissolves the society automatically.';

  @override
  String get amendmentsNoProposals => 'No proposals yet.';

  @override
  String get amendmentsStatusesAll => 'All statuses';

  @override
  String get amendmentsMajoritySimple => 'Simple majority';

  @override
  String get amendmentsMajorityFourFifths => 'Four-fifths';

  @override
  String get amendmentsDecisionNote => 'Decision note';

  @override
  String get amendmentsVersionsTitle => 'Constitution versions';

  @override
  String get amendmentsVersionsAdminHint =>
      'The version register only grows — it cannot be edited. New versions come only from adopted amendments.';

  @override
  String get amendmentsLoadError => 'Could not load data.';

  @override
  String get amendmentsAdminCreate => 'Create proposal';

  @override
  String amendmentsProposedBy(Object name) {
    return 'Proposed by $name';
  }

  @override
  String amendmentsMeetingRef(Object meeting) {
    return 'Meeting: $meeting';
  }

  @override
  String get amendmentsPickMeeting => 'Pick a meeting';

  @override
  String get amendmentsMeetingNotNoticed => 'notice not published';

  @override
  String get amendmentsSchedule => 'Schedule in meeting';

  @override
  String get amendmentsRecordVotes => 'Record votes';

  @override
  String get amendmentsVotesFor => 'For';

  @override
  String get amendmentsVotesAgainst => 'Against';

  @override
  String get amendmentsVotesAbstain => 'Abstain';

  @override
  String amendmentsVotesLine(Object votesFor, Object against, Object abstain) {
    return 'Votes — for $votesFor, against $against, abstain $abstain';
  }

  @override
  String get amendmentsDecide => 'Apply votes';

  @override
  String get amendmentsSimpleHint =>
      'Simple majority: for > against AND for at least half + 1.';

  @override
  String get amendmentsFourFifthsHint =>
      'Dissolution proposals need four-fifths: for at least 80% of (for + against).';

  @override
  String get amendmentsReject => 'Reject';

  @override
  String get amendmentsRejectReason => 'Rejection reason';

  @override
  String get amendmentsCertificate => 'Certificate (PDF)';

  @override
  String get amendmentsSeedHint =>
      'Add the first (v1) text of the constitution here. Later versions come only from adopted amendments.';

  @override
  String get amendmentsSeedText => 'Original constitution text';

  @override
  String get amendmentsSeed => 'Create version 1';

  @override
  String get amendmentsSubmitSuccess => 'Proposal submitted successfully.';

  @override
  String get adminConsoleBulkConfirmYes => 'Yes, approve';

  @override
  String get adminConsoleBulkConfirmNo => 'No, go back';

  @override
  String get adminConsoleBulkSelectAll => 'Select all';

  @override
  String get commonPreviousPage => 'Previous page';

  @override
  String get commonNextPage => 'Next page';

  @override
  String get commonLoadFailed => 'Could not load data. Please try again.';

  @override
  String get commonSaveFailed => 'Could not save. Please try again.';

  @override
  String get profileSecurityTitle => 'Security';

  @override
  String get profileAccountTitle => 'My membership';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeMemberIdLabel => 'Member ID';

  @override
  String get homeAllPayments => 'See all payments';

  @override
  String get homeDetails => 'Details';

  @override
  String get homeTilesTitle => 'Quick services';

  @override
  String get homeTilesComplaints => 'Complaints / Help';

  @override
  String get homeTilesResolutions => 'Meeting decisions';

  @override
  String get memberFundTransparencyFiltersTitle => 'Filter transactions';

  @override
  String get memberFundTransparencyFiltersShowAdvanced => 'More filters';

  @override
  String get memberFundTransparencyFiltersHideAdvanced => 'Fewer filters';

  @override
  String get memberFundTransparencyReadOnlyNote =>
      'View only — nothing can be changed here';

  @override
  String get memberFundTransparencyVsPrevious => 'vs previous period';

  @override
  String get welfareFundDecisionLetter => 'Decision letter (PDF)';

  @override
  String get welfareFundLetterError =>
      'Could not download the decision letter.';

  @override
  String auditReportsFyLabel(Object fy) {
    return 'FY $fy';
  }

  @override
  String get auditReportsPublished => 'Published';

  @override
  String get auditReportsNoSummary => 'No summary written yet.';

  @override
  String get auditReportsDownload => 'Download file';

  @override
  String get auditReportsMemberTitle => 'Annual audit summaries';

  @override
  String get auditReportsMemberHint =>
      'Summaries of published audit reports appear here.';

  @override
  String get auditReportsMemberEmpty =>
      'No audit summary has been published yet.';

  @override
  String get auditReportsMemberEmptyHint =>
      'Summaries and files will appear here once the committee publishes an annual audit.';

  @override
  String auditReportsMemberCount(Object count) {
    return '$count report(s)';
  }

  @override
  String get auditReportsNoFile => 'No file attached';

  @override
  String get auditReportsLoadError => 'Could not load audit reports.';

  @override
  String get auditReportsDownloadError => 'Could not download the file.';

  @override
  String welfareActivitiesParticipants(Object count) {
    return 'Participants: $count';
  }

  @override
  String get welfareActivitiesTypesTraining => 'Training';

  @override
  String get welfareActivitiesTypesWelfare => 'Welfare';

  @override
  String get welfareActivitiesTypesOther => 'Other';

  @override
  String get welfareActivitiesMemberTitle => 'Recent welfare activities';

  @override
  String get welfareActivitiesMemberHint =>
      'Recent activities organised by the committee.';

  @override
  String get memberNeighboursSearchPlaceholder =>
      'Search by name or dag number';

  @override
  String get memberNeighboursNoSearchResults => 'No owners match your search.';

  @override
  String get registrationPropertyTypeOptionsLand => 'Land';

  @override
  String get registrationPropertyTypeOptionsHouse => 'House';

  @override
  String get registrationPropertyTypeOptionsFlat => 'Flat';

  @override
  String get registrationPropertyTypeOptionsPlot => 'Plot';

  @override
  String get registrationPropertyTypeOptionsOther => 'Other';

  @override
  String get registrationPropertyOwnershipOptionsSingle => 'Single';

  @override
  String get registrationPropertyOwnershipOptionsJoint => 'Joint';

  @override
  String get hubMyLandPropertiesTitle => 'My properties';

  @override
  String get hubMyLandEmpty => 'No properties added yet';

  @override
  String get hubMyLandEmptyHint =>
      'Send a new property request to add your land details.';

  @override
  String get hubMyLandKhatian => 'Khatian no.';

  @override
  String get hubMyLandCoOwners => 'Co-owners';

  @override
  String hubMyLandCoOwnersCount(Object count) {
    return '$count';
  }

  @override
  String get hubMyLandStatusPending => 'Under verification';

  @override
  String get hubMyLandStatusNeedsDag => 'Dag number needed';

  @override
  String get hubMyLandRequestEdit => 'Request edit';

  @override
  String get hubMyLandDocsTitle => 'Documents';

  @override
  String get hubMyLandDocUploaded => 'Uploaded';

  @override
  String get hubMyLandDocMissing => 'Missing';

  @override
  String get hubMyLandUpload => 'Upload';

  @override
  String hubMyLandDocProperty(Object n) {
    return 'Property $n';
  }

  @override
  String hubMyLandPropertyLabel(Object n) {
    return 'Property $n';
  }

  @override
  String get hubComplaintsHelp => 'Complaints / help';

  @override
  String get hubMore => 'More';

  @override
  String get hubElectionActive => 'Election in progress';

  @override
  String hubElectionNominationsClose(Object date) {
    return 'Nominations close: $date';
  }

  @override
  String hubElectionVotingClose(Object date) {
    return 'Voting closes: $date';
  }

  @override
  String get hubElectionViewDetails => 'View details';

  @override
  String get hubTileDescNotices => 'Latest society announcements';

  @override
  String get hubTileDescEvents => 'Upcoming meetings and events';

  @override
  String get hubTileDescResolutionBook => 'Meeting decisions and attendance';

  @override
  String get hubTileDescAccounts => 'Published income and expense reports';

  @override
  String get hubTileDescRoadmap => 'The society\'s development plan';

  @override
  String get hubTileDescCommitteeRegistry => 'List of committee members';

  @override
  String get hubTileDescElections => 'Nominate and vote';

  @override
  String get hubTileDescWelfareFund => 'Apply for support';

  @override
  String get hubTileDescComplaints => 'Report a problem and track it';

  @override
  String get hubTileDescLandProtection => 'Report land encroachment or damage';

  @override
  String get hubTileDescServiceStandard => 'How long each service takes';

  @override
  String get hubTileDescEmergencyHelp => 'Emergency contact numbers';

  @override
  String get hubTileDescPetitions => 'Joint requests from members';

  @override
  String get hubTileDescAmendments => 'Proposals to amend the constitution';

  @override
  String get hubTileDescNeighbours => 'Owners of the neighbouring dags';

  @override
  String get hubTileDescPlotMap => 'See your plot boundary on the map';

  @override
  String get plotMapValidationAreaExceeds =>
      'The drawn area is larger than your declared land quantity. It cannot exceed it - adjust the outline to fit within your plot.';

  @override
  String get memberOtherFeesTitle => 'Other Fees';

  @override
  String get memberOtherFeesSubtitle =>
      'Pay any non-installment fee - admission, picnic, development, donation and more - in one place.';

  @override
  String get memberOtherFeesTypeLabel => 'Fee Type';

  @override
  String get memberOtherFeesPaidSuffix => 'Paid';

  @override
  String memberOtherFeesAlreadyPaid(Object type) {
    return '$type was already paid - no further payment is needed.';
  }

  @override
  String get memberOtherFeesAmountLabel => 'Amount';

  @override
  String get memberOtherFeesAmountInvalid =>
      'Enter a valid amount greater than zero.';

  @override
  String get memberOtherFeesNoTypes => 'No fee is payable right now.';

  @override
  String get memberOtherFeesFixedAmountHint =>
      'The amount is fixed by the committee\'s rate - read-only.';

  @override
  String get memberOtherFeesVariableAmountHint =>
      'Enter the amount you are paying (must be greater than zero).';

  @override
  String get memberOtherFeesNoteLabel => 'Note / Purpose (optional)';

  @override
  String memberOtherFeesSaveSuccess(Object total) {
    return 'Payment of ৳ $total recorded. Thank you!';
  }

  @override
  String get memberOtherFeesHistoryTitle => 'Payment History';

  @override
  String get memberOtherFeesFilterAll => 'All fee types';

  @override
  String get memberOtherFeesFilterApply => 'Apply';

  @override
  String get memberOtherFeesFilterReset => 'Reset';

  @override
  String get memberOtherFeesSummaryTotal => 'Total paid';

  @override
  String memberOtherFeesDetailsHeads(Object n) {
    return '+$n additional heads';
  }

  @override
  String get memberOtherFeesDetailsAdmission => 'Recorded at registration';

  @override
  String get memberOtherFeesEmptyState => 'No other-fee payments yet.';

  @override
  String get memberOtherFeesEmptyStateFiltered =>
      'No payments match the selected filters.';

  @override
  String get memberOtherFeesPrevPage => 'Previous';

  @override
  String get memberOtherFeesNextPage => 'Next';

  @override
  String get memberOtherFeesMethodsCash => 'Cash';

  @override
  String get memberOtherFeesMethodsBKash => 'bKash';

  @override
  String get memberOtherFeesMethodsNagad => 'Nagad';

  @override
  String get memberOtherFeesMethodsBankTransfer => 'Bank Transfer';

  @override
  String get memberOtherFeesMethodsOther => 'Other';

  @override
  String get membershipGovEventsDocumentsUploaded => 'Documents uploaded';

  @override
  String get membershipReviewDocumentProvided => 'Provided';

  @override
  String get membershipReviewApproveConfirmTitle => 'Approve this application?';

  @override
  String membershipReviewApproveConfirmMessage(Object name, Object no) {
    return '$name (application no. $no) will be approved as a general member.';
  }

  @override
  String membershipGovernanceDecideTitle(Object action) {
    return '$action?';
  }

  @override
  String membershipGovernanceDecideMessage(Object member) {
    return 'This decision on the request from $member cannot be changed later.';
  }

  @override
  String get membershipGovernanceActionsNoticeNoEmail =>
      'The notice is recorded, but the email could not be sent. Tell the member another way.';

  @override
  String get membershipGovernanceActionsTerminateConfirm =>
      'Confirm termination for this member? The decision is recorded and emailed to the member, who can file an appeal.';

  @override
  String membershipGovernanceActionsNoticeConfirm(Object member) {
    return 'A written notice will be emailed to $member and the response period will start.';
  }

  @override
  String get membershipGovernanceActionsConfirmTerminate =>
      'Confirm termination';

  @override
  String membershipGovernanceActionsDropConfirm(Object member) {
    return 'The case against $member will be closed and the member will be told by email.';
  }

  @override
  String membershipGovernanceActionsCancelConfirm(Object member) {
    return 'The draft action against $member will be cancelled. This cannot be undone.';
  }

  @override
  String membershipGovernanceCorrectionsApplyConfirm(Object member) {
    return 'The request from $member will be marked as applied. The member\'s record is not changed automatically.';
  }

  @override
  String get adminFinanceManagementErrorsSecondApproverSame =>
      'The first approver cannot give the second approval as well — another committee member must approve.';

  @override
  String get paymentAccountsFormQrNotKept =>
      'The account was saved, but the server did not attach the QR image.';

  @override
  String get paymentAccountsErrorsAccountNumberLength =>
      'Account number must be 6 to 24 digits.';

  @override
  String get memberFeesTypesInstallmentLabel => 'Installment fee';

  @override
  String get memberFeesTypesPicnicLabel => 'Picnic fee';

  @override
  String get memberFeesTypesMaintenanceLabel => 'Maintenance fee';

  @override
  String get memberFeesTypesDevelopmentLabel => 'Development fee';

  @override
  String get memberFeesTypesDonationLabel => 'Donation';

  @override
  String get memberFeesTypesExtraLabel => 'Extra fee';

  @override
  String get plotBoundariesSubtitle => 'Review member-drawn plot boundaries';

  @override
  String get plotBoundariesDisputesSubtitle =>
      'Disputes over overlapping boundaries';

  @override
  String get plotBoundariesTabQueue => 'Review queue';

  @override
  String get plotBoundariesTabDisputes => 'Disputes';

  @override
  String get plotBoundariesSearch => 'Search by dag or member name';

  @override
  String plotBoundariesCount(String count) {
    return '$count found';
  }

  @override
  String get plotBoundariesEmpty => 'No boundaries found for this filter.';

  @override
  String get plotBoundariesLoadFailed => 'Could not load boundaries.';

  @override
  String plotBoundariesVersionNo(String version) {
    return 'version $version';
  }

  @override
  String plotBoundariesSqm(String area) {
    return '$area m²';
  }

  @override
  String get plotBoundariesBackToList => 'Back to list';

  @override
  String get plotBoundariesPreviewTitle => 'Boundary';

  @override
  String get plotBoundariesNoGeometry =>
      'No shape has been drawn for this boundary yet.';

  @override
  String get plotBoundariesPendingNotice =>
      'A member submission is awaiting review; the approved shape stays live for others until you decide.';

  @override
  String get plotBoundariesRejectionNote => 'Rejection note';

  @override
  String get plotBoundariesDeletedReason => 'Reason for deletion';

  @override
  String get plotBoundariesMember => 'Member';

  @override
  String get plotBoundariesKhatian => 'Khatian';

  @override
  String get plotBoundariesDag => 'Dag';

  @override
  String get plotBoundariesProperty => 'Property';

  @override
  String get plotBoundariesRsMatch => 'RS dag match';

  @override
  String plotBoundariesRsMatchValue(String dag, String percent) {
    return 'RS dag No. $dag · $percent% overlap';
  }

  @override
  String get plotBoundariesRsNoMatch => 'No RS dag overlaps this shape';

  @override
  String get plotBoundariesApprove => 'Approve';

  @override
  String get plotBoundariesReject => 'Reject';

  @override
  String get plotBoundariesAdd => 'Add boundary';

  @override
  String get plotBoundariesEdit => 'Edit shape';

  @override
  String get plotBoundariesDelete => 'Delete boundary';

  @override
  String get plotBoundariesVersions => 'Version history';

  @override
  String get plotBoundariesVersionsEmpty => 'No versions recorded yet.';

  @override
  String get plotBoundariesEvidence => 'Evidence export';

  @override
  String get plotBoundariesChangeCreate => 'Drawn';

  @override
  String get plotBoundariesChangeEdit => 'Edited';

  @override
  String get plotBoundariesChangeDelete => 'Deleted';

  @override
  String plotBoundariesByAdmin(String id) {
    return 'Committee #$id';
  }

  @override
  String plotBoundariesByMember(String id) {
    return 'Member #$id';
  }

  @override
  String get plotBoundariesNoteOptional => 'Note (optional)';

  @override
  String get plotBoundariesNoteRequired => 'Note (required)';

  @override
  String get plotBoundariesNoteNeeded => 'A note is required to reject.';

  @override
  String get plotBoundariesNoteShort =>
      'Write a note of at least 5 characters.';

  @override
  String get plotBoundariesReasonRequired => 'Reason (required)';

  @override
  String get plotBoundariesReasonShort =>
      'Write a reason of at least 3 characters.';

  @override
  String get plotBoundariesDeleteWarning =>
      'The member loses this boundary immediately, but the version history is kept as evidence.';

  @override
  String get plotBoundariesApproved => 'Boundary approved.';

  @override
  String get plotBoundariesRejected => 'Boundary rejected.';

  @override
  String get plotBoundariesDeleted => 'Boundary deleted.';

  @override
  String get plotBoundariesSaved => 'Boundary saved.';

  @override
  String get plotBoundariesDisputeClosed => 'The dispute decision was saved.';

  @override
  String get plotBoundariesActionFailed =>
      'Could not complete the action. Please try again.';

  @override
  String get plotBoundariesForbidden =>
      'You do not have permission for this action.';

  @override
  String get plotBoundariesNotFound =>
      'This boundary, member or property was not found.';

  @override
  String get plotBoundariesAlreadyDecided =>
      'Someone else has already decided this. The list has been refreshed.';

  @override
  String get plotBoundariesWrongProperty =>
      'That property does not belong to this member.';

  @override
  String get plotBoundariesOverlapConfirm =>
      'This shape overlaps approved boundaries. Confirm below to save it and open disputes.';

  @override
  String get plotBoundariesOverlapAccept => 'Save anyway and open disputes';

  @override
  String get plotBoundariesOverlapArea => 'Overlap';

  @override
  String get plotBoundariesMemberId => 'Member ID (number)';

  @override
  String get plotBoundariesPropertyId => 'Property ID (number)';

  @override
  String get plotBoundariesDrawHint =>
      'Tap the map to place points, drag to move them, press and hold to remove.';

  @override
  String get plotBoundariesDrawAgain => 'Draw again';

  @override
  String get plotBoundariesDisputesEmpty =>
      'No disputes found for this filter.';

  @override
  String get plotBoundariesDisputeOpen => 'Open';

  @override
  String get plotBoundariesDisputeResolved => 'Resolved';

  @override
  String get plotBoundariesDisputeDismissed => 'Dismissed';

  @override
  String get plotBoundariesResolve => 'Resolve';

  @override
  String get plotBoundariesDismiss => 'Dismiss';

  @override
  String get plotBoundariesResolutionNote => 'Decision';

  @override
  String get complaintsAdminAssigneeNotFound =>
      'No admin has this ID. Check the ID and try again.';

  @override
  String get complaintsAdminAssigneeAccused =>
      'The person the complaint is about cannot be given this duty.';

  @override
  String get complaintsAdminResolveWarning =>
      'The complainant will see this text. After this, no more updates can be sent.';

  @override
  String get complaintsAdminCloseWarning =>
      'A closed complaint cannot be opened again. Close it?';

  @override
  String get electionsAdminDecisionWarning =>
      'This decision cannot be changed later.';

  @override
  String get electionsAdminStepWarning =>
      'Once this stage starts, you cannot go back to the one before. Continue?';

  @override
  String get electionsAdminTabulateWarning =>
      'Counting ends the voting at once: nobody can vote after this. Continue?';

  @override
  String get amendmentsMeetingsUnavailable =>
      'The list of meetings could not be loaded, or there are no meetings. Pull down to refresh.';

  @override
  String get amendmentsDecideWarning =>
      'If the vote passes, a new version of the constitution is made and a notice is published at once. This cannot be undone.';

  @override
  String get amendmentsRejectWarning =>
      'A rejected proposal cannot be opened again.';

  @override
  String get registersRetry => 'Try again';

  @override
  String get registersLoadFailed => 'Could not load. Please try again.';

  @override
  String get registersRequired => 'This field is required';

  @override
  String get registersSaved => 'Saved';

  @override
  String get registersReasonLabel => 'Reason';

  @override
  String get registersAssetTitle => 'Asset register';

  @override
  String get registersAssetSubtitle =>
      'Every movable and immovable society asset.';

  @override
  String get registersAssetPdf => 'Register (PDF)';

  @override
  String get registersAssetAdd => 'New asset';

  @override
  String get registersAssetAddTitle => 'Add asset';

  @override
  String get registersAssetEditTitle => 'Edit asset';

  @override
  String get registersAssetSearch => 'Search by name/code/category…';

  @override
  String get registersAssetIncludeInactive => 'Show removed assets too';

  @override
  String get registersAssetEmpty => 'The asset register is empty.';

  @override
  String get registersAssetCode => 'Code';

  @override
  String get registersAssetName => 'Asset name';

  @override
  String get registersAssetCategory => 'Category';

  @override
  String get registersAssetAcquired => 'Acquired on';

  @override
  String get registersAssetValue => 'Value (Tk)';

  @override
  String get registersAssetCondition => 'Condition';

  @override
  String get registersAssetInactive => 'Removed';

  @override
  String get registersAssetLocation => 'Location';

  @override
  String get registersAssetDescription => 'Description';

  @override
  String get registersAssetDeactivateReason =>
      'Reason for removing from the register:';

  @override
  String get registersAssetLoadError => 'Could not load assets.';

  @override
  String get registersAssetFormSubtitle => 'Fill in the asset details.';

  @override
  String get registersAssetValueInvalid => 'Enter a valid value';

  @override
  String get registersConditionGood => 'Good';

  @override
  String get registersConditionFair => 'Fair';

  @override
  String get registersConditionPoor => 'Poor';

  @override
  String get registersConditionLost => 'Lost';

  @override
  String get registersActTitle => 'Welfare activities';

  @override
  String get registersActSubtitle =>
      'Record of training, welfare and other activities.';

  @override
  String get registersActPdf => 'List (PDF)';

  @override
  String get registersActAdd => 'New activity';

  @override
  String get registersActAddTitle => 'Add activity';

  @override
  String get registersActEditTitle => 'Edit activity';

  @override
  String get registersActFormHint =>
      'The activity will appear in the welfare record.';

  @override
  String get registersActAllTypes => 'All types';

  @override
  String get registersActType => 'Type';

  @override
  String get registersActTitleLabel => 'Activity title';

  @override
  String get registersActDate => 'Date';

  @override
  String get registersActParticipantsLabel => 'Number of participants';

  @override
  String registersActParticipants(String count) {
    return 'Participants: $count';
  }

  @override
  String get registersActOrganizer => 'Organiser';

  @override
  String get registersActOutcome => 'Outcome';

  @override
  String get registersActEmpty => 'No activity recorded yet.';

  @override
  String get registersActLoadError => 'Could not load activities.';

  @override
  String get registersActDeleteConfirm => 'Delete this activity?';

  @override
  String get registersActCountInvalid => 'Enter 0 or more';

  @override
  String get registersActivityTypeTraining => 'Training';

  @override
  String get registersActivityTypeWelfare => 'Welfare';

  @override
  String get registersActivityTypeOther => 'Other';

  @override
  String get fundControlsTitle => 'Fund Controls & Audit';

  @override
  String get fundControlsSubtitle =>
      'Income sources, two-person approval on large expenses, bank signatories and the annual audit — all in one place.';

  @override
  String get fundControlsTabIncomePolicy => 'Income policy';

  @override
  String get fundControlsTabThreshold => 'Two-person threshold';

  @override
  String get fundControlsTabSignatories => 'Bank signatories';

  @override
  String get fundControlsTabAudit => 'Annual audit';

  @override
  String get fundControlsTabWelfare => 'Welfare requests';

  @override
  String fundControlsReminderTitle(String fy) {
    return 'Prepare the annual audit report (FY $fy)';
  }

  @override
  String get fundControlsReminderBody =>
      'The fiscal year has ended but this year\'s audit report is not in yet. This reminder shows from June.';

  @override
  String get fundControlsIncomeTitle => 'Income source policy';

  @override
  String get fundControlsIncomeHint =>
      'Under the constitution income may only come from these sources. \'Other\' needs a written justification.';

  @override
  String get fundControlsNeedsJustification => 'Justification needed';

  @override
  String get fundControlsForeignTitle => 'Foreign funding';

  @override
  String get fundControlsForeignBody =>
      'Foreign funding is not accepted without government approval; the system rejects it without an approval reference.';

  @override
  String get fundControlsThresholdTitle =>
      'Second-approval threshold for expenses';

  @override
  String get fundControlsThresholdHint =>
      'Expenses above this amount need two signatures — the second from another fund.approve_secondary holder who is not the first approver.';

  @override
  String get fundControlsDefaultTag => 'Policy default';

  @override
  String get fundControlsNewThreshold => 'New threshold (Tk)';

  @override
  String get fundControlsThresholdSave => 'Save';

  @override
  String get fundControlsAmountInvalid => 'Enter a valid amount';

  @override
  String get fundControlsSgTitle => 'Bank signatories';

  @override
  String get fundControlsSgBankLetter => 'Bank letter (PDF)';

  @override
  String get fundControlsSgAdd => 'New signatory';

  @override
  String get fundControlsSgEmpty => 'No signatory registered.';

  @override
  String get fundControlsSgMember => 'Member';

  @override
  String get fundControlsSgBank => 'Bank';

  @override
  String get fundControlsSgBranch => 'Branch';

  @override
  String get fundControlsSgAccountName => 'Account name';

  @override
  String get fundControlsSgValidity => 'Validity';

  @override
  String get fundControlsSgInactive => 'Inactive';

  @override
  String get fundControlsSgAddTitle => 'Add signatory';

  @override
  String get fundControlsSgEditTitle => 'Edit signatory';

  @override
  String get fundControlsSgLast4 => 'Last 4 digits of the account';

  @override
  String get fundControlsSgLast4Hint =>
      'The full account number is never stored, only the last 4 digits.';

  @override
  String get fundControlsSgLast4Invalid => 'Enter exactly 4 digits';

  @override
  String get fundControlsSgScope => 'Signing authority (joint/single etc.)';

  @override
  String get fundControlsSgTermId => 'Committee term id (optional)';

  @override
  String get fundControlsSgValidFrom => 'Valid from';

  @override
  String get fundControlsSgValidTo => 'Valid to (optional)';

  @override
  String get fundControlsSgMemberRequired => 'Choose a member.';

  @override
  String get fundControlsSgDeactivateReason => 'Reason for deactivating:';

  @override
  String get fundControlsAuUploadTitle => 'Upload audit report';

  @override
  String get fundControlsAuFiscalYear => 'Fiscal year (e.g. 2025-26)';

  @override
  String get fundControlsAuReportDate => 'Report date';

  @override
  String get fundControlsAuFile => 'File (PDF/image)';

  @override
  String get fundControlsAuPickFile => 'Choose file';

  @override
  String get fundControlsAuSummary => 'Summary';

  @override
  String get fundControlsAuUpload => 'Upload';

  @override
  String get fundControlsAuListTitle => 'Audit reports';

  @override
  String get fundControlsAuEmpty => 'No audit report submitted.';

  @override
  String fundControlsAuFyLabel(String fy) {
    return 'FY $fy';
  }

  @override
  String get fundControlsAuPublished => 'Published';

  @override
  String get fundControlsAuUnpublished => 'Not published';

  @override
  String get fundControlsAuNoSummary => 'No summary yet.';

  @override
  String get fundControlsAuEditSummary => 'Edit summary';

  @override
  String get fundControlsAuDownload => 'Download file';

  @override
  String get fundControlsAuPublish => 'Publish to members';

  @override
  String get fundControlsWfAdminTitle => 'Welfare fund requests';

  @override
  String get fundControlsWfNoAutoApproval =>
      'No request is approved automatically; the committee\'s written decision is final.';

  @override
  String get fundControlsWfStatusLabel => 'Status';

  @override
  String get fundControlsWfAllStatuses => 'All statuses';

  @override
  String get fundControlsWfEmpty => 'No requests.';

  @override
  String get fundControlsWfStartReview => 'Start review';

  @override
  String get fundControlsWfDecide => 'Decide';

  @override
  String get fundControlsWfDisburse => 'Mark disbursed';

  @override
  String fundControlsWfDecideTitle(String no) {
    return 'Decision: $no';
  }

  @override
  String fundControlsWfRequested(String amount) {
    return 'Requested: $amount';
  }

  @override
  String fundControlsWfApproved(String amount) {
    return 'Approved: $amount';
  }

  @override
  String get fundControlsWfApprovedAmount => 'Approved amount (Tk)';

  @override
  String get fundControlsWfCommitteeReason =>
      'Committee reason (required for approval and rejection)';

  @override
  String get fundControlsWfReasonRequired => 'A reason is required.';

  @override
  String get fundControlsWfAmountRequired => 'Enter the approved amount.';

  @override
  String get fundControlsWfRequestedReason => 'Reason given';

  @override
  String get fundControlsWfStatusSubmitted => 'Submitted';

  @override
  String get fundControlsWfStatusUnderReview => 'Under review';

  @override
  String get fundControlsWfStatusDisbursed => 'Disbursed';

  @override
  String get fundControlsWfTypeMedical => 'Medical';

  @override
  String get fundControlsWfTypeEmergency => 'Emergency';

  @override
  String get fundControlsWfTypeEducation => 'Education';

  @override
  String get fundControlsWfTypeOther => 'Other';

  @override
  String get committeeRegistryTitle => 'Elected Committee';

  @override
  String get committeeRegistrySubtitle =>
      'Current holders, terms and vacancies across the 11 council posts.';

  @override
  String get committeeRegistryExpiredWarning =>
      'An expired council may only handle routine work';

  @override
  String get committeeRegistryHolder => 'Holder';

  @override
  String get committeeRegistryTermStart => 'Term start';

  @override
  String get committeeRegistryTermEnd => 'Term end';

  @override
  String get committeeRegistryTermEndHint =>
      'Leave empty to default to 3 years from the start date.';

  @override
  String get committeeRegistryHistory => 'History';

  @override
  String get committeeRegistryOngoing => 'Ongoing';

  @override
  String get committeeRegistryEmptyHistory =>
      'No term records for this post yet.';

  @override
  String get committeeRegistryEmptyVacancies =>
      'No vacancies or resignation cases.';

  @override
  String get committeeRegistryEmptyVacanciesHint =>
      'When a resignation or removal is recorded from the registry above, the case and its response deadline will appear here.';

  @override
  String get committeeRegistryFilterNoMatch => 'No case matches this filter.';

  @override
  String get committeeRegistryEditTerm => 'Edit term';

  @override
  String get committeeRegistryCreateTermTitle => 'New term';

  @override
  String get committeeRegistrySaveTerm => 'Save term';

  @override
  String get committeeRegistryMember => 'Member';

  @override
  String get committeeRegistryMemberRequired => 'Choose a member.';

  @override
  String get committeeRegistryCaretaker => 'Caretaker term';

  @override
  String get committeeRegistryNotes => 'Notes (optional)';

  @override
  String get committeeRegistryVacanciesTitle =>
      'Vacancies, resignations and removals';

  @override
  String get committeeRegistryVacanciesSubtitle =>
      'Resignation and removal cases with response deadlines, member replies and final decisions.';

  @override
  String get committeeRegistryResponseDeadline => 'Response deadline';

  @override
  String get committeeRegistryMemberResponse => 'Member response';

  @override
  String get committeeRegistryAcknowledge => 'Acknowledge resignation';

  @override
  String get committeeRegistryRemovalNotice => 'Removal notice';

  @override
  String get committeeRegistryInvestigationNote => 'Investigation note';

  @override
  String get committeeRegistryRemovalWindowHint =>
      'The member gets 15 working days to respond in writing.';

  @override
  String get committeeRegistryIssueRemoval => 'Start removal';

  @override
  String get committeeRegistryDecisionNote => 'Decision note';

  @override
  String get committeeRegistryDecideTitle => 'Final decision';

  @override
  String get committeeRegistryDecideRemoved => 'Remove from post';

  @override
  String get committeeRegistryDecideRetained => 'Retain';

  @override
  String committeeRegistryDecideRemovedConfirm(String m) {
    return '$m will be removed from the post and the term ended. Confirm?';
  }

  @override
  String committeeRegistryDecideRetainedConfirm(String m) {
    return '$m will be retained in the post. Confirm?';
  }

  @override
  String get committeeRegistryRecordResignation => 'Record resignation';

  @override
  String committeeRegistryResignConfirm(String post) {
    return 'A resignation will be recorded for the holder of $post (pending acknowledgement).';
  }

  @override
  String get committeeRegistryOpenVacancy => 'Vacancy open';

  @override
  String get committeeRegistryLoadError =>
      'Failed to load the committee registry.';

  @override
  String get committeeRegistryActionError =>
      'The action failed. Please try again.';

  @override
  String get committeeRegistryVacant => 'Vacant';

  @override
  String committeeRegistryDaysLeft(String n) {
    return '$n day(s) left';
  }

  @override
  String committeeRegistryDaysOverdue(String n) {
    return '$n day(s) overdue';
  }

  @override
  String get committeeRegistryFilterAll => 'All';

  @override
  String get committeeRegistryFilterPending => 'Pending';

  @override
  String get committeeRegistryFilterProgress => 'In progress';

  @override
  String get committeeRegistryFilterDecided => 'Decided';

  @override
  String get committeeRegistryTermStatusActive => 'Active';

  @override
  String get committeeRegistryTermStatusExpired => 'Expired';

  @override
  String get committeeRegistryTermStatusCaretaker => 'Caretaker';

  @override
  String get committeeRegistryTermStatusVacant => 'Vacant';

  @override
  String get committeeRegistryVacancyTypeResignation => 'Resignation';

  @override
  String get committeeRegistryVacancyTypeRemoval => 'Removal';

  @override
  String get committeeRegistryVacancyStatusPendingAcknowledgement =>
      'Pending acknowledgement';

  @override
  String get committeeRegistryVacancyStatusInvestigation =>
      'Under investigation';

  @override
  String get committeeRegistryVacancyStatusAcknowledged => 'Acknowledged';

  @override
  String get committeeRegistryVacancyStatusDecided => 'Decided';

  @override
  String get committeeRegistrySlaOnTrack => 'On track';

  @override
  String get committeeRegistrySlaDueSoon => 'Due soon';

  @override
  String get committeeRegistrySlaOverdue => 'Overdue';

  @override
  String get committeeRegistrySlaMet => 'Met';

  @override
  String get profileDisplayTheme => 'Screen colours';

  @override
  String get profileDisplayTextSizeLabel => 'Text size';

  @override
  String get profileDisplayTextSizeSm => 'Small';

  @override
  String get profileDisplayTextSizeMd => 'Medium';

  @override
  String get profileDisplayTextSizeLg => 'Large';

  @override
  String get langBn => 'বাংলা';

  @override
  String get langEn => 'English';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'As phone';

  @override
  String get rbFormSavedFilesLeft =>
      'The meeting is saved. Only the files below still have to be sent.';

  @override
  String get rbFormOpenMeeting => 'Open the meeting';

  @override
  String get regPayAccountQr => 'QR code of this account';

  @override
  String get plotBoundariesDiscardTitle => 'Discard the drawing?';

  @override
  String get plotBoundariesDiscardConfirm => 'Discard';

  @override
  String get plotBoundariesDiscardMessage =>
      'Corners that are not saved will be lost.';

  @override
  String get noticesSearchLabel => 'Search';

  @override
  String get noticesSearchPlaceholder => 'Search notices…';

  @override
  String get noticesNoMatch => 'No notices match your search';

  @override
  String get noticesLoadMore => 'Show more';

  @override
  String get noticesReadMore => 'Details';

  @override
  String get noticesCopyLink => 'Copy link';

  @override
  String get noticesLinkCopied => 'Link copied';

  @override
  String get noticesCopyFailed => 'Could not copy the link';

  @override
  String get noticesMoreNotices => 'More notices';

  @override
  String get eventsDone => 'Done';

  @override
  String get homeLandingHowTitle => 'How it works';

  @override
  String get homeLandingLatestNotices => 'Latest notices';

  @override
  String get homeLandingAllNotices => 'See all notices';

  @override
  String get homeLandingUpcomingEvents => 'Upcoming events';

  @override
  String get homeLandingAllEvents => 'See all events';

  @override
  String get homeLandingHelpSubtitle =>
      'Talk to the office by phone or WhatsApp';

  @override
  String get authPasswordRulesTitle => 'Password rules';

  @override
  String get authPasswordRulesMinLength => 'At least 8 characters';

  @override
  String get authPasswordRulesHasDigit => 'At least one number';

  @override
  String get authPasswordRulesMatches => 'Both passwords match';

  @override
  String get authPasswordRulesMet => 'done';

  @override
  String get authPasswordRulesUnmet => 'not yet';

  @override
  String regRemovePropertyConfirm(Object n) {
    return 'Property #$n has information entered. Remove it anyway?';
  }

  @override
  String regPropertyAdded(Object n) {
    return 'Property #$n added';
  }

  @override
  String regPropertyRemoved(Object n) {
    return 'Property #$n removed';
  }

  @override
  String regPropertyMax(Object max) {
    return 'You can add up to $max properties.';
  }

  @override
  String get mpayDuesTitle => 'Dues';

  @override
  String mpayDueBy(Object date) {
    return 'Due $date';
  }

  @override
  String memberRoadmapImageMore(Object n) {
    return '+ $n more';
  }

  @override
  String get committeeBoardTitle => 'Executive Committee';

  @override
  String get committeeBoardStandingCouncil => 'Standing Council';

  @override
  String get committeeBoardMemberId => 'Member ID';

  @override
  String get committeeBoardStatPosts => 'Posts';

  @override
  String get committeeBoardStatFilled => 'Filled';

  @override
  String get committeeBoardStatVacant => 'Vacant';

  @override
  String get committeeBoardStatAttention => 'Needs attention';

  @override
  String get committeeBoardFilterFilled => 'Filled';

  @override
  String get committeeBoardFilterVacant => 'Vacant';

  @override
  String get committeeBoardSearchPlaceholder => 'Search name or post…';

  @override
  String get committeeBoardNoMatch => 'No posts match this filter.';

  @override
  String get committeeBoardAssignMember => 'Add member';
}
