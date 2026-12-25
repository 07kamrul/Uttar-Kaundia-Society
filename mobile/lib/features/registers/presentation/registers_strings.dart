import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';

/// Text for the asset register and welfare-activity register pages, copied from
/// the Angular `assetRegister.*` / `welfareActivities.*` / `common.*` keys.
class RegistersStrings {
  const RegistersStrings(this.l);

  factory RegistersStrings.of(BuildContext context) =>
      RegistersStrings(AppLocalizations.of(context));

  final AppLocalizations l;

  bool get isBn => lang == 'bn';

  String get lang => l.localeName;

  // common.* ----------------------------------------------------------------
  String get retry => l.registersRetry;
  String get save => l.commonSave;
  String get cancel => l.commonConfirmModalCancelButton;
  String get edit => l.commonEdit;
  String get delete => l.commonDelete;
  String get confirm => l.commonConfirmAction;
  String get saveFailed => l.commonSaveFailed;
  String get loadFailed => l.registersLoadFailed;
  String get required => l.registersRequired;
  String get saved => l.registersSaved;
  String get reasonLabel => l.registersReasonLabel;

  // assetRegister.* ---------------------------------------------------------
  String get assetTitle => l.registersAssetTitle;
  String get assetSubtitle => l.registersAssetSubtitle;
  String get assetPdf => l.registersAssetPdf;
  String get assetAdd => l.registersAssetAdd;
  String get assetAddTitle => l.registersAssetAddTitle;
  String get assetEditTitle => l.registersAssetEditTitle;
  String get assetSearch => l.registersAssetSearch;
  String get assetIncludeInactive => l.registersAssetIncludeInactive;
  String get assetEmpty => l.registersAssetEmpty;
  String get assetCode => l.registersAssetCode;
  String get assetName => l.registersAssetName;
  String get assetCategory => l.registersAssetCategory;
  String get assetAcquired => l.registersAssetAcquired;
  String get assetValue => l.registersAssetValue;
  String get assetCondition => l.registersAssetCondition;
  String get assetInactive => l.registersAssetInactive;
  String get assetLocation => l.registersAssetLocation;
  String get assetDescription => l.registersAssetDescription;
  String get assetDeactivateReason => l.registersAssetDeactivateReason;
  String get assetLoadError => l.registersAssetLoadError;
  String get assetFormSubtitle => l.registersAssetFormSubtitle;
  String get assetValueInvalid => l.registersAssetValueInvalid;

  String condition(String c) => switch (c) {
        'good' => l.registersConditionGood,
        'fair' => l.registersConditionFair,
        'poor' => l.registersConditionPoor,
        'lost' => l.registersConditionLost,
        _ => '—',
      };

  // welfareActivities.* ----------------------------------------------------
  String get actTitle => l.registersActTitle;
  String get actSubtitle =>
      l.registersActSubtitle;
  String get actPdf => l.registersActPdf;
  String get actAdd => l.registersActAdd;
  String get actAddTitle => l.registersActAddTitle;
  String get actEditTitle => l.registersActEditTitle;
  String get actFormHint =>
      l.registersActFormHint;
  String get actAllTypes => l.registersActAllTypes;
  String get actType => l.registersActType;
  String get actTitleLabel => l.registersActTitleLabel;
  String get actDate => l.registersActDate;
  String get actParticipantsLabel => l.registersActParticipantsLabel;
  String actParticipants(String count) => l.registersActParticipants(count);
  String get actOrganizer => l.registersActOrganizer;
  String get actOutcome => l.registersActOutcome;
  String get actEmpty => l.registersActEmpty;
  String get actLoadError => l.registersActLoadError;
  String get actDeleteConfirm => l.registersActDeleteConfirm;
  String get actCountInvalid => l.registersActCountInvalid;

  String activityType(String type) => switch (type) {
        'training' => l.registersActivityTypeTraining,
        'welfare' => l.registersActivityTypeWelfare,
        'other' => l.registersActivityTypeOther,
        _ => '—',
      };
}

/// Accepts Bangla or English digits and thousands commas; null when not a number.
num? parseLocalNumber(String text) {
  const bnDigits = '০১২৩৪৫৬৭৮৯';
  final ascii = text.trim().split('').map((ch) {
    final i = bnDigits.indexOf(ch);
    return i >= 0 ? '$i' : ch;
  }).join().replaceAll(',', '');
  return num.tryParse(ascii);
}

/// `yyyy-MM-dd` for [date] (the format every register endpoint takes).
String isoDay(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
