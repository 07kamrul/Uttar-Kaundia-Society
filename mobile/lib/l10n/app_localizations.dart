import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @adminAuditLogDetailsClose.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get adminAuditLogDetailsClose;

  /// No description provided for @adminAuditLogDetailsTitle.
  ///
  /// In bn, this message translates to:
  /// **'এন্ট্রির বিস্তারিত'**
  String get adminAuditLogDetailsTitle;

  /// No description provided for @adminAuditLogDetailsView.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get adminAuditLogDetailsView;

  /// No description provided for @adminAuditLogErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'অডিট লগ লোড করা যায়নি।'**
  String get adminAuditLogErrorsLoadFailed;

  /// No description provided for @adminAuditLogFiltersAction.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম'**
  String get adminAuditLogFiltersAction;

  /// No description provided for @adminAuditLogFiltersActor.
  ///
  /// In bn, this message translates to:
  /// **'প্রশাসক'**
  String get adminAuditLogFiltersActor;

  /// No description provided for @adminAuditLogFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminAuditLogFiltersAll;

  /// No description provided for @adminAuditLogFiltersDateFrom.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ'**
  String get adminAuditLogFiltersDateFrom;

  /// No description provided for @adminAuditLogFiltersDateTo.
  ///
  /// In bn, this message translates to:
  /// **'শেষের তারিখ'**
  String get adminAuditLogFiltersDateTo;

  /// No description provided for @adminAuditLogFiltersEntityType.
  ///
  /// In bn, this message translates to:
  /// **'সত্তার ধরন'**
  String get adminAuditLogFiltersEntityType;

  /// No description provided for @adminAuditLogNoEntries.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অডিট লগ এন্ট্রি নেই।'**
  String get adminAuditLogNoEntries;

  /// No description provided for @adminAuditLogNoEntriesMatch.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো এন্ট্রি মেলেনি।'**
  String get adminAuditLogNoEntriesMatch;

  /// No description provided for @adminAuditLogPaginationNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get adminAuditLogPaginationNext;

  /// No description provided for @adminAuditLogPaginationPageSize.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি পৃষ্ঠায়'**
  String get adminAuditLogPaginationPageSize;

  /// No description provided for @adminAuditLogPaginationPrev.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ববর্তী'**
  String get adminAuditLogPaginationPrev;

  /// No description provided for @adminAuditLogPaginationRange.
  ///
  /// In bn, this message translates to:
  /// **'{from_val}–{to_val} / {total}'**
  String adminAuditLogPaginationRange(
      Object from_val, Object to_val, Object total);

  /// No description provided for @adminAuditLogSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কে কখন কী অনুমোদন, প্রত্যাখ্যান বা পরিবর্তন করেছেন'**
  String get adminAuditLogSubtitle;

  /// No description provided for @adminAuditLogTableAction.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম'**
  String get adminAuditLogTableAction;

  /// No description provided for @adminAuditLogTableActor.
  ///
  /// In bn, this message translates to:
  /// **'প্রশাসক'**
  String get adminAuditLogTableActor;

  /// No description provided for @adminAuditLogTableDetail.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get adminAuditLogTableDetail;

  /// No description provided for @adminAuditLogTableEntity.
  ///
  /// In bn, this message translates to:
  /// **'সত্তা'**
  String get adminAuditLogTableEntity;

  /// No description provided for @adminAuditLogTableTime.
  ///
  /// In bn, this message translates to:
  /// **'সময়'**
  String get adminAuditLogTableTime;

  /// No description provided for @adminAuditLogTitle.
  ///
  /// In bn, this message translates to:
  /// **'অডিট লগ'**
  String get adminAuditLogTitle;

  /// No description provided for @adminConfigListsActionsCancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get adminConfigListsActionsCancel;

  /// No description provided for @adminConfigListsActionsEditLabel.
  ///
  /// In bn, this message translates to:
  /// **'লেবেল সম্পাদনা করুন'**
  String get adminConfigListsActionsEditLabel;

  /// No description provided for @adminConfigListsActionsMoveDown.
  ///
  /// In bn, this message translates to:
  /// **'নিচে সরান'**
  String get adminConfigListsActionsMoveDown;

  /// No description provided for @adminConfigListsActionsMoveUp.
  ///
  /// In bn, this message translates to:
  /// **'উপরে সরান'**
  String get adminConfigListsActionsMoveUp;

  /// No description provided for @adminConfigListsActionsSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get adminConfigListsActionsSave;

  /// No description provided for @adminConfigListsActivate.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয় করুন'**
  String get adminConfigListsActivate;

  /// No description provided for @adminConfigListsActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get adminConfigListsActive;

  /// No description provided for @adminConfigListsAddItem.
  ///
  /// In bn, this message translates to:
  /// **'নতুন আইটেম যোগ করুন'**
  String get adminConfigListsAddItem;

  /// No description provided for @adminConfigListsCategoriesDocumentType.
  ///
  /// In bn, this message translates to:
  /// **'দলিলের ধরন'**
  String get adminConfigListsCategoriesDocumentType;

  /// No description provided for @adminConfigListsCategoriesEventCategory.
  ///
  /// In bn, this message translates to:
  /// **'ইভেন্ট বিভাগ'**
  String get adminConfigListsCategoriesEventCategory;

  /// No description provided for @adminConfigListsCategoriesFinanceExpenseCategory.
  ///
  /// In bn, this message translates to:
  /// **'ব্যয়ের খাত (ফান্ড)'**
  String get adminConfigListsCategoriesFinanceExpenseCategory;

  /// No description provided for @adminConfigListsCategoriesFinanceIncomeCategory.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের খাত (ফান্ড)'**
  String get adminConfigListsCategoriesFinanceIncomeCategory;

  /// No description provided for @adminConfigListsCategoriesNoticeCategory.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ বিভাগ'**
  String get adminConfigListsCategoriesNoticeCategory;

  /// No description provided for @adminConfigListsCategoriesPaymentAccount.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট (মান = মাধ্যম, লেবেল = অ্যাকাউন্ট বিবরণ)'**
  String get adminConfigListsCategoriesPaymentAccount;

  /// No description provided for @adminConfigListsCategoriesPropertyType.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির ধরন'**
  String get adminConfigListsCategoriesPropertyType;

  /// No description provided for @adminConfigListsDeactivate.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয় করুন'**
  String get adminConfigListsDeactivate;

  /// No description provided for @adminConfigListsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'কনফিগ তালিকা আইটেম লোড করা যায়নি।'**
  String get adminConfigListsErrorsLoadFailed;

  /// No description provided for @adminConfigListsErrorsSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করা যায়নি।'**
  String get adminConfigListsErrorsSaveFailed;

  /// No description provided for @adminConfigListsFormLabel.
  ///
  /// In bn, this message translates to:
  /// **'লেবেল (ঐচ্ছিক)'**
  String get adminConfigListsFormLabel;

  /// No description provided for @adminConfigListsFormSubmit.
  ///
  /// In bn, this message translates to:
  /// **'আইটেম যোগ করুন'**
  String get adminConfigListsFormSubmit;

  /// No description provided for @adminConfigListsFormValue.
  ///
  /// In bn, this message translates to:
  /// **'মান'**
  String get adminConfigListsFormValue;

  /// No description provided for @adminConfigListsInactive.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয়'**
  String get adminConfigListsInactive;

  /// No description provided for @adminConfigListsNoItems.
  ///
  /// In bn, this message translates to:
  /// **'এই বিভাগে এখনো কোনো আইটেম নেই।'**
  String get adminConfigListsNoItems;

  /// No description provided for @adminConfigListsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধন ফর্ম ও অন্যান্য স্ক্রিনে ব্যবহৃত অপশন তালিকা পরিচালনা করুন'**
  String get adminConfigListsSubtitle;

  /// No description provided for @adminConfigListsTitle.
  ///
  /// In bn, this message translates to:
  /// **'কনফিগ তালিকা'**
  String get adminConfigListsTitle;

  /// No description provided for @adminEventsCreate.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অনুষ্ঠান'**
  String get adminEventsCreate;

  /// No description provided for @adminEventsCreateFirst.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রথম অনুষ্ঠান তৈরি করুন'**
  String get adminEventsCreateFirst;

  /// No description provided for @adminEventsDeleteModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get adminEventsDeleteModalConfirmLabel;

  /// No description provided for @adminEventsDeleteModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ীভাবে মুছে ফেলা হবে।'**
  String get adminEventsDeleteModalMessageSuffix;

  /// No description provided for @adminEventsDeleteModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান মুছুন'**
  String get adminEventsDeleteModalTitle;

  /// No description provided for @adminEventsEmptyHelper.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত ও খসড়া অনুষ্ঠান এখানে দেখা যাবে।'**
  String get adminEventsEmptyHelper;

  /// No description provided for @adminEventsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান লোড করা যায়নি।'**
  String get adminEventsErrorsLoadFailed;

  /// No description provided for @adminEventsErrorsSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান সংরক্ষণ করা যায়নি।'**
  String get adminEventsErrorsSaveFailed;

  /// No description provided for @adminEventsFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminEventsFiltersAll;

  /// No description provided for @adminEventsFiltersAllCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব ক্যাটাগরি'**
  String get adminEventsFiltersAllCategories;

  /// No description provided for @adminEventsFiltersCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি ফিল্টার'**
  String get adminEventsFiltersCategory;

  /// No description provided for @adminEventsFiltersDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get adminEventsFiltersDraft;

  /// No description provided for @adminEventsFiltersPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminEventsFiltersPublished;

  /// No description provided for @adminEventsFormCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি'**
  String get adminEventsFormCategory;

  /// No description provided for @adminEventsFormCreate.
  ///
  /// In bn, this message translates to:
  /// **'তৈরি করুন'**
  String get adminEventsFormCreate;

  /// No description provided for @adminEventsFormCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অনুষ্ঠান'**
  String get adminEventsFormCreateTitle;

  /// No description provided for @adminEventsFormDescription.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ'**
  String get adminEventsFormDescription;

  /// No description provided for @adminEventsFormEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান সম্পাদনা'**
  String get adminEventsFormEditTitle;

  /// No description provided for @adminEventsFormEndAt.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get adminEventsFormEndAt;

  /// No description provided for @adminEventsFormEndBeforeStart.
  ///
  /// In bn, this message translates to:
  /// **'শেষ সময় শুরুর সময়ের পরে হতে হবে।'**
  String get adminEventsFormEndBeforeStart;

  /// No description provided for @adminEventsFormLocation.
  ///
  /// In bn, this message translates to:
  /// **'স্থান'**
  String get adminEventsFormLocation;

  /// No description provided for @adminEventsFormMembersOnly.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সদস্যদের জন্য (সর্বসাধারণের তালিকায় দেখা যাবে না)'**
  String get adminEventsFormMembersOnly;

  /// No description provided for @adminEventsFormNoCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি নেই'**
  String get adminEventsFormNoCategory;

  /// No description provided for @adminEventsFormPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminEventsFormPublished;

  /// No description provided for @adminEventsFormStartAt.
  ///
  /// In bn, this message translates to:
  /// **'শুরু'**
  String get adminEventsFormStartAt;

  /// No description provided for @adminEventsFormStartAtRequired.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ ও সময় আবশ্যক।'**
  String get adminEventsFormStartAtRequired;

  /// No description provided for @adminEventsFormTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get adminEventsFormTitle;

  /// No description provided for @adminEventsMembersOnlyBadge.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সদস্যদের জন্য'**
  String get adminEventsMembersOnlyBadge;

  /// No description provided for @adminEventsNoItems.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অনুষ্ঠান নেই।'**
  String get adminEventsNoItems;

  /// No description provided for @adminEventsPublish.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ করুন'**
  String get adminEventsPublish;

  /// No description provided for @adminEventsStatusDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get adminEventsStatusDraft;

  /// No description provided for @adminEventsStatusPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminEventsStatusPublished;

  /// No description provided for @adminEventsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিষদের অনুষ্ঠান তালিকা তৈরি ও প্রকাশ করুন'**
  String get adminEventsSubtitle;

  /// No description provided for @adminEventsTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get adminEventsTitle;

  /// No description provided for @adminEventsUnpublish.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ বন্ধ করুন'**
  String get adminEventsUnpublish;

  /// No description provided for @adminFeeSettingsActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get adminFeeSettingsActive;

  /// No description provided for @adminFeeSettingsAddVersion.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ভার্সন যোগ করুন'**
  String get adminFeeSettingsAddVersion;

  /// No description provided for @adminFeeSettingsCalculatorFee.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক ফি'**
  String get adminFeeSettingsCalculatorFee;

  /// No description provided for @adminFeeSettingsCalculatorLandSize.
  ///
  /// In bn, this message translates to:
  /// **'জমির আয়তন (ডেসিমেল)'**
  String get adminFeeSettingsCalculatorLandSize;

  /// No description provided for @adminFeeSettingsCalculatorTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি ক্যালকুলেটর'**
  String get adminFeeSettingsCalculatorTitle;

  /// No description provided for @adminFeeSettingsConfirmMessage.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ভার্সন আজ থেকে নিষ্ক্রিয় হবে। নতুন ভার্সন সংরক্ষণ করতে চান?'**
  String get adminFeeSettingsConfirmMessage;

  /// No description provided for @adminFeeSettingsConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ভার্সন নিশ্চিত করুন'**
  String get adminFeeSettingsConfirmTitle;

  /// No description provided for @adminFeeSettingsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'ফি সেটিংস লোড করা যায়নি।'**
  String get adminFeeSettingsErrorsLoadFailed;

  /// No description provided for @adminFeeSettingsErrorsLoadHistoryFailed.
  ///
  /// In bn, this message translates to:
  /// **'ফি সেটিংসের ইতিহাস লোড করা যায়নি।'**
  String get adminFeeSettingsErrorsLoadHistoryFailed;

  /// No description provided for @adminFeeSettingsFormAdditionalRate.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি অতিরিক্ত ডেসিমেলে হার'**
  String get adminFeeSettingsFormAdditionalRate;

  /// No description provided for @adminFeeSettingsFormAdditionalRateHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি অতিরিক্ত ডেসিমেল, অথবা ডেসিমেলের অংশ, সম্পূর্ণ হিসেবে চার্জ করা হয়।'**
  String get adminFeeSettingsFormAdditionalRateHint;

  /// No description provided for @adminFeeSettingsFormBaseAmount.
  ///
  /// In bn, this message translates to:
  /// **'বেস পরিমাণ'**
  String get adminFeeSettingsFormBaseAmount;

  /// No description provided for @adminFeeSettingsFormBaseThreshold.
  ///
  /// In bn, this message translates to:
  /// **'বেস থ্রেশহোল্ড (ডেসিমেল)'**
  String get adminFeeSettingsFormBaseThreshold;

  /// No description provided for @adminFeeSettingsFormKey.
  ///
  /// In bn, this message translates to:
  /// **'ফি'**
  String get adminFeeSettingsFormKey;

  /// No description provided for @adminFeeSettingsFormStartDate.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ (ঐচ্ছিক)'**
  String get adminFeeSettingsFormStartDate;

  /// No description provided for @adminFeeSettingsFormStartDateHint.
  ///
  /// In bn, this message translates to:
  /// **'খালি রাখলে আজ থেকে কার্যকর'**
  String get adminFeeSettingsFormStartDateHint;

  /// No description provided for @adminFeeSettingsFormSubmit.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get adminFeeSettingsFormSubmit;

  /// No description provided for @adminFeeSettingsFormUnit.
  ///
  /// In bn, this message translates to:
  /// **'একক'**
  String get adminFeeSettingsFormUnit;

  /// No description provided for @adminFeeSettingsFormValue.
  ///
  /// In bn, this message translates to:
  /// **'মান'**
  String get adminFeeSettingsFormValue;

  /// No description provided for @adminFeeSettingsHideHistory.
  ///
  /// In bn, this message translates to:
  /// **'ইতিহাস লুকান'**
  String get adminFeeSettingsHideHistory;

  /// No description provided for @adminFeeSettingsInactive.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয়'**
  String get adminFeeSettingsInactive;

  /// No description provided for @adminFeeSettingsKeysAdmissionFee.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি'**
  String get adminFeeSettingsKeysAdmissionFee;

  /// No description provided for @adminFeeSettingsKeysMonthlySubscription.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা হার'**
  String get adminFeeSettingsKeysMonthlySubscription;

  /// No description provided for @adminFeeSettingsNoSettings.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো ফি সেটিংস কনফিগার করা হয়নি।'**
  String get adminFeeSettingsNoSettings;

  /// No description provided for @adminFeeSettingsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কার্যকর তারিখের পরিসরসহ ফি হারের সংস্করণ পরিচালনা করুন'**
  String get adminFeeSettingsSubtitle;

  /// No description provided for @adminFeeSettingsTableStartDate.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ'**
  String get adminFeeSettingsTableStartDate;

  /// No description provided for @adminFeeSettingsTableUnit.
  ///
  /// In bn, this message translates to:
  /// **'একক'**
  String get adminFeeSettingsTableUnit;

  /// No description provided for @adminFeeSettingsTieredSummary.
  ///
  /// In bn, this message translates to:
  /// **'প্রথম {threshold} ডেসিমেল পর্যন্ত {base} টাকা + প্রতি অতিরিক্ত ডেসিমেলে {rate} টাকা (আংশিক ডেসিমেলও পূর্ণ ধরা হয়)'**
  String adminFeeSettingsTieredSummary(
      Object base, Object rate, Object threshold);

  /// No description provided for @adminFeeSettingsTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি সেটিংস'**
  String get adminFeeSettingsTitle;

  /// No description provided for @adminFeeSettingsUnitsPercent.
  ///
  /// In bn, this message translates to:
  /// **'%'**
  String get adminFeeSettingsUnitsPercent;

  /// No description provided for @adminFeeSettingsUnitsTaka.
  ///
  /// In bn, this message translates to:
  /// **'টাকা'**
  String get adminFeeSettingsUnitsTaka;

  /// No description provided for @adminFeeSettingsViewHistory.
  ///
  /// In bn, this message translates to:
  /// **'ইতিহাস দেখুন'**
  String get adminFeeSettingsViewHistory;

  /// No description provided for @adminFinanceManagementActionsApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get adminFinanceManagementActionsApprove;

  /// No description provided for @adminFinanceManagementActionsReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminFinanceManagementActionsReject;

  /// No description provided for @adminFinanceManagementActionsReverse.
  ///
  /// In bn, this message translates to:
  /// **'রিভার্সাল'**
  String get adminFinanceManagementActionsReverse;

  /// No description provided for @adminFinanceManagementActionsSaveDraft.
  ///
  /// In bn, this message translates to:
  /// **'ড্রাফট সেভ'**
  String get adminFinanceManagementActionsSaveDraft;

  /// No description provided for @adminFinanceManagementActionsSavePending.
  ///
  /// In bn, this message translates to:
  /// **'সেভ ও অনুমোদনে পাঠান'**
  String get adminFinanceManagementActionsSavePending;

  /// No description provided for @adminFinanceManagementActionsSubmit.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনে পাঠান'**
  String get adminFinanceManagementActionsSubmit;

  /// No description provided for @adminFinanceManagementCreate.
  ///
  /// In bn, this message translates to:
  /// **'নতুন লেনদেন'**
  String get adminFinanceManagementCreate;

  /// No description provided for @adminFinanceManagementCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন লেনদেন যোগ করুন'**
  String get adminFinanceManagementCreateTitle;

  /// No description provided for @adminFinanceManagementEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'লেনদেন সম্পাদনা'**
  String get adminFinanceManagementEditTitle;

  /// No description provided for @adminFinanceManagementErrorsAmountRequired.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যের বেশি পরিমাণ দিন।'**
  String get adminFinanceManagementErrorsAmountRequired;

  /// No description provided for @adminFinanceManagementErrorsAttachmentFailed.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্তি আপলোড করা যায়নি।'**
  String get adminFinanceManagementErrorsAttachmentFailed;

  /// No description provided for @adminFinanceManagementErrorsCategoryAddFailed.
  ///
  /// In bn, this message translates to:
  /// **'নতুন খাত যোগ করা যায়নি।'**
  String get adminFinanceManagementErrorsCategoryAddFailed;

  /// No description provided for @adminFinanceManagementErrorsCategoryRequired.
  ///
  /// In bn, this message translates to:
  /// **'খাত নির্বাচন করুন।'**
  String get adminFinanceManagementErrorsCategoryRequired;

  /// No description provided for @adminFinanceManagementErrorsDescriptionRequired.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ দিন।'**
  String get adminFinanceManagementErrorsDescriptionRequired;

  /// No description provided for @adminFinanceManagementErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminFinanceManagementErrorsLoadFailed;

  /// No description provided for @adminFinanceManagementErrorsReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'কারণ লেখা আবশ্যক।'**
  String get adminFinanceManagementErrorsReasonRequired;

  /// No description provided for @adminFinanceManagementFiltersAllCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব খাত'**
  String get adminFinanceManagementFiltersAllCategories;

  /// No description provided for @adminFinanceManagementFiltersAllTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get adminFinanceManagementFiltersAllTypes;

  /// No description provided for @adminFinanceManagementFiltersCategory.
  ///
  /// In bn, this message translates to:
  /// **'খাত'**
  String get adminFinanceManagementFiltersCategory;

  /// No description provided for @adminFinanceManagementFiltersReset.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট'**
  String get adminFinanceManagementFiltersReset;

  /// No description provided for @adminFinanceManagementFiltersSearch.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ/রেফারেন্স খুঁজুন…'**
  String get adminFinanceManagementFiltersSearch;

  /// No description provided for @adminFinanceManagementFiltersType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get adminFinanceManagementFiltersType;

  /// No description provided for @adminFinanceManagementFormAddCategory.
  ///
  /// In bn, this message translates to:
  /// **'নতুন খাত যোগ করুন (Enter)'**
  String get adminFinanceManagementFormAddCategory;

  /// No description provided for @adminFinanceManagementFormAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ'**
  String get adminFinanceManagementFormAmount;

  /// No description provided for @adminFinanceManagementFormAttachment.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্তি (ছবি/PDF)'**
  String get adminFinanceManagementFormAttachment;

  /// No description provided for @adminFinanceManagementFormCategory.
  ///
  /// In bn, this message translates to:
  /// **'খাত'**
  String get adminFinanceManagementFormCategory;

  /// No description provided for @adminFinanceManagementFormDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get adminFinanceManagementFormDate;

  /// No description provided for @adminFinanceManagementFormDescription.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ'**
  String get adminFinanceManagementFormDescription;

  /// No description provided for @adminFinanceManagementFormInternalNotes.
  ///
  /// In bn, this message translates to:
  /// **'অভ্যন্তরীণ নোট'**
  String get adminFinanceManagementFormInternalNotes;

  /// No description provided for @adminFinanceManagementFormInternalNotesHint.
  ///
  /// In bn, this message translates to:
  /// **'মেম্বাররা এই নোট দেখতে পাবে না।'**
  String get adminFinanceManagementFormInternalNotesHint;

  /// No description provided for @adminFinanceManagementFormReference.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স নম্বর'**
  String get adminFinanceManagementFormReference;

  /// No description provided for @adminFinanceManagementFormReferenceAuto.
  ///
  /// In bn, this message translates to:
  /// **'খালি রাখলে স্বয়ংক্রিয়ভাবে তৈরি হবে'**
  String get adminFinanceManagementFormReferenceAuto;

  /// No description provided for @adminFinanceManagementLedgerApprovedBy.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনকারী'**
  String get adminFinanceManagementLedgerApprovedBy;

  /// No description provided for @adminFinanceManagementLedgerCount.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count}টি লেনদেন'**
  String adminFinanceManagementLedgerCount(Object count);

  /// No description provided for @adminFinanceManagementLedgerCreatedBy.
  ///
  /// In bn, this message translates to:
  /// **'তৈরি করেছেন'**
  String get adminFinanceManagementLedgerCreatedBy;

  /// No description provided for @adminFinanceManagementLedgerEditWindowClosed.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের ৭ দিন পর সরাসরি সম্পাদনা বন্ধ — সংশোধনের জন্য রিভার্সাল তৈরি করুন।'**
  String get adminFinanceManagementLedgerEditWindowClosed;

  /// No description provided for @adminFinanceManagementLedgerEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো লেনদেন নেই'**
  String get adminFinanceManagementLedgerEmpty;

  /// No description provided for @adminFinanceManagementLedgerEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'\'নতুন লেনদেন\' বাটন থেকে প্রথম এন্ট্রি যোগ করুন।'**
  String get adminFinanceManagementLedgerEmptyHint;

  /// No description provided for @adminFinanceManagementLedgerInternalNotes.
  ///
  /// In bn, this message translates to:
  /// **'অভ্যন্তরীণ নোট (শুধু কমিটি দেখে)'**
  String get adminFinanceManagementLedgerInternalNotes;

  /// No description provided for @adminFinanceManagementLedgerLinkedPayment.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্ত পেমেন্ট'**
  String get adminFinanceManagementLedgerLinkedPayment;

  /// No description provided for @adminFinanceManagementLedgerPage.
  ///
  /// In bn, this message translates to:
  /// **'পৃষ্ঠা {page} / {total}'**
  String adminFinanceManagementLedgerPage(Object page, Object total);

  /// No description provided for @adminFinanceManagementLedgerReference.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স'**
  String get adminFinanceManagementLedgerReference;

  /// No description provided for @adminFinanceManagementLedgerRejectionReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get adminFinanceManagementLedgerRejectionReason;

  /// No description provided for @adminFinanceManagementLedgerReversalOf.
  ///
  /// In bn, this message translates to:
  /// **'রিভার্সাল হয়েছে লেনদেন'**
  String get adminFinanceManagementLedgerReversalOf;

  /// No description provided for @adminFinanceManagementLedgerStatus.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get adminFinanceManagementLedgerStatus;

  /// No description provided for @adminFinanceManagementLedgerViewAttachment.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্তি দেখুন'**
  String get adminFinanceManagementLedgerViewAttachment;

  /// No description provided for @adminFinanceManagementModalsApproveConfirm.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন করুন'**
  String get adminFinanceManagementModalsApproveConfirm;

  /// No description provided for @adminFinanceManagementModalsApproveTitle.
  ///
  /// In bn, this message translates to:
  /// **'লেনদেন অনুমোদন'**
  String get adminFinanceManagementModalsApproveTitle;

  /// No description provided for @adminFinanceManagementModalsApproveTwoPerson.
  ///
  /// In bn, this message translates to:
  /// **'যিনি এন্ট্রি তৈরি করেছেন তিনি নিজে অনুমোদন করতে পারবেন না — অন্য কমিটি সদস্য অনুমোদন করবেন।'**
  String get adminFinanceManagementModalsApproveTwoPerson;

  /// No description provided for @adminFinanceManagementModalsDeleteConfirm.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get adminFinanceManagementModalsDeleteConfirm;

  /// No description provided for @adminFinanceManagementModalsDeleteReason.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলার কারণ (অডিটে থাকবে)'**
  String get adminFinanceManagementModalsDeleteReason;

  /// No description provided for @adminFinanceManagementModalsDeleteTitle.
  ///
  /// In bn, this message translates to:
  /// **'লেনদেন মুছুন'**
  String get adminFinanceManagementModalsDeleteTitle;

  /// No description provided for @adminFinanceManagementModalsRejectConfirm.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get adminFinanceManagementModalsRejectConfirm;

  /// No description provided for @adminFinanceManagementModalsRejectReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get adminFinanceManagementModalsRejectReason;

  /// No description provided for @adminFinanceManagementModalsRejectTitle.
  ///
  /// In bn, this message translates to:
  /// **'লেনদেন বাতিল'**
  String get adminFinanceManagementModalsRejectTitle;

  /// No description provided for @adminFinanceManagementModalsReverseConfirm.
  ///
  /// In bn, this message translates to:
  /// **'রিভার্সাল তৈরি করুন'**
  String get adminFinanceManagementModalsReverseConfirm;

  /// No description provided for @adminFinanceManagementModalsReverseReason.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের কারণ'**
  String get adminFinanceManagementModalsReverseReason;

  /// No description provided for @adminFinanceManagementModalsReverseTitle.
  ///
  /// In bn, this message translates to:
  /// **'রিভার্সাল (সংশোধন এন্ট্রি)'**
  String get adminFinanceManagementModalsReverseTitle;

  /// No description provided for @adminFinanceManagementNoticeAll.
  ///
  /// In bn, this message translates to:
  /// **'সর্বমোট'**
  String get adminFinanceManagementNoticeAll;

  /// No description provided for @adminFinanceManagementNoticeDone.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশিত হয়েছে ✓'**
  String get adminFinanceManagementNoticeDone;

  /// No description provided for @adminFinanceManagementNoticeMonth.
  ///
  /// In bn, this message translates to:
  /// **'এই মাস'**
  String get adminFinanceManagementNoticeMonth;

  /// No description provided for @adminFinanceManagementNoticePeriod.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্টের সময়কাল'**
  String get adminFinanceManagementNoticePeriod;

  /// No description provided for @adminFinanceManagementNoticePublish.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট নোটিশ প্রকাশ'**
  String get adminFinanceManagementNoticePublish;

  /// No description provided for @adminFinanceManagementNoticeYear.
  ///
  /// In bn, this message translates to:
  /// **'এই বছর'**
  String get adminFinanceManagementNoticeYear;

  /// No description provided for @adminFinanceManagementOverviewBalance.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ব্যালেন্স'**
  String get adminFinanceManagementOverviewBalance;

  /// No description provided for @adminFinanceManagementOverviewMonthNet.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসের নিট'**
  String get adminFinanceManagementOverviewMonthNet;

  /// No description provided for @adminFinanceManagementOverviewNoRecent.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো লেনদেন নেই।'**
  String get adminFinanceManagementOverviewNoRecent;

  /// No description provided for @adminFinanceManagementOverviewPending.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের অপেক্ষায়'**
  String get adminFinanceManagementOverviewPending;

  /// No description provided for @adminFinanceManagementOverviewRecent.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ ৫টি লেনদেন'**
  String get adminFinanceManagementOverviewRecent;

  /// No description provided for @adminFinanceManagementPaymentLinkAllSources.
  ///
  /// In bn, this message translates to:
  /// **'সব সোর্স'**
  String get adminFinanceManagementPaymentLinkAllSources;

  /// No description provided for @adminFinanceManagementPaymentLinkAlreadyLinked.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমানে সংযুক্ত: {source} #{id}'**
  String adminFinanceManagementPaymentLinkAlreadyLinked(
      Object id, Object source);

  /// No description provided for @adminFinanceManagementPaymentLinkEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে লিংক করার মতো কোনো পেমেন্ট নেই।'**
  String get adminFinanceManagementPaymentLinkEmpty;

  /// No description provided for @adminFinanceManagementPaymentLinkSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'মেম্বারের নাম খুঁজুন…'**
  String get adminFinanceManagementPaymentLinkSearchPlaceholder;

  /// No description provided for @adminFinanceManagementPaymentLinkTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রেকর্ডের সাথে লিংক করুন (ডাবল এন্ট্রি এড়াতে)'**
  String get adminFinanceManagementPaymentLinkTitle;

  /// No description provided for @adminFinanceManagementSourceCostShare.
  ///
  /// In bn, this message translates to:
  /// **'খরচের কিস্তি'**
  String get adminFinanceManagementSourceCostShare;

  /// No description provided for @adminFinanceManagementSourceInstallment.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা'**
  String get adminFinanceManagementSourceInstallment;

  /// No description provided for @adminFinanceManagementSourcePicnicPayment.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক ফি'**
  String get adminFinanceManagementSourcePicnicPayment;

  /// No description provided for @adminFinanceManagementStatusAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminFinanceManagementStatusAll;

  /// No description provided for @adminFinanceManagementStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get adminFinanceManagementStatusApproved;

  /// No description provided for @adminFinanceManagementStatusDraft.
  ///
  /// In bn, this message translates to:
  /// **'ড্রাফট'**
  String get adminFinanceManagementStatusDraft;

  /// No description provided for @adminFinanceManagementStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get adminFinanceManagementStatusPending;

  /// No description provided for @adminFinanceManagementStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminFinanceManagementStatusRejected;

  /// No description provided for @adminFinanceManagementSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ফান্ডের আয়-ব্যয়ের লেনদেন যোগ, সম্পাদনা ও অনুমোদন করুন'**
  String get adminFinanceManagementSubtitle;

  /// No description provided for @adminFinanceManagementTitle.
  ///
  /// In bn, this message translates to:
  /// **'আর্থিক ব্যবস্থাপনা'**
  String get adminFinanceManagementTitle;

  /// No description provided for @adminFinanceManagementTypeExpense.
  ///
  /// In bn, this message translates to:
  /// **'ব্যয়'**
  String get adminFinanceManagementTypeExpense;

  /// No description provided for @adminFinanceManagementTypeIncome.
  ///
  /// In bn, this message translates to:
  /// **'আয়'**
  String get adminFinanceManagementTypeIncome;

  /// No description provided for @adminInstallmentsErrorsLoadInstallmentsFailed.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তির তথ্য লোড করা যায়নি।'**
  String get adminInstallmentsErrorsLoadInstallmentsFailed;

  /// No description provided for @adminInstallmentsErrorsLoadMembersFailed.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য তালিকা লোড করা যায়নি।'**
  String get adminInstallmentsErrorsLoadMembersFailed;

  /// No description provided for @adminInstallmentsMarkPaidButton.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত হিসেবে চিহ্নিত করুন'**
  String get adminInstallmentsMarkPaidButton;

  /// No description provided for @adminInstallmentsNoInstallments.
  ///
  /// In bn, this message translates to:
  /// **'এই সদস্যের কোনো কিস্তি নেই।'**
  String get adminInstallmentsNoInstallments;

  /// No description provided for @adminInstallmentsNoMembers.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সদস্য পাওয়া যায়নি।'**
  String get adminInstallmentsNoMembers;

  /// No description provided for @adminInstallmentsPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get adminInstallmentsPaid;

  /// No description provided for @adminInstallmentsPermissionRequired.
  ///
  /// In bn, this message translates to:
  /// **'অনুমতি প্রয়োজন'**
  String get adminInstallmentsPermissionRequired;

  /// No description provided for @adminInstallmentsSelectMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নির্বাচন করুন।'**
  String get adminInstallmentsSelectMember;

  /// No description provided for @adminInstallmentsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নির্বাচন করে মাসিক কিস্তির অবস্থা দেখুন ও হালনাগাদ করুন'**
  String get adminInstallmentsSubtitle;

  /// No description provided for @adminInstallmentsTitle.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা ব্যবস্থাপনা'**
  String get adminInstallmentsTitle;

  /// No description provided for @adminMemberDetailDue.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া'**
  String get adminMemberDetailDue;

  /// No description provided for @adminMemberDetailFAdmissionFee.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি'**
  String get adminMemberDetailFAdmissionFee;

  /// No description provided for @adminMemberDetailFApprovedBy.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাকারী'**
  String get adminMemberDetailFApprovedBy;

  /// No description provided for @adminMemberDetailFContribution.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার অবস্থা'**
  String get adminMemberDetailFContribution;

  /// No description provided for @adminMemberDetailFDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং (সিএস / আরএস)'**
  String get adminMemberDetailFDag;

  /// No description provided for @adminMemberDetailFDob.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get adminMemberDetailFDob;

  /// No description provided for @adminMemberDetailFDueTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট বকেয়া'**
  String get adminMemberDetailFDueTotal;

  /// No description provided for @adminMemberDetailFEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get adminMemberDetailFEmail;

  /// No description provided for @adminMemberDetailFExtraHeads.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত জন'**
  String get adminMemberDetailFExtraHeads;

  /// No description provided for @adminMemberDetailFFatherOrHusband.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামীর নাম'**
  String get adminMemberDetailFFatherOrHusband;

  /// No description provided for @adminMemberDetailFGender.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get adminMemberDetailFGender;

  /// No description provided for @adminMemberDetailFHolding.
  ///
  /// In bn, this message translates to:
  /// **'হোল্ডিং নং'**
  String get adminMemberDetailFHolding;

  /// No description provided for @adminMemberDetailFJoined.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের তারিখ'**
  String get adminMemberDetailFJoined;

  /// No description provided for @adminMemberDetailFKhatian.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get adminMemberDetailFKhatian;

  /// No description provided for @adminMemberDetailFLandSize.
  ///
  /// In bn, this message translates to:
  /// **'জমির পরিমাণ (শতাংশ)'**
  String get adminMemberDetailFLandSize;

  /// No description provided for @adminMemberDetailFMemberId.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি'**
  String get adminMemberDetailFMemberId;

  /// No description provided for @adminMemberDetailFMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get adminMemberDetailFMobile;

  /// No description provided for @adminMemberDetailFMonthly.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা'**
  String get adminMemberDetailFMonthly;

  /// No description provided for @adminMemberDetailFMother.
  ///
  /// In bn, this message translates to:
  /// **'মাতার নাম'**
  String get adminMemberDetailFMother;

  /// No description provided for @adminMemberDetailFMyShare.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশ (শতাংশ)'**
  String get adminMemberDetailFMyShare;

  /// No description provided for @adminMemberDetailFName.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get adminMemberDetailFName;

  /// No description provided for @adminMemberDetailFNid.
  ///
  /// In bn, this message translates to:
  /// **'এনআইডি / জন্মনিবন্ধন'**
  String get adminMemberDetailFNid;

  /// No description provided for @adminMemberDetailFOccupation.
  ///
  /// In bn, this message translates to:
  /// **'পেশা'**
  String get adminMemberDetailFOccupation;

  /// No description provided for @adminMemberDetailFOwnership.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা'**
  String get adminMemberDetailFOwnership;

  /// No description provided for @adminMemberDetailFPaidOn.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের তারিখ'**
  String get adminMemberDetailFPaidOn;

  /// No description provided for @adminMemberDetailFPaidTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট পরিশোধিত'**
  String get adminMemberDetailFPaidTotal;

  /// No description provided for @adminMemberDetailFPermanentAddress.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা'**
  String get adminMemberDetailFPermanentAddress;

  /// No description provided for @adminMemberDetailFPresentAddress.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানা'**
  String get adminMemberDetailFPresentAddress;

  /// No description provided for @adminMemberDetailFReceiptNo.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নং'**
  String get adminMemberDetailFReceiptNo;

  /// No description provided for @adminMemberDetailFRejectionReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get adminMemberDetailFRejectionReason;

  /// No description provided for @adminMemberDetailFReviewedAt.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার তারিখ'**
  String get adminMemberDetailFReviewedAt;

  /// No description provided for @adminMemberDetailFUpdated.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ হালনাগাদ'**
  String get adminMemberDetailFUpdated;

  /// No description provided for @adminMemberDetailFUrgentContact.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get adminMemberDetailFUrgentContact;

  /// No description provided for @adminMemberDetailFullyPaid.
  ///
  /// In bn, this message translates to:
  /// **'সম্পূর্ণ পরিশোধিত'**
  String get adminMemberDetailFullyPaid;

  /// No description provided for @adminMemberDetailLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের তথ্য লোড করা যায়নি।'**
  String get adminMemberDetailLoadFailed;

  /// No description provided for @adminMemberDetailMemberPhoto.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get adminMemberDetailMemberPhoto;

  /// No description provided for @adminMemberDetailMonthsOverdue.
  ///
  /// In bn, this message translates to:
  /// **'মাস বকেয়া'**
  String get adminMemberDetailMonthsOverdue;

  /// No description provided for @adminMemberDetailNoAudit.
  ///
  /// In bn, this message translates to:
  /// **'কোনো অডিট এন্ট্রি নেই।'**
  String get adminMemberDetailNoAudit;

  /// No description provided for @adminMemberDetailNoInstallments.
  ///
  /// In bn, this message translates to:
  /// **'কোনো কিস্তি নেই।'**
  String get adminMemberDetailNoInstallments;

  /// No description provided for @adminMemberDetailNoNominees.
  ///
  /// In bn, this message translates to:
  /// **'কোনো মনোনীত ব্যক্তি নেই।'**
  String get adminMemberDetailNoNominees;

  /// No description provided for @adminMemberDetailNoPicnic.
  ///
  /// In bn, this message translates to:
  /// **'কোনো পিকনিক পরিশোধ নেই।'**
  String get adminMemberDetailNoPicnic;

  /// No description provided for @adminMemberDetailNoProperties.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সম্পত্তি নেই।'**
  String get adminMemberDetailNoProperties;

  /// No description provided for @adminMemberDetailOpenInstallments.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি ব্যবস্থাপনা'**
  String get adminMemberDetailOpenInstallments;

  /// No description provided for @adminMemberDetailPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get adminMemberDetailPaid;

  /// No description provided for @adminMemberDetailReceiptPhoto.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রশিদ'**
  String get adminMemberDetailReceiptPhoto;

  /// No description provided for @adminMemberDetailSectionsAudit.
  ///
  /// In bn, this message translates to:
  /// **'অডিট ট্রেইল'**
  String get adminMemberDetailSectionsAudit;

  /// No description provided for @adminMemberDetailSectionsContact.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ'**
  String get adminMemberDetailSectionsContact;

  /// No description provided for @adminMemberDetailSectionsDocuments.
  ///
  /// In bn, this message translates to:
  /// **'ডকুমেন্ট'**
  String get adminMemberDetailSectionsDocuments;

  /// No description provided for @adminMemberDetailSectionsFees.
  ///
  /// In bn, this message translates to:
  /// **'ফি ও চাঁদা'**
  String get adminMemberDetailSectionsFees;

  /// No description provided for @adminMemberDetailSectionsIdentity.
  ///
  /// In bn, this message translates to:
  /// **'পরিচয়'**
  String get adminMemberDetailSectionsIdentity;

  /// No description provided for @adminMemberDetailSectionsInstallments.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি'**
  String get adminMemberDetailSectionsInstallments;

  /// No description provided for @adminMemberDetailSectionsMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের অবস্থা'**
  String get adminMemberDetailSectionsMembership;

  /// No description provided for @adminMemberDetailSectionsNominees.
  ///
  /// In bn, this message translates to:
  /// **'মনোনীত ব্যক্তি'**
  String get adminMemberDetailSectionsNominees;

  /// No description provided for @adminMemberDetailSectionsPicnic.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক পরিশোধ'**
  String get adminMemberDetailSectionsPicnic;

  /// No description provided for @adminMemberDetailSectionsProperty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get adminMemberDetailSectionsProperty;

  /// No description provided for @adminMemberDetailSignature.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর'**
  String get adminMemberDetailSignature;

  /// No description provided for @adminMemberDetailTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের বিস্তারিত'**
  String get adminMemberDetailTitle;

  /// No description provided for @adminMembersListDeleteMemberTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য মুছে ফেলুন'**
  String get adminMembersListDeleteMemberTitle;

  /// No description provided for @adminMembersListDeleteModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলুন'**
  String get adminMembersListDeleteModalConfirmLabel;

  /// No description provided for @adminMembersListDeleteModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'এর সদস্য রেকর্ড স্থায়ীভাবে মুছে যাবে। এই কাজটি পূর্বাবস্থায় ফেরানো যাবে না।'**
  String get adminMembersListDeleteModalMessageSuffix;

  /// No description provided for @adminMembersListDeleteModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ড মুছে ফেলুন?'**
  String get adminMembersListDeleteModalTitle;

  /// No description provided for @adminMembersListErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য তালিকা লোড করা যায়নি।'**
  String get adminMembersListErrorsLoadFailed;

  /// No description provided for @adminMembersListFullyPaid.
  ///
  /// In bn, this message translates to:
  /// **'সম্পূর্ণ পরিশোধিত'**
  String get adminMembersListFullyPaid;

  /// No description provided for @adminMembersListNoMembers.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সদস্য পাওয়া যায়নি।'**
  String get adminMembersListNoMembers;

  /// No description provided for @adminMembersListResetModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট ও ইমেইল'**
  String get adminMembersListResetModalConfirmLabel;

  /// No description provided for @adminMembersListResetModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'এর লগইন পাসওয়ার্ড রিসেট করা হবে এবং নতুন পাসওয়ার্ড সদস্যের নিবন্ধিত ইমেইলে পাঠানো হবে।'**
  String get adminMembersListResetModalMessageSuffix;

  /// No description provided for @adminMembersListResetModalSuccessMessage.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড সফলভাবে রিসেট হয়েছে। নতুন পাসওয়ার্ড {name}-এর নিবন্ধিত ইমেইলে পাঠানো হয়েছে।'**
  String adminMembersListResetModalSuccessMessage(Object name);

  /// No description provided for @adminMembersListResetModalSuccessNoEmail.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড রিসেট সফল হয়েছে, তবে ইমেইল পাঠানো যায়নি। অনুগ্রহ করে সরাসরি সদস্যকে এই অস্থায়ী পাসওয়ার্ড জানিয়ে দিন:'**
  String get adminMembersListResetModalSuccessNoEmail;

  /// No description provided for @adminMembersListResetModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড রিসেট করবেন?'**
  String get adminMembersListResetModalTitle;

  /// No description provided for @adminMembersListResetPasswordTitle.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড রিসেট করে নতুন তথ্য ইমেইল করুন'**
  String get adminMembersListResetPasswordTitle;

  /// No description provided for @adminMembersListSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের তথ্য ও চাঁদার অবস্থা দেখুন'**
  String get adminMembersListSubtitle;

  /// No description provided for @adminMembersListTableHeadersContributionStatus.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার অবস্থা'**
  String get adminMembersListTableHeadersContributionStatus;

  /// No description provided for @adminMembersListTableHeadersMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get adminMembersListTableHeadersMobile;

  /// No description provided for @adminMembersListTitle.
  ///
  /// In bn, this message translates to:
  /// **'সকল সদস্য'**
  String get adminMembersListTitle;

  /// No description provided for @adminMembersListViewDetailsTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের বিস্তারিত দেখুন'**
  String get adminMembersListViewDetailsTitle;

  /// No description provided for @adminNoticesCreate.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নোটিশ'**
  String get adminNoticesCreate;

  /// No description provided for @adminNoticesCreateFirst.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রথম নোটিশ তৈরি করুন'**
  String get adminNoticesCreateFirst;

  /// No description provided for @adminNoticesDeleteModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get adminNoticesDeleteModalConfirmLabel;

  /// No description provided for @adminNoticesDeleteModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ীভাবে মুছে ফেলা হবে।'**
  String get adminNoticesDeleteModalMessageSuffix;

  /// No description provided for @adminNoticesDeleteModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ মুছুন'**
  String get adminNoticesDeleteModalTitle;

  /// No description provided for @adminNoticesEmptyHelper.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত ও খসড়া নোটিশ এখানে দেখা যাবে।'**
  String get adminNoticesEmptyHelper;

  /// No description provided for @adminNoticesErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ লোড করা যায়নি।'**
  String get adminNoticesErrorsLoadFailed;

  /// No description provided for @adminNoticesErrorsSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ সংরক্ষণ করা যায়নি।'**
  String get adminNoticesErrorsSaveFailed;

  /// No description provided for @adminNoticesFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminNoticesFiltersAll;

  /// No description provided for @adminNoticesFiltersAllCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব ক্যাটাগরি'**
  String get adminNoticesFiltersAllCategories;

  /// No description provided for @adminNoticesFiltersCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি ফিল্টার'**
  String get adminNoticesFiltersCategory;

  /// No description provided for @adminNoticesFiltersDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get adminNoticesFiltersDraft;

  /// No description provided for @adminNoticesFiltersPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminNoticesFiltersPublished;

  /// No description provided for @adminNoticesFormBody.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get adminNoticesFormBody;

  /// No description provided for @adminNoticesFormCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি'**
  String get adminNoticesFormCategory;

  /// No description provided for @adminNoticesFormCreate.
  ///
  /// In bn, this message translates to:
  /// **'তৈরি করুন'**
  String get adminNoticesFormCreate;

  /// No description provided for @adminNoticesFormCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নোটিশ'**
  String get adminNoticesFormCreateTitle;

  /// No description provided for @adminNoticesFormEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ সম্পাদনা'**
  String get adminNoticesFormEditTitle;

  /// No description provided for @adminNoticesFormMembersOnly.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সদস্যদের জন্য (সর্বসাধারণের তালিকায় দেখা যাবে না)'**
  String get adminNoticesFormMembersOnly;

  /// No description provided for @adminNoticesFormNoCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি নেই'**
  String get adminNoticesFormNoCategory;

  /// No description provided for @adminNoticesFormPublishAt.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশের সময়'**
  String get adminNoticesFormPublishAt;

  /// No description provided for @adminNoticesFormPublishAtHint.
  ///
  /// In bn, this message translates to:
  /// **'ঐচ্ছিক। নির্ধারিত সময় না আসা পর্যন্ত সময়নির্ধারিত নোটিশ লুকানো থাকে।'**
  String get adminNoticesFormPublishAtHint;

  /// No description provided for @adminNoticesFormPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminNoticesFormPublished;

  /// No description provided for @adminNoticesFormTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get adminNoticesFormTitle;

  /// No description provided for @adminNoticesMembersOnlyBadge.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সদস্যদের জন্য'**
  String get adminNoticesMembersOnlyBadge;

  /// No description provided for @adminNoticesNoItems.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো নোটিশ নেই।'**
  String get adminNoticesNoItems;

  /// No description provided for @adminNoticesPublish.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ করুন'**
  String get adminNoticesPublish;

  /// No description provided for @adminNoticesStatusDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get adminNoticesStatusDraft;

  /// No description provided for @adminNoticesStatusPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get adminNoticesStatusPublished;

  /// No description provided for @adminNoticesStatusScheduled.
  ///
  /// In bn, this message translates to:
  /// **'সময়নির্ধারিত'**
  String get adminNoticesStatusScheduled;

  /// No description provided for @adminNoticesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য ও দর্শকদের জন্য নোটিশ লিখে প্রকাশ করুন'**
  String get adminNoticesSubtitle;

  /// No description provided for @adminNoticesTitle.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ'**
  String get adminNoticesTitle;

  /// No description provided for @adminNoticesUnpublish.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ বন্ধ করুন'**
  String get adminNoticesUnpublish;

  /// No description provided for @adminPaymentVerificationsApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get adminPaymentVerificationsApprove;

  /// No description provided for @adminPaymentVerificationsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ তালিকা লোড করা যায়নি।'**
  String get adminPaymentVerificationsLoadError;

  /// No description provided for @adminPaymentVerificationsMethod.
  ///
  /// In bn, this message translates to:
  /// **'মাধ্যম'**
  String get adminPaymentVerificationsMethod;

  /// No description provided for @adminPaymentVerificationsPaidOn.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের তারিখ'**
  String get adminPaymentVerificationsPaidOn;

  /// No description provided for @adminPaymentVerificationsReason.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যকে দেখানো কারণ'**
  String get adminPaymentVerificationsReason;

  /// No description provided for @adminPaymentVerificationsReasonPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন bKash স্টেটমেন্টে ট্রানজেকশন আইডি পাওয়া যায়নি'**
  String get adminPaymentVerificationsReasonPlaceholder;

  /// No description provided for @adminPaymentVerificationsReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminPaymentVerificationsReject;

  /// No description provided for @adminPaymentVerificationsRejectTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ বাতিল'**
  String get adminPaymentVerificationsRejectTitle;

  /// No description provided for @adminPaymentVerificationsSender.
  ///
  /// In bn, this message translates to:
  /// **'প্রেরক'**
  String get adminPaymentVerificationsSender;

  /// No description provided for @adminPaymentVerificationsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের জমা দেওয়া চাঁদা পরিশোধ অ্যাকাউন্ট স্টেটমেন্টের সাথে মিলিয়ে যাচাই করুন।'**
  String get adminPaymentVerificationsSubtitle;

  /// No description provided for @adminPaymentVerificationsTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট যাচাই'**
  String get adminPaymentVerificationsTitle;

  /// No description provided for @adminPaymentVerificationsViewProof.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ দেখুন'**
  String get adminPaymentVerificationsViewProof;

  /// No description provided for @adminPicnicPaymentsDateFrom.
  ///
  /// In bn, this message translates to:
  /// **'থেকে'**
  String get adminPicnicPaymentsDateFrom;

  /// No description provided for @adminPicnicPaymentsDateTo.
  ///
  /// In bn, this message translates to:
  /// **'পর্যন্ত'**
  String get adminPicnicPaymentsDateTo;

  /// No description provided for @adminPicnicPaymentsHeadsColumn.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত জন'**
  String get adminPicnicPaymentsHeadsColumn;

  /// No description provided for @adminPicnicPaymentsReceiptColumn.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নম্বর'**
  String get adminPicnicPaymentsReceiptColumn;

  /// No description provided for @adminPropertyRequestsActionsAdd.
  ///
  /// In bn, this message translates to:
  /// **'সংযোজন'**
  String get adminPropertyRequestsActionsAdd;

  /// No description provided for @adminPropertyRequestsActionsDelete.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলা'**
  String get adminPropertyRequestsActionsDelete;

  /// No description provided for @adminPropertyRequestsActionsEdit.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধন'**
  String get adminPropertyRequestsActionsEdit;

  /// No description provided for @adminPropertyRequestsApproveButton.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get adminPropertyRequestsApproveButton;

  /// No description provided for @adminPropertyRequestsApproveModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন করুন'**
  String get adminPropertyRequestsApproveModalConfirmLabel;

  /// No description provided for @adminPropertyRequestsApproveModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের তথ্যে প্রয়োগ করা হবে।'**
  String get adminPropertyRequestsApproveModalMessageSuffix;

  /// No description provided for @adminPropertyRequestsApproveModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ অনুমোদন'**
  String get adminPropertyRequestsApproveModalTitle;

  /// No description provided for @adminPropertyRequestsCancelButton.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminPropertyRequestsCancelButton;

  /// No description provided for @adminPropertyRequestsCancelModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ বাতিল করুন'**
  String get adminPropertyRequestsCancelModalConfirmLabel;

  /// No description provided for @adminPropertyRequestsCancelModalMessageSuffix.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করা হবে।'**
  String get adminPropertyRequestsCancelModalMessageSuffix;

  /// No description provided for @adminPropertyRequestsCancelModalPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ লিখুন...'**
  String get adminPropertyRequestsCancelModalPlaceholder;

  /// No description provided for @adminPropertyRequestsCancelModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ বাতিল'**
  String get adminPropertyRequestsCancelModalTitle;

  /// No description provided for @adminPropertyRequestsCancelReasonLabel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get adminPropertyRequestsCancelReasonLabel;

  /// No description provided for @adminPropertyRequestsDeleteRequestNote.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য এই সম্পত্তিটি মুছে ফেলার অনুরোধ করেছেন।'**
  String get adminPropertyRequestsDeleteRequestNote;

  /// No description provided for @adminPropertyRequestsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা লোড করা যায়নি।'**
  String get adminPropertyRequestsErrorsLoadFailed;

  /// No description provided for @adminPropertyRequestsErrorsReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করতে কারণ দিতে হবে।'**
  String get adminPropertyRequestsErrorsReasonRequired;

  /// No description provided for @adminPropertyRequestsNoRequests.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সম্পত্তি সংক্রান্ত অনুরোধ পাওয়া যায়নি'**
  String get adminPropertyRequestsNoRequests;

  /// No description provided for @adminPropertyRequestsStatusLabelsAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminPropertyRequestsStatusLabelsAll;

  /// No description provided for @adminPropertyRequestsStatusLabelsApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get adminPropertyRequestsStatusLabelsApproved;

  /// No description provided for @adminPropertyRequestsStatusLabelsCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminPropertyRequestsStatusLabelsCancelled;

  /// No description provided for @adminPropertyRequestsStatusLabelsPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get adminPropertyRequestsStatusLabelsPending;

  /// No description provided for @adminPropertyRequestsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের সম্পত্তি সংযোজন, সংশোধন বা মুছে ফেলার অনুরোধ পর্যালোচনা করুন'**
  String get adminPropertyRequestsSubtitle;

  /// No description provided for @adminPropertyRequestsTableHeadersAction.
  ///
  /// In bn, this message translates to:
  /// **'কার্য'**
  String get adminPropertyRequestsTableHeadersAction;

  /// No description provided for @adminPropertyRequestsTableHeadersDate.
  ///
  /// In bn, this message translates to:
  /// **'জমাদান'**
  String get adminPropertyRequestsTableHeadersDate;

  /// No description provided for @adminPropertyRequestsTableHeadersProperty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get adminPropertyRequestsTableHeadersProperty;

  /// No description provided for @adminPropertyRequestsTableHeadersReference.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স'**
  String get adminPropertyRequestsTableHeadersReference;

  /// No description provided for @adminPropertyRequestsTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংক্রান্ত অনুরোধ'**
  String get adminPropertyRequestsTitle;

  /// No description provided for @adminRoadmapAdd.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পরিকল্পনা'**
  String get adminRoadmapAdd;

  /// No description provided for @adminRoadmapAddHere.
  ///
  /// In bn, this message translates to:
  /// **'যোগ করুন'**
  String get adminRoadmapAddHere;

  /// No description provided for @adminRoadmapArchiveButton.
  ///
  /// In bn, this message translates to:
  /// **'চক্র আর্কাইভ'**
  String get adminRoadmapArchiveButton;

  /// No description provided for @adminRoadmapArchiveConfirm.
  ///
  /// In bn, this message translates to:
  /// **'আর্কাইভ করুন'**
  String get adminRoadmapArchiveConfirm;

  /// No description provided for @adminRoadmapArchiveCycleSummary.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {done}টি সম্পন্ন'**
  String adminRoadmapArchiveCycleSummary(Object done, Object total);

  /// No description provided for @adminRoadmapArchiveDone.
  ///
  /// In bn, this message translates to:
  /// **'{n}টি পরিকল্পনা আর্কাইভ করা হয়েছে।'**
  String adminRoadmapArchiveDone(Object n);

  /// No description provided for @adminRoadmapArchiveEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো চক্র আর্কাইভ করা হয়নি।'**
  String get adminRoadmapArchiveEmpty;

  /// No description provided for @adminRoadmapArchiveHistory.
  ///
  /// In bn, this message translates to:
  /// **'আর্কাইভ করা চক্র'**
  String get adminRoadmapArchiveHistory;

  /// No description provided for @adminRoadmapArchiveMessage.
  ///
  /// In bn, this message translates to:
  /// **'আর্কাইভ করা পরিকল্পনা সদস্যদের পেজ থেকে সরে যাবে, তবে ইতিহাসে সংরক্ষিত থাকবে।'**
  String get adminRoadmapArchiveMessage;

  /// No description provided for @adminRoadmapArchiveOnlyDone.
  ///
  /// In bn, this message translates to:
  /// **'শুধু সম্পন্ন পরিকল্পনা আর্কাইভ করুন (বাকিগুলো নতুন চক্রে থাকবে)'**
  String get adminRoadmapArchiveOnlyDone;

  /// No description provided for @adminRoadmapArchiveTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা চক্র আর্কাইভ করুন'**
  String get adminRoadmapArchiveTitle;

  /// No description provided for @adminRoadmapDeleteTitle.
  ///
  /// In bn, this message translates to:
  /// **'এই পরিকল্পনাটি মুছবেন?'**
  String get adminRoadmapDeleteTitle;

  /// No description provided for @adminRoadmapErrorsGeneric.
  ///
  /// In bn, this message translates to:
  /// **'কাজটি সম্পন্ন করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminRoadmapErrorsGeneric;

  /// No description provided for @adminRoadmapErrorsTextRequired.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনার বিবরণ লিখুন।'**
  String get adminRoadmapErrorsTextRequired;

  /// No description provided for @adminRoadmapFormCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পরিকল্পনা যোগ করুন'**
  String get adminRoadmapFormCreateTitle;

  /// No description provided for @adminRoadmapFormEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা সম্পাদনা'**
  String get adminRoadmapFormEditTitle;

  /// No description provided for @adminRoadmapFormMoveHint.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করলে পরিকল্পনাটি নির্বাচিত সময়সীমার শেষে চলে যাবে।'**
  String get adminRoadmapFormMoveHint;

  /// No description provided for @adminRoadmapFormNote.
  ///
  /// In bn, this message translates to:
  /// **'হালনাগাদ / নোট (ঐচ্ছিক)'**
  String get adminRoadmapFormNote;

  /// No description provided for @adminRoadmapFormNotePlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: বালু ভরাট শুরু হয়েছে, আশা করা হচ্ছে নভেম্বরের মধ্যে শেষ হবে'**
  String get adminRoadmapFormNotePlaceholder;

  /// No description provided for @adminRoadmapFormOwner.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বপ্রাপ্ত (ঐচ্ছিক)'**
  String get adminRoadmapFormOwner;

  /// No description provided for @adminRoadmapFormOwnerPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: সাধারণ সম্পাদক'**
  String get adminRoadmapFormOwnerPlaceholder;

  /// No description provided for @adminRoadmapFormStatus.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get adminRoadmapFormStatus;

  /// No description provided for @adminRoadmapFormTargetDate.
  ///
  /// In bn, this message translates to:
  /// **'লক্ষ্য তারিখ (ঐচ্ছিক)'**
  String get adminRoadmapFormTargetDate;

  /// No description provided for @adminRoadmapFormText.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা'**
  String get adminRoadmapFormText;

  /// No description provided for @adminRoadmapFormTimeframe.
  ///
  /// In bn, this message translates to:
  /// **'সময়সীমা'**
  String get adminRoadmapFormTimeframe;

  /// No description provided for @adminRoadmapMoveDown.
  ///
  /// In bn, this message translates to:
  /// **'নিচে সরান'**
  String get adminRoadmapMoveDown;

  /// No description provided for @adminRoadmapMoveUp.
  ///
  /// In bn, this message translates to:
  /// **'উপরে সরান'**
  String get adminRoadmapMoveUp;

  /// No description provided for @adminRoadmapNotifyOnDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন হলে সদস্যদের নোটিশ পাঠান'**
  String get adminRoadmapNotifyOnDone;

  /// No description provided for @adminRoadmapOverall.
  ///
  /// In bn, this message translates to:
  /// **'মোট {total}টির মধ্যে {done}টি সম্পন্ন'**
  String adminRoadmapOverall(Object done, Object total);

  /// No description provided for @adminRoadmapStatusAria.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা পরিবর্তন'**
  String get adminRoadmapStatusAria;

  /// No description provided for @adminRoadmapSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'স্বল্প, মধ্য ও দীর্ঘমেয়াদি পরিকল্পনা যোগ, সম্পাদনা ও অগ্রগতি হালনাগাদ করুন। প্রতিটি পরিবর্তন অডিট লগে সংরক্ষিত হয়।'**
  String get adminRoadmapSubtitle;

  /// No description provided for @adminRoadmapTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা ব্যবস্থাপনা'**
  String get adminRoadmapTitle;

  /// No description provided for @adminRoadmapViewAsMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের ভিউ'**
  String get adminRoadmapViewAsMember;

  /// No description provided for @adminRoleManagementCreateAdminEmailLabel.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get adminRoleManagementCreateAdminEmailLabel;

  /// No description provided for @adminRoleManagementCreateAdminNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get adminRoleManagementCreateAdminNameLabel;

  /// No description provided for @adminRoleManagementCreateAdminNamePlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get adminRoleManagementCreateAdminNamePlaceholder;

  /// No description provided for @adminRoleManagementCreateAdminPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড'**
  String get adminRoleManagementCreateAdminPasswordLabel;

  /// No description provided for @adminRoleManagementCreateAdminRoleLabel.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা'**
  String get adminRoleManagementCreateAdminRoleLabel;

  /// No description provided for @adminRoleManagementCreateAdminSubmitButton.
  ///
  /// In bn, this message translates to:
  /// **'প্রশাসক তৈরি করুন'**
  String get adminRoleManagementCreateAdminSubmitButton;

  /// No description provided for @adminRoleManagementCreateAdminSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল ও পাসওয়ার্ড দিয়ে একজন নতুন প্রশাসক অ্যাকাউন্ট তৈরি করুন।'**
  String get adminRoleManagementCreateAdminSubtitle;

  /// No description provided for @adminRoleManagementCreateAdminSuccessPrefix.
  ///
  /// In bn, this message translates to:
  /// **'নতুন প্রশাসক তৈরি হয়েছে:'**
  String get adminRoleManagementCreateAdminSuccessPrefix;

  /// No description provided for @adminRoleManagementCreateAdminTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন প্রশাসক তৈরি করুন'**
  String get adminRoleManagementCreateAdminTitle;

  /// No description provided for @adminRoleManagementErrorsAssignRoleFailed.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা নির্ধারণ করা যায়নি।'**
  String get adminRoleManagementErrorsAssignRoleFailed;

  /// No description provided for @adminRoleManagementErrorsCreateUserFailed.
  ///
  /// In bn, this message translates to:
  /// **'নতুন প্রশাসক তৈরি করা যায়নি।'**
  String get adminRoleManagementErrorsCreateUserFailed;

  /// No description provided for @adminRoleManagementErrorsLoadOverridesFailed.
  ///
  /// In bn, this message translates to:
  /// **'স্বতন্ত্র অনুমতি লোড করা যায়নি।'**
  String get adminRoleManagementErrorsLoadOverridesFailed;

  /// No description provided for @adminRoleManagementErrorsLoadPermissionsFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুমতি তালিকা লোড করা যায়নি।'**
  String get adminRoleManagementErrorsLoadPermissionsFailed;

  /// No description provided for @adminRoleManagementErrorsLoadRolesFailed.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা তালিকা লোড করা যায়নি।'**
  String get adminRoleManagementErrorsLoadRolesFailed;

  /// No description provided for @adminRoleManagementErrorsLoadUsersFailed.
  ///
  /// In bn, this message translates to:
  /// **'ব্যবহারকারী তালিকা লোড করা যায়নি।'**
  String get adminRoleManagementErrorsLoadUsersFailed;

  /// No description provided for @adminRoleManagementErrorsSaveChangeFailed.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করা যায়নি।'**
  String get adminRoleManagementErrorsSaveChangeFailed;

  /// No description provided for @adminRoleManagementErrorsSaveOverridesFailed.
  ///
  /// In bn, this message translates to:
  /// **'স্বতন্ত্র অনুমতি সংরক্ষণ করা যায়নি।'**
  String get adminRoleManagementErrorsSaveOverridesFailed;

  /// No description provided for @adminRoleManagementTitle.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা ও অনুমতি ব্যবস্থাপনা'**
  String get adminRoleManagementTitle;

  /// No description provided for @adminRoleManagementUserOverridesApplyButton.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ করুন'**
  String get adminRoleManagementUserOverridesApplyButton;

  /// No description provided for @adminRoleManagementUserOverridesAssignRoleLabel.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা নির্ধারণ করুন'**
  String get adminRoleManagementUserOverridesAssignRoleLabel;

  /// No description provided for @adminRoleManagementUserOverridesGrantOption.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত গ্রান্ট করুন'**
  String get adminRoleManagementUserOverridesGrantOption;

  /// No description provided for @adminRoleManagementUserOverridesNoOverrides.
  ///
  /// In bn, this message translates to:
  /// **'এই ব্যবহারকারীর জন্য কোনো স্বতন্ত্র অনুমতি নেই।'**
  String get adminRoleManagementUserOverridesNoOverrides;

  /// No description provided for @adminRoleManagementUserOverridesPermissionLabel.
  ///
  /// In bn, this message translates to:
  /// **'অনুমতি'**
  String get adminRoleManagementUserOverridesPermissionLabel;

  /// No description provided for @adminRoleManagementUserOverridesRevokeOption.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার করুন'**
  String get adminRoleManagementUserOverridesRevokeOption;

  /// No description provided for @adminRoleManagementUserOverridesSaveRoleButton.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা সংরক্ষণ করুন'**
  String get adminRoleManagementUserOverridesSaveRoleButton;

  /// No description provided for @adminRoleManagementUserOverridesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'একজন নির্দিষ্ট ব্যবহারকারীর জন্য তার ভূমিকার ডিফল্টের বাইরে গিয়ে অতিরিক্ত অনুমতি দিন বা প্রত্যাহার করুন।'**
  String get adminRoleManagementUserOverridesSubtitle;

  /// No description provided for @adminRoleManagementUserOverridesTitle.
  ///
  /// In bn, this message translates to:
  /// **'ব্যবহারকারী-ভিত্তিক ওভাররাইড'**
  String get adminRoleManagementUserOverridesTitle;

  /// No description provided for @adminRoleManagementUserOverridesUserLabel.
  ///
  /// In bn, this message translates to:
  /// **'ব্যবহারকারী'**
  String get adminRoleManagementUserOverridesUserLabel;

  /// No description provided for @adminSocietyCostsCreate.
  ///
  /// In bn, this message translates to:
  /// **'নতুন খরচ'**
  String get adminSocietyCostsCreate;

  /// No description provided for @adminSocietyCostsCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচ লিপিবদ্ধ করুন'**
  String get adminSocietyCostsCreateTitle;

  /// No description provided for @adminSocietyCostsDeleteMessage.
  ///
  /// In bn, this message translates to:
  /// **'খরচ ও তার ভাগ মুছে যাবে। এটি ফিরিয়ে আনা যাবে না।'**
  String get adminSocietyCostsDeleteMessage;

  /// No description provided for @adminSocietyCostsDeleteTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচ মুছুন'**
  String get adminSocietyCostsDeleteTitle;

  /// No description provided for @adminSocietyCostsEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচ সম্পাদনা'**
  String get adminSocietyCostsEditTitle;

  /// No description provided for @adminSocietyCostsEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো খরচ লিপিবদ্ধ হয়নি'**
  String get adminSocietyCostsEmptyState;

  /// No description provided for @adminSocietyCostsErrorsAmountRequired.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যের বেশি পরিমাণ লিখুন।'**
  String get adminSocietyCostsErrorsAmountRequired;

  /// No description provided for @adminSocietyCostsErrorsDateRequired.
  ///
  /// In bn, this message translates to:
  /// **'খরচের তারিখ দিতে হবে।'**
  String get adminSocietyCostsErrorsDateRequired;

  /// No description provided for @adminSocietyCostsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটি খরচ লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminSocietyCostsErrorsLoadFailed;

  /// No description provided for @adminSocietyCostsErrorsPaymentFailed.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রেকর্ড করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminSocietyCostsErrorsPaymentFailed;

  /// No description provided for @adminSocietyCostsErrorsReceiptUploadFailed.
  ///
  /// In bn, this message translates to:
  /// **'খরচ সেভ হয়েছে, কিন্তু রসিদ আপলোড ব্যর্থ হয়েছে। সম্পাদনা থেকে আবার চেষ্টা করুন।'**
  String get adminSocietyCostsErrorsReceiptUploadFailed;

  /// No description provided for @adminSocietyCostsErrorsSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'খরচ সেভ করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminSocietyCostsErrorsSaveFailed;

  /// No description provided for @adminSocietyCostsErrorsSplitPreviewFailed.
  ///
  /// In bn, this message translates to:
  /// **'ভাগের প্রিভিউ হিসাব করা যায়নি।'**
  String get adminSocietyCostsErrorsSplitPreviewFailed;

  /// No description provided for @adminSocietyCostsErrorsTitleRequired.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম দিতে হবে।'**
  String get adminSocietyCostsErrorsTitleRequired;

  /// No description provided for @adminSocietyCostsExportCsv.
  ///
  /// In bn, this message translates to:
  /// **'CSV এক্সপোর্ট'**
  String get adminSocietyCostsExportCsv;

  /// No description provided for @adminSocietyCostsFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminSocietyCostsFiltersAll;

  /// No description provided for @adminSocietyCostsFiltersAllCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব ক্যাটাগরি'**
  String get adminSocietyCostsFiltersAllCategories;

  /// No description provided for @adminSocietyCostsFiltersAllSources.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminSocietyCostsFiltersAllSources;

  /// No description provided for @adminSocietyCostsFiltersBilled.
  ///
  /// In bn, this message translates to:
  /// **'বিলিং অবস্থা'**
  String get adminSocietyCostsFiltersBilled;

  /// No description provided for @adminSocietyCostsFiltersBilledOnly.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের বিল করা'**
  String get adminSocietyCostsFiltersBilledOnly;

  /// No description provided for @adminSocietyCostsFiltersCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি'**
  String get adminSocietyCostsFiltersCategory;

  /// No description provided for @adminSocietyCostsFiltersReset.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট'**
  String get adminSocietyCostsFiltersReset;

  /// No description provided for @adminSocietyCostsFiltersSearch.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজুন'**
  String get adminSocietyCostsFiltersSearch;

  /// No description provided for @adminSocietyCostsFiltersSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম দিয়ে খুঁজুন…'**
  String get adminSocietyCostsFiltersSearchPlaceholder;

  /// No description provided for @adminSocietyCostsFiltersSource.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট সোর্স'**
  String get adminSocietyCostsFiltersSource;

  /// No description provided for @adminSocietyCostsFiltersUnbilledOnly.
  ///
  /// In bn, this message translates to:
  /// **'বিল করা হয়নি'**
  String get adminSocietyCostsFiltersUnbilledOnly;

  /// No description provided for @adminSocietyCostsFormAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ (৳)'**
  String get adminSocietyCostsFormAmount;

  /// No description provided for @adminSocietyCostsFormCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি'**
  String get adminSocietyCostsFormCategory;

  /// No description provided for @adminSocietyCostsFormDate.
  ///
  /// In bn, this message translates to:
  /// **'খরচের তারিখ'**
  String get adminSocietyCostsFormDate;

  /// No description provided for @adminSocietyCostsFormDescription.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ'**
  String get adminSocietyCostsFormDescription;

  /// No description provided for @adminSocietyCostsFormNoCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি নেই'**
  String get adminSocietyCostsFormNoCategory;

  /// No description provided for @adminSocietyCostsFormNotes.
  ///
  /// In bn, this message translates to:
  /// **'নোট'**
  String get adminSocietyCostsFormNotes;

  /// No description provided for @adminSocietyCostsFormReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ (ছবি/PDF)'**
  String get adminSocietyCostsFormReceipt;

  /// No description provided for @adminSocietyCostsFormSource.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ সূত্র'**
  String get adminSocietyCostsFormSource;

  /// No description provided for @adminSocietyCostsFormTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get adminSocietyCostsFormTitle;

  /// No description provided for @adminSocietyCostsNotBilled.
  ///
  /// In bn, this message translates to:
  /// **'বিল করা হয়নি'**
  String get adminSocietyCostsNotBilled;

  /// No description provided for @adminSocietyCostsPaymentAmount.
  ///
  /// In bn, this message translates to:
  /// **'এখন পরিশোধিত পরিমাণ (৳)'**
  String get adminSocietyCostsPaymentAmount;

  /// No description provided for @adminSocietyCostsPaymentRemaining.
  ///
  /// In bn, this message translates to:
  /// **'বাকি'**
  String get adminSocietyCostsPaymentRemaining;

  /// No description provided for @adminSocietyCostsPaymentTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রেকর্ড করুন'**
  String get adminSocietyCostsPaymentTitle;

  /// No description provided for @adminSocietyCostsRecordPayment.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রেকর্ড করুন'**
  String get adminSocietyCostsRecordPayment;

  /// No description provided for @adminSocietyCostsShareStatusPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get adminSocietyCostsShareStatusPaid;

  /// No description provided for @adminSocietyCostsShareStatusPartial.
  ///
  /// In bn, this message translates to:
  /// **'আংশিক'**
  String get adminSocietyCostsShareStatusPartial;

  /// No description provided for @adminSocietyCostsShareStatusUnpaid.
  ///
  /// In bn, this message translates to:
  /// **'অনাদায়ী'**
  String get adminSocietyCostsShareStatusUnpaid;

  /// No description provided for @adminSocietyCostsSourceMemberBilled.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের কাছে বিল'**
  String get adminSocietyCostsSourceMemberBilled;

  /// No description provided for @adminSocietyCostsSourceSocietyFund.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটি ফান্ড'**
  String get adminSocietyCostsSourceSocietyFund;

  /// No description provided for @adminSocietyCostsSplitConfirm.
  ///
  /// In bn, this message translates to:
  /// **'ভাগ নিশ্চিত করুন'**
  String get adminSocietyCostsSplitConfirm;

  /// No description provided for @adminSocietyCostsSplitMismatchWarning.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণগুলো খরচের মোটের সাথে মিলছে না। ঠিক করুন, অথবা এভাবেই সেভ করতে ওভাররাইড নিশ্চিত করুন।'**
  String get adminSocietyCostsSplitMismatchWarning;

  /// No description provided for @adminSocietyCostsSplitNoMembers.
  ///
  /// In bn, this message translates to:
  /// **'ভাগ করার মতো কোনো সক্রিয় সদস্য নেই।'**
  String get adminSocietyCostsSplitNoMembers;

  /// No description provided for @adminSocietyCostsSplitRunningTotal.
  ///
  /// In bn, this message translates to:
  /// **'চলতি মোট'**
  String get adminSocietyCostsSplitRunningTotal;

  /// No description provided for @adminSocietyCostsSplitSummaryLine.
  ///
  /// In bn, this message translates to:
  /// **'{total} সক্রিয় সদস্যদের মধ্যে ভাগ হচ্ছে ({method})'**
  String adminSocietyCostsSplitSummaryLine(Object method, Object total);

  /// No description provided for @adminSocietyCostsSplitTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচ ভাগ করুন'**
  String get adminSocietyCostsSplitTitle;

  /// No description provided for @adminSocietyCostsSplitAction.
  ///
  /// In bn, this message translates to:
  /// **'ভাগ করুন'**
  String get adminSocietyCostsSplitAction;

  /// No description provided for @adminSocietyCostsSplitMethodByLandQuantity.
  ///
  /// In bn, this message translates to:
  /// **'জমির পরিমাণ অনুযায়ী'**
  String get adminSocietyCostsSplitMethodByLandQuantity;

  /// No description provided for @adminSocietyCostsSplitMethodEqual.
  ///
  /// In bn, this message translates to:
  /// **'সমান ভাগ'**
  String get adminSocietyCostsSplitMethodEqual;

  /// No description provided for @adminSocietyCostsSplitMethodManual.
  ///
  /// In bn, this message translates to:
  /// **'ম্যানুয়াল'**
  String get adminSocietyCostsSplitMethodManual;

  /// No description provided for @adminSocietyCostsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটির প্রতিটি খরচ লিপিবদ্ধ করুন, প্রয়োজনে সদস্যদের মধ্যে ভাগ করুন'**
  String get adminSocietyCostsSubtitle;

  /// No description provided for @adminSocietyCostsSummaryOutstanding.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের বকেয়া'**
  String get adminSocietyCostsSummaryOutstanding;

  /// No description provided for @adminSocietyCostsSummarySocietyFund.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটি ফান্ড থেকে'**
  String get adminSocietyCostsSummarySocietyFund;

  /// No description provided for @adminSocietyCostsSummaryTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট খরচ'**
  String get adminSocietyCostsSummaryTotal;

  /// No description provided for @adminSocietyCostsTableAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ'**
  String get adminSocietyCostsTableAmount;

  /// No description provided for @adminSocietyCostsTableCategory.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাটাগরি'**
  String get adminSocietyCostsTableCategory;

  /// No description provided for @adminSocietyCostsTableDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get adminSocietyCostsTableDate;

  /// No description provided for @adminSocietyCostsTableSource.
  ///
  /// In bn, this message translates to:
  /// **'সোর্স'**
  String get adminSocietyCostsTableSource;

  /// No description provided for @adminSocietyCostsTableSplit.
  ///
  /// In bn, this message translates to:
  /// **'ভাগ'**
  String get adminSocietyCostsTableSplit;

  /// No description provided for @adminSocietyCostsTableTitle.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get adminSocietyCostsTableTitle;

  /// No description provided for @adminSocietyCostsTitle.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটি খরচ'**
  String get adminSocietyCostsTitle;

  /// No description provided for @adminSocietyCostsViewReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ দেখুন'**
  String get adminSocietyCostsViewReceipt;

  /// No description provided for @adminStatusLabelsAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminStatusLabelsAll;

  /// No description provided for @adminStatusLabelsApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get adminStatusLabelsApproved;

  /// No description provided for @adminStatusLabelsPending.
  ///
  /// In bn, this message translates to:
  /// **'বিচারাধীন'**
  String get adminStatusLabelsPending;

  /// No description provided for @adminStatusLabelsRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get adminStatusLabelsRejected;

  /// No description provided for @adminSubmissionDetailApplicableDocs.
  ///
  /// In bn, this message translates to:
  /// **'প্রযোজ্য দলিল'**
  String get adminSubmissionDetailApplicableDocs;

  /// No description provided for @adminSubmissionDetailApproveButton.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন করুন'**
  String get adminSubmissionDetailApproveButton;

  /// No description provided for @adminSubmissionDetailApproveModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন অনুমোদন করুন'**
  String get adminSubmissionDetailApproveModalTitle;

  /// No description provided for @adminSubmissionDetailAttachments.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্তি'**
  String get adminSubmissionDetailAttachments;

  /// No description provided for @adminSubmissionDetailCurrentAddress.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানা'**
  String get adminSubmissionDetailCurrentAddress;

  /// No description provided for @adminSubmissionDetailErrorsDownloadFailed.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলব্যর্থ হয়েছে। ফাইলটি সার্ভারে নেই বা নেটওয়ার্কে সমস্যা হয়েছে।'**
  String get adminSubmissionDetailErrorsDownloadFailed;

  /// No description provided for @adminSubmissionDetailErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের তথ্য পাওয়া যায়নি।'**
  String get adminSubmissionDetailErrorsLoadFailed;

  /// No description provided for @adminSubmissionDetailErrorsRejectEmailFailed.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত হয়েছে, কিন্তু ইমেইল পাঠানো যায়নি।'**
  String get adminSubmissionDetailErrorsRejectEmailFailed;

  /// No description provided for @adminSubmissionDetailFieldLabelsDagNoCs.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং (সিএস)'**
  String get adminSubmissionDetailFieldLabelsDagNoCs;

  /// No description provided for @adminSubmissionDetailFieldLabelsDagNoRs.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং (আরএস)'**
  String get adminSubmissionDetailFieldLabelsDagNoRs;

  /// No description provided for @adminSubmissionDetailFieldLabelsHoldingNumber.
  ///
  /// In bn, this message translates to:
  /// **'হোল্ডিং নং'**
  String get adminSubmissionDetailFieldLabelsHoldingNumber;

  /// No description provided for @adminSubmissionDetailFieldLabelsKhatianNo.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get adminSubmissionDetailFieldLabelsKhatianNo;

  /// No description provided for @adminSubmissionDetailFieldLabelsLandQuantity.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ (শতাংশ)'**
  String get adminSubmissionDetailFieldLabelsLandQuantity;

  /// No description provided for @adminSubmissionDetailFieldLabelsMyShareQuantity.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ (শতাংশ)'**
  String get adminSubmissionDetailFieldLabelsMyShareQuantity;

  /// No description provided for @adminSubmissionDetailFieldLabelsNid.
  ///
  /// In bn, this message translates to:
  /// **'NID'**
  String get adminSubmissionDetailFieldLabelsNid;

  /// No description provided for @adminSubmissionDetailFieldLabelsOwnership.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা'**
  String get adminSubmissionDetailFieldLabelsOwnership;

  /// No description provided for @adminSubmissionDetailFieldLabelsPercentage.
  ///
  /// In bn, this message translates to:
  /// **'শতাংশ'**
  String get adminSubmissionDetailFieldLabelsPercentage;

  /// No description provided for @adminSubmissionDetailFieldLabelsType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get adminSubmissionDetailFieldLabelsType;

  /// No description provided for @adminSubmissionDetailFieldsAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get adminSubmissionDetailFieldsAddress;

  /// No description provided for @adminSubmissionDetailFieldsAdmissionFee.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি'**
  String get adminSubmissionDetailFieldsAdmissionFee;

  /// No description provided for @adminSubmissionDetailFieldsDob.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get adminSubmissionDetailFieldsDob;

  /// No description provided for @adminSubmissionDetailFieldsEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get adminSubmissionDetailFieldsEmail;

  /// No description provided for @adminSubmissionDetailFieldsFatherOrHusband.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী'**
  String get adminSubmissionDetailFieldsFatherOrHusband;

  /// No description provided for @adminSubmissionDetailFieldsGender.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get adminSubmissionDetailFieldsGender;

  /// No description provided for @adminSubmissionDetailFieldsMemberPhoto.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get adminSubmissionDetailFieldsMemberPhoto;

  /// No description provided for @adminSubmissionDetailFieldsMemberSignature.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের স্বাক্ষর'**
  String get adminSubmissionDetailFieldsMemberSignature;

  /// No description provided for @adminSubmissionDetailFieldsMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get adminSubmissionDetailFieldsMobile;

  /// No description provided for @adminSubmissionDetailFieldsMother.
  ///
  /// In bn, this message translates to:
  /// **'মাতা'**
  String get adminSubmissionDetailFieldsMother;

  /// No description provided for @adminSubmissionDetailFieldsName.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get adminSubmissionDetailFieldsName;

  /// No description provided for @adminSubmissionDetailFieldsNationality.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয়তা'**
  String get adminSubmissionDetailFieldsNationality;

  /// No description provided for @adminSubmissionDetailFieldsOccupation.
  ///
  /// In bn, this message translates to:
  /// **'পেশা'**
  String get adminSubmissionDetailFieldsOccupation;

  /// No description provided for @adminSubmissionDetailFieldsPaymentMethod.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট মাধ্যম'**
  String get adminSubmissionDetailFieldsPaymentMethod;

  /// No description provided for @adminSubmissionDetailFieldsReceiptNo.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নং'**
  String get adminSubmissionDetailFieldsReceiptNo;

  /// No description provided for @adminSubmissionDetailFieldsReceiptPhoto.
  ///
  /// In bn, this message translates to:
  /// **'রশিদের ছবি'**
  String get adminSubmissionDetailFieldsReceiptPhoto;

  /// No description provided for @adminSubmissionDetailFieldsRejectionReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get adminSubmissionDetailFieldsRejectionReason;

  /// No description provided for @adminSubmissionDetailFieldsRelation.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্ক'**
  String get adminSubmissionDetailFieldsRelation;

  /// No description provided for @adminSubmissionDetailFieldsSubscription.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা'**
  String get adminSubmissionDetailFieldsSubscription;

  /// No description provided for @adminSubmissionDetailFileMissing.
  ///
  /// In bn, this message translates to:
  /// **'ফাইলটি সার্ভারে পাওয়া যায়নি। অনুগ্রহ করে আবার আপলোড করুন।'**
  String get adminSubmissionDetailFileMissing;

  /// No description provided for @adminSubmissionDetailJointOwnerCountLabel.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিকগণের সংখ্যা'**
  String get adminSubmissionDetailJointOwnerCountLabel;

  /// No description provided for @adminSubmissionDetailNoApplicableDocs.
  ///
  /// In bn, this message translates to:
  /// **'কোনো দলিল সংযুক্ত নেই।'**
  String get adminSubmissionDetailNoApplicableDocs;

  /// No description provided for @adminSubmissionDetailNoAttachment.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্ত নেই'**
  String get adminSubmissionDetailNoAttachment;

  /// No description provided for @adminSubmissionDetailNoNominees.
  ///
  /// In bn, this message translates to:
  /// **'কোনো মনোনীত ব্যক্তির তথ্য দেওয়া হয়নি।'**
  String get adminSubmissionDetailNoNominees;

  /// No description provided for @adminSubmissionDetailNoProperties.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সম্পত্তির তথ্য দেওয়া হয়নি।'**
  String get adminSubmissionDetailNoProperties;

  /// No description provided for @adminSubmissionDetailNomineeCount.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count}জন'**
  String adminSubmissionDetailNomineeCount(Object count);

  /// No description provided for @adminSubmissionDetailNominees.
  ///
  /// In bn, this message translates to:
  /// **'মনোনীত ব্যক্তি'**
  String get adminSubmissionDetailNominees;

  /// No description provided for @adminSubmissionDetailNotNotified.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনকারীকে ইমেইলে জানানো হয়নি।'**
  String get adminSubmissionDetailNotNotified;

  /// No description provided for @adminSubmissionDetailNotProvided.
  ///
  /// In bn, this message translates to:
  /// **'দেওয়া হয়নি'**
  String get adminSubmissionDetailNotProvided;

  /// No description provided for @adminSubmissionDetailPaymentSummary.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট ও স্ট্যাটাস'**
  String get adminSubmissionDetailPaymentSummary;

  /// No description provided for @adminSubmissionDetailPermanentAddress.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা'**
  String get adminSubmissionDetailPermanentAddress;

  /// No description provided for @adminSubmissionDetailPersonalInfo.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত তথ্য'**
  String get adminSubmissionDetailPersonalInfo;

  /// No description provided for @adminSubmissionDetailProperties.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তিসমূহ'**
  String get adminSubmissionDetailProperties;

  /// No description provided for @adminSubmissionDetailPropertyCardTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get adminSubmissionDetailPropertyCardTitle;

  /// No description provided for @adminSubmissionDetailPropertyCount.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count}টি'**
  String adminSubmissionDetailPropertyCount(Object count);

  /// No description provided for @adminSubmissionDetailRejectModalPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: প্রয়োজনীয় দলিল সংযুক্ত নেই...'**
  String get adminSubmissionDetailRejectModalPlaceholder;

  /// No description provided for @adminSubmissionDetailReplaceFile.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল পরিবর্তন করুন'**
  String get adminSubmissionDetailReplaceFile;

  /// No description provided for @adminSubmissionDetailResendButton.
  ///
  /// In bn, this message translates to:
  /// **'আবার পাঠান'**
  String get adminSubmissionDetailResendButton;

  /// No description provided for @adminSubmissionDetailShareTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট শতাংশ: {value}%'**
  String adminSubmissionDetailShareTotal(Object value);

  /// No description provided for @adminSubmissionDetailShareWarning.
  ///
  /// In bn, this message translates to:
  /// **'মোট শতাংশ {value}% — ১০০% হতে হবে'**
  String adminSubmissionDetailShareWarning(Object value);

  /// No description provided for @adminSubmissionDetailTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের বিস্তারিত'**
  String get adminSubmissionDetailTitle;

  /// No description provided for @adminSubmissionDetailUploadAgain.
  ///
  /// In bn, this message translates to:
  /// **'আবার আপলোড করুন'**
  String get adminSubmissionDetailUploadAgain;

  /// No description provided for @adminSubmissionDetailUrgentContact.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get adminSubmissionDetailUrgentContact;

  /// No description provided for @adminSubmissionDetailView.
  ///
  /// In bn, this message translates to:
  /// **'দেখুন'**
  String get adminSubmissionDetailView;

  /// No description provided for @adminSubmissionsListAllOption.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminSubmissionsListAllOption;

  /// No description provided for @adminSubmissionsListDetailsLink.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get adminSubmissionsListDetailsLink;

  /// No description provided for @adminSubmissionsListErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা লোড করা যায়নি।'**
  String get adminSubmissionsListErrorsLoadFailed;

  /// No description provided for @adminSubmissionsListFilterLabel.
  ///
  /// In bn, this message translates to:
  /// **'স্ট্যাটাস অনুযায়ী ফিল্টার'**
  String get adminSubmissionsListFilterLabel;

  /// No description provided for @adminSubmissionsListNoSubmissions.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আবেদন পাওয়া যায়নি'**
  String get adminSubmissionsListNoSubmissions;

  /// No description provided for @adminSubmissionsListSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সদস্যপদের আবেদন পর্যালোচনা করুন'**
  String get adminSubmissionsListSubtitle;

  /// No description provided for @adminSubmissionsListTableHeadersDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get adminSubmissionsListTableHeadersDate;

  /// No description provided for @adminSubmissionsListTableHeadersMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get adminSubmissionsListTableHeadersMobile;

  /// No description provided for @adminSubmissionsListTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনসমূহ'**
  String get adminSubmissionsListTitle;

  /// No description provided for @authForgotPasswordBackToLogin.
  ///
  /// In bn, this message translates to:
  /// **'লগইনে ফিরে যান'**
  String get authForgotPasswordBackToLogin;

  /// No description provided for @authForgotPasswordErrorsRequestFailed.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট অনুরোধ পাঠানো যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get authForgotPasswordErrorsRequestFailed;

  /// No description provided for @authForgotPasswordIdentifierLabel.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি / ইউজারনেম / ইমেইল'**
  String get authForgotPasswordIdentifierLabel;

  /// No description provided for @authForgotPasswordIdentifierRequiredError.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি / ইউজারনেম / ইমেইল প্রয়োজন'**
  String get authForgotPasswordIdentifierRequiredError;

  /// No description provided for @authForgotPasswordSendingButton.
  ///
  /// In bn, this message translates to:
  /// **'পাঠানো হচ্ছে...'**
  String get authForgotPasswordSendingButton;

  /// No description provided for @authForgotPasswordSentMessage.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্যের সাথে কোনো অ্যাকাউন্ট থাকলে পাসওয়ার্ড রিসেট লিংক নিবন্ধিত ইমেইলে পাঠানো হয়েছে। অনুগ্রহ করে আপনার ইনবক্স (এবং স্প্যাম ফোল্ডার) দেখুন। লিংকটি ৩০ মিনিট পর্যন্ত কার্যকর থাকবে।'**
  String get authForgotPasswordSentMessage;

  /// No description provided for @authForgotPasswordSubmitButton.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট লিংক পাঠান'**
  String get authForgotPasswordSubmitButton;

  /// No description provided for @authForgotPasswordSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সদস্য আইডি, ইউজারনেম বা নিবন্ধিত ইমেইল লিখুন — আমরা পাসওয়ার্ড রিসেট লিংক ইমেইলে পাঠিয়ে দেব।'**
  String get authForgotPasswordSubtitle;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড ভুলে গেছেন'**
  String get authForgotPasswordTitle;

  /// No description provided for @authLoginBackToHome.
  ///
  /// In bn, this message translates to:
  /// **'হোমে ফিরুন'**
  String get authLoginBackToHome;

  /// No description provided for @authLoginForgotPasswordLink.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড ভুলে গেছেন?'**
  String get authLoginForgotPasswordLink;

  /// No description provided for @authLoginHidePassword.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড লুকান'**
  String get authLoginHidePassword;

  /// No description provided for @authLoginIdentifierLabel.
  ///
  /// In bn, this message translates to:
  /// **'ইউজারনেম / ইমেইল / সদস্য আইডি'**
  String get authLoginIdentifierLabel;

  /// No description provided for @authLoginIdentifierRequiredError.
  ///
  /// In bn, this message translates to:
  /// **'ইউজারনেম / ইমেইল / সদস্য আইডি আবশ্যক'**
  String get authLoginIdentifierRequiredError;

  /// No description provided for @authLoginLoggingInButton.
  ///
  /// In bn, this message translates to:
  /// **'লগইন হচ্ছে...'**
  String get authLoginLoggingInButton;

  /// No description provided for @authLoginLoginFailedError.
  ///
  /// In bn, this message translates to:
  /// **'লগইন ব্যর্থ হয়েছে। তথ্য সঠিক নয়।'**
  String get authLoginLoginFailedError;

  /// No description provided for @authLoginLogoAlt.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি লোগো'**
  String get authLoginLogoAlt;

  /// No description provided for @authLoginNotAMemberYet.
  ///
  /// In bn, this message translates to:
  /// **'এখনো সদস্য নন?'**
  String get authLoginNotAMemberYet;

  /// No description provided for @authLoginPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড'**
  String get authLoginPasswordLabel;

  /// No description provided for @authLoginPasswordRequiredError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড আবশ্যক'**
  String get authLoginPasswordRequiredError;

  /// No description provided for @authLoginRegisterButton.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সদস্য নিবন্ধন করুন'**
  String get authLoginRegisterButton;

  /// No description provided for @authLoginShowPassword.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড দেখুন'**
  String get authLoginShowPassword;

  /// No description provided for @authLoginSubmitButton.
  ///
  /// In bn, this message translates to:
  /// **'প্রবেশ করুন'**
  String get authLoginSubmitButton;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য অথবা প্রশাসক হিসেবে প্রবেশ করুন'**
  String get authLoginSubtitle;

  /// No description provided for @authLoginTitle.
  ///
  /// In bn, this message translates to:
  /// **'লগইন করুন'**
  String get authLoginTitle;

  /// No description provided for @authResetPasswordConfirmPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড নিশ্চিত করুন'**
  String get authResetPasswordConfirmPasswordLabel;

  /// No description provided for @authResetPasswordErrorsResetFailed.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড রিসেট করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get authResetPasswordErrorsResetFailed;

  /// No description provided for @authResetPasswordInvalidTokenError.
  ///
  /// In bn, this message translates to:
  /// **'এই রিসেট লিংকটি সঠিক নয় বা মেয়াদ শেষ হয়ে গেছে। অনুগ্রহ করে নতুন লিংকের অনুরোধ করুন।'**
  String get authResetPasswordInvalidTokenError;

  /// No description provided for @authResetPasswordMismatchError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড দুটি মিলছে না'**
  String get authResetPasswordMismatchError;

  /// No description provided for @authResetPasswordMissingTokenError.
  ///
  /// In bn, this message translates to:
  /// **'এই রিসেট লিংকটি সঠিক নয়। অনুগ্রহ করে নতুন পাসওয়ার্ড রিসেট ইমেইলের অনুরোধ করুন।'**
  String get authResetPasswordMissingTokenError;

  /// No description provided for @authResetPasswordNewPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড'**
  String get authResetPasswordNewPasswordLabel;

  /// No description provided for @authResetPasswordPasswordHint.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে এবং এতে একটি সংখ্যা থাকতে হবে।'**
  String get authResetPasswordPasswordHint;

  /// No description provided for @authResetPasswordPasswordRequiredError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড প্রয়োজন'**
  String get authResetPasswordPasswordRequiredError;

  /// No description provided for @authResetPasswordResettingButton.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট হচ্ছে...'**
  String get authResetPasswordResettingButton;

  /// No description provided for @authResetPasswordSubmitButton.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড রিসেট করুন'**
  String get authResetPasswordSubmitButton;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অ্যাকাউন্টের জন্য একটি শক্তিশালী নতুন পাসওয়ার্ড দিন।'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authResetPasswordSuccessMessage.
  ///
  /// In bn, this message translates to:
  /// **'আপনার পাসওয়ার্ড সফলভাবে রিসেট হয়েছে। এখন নতুন পাসওয়ার্ড দিয়ে লগইন করতে পারেন।'**
  String get authResetPasswordSuccessMessage;

  /// No description provided for @authResetPasswordTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড নির্ধারণ করুন'**
  String get authResetPasswordTitle;

  /// No description provided for @authResetPasswordWeakPasswordError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে এবং এতে একটি সংখ্যা থাকতে হবে।'**
  String get authResetPasswordWeakPasswordError;

  /// No description provided for @commonCancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get commonClose;

  /// No description provided for @commonConfirmModalCancelButton.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get commonConfirmModalCancelButton;

  /// No description provided for @commonConfirmModalConfirmButton.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get commonConfirmModalConfirmButton;

  /// No description provided for @commonDelete.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা'**
  String get commonEdit;

  /// No description provided for @commonLoading.
  ///
  /// In bn, this message translates to:
  /// **'লোড হচ্ছে...'**
  String get commonLoading;

  /// No description provided for @commonMonthsApril.
  ///
  /// In bn, this message translates to:
  /// **'এপ্রিল'**
  String get commonMonthsApril;

  /// No description provided for @commonMonthsAugust.
  ///
  /// In bn, this message translates to:
  /// **'আগস্ট'**
  String get commonMonthsAugust;

  /// No description provided for @commonMonthsDecember.
  ///
  /// In bn, this message translates to:
  /// **'ডিসেম্বর'**
  String get commonMonthsDecember;

  /// No description provided for @commonMonthsFebruary.
  ///
  /// In bn, this message translates to:
  /// **'ফেব্রুয়ারি'**
  String get commonMonthsFebruary;

  /// No description provided for @commonMonthsJanuary.
  ///
  /// In bn, this message translates to:
  /// **'জানুয়ারি'**
  String get commonMonthsJanuary;

  /// No description provided for @commonMonthsJuly.
  ///
  /// In bn, this message translates to:
  /// **'জুলাই'**
  String get commonMonthsJuly;

  /// No description provided for @commonMonthsJune.
  ///
  /// In bn, this message translates to:
  /// **'জুন'**
  String get commonMonthsJune;

  /// No description provided for @commonMonthsMarch.
  ///
  /// In bn, this message translates to:
  /// **'মার্চ'**
  String get commonMonthsMarch;

  /// No description provided for @commonMonthsMay.
  ///
  /// In bn, this message translates to:
  /// **'মে'**
  String get commonMonthsMay;

  /// No description provided for @commonMonthsNovember.
  ///
  /// In bn, this message translates to:
  /// **'নভেম্বর'**
  String get commonMonthsNovember;

  /// No description provided for @commonMonthsOctober.
  ///
  /// In bn, this message translates to:
  /// **'অক্টোবর'**
  String get commonMonthsOctober;

  /// No description provided for @commonMonthsSeptember.
  ///
  /// In bn, this message translates to:
  /// **'সেপ্টেম্বর'**
  String get commonMonthsSeptember;

  /// No description provided for @commonRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get commonRetry;

  /// No description provided for @commonSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ'**
  String get commonSave;

  /// No description provided for @eventsBackToList.
  ///
  /// In bn, this message translates to:
  /// **'সব অনুষ্ঠান'**
  String get eventsBackToList;

  /// No description provided for @eventsDetailEndsAt.
  ///
  /// In bn, this message translates to:
  /// **'শেষ'**
  String get eventsDetailEndsAt;

  /// No description provided for @eventsDetailLocation.
  ///
  /// In bn, this message translates to:
  /// **'স্থান'**
  String get eventsDetailLocation;

  /// No description provided for @eventsDetailStartsAt.
  ///
  /// In bn, this message translates to:
  /// **'শুরু'**
  String get eventsDetailStartsAt;

  /// No description provided for @eventsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান লোড করা যায়নি।'**
  String get eventsErrorsLoadFailed;

  /// No description provided for @eventsNoPast.
  ///
  /// In bn, this message translates to:
  /// **'কোনো অতীত অনুষ্ঠান নেই।'**
  String get eventsNoPast;

  /// No description provided for @eventsNoUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আসন্ন অনুষ্ঠান নেই।'**
  String get eventsNoUpcoming;

  /// No description provided for @eventsNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই অনুষ্ঠানটি আর পাওয়া যাচ্ছে না।'**
  String get eventsNotFound;

  /// No description provided for @eventsPast.
  ///
  /// In bn, this message translates to:
  /// **'অতীত'**
  String get eventsPast;

  /// No description provided for @eventsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিষদের সভা, কর্মসূচি ও অনুষ্ঠান'**
  String get eventsSubtitle;

  /// No description provided for @eventsTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get eventsTitle;

  /// No description provided for @eventsUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন'**
  String get eventsUpcoming;

  /// No description provided for @forbiddenBackToDashboard.
  ///
  /// In bn, this message translates to:
  /// **'ড্যাশবোর্ডে ফিরে যান'**
  String get forbiddenBackToDashboard;

  /// No description provided for @forbiddenMessage.
  ///
  /// In bn, this message translates to:
  /// **'এই পাতাটি দেখার অনুমতি আপনার নেই।'**
  String get forbiddenMessage;

  /// No description provided for @forbiddenTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রবেশাধিকার নেই'**
  String get forbiddenTitle;

  /// No description provided for @homeHeroApplicationReviewLabel.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন আবেদন'**
  String get homeHeroApplicationReviewLabel;

  /// No description provided for @homeHeroApplyButton.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের জন্য আবেদন করুন'**
  String get homeHeroApplyButton;

  /// No description provided for @homeHeroEyebrow.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য ব্যবস্থাপনা পোর্টাল'**
  String get homeHeroEyebrow;

  /// No description provided for @homeHeroLoginButton.
  ///
  /// In bn, this message translates to:
  /// **'ইতিমধ্যে সদস্য? লগইন করুন'**
  String get homeHeroLoginButton;

  /// No description provided for @homeHeroMemberIdLabel.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধিত সদস্য'**
  String get homeHeroMemberIdLabel;

  /// No description provided for @homeHeroMonthlySubscriptionLabel.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা'**
  String get homeHeroMonthlySubscriptionLabel;

  /// No description provided for @homeHeroStatCardTitle.
  ///
  /// In bn, this message translates to:
  /// **'এই মুহূর্তে'**
  String get homeHeroStatCardTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন থেকে শুরু করে মাসিক চাঁদা পরিশোধ পর্যন্ত — পুরো প্রক্রিয়া এখন অনলাইনে। কাগজে আবেদন করার ঝামেলা নেই, অফিসে বারবার যাওয়ার প্রয়োজন নেই।'**
  String get homeHeroSubtitle;

  /// No description provided for @homeHeroTitle.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়ার<br />আবাসন মালিক কল্যাণ সোসাইটি'**
  String get homeHeroTitle;

  /// No description provided for @homeStepsApplyDesc.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত তথ্য, ঠিকানা, জমির বিবরণ ও পেমেন্ট তথ্যসহ ধাপে ধাপে ফর্ম পূরণ করুন।'**
  String get homeStepsApplyDesc;

  /// No description provided for @homeStepsApplyTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন করুন'**
  String get homeStepsApplyTitle;

  /// No description provided for @homeStepsMemberIdDesc.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের পর স্বয়ংক্রিয়ভাবে সদস্য আইডি তৈরি হয় এবং লগইন তথ্য ইস্যু করা হয়।'**
  String get homeStepsMemberIdDesc;

  /// No description provided for @homeStepsMemberIdTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি ও লগইন'**
  String get homeStepsMemberIdTitle;

  /// No description provided for @homeStepsReviewDesc.
  ///
  /// In bn, this message translates to:
  /// **'কার্যনির্বাহী কমিটি ও প্রশাসন প্রতিটি আবেদন যাচাই করে অনুমোদন বা প্রত্যাখ্যান করেন।'**
  String get homeStepsReviewDesc;

  /// No description provided for @homeStepsReviewTitle.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির পর্যালোচনা'**
  String get homeStepsReviewTitle;

  /// No description provided for @memberChangePasswordChangeFailedError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড পরিবর্তন ব্যর্থ হয়েছে।'**
  String get memberChangePasswordChangeFailedError;

  /// No description provided for @memberChangePasswordConfirmPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড নিশ্চিত করুন'**
  String get memberChangePasswordConfirmPasswordLabel;

  /// No description provided for @memberChangePasswordCurrentPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান পাসওয়ার্ড'**
  String get memberChangePasswordCurrentPasswordLabel;

  /// No description provided for @memberChangePasswordCurrentPasswordRequiredError.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান পাসওয়ার্ড দিন।'**
  String get memberChangePasswordCurrentPasswordRequiredError;

  /// No description provided for @memberChangePasswordNewPasswordLabel.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড'**
  String get memberChangePasswordNewPasswordLabel;

  /// No description provided for @memberChangePasswordPasswordMismatchError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড মিলছে না।'**
  String get memberChangePasswordPasswordMismatchError;

  /// No description provided for @memberChangePasswordPasswordPolicyError.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে এবং একটি সংখ্যা থাকতে হবে।'**
  String get memberChangePasswordPasswordPolicyError;

  /// No description provided for @memberChangePasswordSameAsCurrentError.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড বর্তমান পাসওয়ার্ড থেকে আলাদা হতে হবে।'**
  String get memberChangePasswordSameAsCurrentError;

  /// No description provided for @memberChangePasswordSaveButton.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করুন'**
  String get memberChangePasswordSaveButton;

  /// No description provided for @memberChangePasswordSavingButton.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ হচ্ছে...'**
  String get memberChangePasswordSavingButton;

  /// No description provided for @memberChangePasswordSuccessMessage.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে।'**
  String get memberChangePasswordSuccessMessage;

  /// No description provided for @memberChangePasswordTitle.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড পরিবর্তন করুন'**
  String get memberChangePasswordTitle;

  /// No description provided for @memberCostSharesEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের মধ্যে ভাগ করা খরচ এখানে দেখা যাবে।'**
  String get memberCostSharesEmptyHint;

  /// No description provided for @memberCostSharesEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'আপনার কোনো বকেয়া নেই'**
  String get memberCostSharesEmptyState;

  /// No description provided for @memberCostSharesLoadError.
  ///
  /// In bn, this message translates to:
  /// **'আপনার খরচের ভাগ লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberCostSharesLoadError;

  /// No description provided for @memberCostSharesStatusPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get memberCostSharesStatusPaid;

  /// No description provided for @memberCostSharesStatusPartial.
  ///
  /// In bn, this message translates to:
  /// **'আংশিক'**
  String get memberCostSharesStatusPartial;

  /// No description provided for @memberCostSharesStatusUnpaid.
  ///
  /// In bn, this message translates to:
  /// **'অনাদায়ী'**
  String get memberCostSharesStatusUnpaid;

  /// No description provided for @memberCostSharesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটির যেসব খরচ আপনার অ্যাকাউন্টে ভাগ হয়েছে'**
  String get memberCostSharesSubtitle;

  /// No description provided for @memberCostSharesTableCost.
  ///
  /// In bn, this message translates to:
  /// **'খরচ'**
  String get memberCostSharesTableCost;

  /// No description provided for @memberCostSharesTableDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get memberCostSharesTableDate;

  /// No description provided for @memberCostSharesTableDue.
  ///
  /// In bn, this message translates to:
  /// **'দেয়'**
  String get memberCostSharesTableDue;

  /// No description provided for @memberCostSharesTablePaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get memberCostSharesTablePaid;

  /// No description provided for @memberCostSharesTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচের ভাগ'**
  String get memberCostSharesTitle;

  /// No description provided for @memberCostSharesTotalOutstanding.
  ///
  /// In bn, this message translates to:
  /// **'মোট বকেয়া'**
  String get memberCostSharesTotalOutstanding;

  /// No description provided for @memberFundTransparencyChartsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'গ্রাফ দেখানোর মতো পর্যাপ্ত তথ্য এখনো নেই।'**
  String get memberFundTransparencyChartsEmpty;

  /// No description provided for @memberFundTransparencyChartsExpenseDonut.
  ///
  /// In bn, this message translates to:
  /// **'ব্যয়ের খাতভিত্তিক চিত্র'**
  String get memberFundTransparencyChartsExpenseDonut;

  /// No description provided for @memberFundTransparencyChartsTrend.
  ///
  /// In bn, this message translates to:
  /// **'আয়-ব্যয়ের প্রবণতা'**
  String get memberFundTransparencyChartsTrend;

  /// No description provided for @memberFundTransparencyCurrentBalance.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ব্যালেন্স'**
  String get memberFundTransparencyCurrentBalance;

  /// No description provided for @memberFundTransparencyDownloadPdf.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট ডাউনলোড (PDF)'**
  String get memberFundTransparencyDownloadPdf;

  /// No description provided for @memberFundTransparencyEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি লেনদেন যোগ করে অনুমোদন করলে এখানে সোসাইটির সব আয়-ব্যয় দেখা যাবে।'**
  String get memberFundTransparencyEmptyHint;

  /// No description provided for @memberFundTransparencyEmptyTitle.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো লেনদেন প্রকাশিত হয়নি'**
  String get memberFundTransparencyEmptyTitle;

  /// No description provided for @memberFundTransparencyErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberFundTransparencyErrorsLoadFailed;

  /// No description provided for @memberFundTransparencyErrorsPdfFailed.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট তৈরি করা যায়নি। কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get memberFundTransparencyErrorsPdfFailed;

  /// No description provided for @memberFundTransparencyExpenseBreakdown.
  ///
  /// In bn, this message translates to:
  /// **'কোন কোন খাতে কত টাকা খরচ হয়েছে'**
  String get memberFundTransparencyExpenseBreakdown;

  /// No description provided for @memberFundTransparencyExpenseBreakdownEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়কালে কোনো ব্যয় নেই।'**
  String get memberFundTransparencyExpenseBreakdownEmpty;

  /// No description provided for @memberFundTransparencyFiltersAllCategories.
  ///
  /// In bn, this message translates to:
  /// **'সব খাত'**
  String get memberFundTransparencyFiltersAllCategories;

  /// No description provided for @memberFundTransparencyFiltersAllTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get memberFundTransparencyFiltersAllTypes;

  /// No description provided for @memberFundTransparencyFiltersApprovedBy.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনকারী'**
  String get memberFundTransparencyFiltersApprovedBy;

  /// No description provided for @memberFundTransparencyFiltersCategory.
  ///
  /// In bn, this message translates to:
  /// **'খাত'**
  String get memberFundTransparencyFiltersCategory;

  /// No description provided for @memberFundTransparencyFiltersClearAll.
  ///
  /// In bn, this message translates to:
  /// **'✕ সব মুছুন'**
  String get memberFundTransparencyFiltersClearAll;

  /// No description provided for @memberFundTransparencyFiltersDateRange.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ রেঞ্জ'**
  String get memberFundTransparencyFiltersDateRange;

  /// No description provided for @memberFundTransparencyFiltersMax.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ'**
  String get memberFundTransparencyFiltersMax;

  /// No description provided for @memberFundTransparencyFiltersMin.
  ///
  /// In bn, this message translates to:
  /// **'সর্বনিম্ন'**
  String get memberFundTransparencyFiltersMin;

  /// No description provided for @memberFundTransparencyFiltersReference.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স নম্বর'**
  String get memberFundTransparencyFiltersReference;

  /// No description provided for @memberFundTransparencyFiltersSearch.
  ///
  /// In bn, this message translates to:
  /// **'অনুসন্ধান'**
  String get memberFundTransparencyFiltersSearch;

  /// No description provided for @memberFundTransparencyFiltersSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ বা রেফারেন্স খুঁজুন…'**
  String get memberFundTransparencyFiltersSearchPlaceholder;

  /// No description provided for @memberFundTransparencyFiltersType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get memberFundTransparencyFiltersType;

  /// No description provided for @memberFundTransparencyFlagsSpike.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়ে {category} খরচ গত সময়ের চেয়ে {pct} বেশি'**
  String memberFundTransparencyFlagsSpike(Object category, Object pct);

  /// No description provided for @memberFundTransparencyFlagsTopCategories.
  ///
  /// In bn, this message translates to:
  /// **'সবচেয়ে বেশি খরচ: {categories}'**
  String memberFundTransparencyFlagsTopCategories(Object categories);

  /// No description provided for @memberFundTransparencyIncomeBreakdown.
  ///
  /// In bn, this message translates to:
  /// **'কোন কোন খাত থেকে কত টাকা কালেকশন হয়েছে'**
  String get memberFundTransparencyIncomeBreakdown;

  /// No description provided for @memberFundTransparencyIncomeBreakdownEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়কালে কোনো আয় নেই।'**
  String get memberFundTransparencyIncomeBreakdownEmpty;

  /// No description provided for @memberFundTransparencyLastUpdated.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ আপডেট'**
  String get memberFundTransparencyLastUpdated;

  /// No description provided for @memberFundTransparencyLedgerApprovedBy.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনকারী'**
  String get memberFundTransparencyLedgerApprovedBy;

  /// No description provided for @memberFundTransparencyLedgerCategory.
  ///
  /// In bn, this message translates to:
  /// **'খাত'**
  String get memberFundTransparencyLedgerCategory;

  /// No description provided for @memberFundTransparencyLedgerCount.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count}টি লেনদেন'**
  String memberFundTransparencyLedgerCount(Object count);

  /// No description provided for @memberFundTransparencyLedgerEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো লেনদেন পাওয়া যায়নি'**
  String get memberFundTransparencyLedgerEmpty;

  /// No description provided for @memberFundTransparencyLedgerEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার পরিবর্তন করে আবার দেখুন।'**
  String get memberFundTransparencyLedgerEmptyHint;

  /// No description provided for @memberFundTransparencyLedgerPage.
  ///
  /// In bn, this message translates to:
  /// **'পৃষ্ঠা {page} / {total}'**
  String memberFundTransparencyLedgerPage(Object page, Object total);

  /// No description provided for @memberFundTransparencyLedgerReference.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স'**
  String get memberFundTransparencyLedgerReference;

  /// No description provided for @memberFundTransparencyLedgerReversalOf.
  ///
  /// In bn, this message translates to:
  /// **'রিভার্সাল হয়েছে লেনদেন'**
  String get memberFundTransparencyLedgerReversalOf;

  /// No description provided for @memberFundTransparencyLedgerType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get memberFundTransparencyLedgerType;

  /// No description provided for @memberFundTransparencyLedgerViewAttachment.
  ///
  /// In bn, this message translates to:
  /// **'সংযুক্তি দেখুন'**
  String get memberFundTransparencyLedgerViewAttachment;

  /// No description provided for @memberFundTransparencyNetSaved.
  ///
  /// In bn, this message translates to:
  /// **'নিট জমা'**
  String get memberFundTransparencyNetSaved;

  /// No description provided for @memberFundTransparencyPeriodAll.
  ///
  /// In bn, this message translates to:
  /// **'সর্বমোট'**
  String get memberFundTransparencyPeriodAll;

  /// No description provided for @memberFundTransparencyPeriodCustom.
  ///
  /// In bn, this message translates to:
  /// **'কাস্টম রেঞ্জ'**
  String get memberFundTransparencyPeriodCustom;

  /// No description provided for @memberFundTransparencyPeriodMonth.
  ///
  /// In bn, this message translates to:
  /// **'এই মাস'**
  String get memberFundTransparencyPeriodMonth;

  /// No description provided for @memberFundTransparencyPeriodYear.
  ///
  /// In bn, this message translates to:
  /// **'এই বছর'**
  String get memberFundTransparencyPeriodYear;

  /// No description provided for @memberFundTransparencySubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটির প্রতিটি আর্থিক লেনদেন সবার জন্য উন্মুক্ত — আয়, ব্যয় ও ব্যালেন্স এক নজরে'**
  String get memberFundTransparencySubtitle;

  /// No description provided for @memberFundTransparencySummaryLine.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়ে আয় হয়েছে {income} টাকা, ব্যয় হয়েছে {expense} টাকা, নিট জমা {net} টাকা।'**
  String memberFundTransparencySummaryLine(
      Object expense, Object income, Object net);

  /// No description provided for @memberFundTransparencyTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফান্ড স্বচ্ছতা'**
  String get memberFundTransparencyTitle;

  /// No description provided for @memberFundTransparencyTopTag.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ'**
  String get memberFundTransparencyTopTag;

  /// No description provided for @memberFundTransparencyTotalExpense.
  ///
  /// In bn, this message translates to:
  /// **'সর্বমোট ব্যয়'**
  String get memberFundTransparencyTotalExpense;

  /// No description provided for @memberFundTransparencyTotalIncome.
  ///
  /// In bn, this message translates to:
  /// **'সর্বমোট আয়'**
  String get memberFundTransparencyTotalIncome;

  /// No description provided for @memberFundTransparencyTypeExpense.
  ///
  /// In bn, this message translates to:
  /// **'ব্যয়'**
  String get memberFundTransparencyTypeExpense;

  /// No description provided for @memberFundTransparencyTypeIncome.
  ///
  /// In bn, this message translates to:
  /// **'আয়'**
  String get memberFundTransparencyTypeIncome;

  /// No description provided for @memberInstallmentsEmptyFiltered.
  ///
  /// In bn, this message translates to:
  /// **'এই বছরের কোনো পেমেন্ট পাওয়া যায়নি।'**
  String get memberInstallmentsEmptyFiltered;

  /// No description provided for @memberInstallmentsEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'কোনো কিস্তি নেই'**
  String get memberInstallmentsEmptyState;

  /// No description provided for @memberInstallmentsFilterAll.
  ///
  /// In bn, this message translates to:
  /// **'সব বছর'**
  String get memberInstallmentsFilterAll;

  /// No description provided for @memberInstallmentsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তির তালিকা লোড করা যায়নি।'**
  String get memberInstallmentsLoadError;

  /// No description provided for @memberInstallmentsPaidAtColumn.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের তারিখ'**
  String get memberInstallmentsPaidAtColumn;

  /// No description provided for @memberInstallmentsPaymentNotice.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা পরিশোধ অফিসে সরাসরি (নগদ/বিকাশ/ব্যাংক) করা হয়; প্রশাসন তা এখানে হালনাগাদ করেন।'**
  String get memberInstallmentsPaymentNotice;

  /// No description provided for @memberInstallmentsStatusDue.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া'**
  String get memberInstallmentsStatusDue;

  /// No description provided for @memberInstallmentsStatusPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get memberInstallmentsStatusPaid;

  /// No description provided for @memberInstallmentsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার মাসিক চাঁদা পরিশোধের হিসাব এক নজরে।'**
  String get memberInstallmentsSubtitle;

  /// No description provided for @memberInstallmentsSummaryDue.
  ///
  /// In bn, this message translates to:
  /// **'মোট বকেয়া'**
  String get memberInstallmentsSummaryDue;

  /// No description provided for @memberInstallmentsSummaryPaid.
  ///
  /// In bn, this message translates to:
  /// **'মোট পরিশোধিত'**
  String get memberInstallmentsSummaryPaid;

  /// No description provided for @memberInstallmentsSummaryPayments.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত কিস্তি'**
  String get memberInstallmentsSummaryPayments;

  /// No description provided for @memberInstallmentsTitle.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার ইতিহাস'**
  String get memberInstallmentsTitle;

  /// No description provided for @memberPayDuesBack.
  ///
  /// In bn, this message translates to:
  /// **'পেছনে'**
  String get memberPayDuesBack;

  /// No description provided for @memberPayDuesBannerTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার {count} মাসের চাঁদা বকেয়া'**
  String memberPayDuesBannerTitle(Object count);

  /// No description provided for @memberPayDuesClose.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get memberPayDuesClose;

  /// No description provided for @memberPayDuesContinue.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get memberPayDuesContinue;

  /// No description provided for @memberPayDuesHistoryTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক অনলাইন পরিশোধ'**
  String get memberPayDuesHistoryTitle;

  /// No description provided for @memberPayDuesKeepReceipt.
  ///
  /// In bn, this message translates to:
  /// **'SMS/রসিদের ট্রানজেকশন আইডি সংরক্ষণ করুন — পরের ধাপে লাগবে।'**
  String get memberPayDuesKeepReceipt;

  /// No description provided for @memberPayDuesMethodHint.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের মাধ্যম বেছে নিন, তারপর এই অ্যাকাউন্টে সঠিক পরিমাণ পাঠান।'**
  String get memberPayDuesMethodHint;

  /// No description provided for @memberPayDuesNote.
  ///
  /// In bn, this message translates to:
  /// **'মন্তব্য (ঐচ্ছিক)'**
  String get memberPayDuesNote;

  /// No description provided for @memberPayDuesNotice.
  ///
  /// In bn, this message translates to:
  /// **'“চাঁদা পরিশোধ” বাটনে অনলাইনে পরিশোধ করুন। কমিটি যাচাই করার পর তা পরিশোধিত হিসেবে দেখাবে।'**
  String get memberPayDuesNotice;

  /// No description provided for @memberPayDuesPaidOn.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের তারিখ'**
  String get memberPayDuesPaidOn;

  /// No description provided for @memberPayDuesPayNow.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা পরিশোধ'**
  String get memberPayDuesPayNow;

  /// No description provided for @memberPayDuesPaymentStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইকৃত'**
  String get memberPayDuesPaymentStatusApproved;

  /// No description provided for @memberPayDuesPaymentStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের অপেক্ষায়'**
  String get memberPayDuesPaymentStatusPending;

  /// No description provided for @memberPayDuesPaymentStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get memberPayDuesPaymentStatusRejected;

  /// No description provided for @memberPayDuesProof.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ / স্ক্রিনশট (ঐচ্ছিক)'**
  String get memberPayDuesProof;

  /// No description provided for @memberPayDuesProofHint.
  ///
  /// In bn, this message translates to:
  /// **'JPG, PNG বা PDF, সর্বোচ্চ ৫ MB।'**
  String get memberPayDuesProofHint;

  /// No description provided for @memberPayDuesProofSizeError.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল ৫ MB-এর বেশি হতে পারবে না।'**
  String get memberPayDuesProofSizeError;

  /// No description provided for @memberPayDuesRejectedReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get memberPayDuesRejectedReason;

  /// No description provided for @memberPayDuesSelectAll.
  ///
  /// In bn, this message translates to:
  /// **'সব নির্বাচন'**
  String get memberPayDuesSelectAll;

  /// No description provided for @memberPayDuesSelectHint.
  ///
  /// In bn, this message translates to:
  /// **'পুরনো বকেয়া আগে থেকেই নির্বাচিত। এখন যে মাস দিচ্ছেন না সেটির টিক তুলে দিন।'**
  String get memberPayDuesSelectHint;

  /// No description provided for @memberPayDuesSendTo.
  ///
  /// In bn, this message translates to:
  /// **'পাঠাবেন'**
  String get memberPayDuesSendTo;

  /// No description provided for @memberPayDuesSenderAccount.
  ///
  /// In bn, this message translates to:
  /// **'যে নম্বর/অ্যাকাউন্ট থেকে পাঠিয়েছেন'**
  String get memberPayDuesSenderAccount;

  /// No description provided for @memberPayDuesStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get memberPayDuesStatusPending;

  /// No description provided for @memberPayDuesSubmit.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের জন্য জমা দিন'**
  String get memberPayDuesSubmit;

  /// No description provided for @memberPayDuesSubmitError.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ জমা দেওয়া যায়নি। আবার চেষ্টা করুন।'**
  String get memberPayDuesSubmitError;

  /// No description provided for @memberPayDuesSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ জমা হয়েছে! কমিটি শীঘ্রই যাচাই করবে এবং আপনাকে ইমেইলে জানানো হবে।'**
  String get memberPayDuesSubmitted;

  /// No description provided for @memberPayDuesSubmitting.
  ///
  /// In bn, this message translates to:
  /// **'জমা হচ্ছে...'**
  String get memberPayDuesSubmitting;

  /// No description provided for @memberPayDuesTitle.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা পরিশোধ'**
  String get memberPayDuesTitle;

  /// No description provided for @memberPayDuesTotalLabel.
  ///
  /// In bn, this message translates to:
  /// **'{count} মাসের মোট'**
  String memberPayDuesTotalLabel(Object count);

  /// No description provided for @memberPayDuesTransactionRef.
  ///
  /// In bn, this message translates to:
  /// **'ট্রানজেকশন আইডি'**
  String get memberPayDuesTransactionRef;

  /// No description provided for @memberPayDuesTransactionRefError.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক ট্রানজেকশন আইডি দিন (৪–৬৪ অক্ষর/সংখ্যা)।'**
  String get memberPayDuesTransactionRefError;

  /// No description provided for @memberPayDuesTransactionRefPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন 9KX7AB12CD'**
  String get memberPayDuesTransactionRefPlaceholder;

  /// No description provided for @memberPicnicAccessDenied.
  ///
  /// In bn, this message translates to:
  /// **'আপনার পিকনিক পরিশোধে প্রবেশাধিকার নেই।'**
  String get memberPicnicAccessDenied;

  /// No description provided for @memberPicnicAdditionalHeads.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত প্রধান'**
  String get memberPicnicAdditionalHeads;

  /// No description provided for @memberPicnicAdditionalHeadsHint.
  ///
  /// In bn, this message translates to:
  /// **'০ থেকে {max} (স্ত্রী, সন্তান, অতিথি)'**
  String memberPicnicAdditionalHeadsHint(Object max);

  /// No description provided for @memberPicnicAdditionalHeadsLabel.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত জনসংখ্যা'**
  String get memberPicnicAdditionalHeadsLabel;

  /// No description provided for @memberPicnicDateLabel.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের তারিখ'**
  String get memberPicnicDateLabel;

  /// No description provided for @memberPicnicFeeLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক ফি লোড করা যায়নি।'**
  String get memberPicnicFeeLoadFailed;

  /// No description provided for @memberPicnicHeadNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রধান {n} নাম'**
  String memberPicnicHeadNameLabel(Object n);

  /// No description provided for @memberPicnicHeadRelationLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রধান {n} সম্পর্ক'**
  String memberPicnicHeadRelationLabel(Object n);

  /// No description provided for @memberPicnicHistoryLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের ইতিহাস লোড করা যায়নি।'**
  String get memberPicnicHistoryLoadFailed;

  /// No description provided for @memberPicnicMemberHead.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য প্রধান'**
  String get memberPicnicMemberHead;

  /// No description provided for @memberPicnicMethodLabel.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ পদ্ধতি'**
  String get memberPicnicMethodLabel;

  /// No description provided for @memberPicnicNotConfigured.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক ফি এখনও নির্ধারণ করা হয়নি। কমিটির সাথে যোগাযোগ করুন।'**
  String get memberPicnicNotConfigured;

  /// No description provided for @memberPicnicReceiptColumn.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নম্বর'**
  String get memberPicnicReceiptColumn;

  /// No description provided for @memberPicnicReceiptNoLabel.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নম্বর'**
  String get memberPicnicReceiptNoLabel;

  /// No description provided for @memberPicnicRelationsChild.
  ///
  /// In bn, this message translates to:
  /// **'সন্তান'**
  String get memberPicnicRelationsChild;

  /// No description provided for @memberPicnicRelationsGuest.
  ///
  /// In bn, this message translates to:
  /// **'অতিথি'**
  String get memberPicnicRelationsGuest;

  /// No description provided for @memberPicnicRelationsSpouse.
  ///
  /// In bn, this message translates to:
  /// **'স্ত্রী/স্বামী'**
  String get memberPicnicRelationsSpouse;

  /// No description provided for @memberPicnicRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get memberPicnicRetry;

  /// No description provided for @memberPicnicSaving.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ হচ্ছে…'**
  String get memberPicnicSaving;

  /// No description provided for @memberPicnicSubmit.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ নিশ্চিত করুন'**
  String get memberPicnicSubmit;

  /// No description provided for @memberPicnicTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট'**
  String get memberPicnicTotal;

  /// No description provided for @memberProfileAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get memberProfileAddressLabel;

  /// No description provided for @memberProfileAddressTitle.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get memberProfileAddressTitle;

  /// No description provided for @memberProfileAdmissionFeeLabel.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি'**
  String get memberProfileAdmissionFeeLabel;

  /// No description provided for @memberProfileCancelButton.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get memberProfileCancelButton;

  /// No description provided for @memberProfileChangePhotoButton.
  ///
  /// In bn, this message translates to:
  /// **'ছবি পরিবর্তন'**
  String get memberProfileChangePhotoButton;

  /// No description provided for @memberProfileCoOwnerLabel.
  ///
  /// In bn, this message translates to:
  /// **'সহ-মালিক'**
  String get memberProfileCoOwnerLabel;

  /// No description provided for @memberProfileContactTitle.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ'**
  String get memberProfileContactTitle;

  /// No description provided for @memberProfileCurrentAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান'**
  String get memberProfileCurrentAddressLabel;

  /// No description provided for @memberProfileDagNoCsLabel.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং (সিএস)'**
  String get memberProfileDagNoCsLabel;

  /// No description provided for @memberProfileDagNoRsLabel.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং (আরএস)'**
  String get memberProfileDagNoRsLabel;

  /// No description provided for @memberProfileDistrictLabel.
  ///
  /// In bn, this message translates to:
  /// **'জেলা'**
  String get memberProfileDistrictLabel;

  /// No description provided for @memberProfileDivisionLabel.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ'**
  String get memberProfileDivisionLabel;

  /// No description provided for @memberProfileDobLabel.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get memberProfileDobLabel;

  /// No description provided for @memberProfileDocumentLabel.
  ///
  /// In bn, this message translates to:
  /// **'দলিল'**
  String get memberProfileDocumentLabel;

  /// No description provided for @memberProfileDownloadFailed.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberProfileDownloadFailed;

  /// No description provided for @memberProfileEditButton.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল সম্পাদনা'**
  String get memberProfileEditButton;

  /// No description provided for @memberProfileEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল সম্পাদনা করুন'**
  String get memberProfileEditTitle;

  /// No description provided for @memberProfileEmailLabel.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get memberProfileEmailLabel;

  /// No description provided for @memberProfileFatherOrHusbandLabel.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী'**
  String get memberProfileFatherOrHusbandLabel;

  /// No description provided for @memberProfileGenderLabel.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get memberProfileGenderLabel;

  /// No description provided for @memberProfileHoldingNumberLabel.
  ///
  /// In bn, this message translates to:
  /// **'হোল্ডিং নম্বর'**
  String get memberProfileHoldingNumberLabel;

  /// No description provided for @memberProfileHouseLabel.
  ///
  /// In bn, this message translates to:
  /// **'বাড়ি'**
  String get memberProfileHouseLabel;

  /// No description provided for @memberProfileKhatianLabel.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান'**
  String get memberProfileKhatianLabel;

  /// No description provided for @memberProfileLandQuantityLabel.
  ///
  /// In bn, this message translates to:
  /// **'জমির পরিমাণ'**
  String get memberProfileLandQuantityLabel;

  /// No description provided for @memberProfileLoadError.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল লোড করা যায়নি।'**
  String get memberProfileLoadError;

  /// No description provided for @memberProfileMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get memberProfileMobileLabel;

  /// No description provided for @memberProfileMotherLabel.
  ///
  /// In bn, this message translates to:
  /// **'মাতা'**
  String get memberProfileMotherLabel;

  /// No description provided for @memberProfileMyShareQuantityLabel.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশ'**
  String get memberProfileMyShareQuantityLabel;

  /// No description provided for @memberProfileNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get memberProfileNameLabel;

  /// No description provided for @memberProfileNationalityLabel.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয়তা'**
  String get memberProfileNationalityLabel;

  /// No description provided for @memberProfileNidLabel.
  ///
  /// In bn, this message translates to:
  /// **'এনআইডি'**
  String get memberProfileNidLabel;

  /// No description provided for @memberProfileNoPropertyInfo.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সম্পত্তির তথ্য দেওয়া হয়নি।'**
  String get memberProfileNoPropertyInfo;

  /// No description provided for @memberProfileNomineesTitle.
  ///
  /// In bn, this message translates to:
  /// **'নমিনি'**
  String get memberProfileNomineesTitle;

  /// No description provided for @memberProfileOccupationLabel.
  ///
  /// In bn, this message translates to:
  /// **'পেশা'**
  String get memberProfileOccupationLabel;

  /// No description provided for @memberProfileOwnershipLabel.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা'**
  String get memberProfileOwnershipLabel;

  /// No description provided for @memberProfilePaymentMethodLabel.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট পদ্ধতি'**
  String get memberProfilePaymentMethodLabel;

  /// No description provided for @memberProfilePaymentTitle.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধন পেমেন্ট'**
  String get memberProfilePaymentTitle;

  /// No description provided for @memberProfilePendingReviewNotice.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক প্রোফাইল হালনাগাদের কারণে আপনার সদস্যপদ বর্তমানে পর্যালোচনাধীন। পর্যালোচনার পর অনুমোদিত অবস্থা পুনরায় কার্যকর হবে।'**
  String get memberProfilePendingReviewNotice;

  /// No description provided for @memberProfilePermanentAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী'**
  String get memberProfilePermanentAddressLabel;

  /// No description provided for @memberProfilePersonalInfoTitle.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত তথ্য'**
  String get memberProfilePersonalInfoTitle;

  /// No description provided for @memberProfilePhotoLabel.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get memberProfilePhotoLabel;

  /// No description provided for @memberProfilePhotoUploadError.
  ///
  /// In bn, this message translates to:
  /// **'ছবি আপলোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberProfilePhotoUploadError;

  /// No description provided for @memberProfilePostOfficeLabel.
  ///
  /// In bn, this message translates to:
  /// **'ডাকঘর'**
  String get memberProfilePostOfficeLabel;

  /// No description provided for @memberProfilePropertyItemLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get memberProfilePropertyItemLabel;

  /// No description provided for @memberProfilePropertyTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get memberProfilePropertyTitle;

  /// No description provided for @memberProfileReceiptNoLabel.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ নং'**
  String get memberProfileReceiptNoLabel;

  /// No description provided for @memberProfileReceiptPhotoLabel.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রসিদ'**
  String get memberProfileReceiptPhotoLabel;

  /// No description provided for @memberProfileRelationLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্ক'**
  String get memberProfileRelationLabel;

  /// No description provided for @memberProfileRemovePhotoButton.
  ///
  /// In bn, this message translates to:
  /// **'সরান'**
  String get memberProfileRemovePhotoButton;

  /// No description provided for @memberProfileRequeueWarning.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্য পরিবর্তন করলে আপনার সদস্যপদ ব্যবস্থাপনা কমিটির পর্যালোচনার জন্য পুনরায় পাঠানো হবে।'**
  String get memberProfileRequeueWarning;

  /// No description provided for @memberProfileRoadLabel.
  ///
  /// In bn, this message translates to:
  /// **'সড়ক'**
  String get memberProfileRoadLabel;

  /// No description provided for @memberProfileSaveButton.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করুন'**
  String get memberProfileSaveButton;

  /// No description provided for @memberProfileSaveError.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল পরিবর্তন সংরক্ষণ করা যায়নি।'**
  String get memberProfileSaveError;

  /// No description provided for @memberProfileStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get memberProfileStatusApproved;

  /// No description provided for @memberProfileStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get memberProfileStatusPending;

  /// No description provided for @memberProfileStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get memberProfileStatusRejected;

  /// No description provided for @memberProfileSubmissionDateLabel.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধনের তারিখ'**
  String get memberProfileSubmissionDateLabel;

  /// No description provided for @memberProfileSubscriptionLabel.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা'**
  String get memberProfileSubscriptionLabel;

  /// No description provided for @memberProfileTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল'**
  String get memberProfileTitle;

  /// No description provided for @memberProfileUpazilaLabel.
  ///
  /// In bn, this message translates to:
  /// **'উপজেলা'**
  String get memberProfileUpazilaLabel;

  /// No description provided for @memberProfileUrgentContactTitle.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get memberProfileUrgentContactTitle;

  /// No description provided for @memberProfileViewFile.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল দেখুন'**
  String get memberProfileViewFile;

  /// No description provided for @memberPropertyRequestsActionsAdd.
  ///
  /// In bn, this message translates to:
  /// **'সংযোজন'**
  String get memberPropertyRequestsActionsAdd;

  /// No description provided for @memberPropertyRequestsActionsDelete.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলা'**
  String get memberPropertyRequestsActionsDelete;

  /// No description provided for @memberPropertyRequestsActionsEdit.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধন'**
  String get memberPropertyRequestsActionsEdit;

  /// No description provided for @memberPropertyRequestsAddButton.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি যোগ করুন'**
  String get memberPropertyRequestsAddButton;

  /// No description provided for @memberPropertyRequestsAddDocButton.
  ///
  /// In bn, this message translates to:
  /// **'নথি যোগ করুন'**
  String get memberPropertyRequestsAddDocButton;

  /// No description provided for @memberPropertyRequestsAddTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংযোজনের অনুরোধ'**
  String get memberPropertyRequestsAddTitle;

  /// No description provided for @memberPropertyRequestsDocDropped.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দেওয়া হবে'**
  String get memberPropertyRequestsDocDropped;

  /// No description provided for @memberPropertyRequestsDocIncomplete.
  ///
  /// In bn, this message translates to:
  /// **'নথির ধরন নির্বাচন করে ফাইল সংযুক্ত করুন।'**
  String get memberPropertyRequestsDocIncomplete;

  /// No description provided for @memberPropertyRequestsDocKept.
  ///
  /// In bn, this message translates to:
  /// **'রাখা হবে'**
  String get memberPropertyRequestsDocKept;

  /// No description provided for @memberPropertyRequestsEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংশোধনের অনুরোধ'**
  String get memberPropertyRequestsEditTitle;

  /// No description provided for @memberPropertyRequestsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংক্রান্ত অনুরোধ লোড করা যায়নি।'**
  String get memberPropertyRequestsErrorsLoadFailed;

  /// No description provided for @memberPropertyRequestsErrorsPropertyNotFound.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধকৃত সম্পত্তিটি পাওয়া যায়নি।'**
  String get memberPropertyRequestsErrorsPropertyNotFound;

  /// No description provided for @memberPropertyRequestsErrorsSubmitFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ পাঠানো যায়নি। আবার চেষ্টা করুন।'**
  String get memberPropertyRequestsErrorsSubmitFailed;

  /// No description provided for @memberPropertyRequestsErrorsWithdrawFailed.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ প্রত্যাহার করা যায়নি।'**
  String get memberPropertyRequestsErrorsWithdrawFailed;

  /// No description provided for @memberPropertyRequestsExistingDocsLabel.
  ///
  /// In bn, this message translates to:
  /// **'বিদ্যমান নথি'**
  String get memberPropertyRequestsExistingDocsLabel;

  /// No description provided for @memberPropertyRequestsFormSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার পরিবর্তনটি প্রশাসকের পর্যালোচনার জন্য জমা দিন।'**
  String get memberPropertyRequestsFormSubtitle;

  /// No description provided for @memberPropertyRequestsListTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংক্রান্ত অনুরোধ'**
  String get memberPropertyRequestsListTitle;

  /// No description provided for @memberPropertyRequestsNewDocsLabel.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নথি যোগ করুন'**
  String get memberPropertyRequestsNewDocsLabel;

  /// No description provided for @memberPropertyRequestsNoExistingDocs.
  ///
  /// In bn, this message translates to:
  /// **'এই সম্পত্তিতে কোনো বিদ্যমান নথি নেই।'**
  String get memberPropertyRequestsNoExistingDocs;

  /// No description provided for @memberPropertyRequestsNoRequests.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো সম্পত্তি সংক্রান্ত অনুরোধ নেই।'**
  String get memberPropertyRequestsNoRequests;

  /// No description provided for @memberPropertyRequestsPropertySectionTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির তথ্য'**
  String get memberPropertyRequestsPropertySectionTitle;

  /// No description provided for @memberPropertyRequestsStatusLabelsApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get memberPropertyRequestsStatusLabelsApproved;

  /// No description provided for @memberPropertyRequestsStatusLabelsCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get memberPropertyRequestsStatusLabelsCancelled;

  /// No description provided for @memberPropertyRequestsStatusLabelsPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get memberPropertyRequestsStatusLabelsPending;

  /// No description provided for @memberPropertyRequestsSubmitButton.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ পাঠান'**
  String get memberPropertyRequestsSubmitButton;

  /// No description provided for @memberPropertyRequestsSuccessSent.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অনুরোধ পর্যালোচনার জন্য পাঠানো হয়েছে।'**
  String get memberPropertyRequestsSuccessSent;

  /// No description provided for @memberPropertyRequestsWithdrawButton.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার'**
  String get memberPropertyRequestsWithdrawButton;

  /// No description provided for @memberPropertyRequestsWithdrawModalConfirmLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার করুন'**
  String get memberPropertyRequestsWithdrawModalConfirmLabel;

  /// No description provided for @memberPropertyRequestsWithdrawModalMessage.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অপেক্ষমাণ অনুরোধটি বাতিল হবে। এটি আর ফেরানো যাবে না।'**
  String get memberPropertyRequestsWithdrawModalMessage;

  /// No description provided for @memberPropertyRequestsWithdrawModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ প্রত্যাহার'**
  String get memberPropertyRequestsWithdrawModalTitle;

  /// No description provided for @memberPropertyRequestsWithdrawnSuccess.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধটি প্রত্যাহার করা হয়েছে।'**
  String get memberPropertyRequestsWithdrawnSuccess;

  /// No description provided for @memberRoadmapActionsImage.
  ///
  /// In bn, this message translates to:
  /// **'শেয়ার করার জন্য ছবি'**
  String get memberRoadmapActionsImage;

  /// No description provided for @memberRoadmapActionsPdf.
  ///
  /// In bn, this message translates to:
  /// **'A4 প্রিন্ট / PDF'**
  String get memberRoadmapActionsPdf;

  /// No description provided for @memberRoadmapActionsSlides.
  ///
  /// In bn, this message translates to:
  /// **'স্লাইড আকারে দেখুন'**
  String get memberRoadmapActionsSlides;

  /// No description provided for @memberRoadmapCompletedOn.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন: {date}'**
  String memberRoadmapCompletedOn(Object date);

  /// No description provided for @memberRoadmapEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই সময়সীমায় এখনো কোনো পরিকল্পনা যোগ করা হয়নি।'**
  String get memberRoadmapEmpty;

  /// No description provided for @memberRoadmapEmptyFiltered.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো পরিকল্পনা নেই।'**
  String get memberRoadmapEmptyFiltered;

  /// No description provided for @memberRoadmapExportError.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড তৈরি করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberRoadmapExportError;

  /// No description provided for @memberRoadmapFilterAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get memberRoadmapFilterAll;

  /// No description provided for @memberRoadmapFilterDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get memberRoadmapFilterDone;

  /// No description provided for @memberRoadmapFilterInProgress.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get memberRoadmapFilterInProgress;

  /// No description provided for @memberRoadmapFilterPlanned.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পিত'**
  String get memberRoadmapFilterPlanned;

  /// No description provided for @memberRoadmapFocusNow.
  ///
  /// In bn, this message translates to:
  /// **'এখন যেদিকে মনোযোগ'**
  String get memberRoadmapFocusNow;

  /// No description provided for @memberRoadmapLastUpdated.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ আপডেট: {date}'**
  String memberRoadmapLastUpdated(Object date);

  /// No description provided for @memberRoadmapLoadError.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get memberRoadmapLoadError;

  /// No description provided for @memberRoadmapOverallProgress.
  ///
  /// In bn, this message translates to:
  /// **'সার্বিক অগ্রগতি'**
  String get memberRoadmapOverallProgress;

  /// No description provided for @memberRoadmapProgressShort.
  ///
  /// In bn, this message translates to:
  /// **'{done}/{total} সম্পন্ন — {pct}%'**
  String memberRoadmapProgressShort(Object done, Object pct, Object total);

  /// No description provided for @memberRoadmapSlidesNext.
  ///
  /// In bn, this message translates to:
  /// **'পরের স্লাইড'**
  String get memberRoadmapSlidesNext;

  /// No description provided for @memberRoadmapSlidesPrev.
  ///
  /// In bn, this message translates to:
  /// **'আগের স্লাইড'**
  String get memberRoadmapSlidesPrev;

  /// No description provided for @memberRoadmapStatusDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get memberRoadmapStatusDone;

  /// No description provided for @memberRoadmapStatusInProgress.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get memberRoadmapStatusInProgress;

  /// No description provided for @memberRoadmapStatusPlanned.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পিত'**
  String get memberRoadmapStatusPlanned;

  /// No description provided for @memberRoadmapSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আমরা কোথায় আছি, কোথায় যাচ্ছি এবং কীভাবে যাচ্ছি।'**
  String get memberRoadmapSubtitle;

  /// No description provided for @memberRoadmapTarget.
  ///
  /// In bn, this message translates to:
  /// **'লক্ষ্য: {date}'**
  String memberRoadmapTarget(Object date);

  /// No description provided for @memberRoadmapTitle.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের পরিকল্পনা'**
  String get memberRoadmapTitle;

  /// No description provided for @memberRoadmapWeAreHere.
  ///
  /// In bn, this message translates to:
  /// **'আমরা এখানে'**
  String get memberRoadmapWeAreHere;

  /// No description provided for @memberRoadmapWhereSummary.
  ///
  /// In bn, this message translates to:
  /// **'মোট {total}টি পরিকল্পনার মধ্যে {done}টি সম্পন্ন হয়েছে।'**
  String memberRoadmapWhereSummary(Object done, Object total);

  /// No description provided for @navAdmin.
  ///
  /// In bn, this message translates to:
  /// **'প্রশাসক'**
  String get navAdmin;

  /// No description provided for @navAuditLog.
  ///
  /// In bn, this message translates to:
  /// **'অডিট লগ'**
  String get navAuditLog;

  /// No description provided for @navChangePassword.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড পরিবর্তন'**
  String get navChangePassword;

  /// No description provided for @navConfigLists.
  ///
  /// In bn, this message translates to:
  /// **'কনফিগ তালিকা'**
  String get navConfigLists;

  /// No description provided for @navCostShares.
  ///
  /// In bn, this message translates to:
  /// **'খরচের ভাগ'**
  String get navCostShares;

  /// No description provided for @navDashboard.
  ///
  /// In bn, this message translates to:
  /// **'ড্যাশবোর্ড'**
  String get navDashboard;

  /// No description provided for @navEvents.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get navEvents;

  /// No description provided for @navEventsManagement.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান ব্যবস্থাপনা'**
  String get navEventsManagement;

  /// No description provided for @navFeeSettings.
  ///
  /// In bn, this message translates to:
  /// **'ফি সেটিংস'**
  String get navFeeSettings;

  /// No description provided for @navFinanceManagement.
  ///
  /// In bn, this message translates to:
  /// **'আর্থিক ব্যবস্থাপনা'**
  String get navFinanceManagement;

  /// No description provided for @navFundTransparency.
  ///
  /// In bn, this message translates to:
  /// **'ফান্ড স্বচ্ছতা'**
  String get navFundTransparency;

  /// No description provided for @navInstallments.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি'**
  String get navInstallments;

  /// No description provided for @navLogin.
  ///
  /// In bn, this message translates to:
  /// **'লগইন'**
  String get navLogin;

  /// No description provided for @navLogout.
  ///
  /// In bn, this message translates to:
  /// **'বের হোন'**
  String get navLogout;

  /// No description provided for @navMembersList.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য তালিকা'**
  String get navMembersList;

  /// No description provided for @navNotices.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ'**
  String get navNotices;

  /// No description provided for @navNoticesManagement.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ ব্যবস্থাপনা'**
  String get navNoticesManagement;

  /// No description provided for @navPaymentVerifications.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট যাচাই'**
  String get navPaymentVerifications;

  /// No description provided for @navProfile.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল'**
  String get navProfile;

  /// No description provided for @navPropertyRequests.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি সংক্রান্ত অনুরোধ'**
  String get navPropertyRequests;

  /// No description provided for @navRegister.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন করুন'**
  String get navRegister;

  /// No description provided for @navResolutionBook.
  ///
  /// In bn, this message translates to:
  /// **'রেজোলিউশন বুক'**
  String get navResolutionBook;

  /// No description provided for @navRoadmap.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের পরিকল্পনা'**
  String get navRoadmap;

  /// No description provided for @navRoadmapManagement.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পনা ব্যবস্থাপনা'**
  String get navRoadmapManagement;

  /// No description provided for @navRolesPermissions.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা ও অনুমতি'**
  String get navRolesPermissions;

  /// No description provided for @navSocietyCosts.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটি খরচ'**
  String get navSocietyCosts;

  /// No description provided for @navSubmissions.
  ///
  /// In bn, this message translates to:
  /// **'সাবমিশন'**
  String get navSubmissions;

  /// No description provided for @noticesBackToList.
  ///
  /// In bn, this message translates to:
  /// **'সব নোটিশ'**
  String get noticesBackToList;

  /// No description provided for @noticesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো নোটিশ প্রকাশ করা হয়নি।'**
  String get noticesEmpty;

  /// No description provided for @noticesErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ লোড করা যায়নি।'**
  String get noticesErrorsLoadFailed;

  /// No description provided for @noticesNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই নোটিশটি আর পাওয়া যাচ্ছে না।'**
  String get noticesNotFound;

  /// No description provided for @noticesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটির ঘোষণা'**
  String get noticesSubtitle;

  /// No description provided for @noticesTitle.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ'**
  String get noticesTitle;

  /// No description provided for @passwordfieldHide.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড লুকান'**
  String get passwordfieldHide;

  /// No description provided for @passwordfieldShow.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড দেখুন'**
  String get passwordfieldShow;

  /// No description provided for @rbActionsAddMeeting.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সভা'**
  String get rbActionsAddMeeting;

  /// No description provided for @rbActionsEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা'**
  String get rbActionsEdit;

  /// No description provided for @rbActionsPdf.
  ///
  /// In bn, this message translates to:
  /// **'পিডিএফ ডাউনলোড'**
  String get rbActionsPdf;

  /// No description provided for @rbAttendanceAbsent.
  ///
  /// In bn, this message translates to:
  /// **'অনুপস্থিত'**
  String get rbAttendanceAbsent;

  /// No description provided for @rbAttendancePresent.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিত'**
  String get rbAttendancePresent;

  /// No description provided for @rbDetailAgenda.
  ///
  /// In bn, this message translates to:
  /// **'আলোচ্যসূচি'**
  String get rbDetailAgenda;

  /// No description provided for @rbDetailAttendanceTitle.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিতি'**
  String get rbDetailAttendanceTitle;

  /// No description provided for @rbDetailChair.
  ///
  /// In bn, this message translates to:
  /// **'সভাপতি'**
  String get rbDetailChair;

  /// No description provided for @rbDetailCreatedBy.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ড করেছেন {name}'**
  String rbDetailCreatedBy(Object name);

  /// No description provided for @rbDetailLastUpdated.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ হালনাগাদ {date}'**
  String rbDetailLastUpdated(Object date);

  /// No description provided for @rbDetailNextMeeting.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী সভা'**
  String get rbDetailNextMeeting;

  /// No description provided for @rbDetailNoAttendance.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিতি রেকর্ড করা হয়নি।'**
  String get rbDetailNoAttendance;

  /// No description provided for @rbDetailNoResolutions.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সিদ্ধান্ত রেকর্ড করা হয়নি।'**
  String get rbDetailNoResolutions;

  /// No description provided for @rbDetailNoSummary.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সারসংক্ষেপ লেখা হয়নি।'**
  String get rbDetailNoSummary;

  /// No description provided for @rbDetailNotSet.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত নয়'**
  String get rbDetailNotSet;

  /// No description provided for @rbDetailResolutionNo.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত-{no}'**
  String rbDetailResolutionNo(Object no);

  /// No description provided for @rbDetailSummary.
  ///
  /// In bn, this message translates to:
  /// **'আলোচনার সারসংক্ষেপ'**
  String get rbDetailSummary;

  /// No description provided for @rbExportError.
  ///
  /// In bn, this message translates to:
  /// **'পিডিএফ তৈরি করা যায়নি। আবার চেষ্টা করুন।'**
  String get rbExportError;

  /// No description provided for @rbFiltersAllStatuses.
  ///
  /// In bn, this message translates to:
  /// **'সব অবস্থা'**
  String get rbFiltersAllStatuses;

  /// No description provided for @rbFiltersAllTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get rbFiltersAllTypes;

  /// No description provided for @rbFiltersApply.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজুন'**
  String get rbFiltersApply;

  /// No description provided for @rbFiltersClear.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get rbFiltersClear;

  /// No description provided for @rbFiltersDateFrom.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ থেকে'**
  String get rbFiltersDateFrom;

  /// No description provided for @rbFiltersDateTo.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ পর্যন্ত'**
  String get rbFiltersDateTo;

  /// No description provided for @rbFiltersSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'সভা নম্বর, বিষয় বা সভাপতি দিয়ে খুঁজুন…'**
  String get rbFiltersSearchPlaceholder;

  /// No description provided for @rbFiltersStatus.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get rbFiltersStatus;

  /// No description provided for @rbFiltersType.
  ///
  /// In bn, this message translates to:
  /// **'সভার ধরন'**
  String get rbFiltersType;

  /// No description provided for @rbFormAddResolution.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত যোগ করুন'**
  String get rbFormAddResolution;

  /// No description provided for @rbFormAgenda.
  ///
  /// In bn, this message translates to:
  /// **'আলোচ্যসূচি'**
  String get rbFormAgenda;

  /// No description provided for @rbFormAgendaSummary.
  ///
  /// In bn, this message translates to:
  /// **'আলোচ্যসূচি ও সারসংক্ষেপ'**
  String get rbFormAgendaSummary;

  /// No description provided for @rbFormAssignee.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বে (ঐচ্ছিক)'**
  String get rbFormAssignee;

  /// No description provided for @rbFormAssigneePlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'কেউ নয়'**
  String get rbFormAssigneePlaceholder;

  /// No description provided for @rbFormAttachments.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ডিং ও সংযুক্তি (ঐচ্ছিক)'**
  String get rbFormAttachments;

  /// No description provided for @rbFormAttendance.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিতি'**
  String get rbFormAttendance;

  /// No description provided for @rbFormAttendancePlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নির্বাচন করুন…'**
  String get rbFormAttendancePlaceholder;

  /// No description provided for @rbFormAutoNo.
  ///
  /// In bn, this message translates to:
  /// **'স্বয়ংক্রিয়ভাবে প্রস্তাবিত'**
  String get rbFormAutoNo;

  /// No description provided for @rbFormChairperson.
  ///
  /// In bn, this message translates to:
  /// **'সভাপতি'**
  String get rbFormChairperson;

  /// No description provided for @rbFormChairpersonPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নির্বাচন করুন…'**
  String get rbFormChairpersonPlaceholder;

  /// No description provided for @rbFormDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get rbFormDate;

  /// No description provided for @rbFormDecision.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত'**
  String get rbFormDecision;

  /// No description provided for @rbFormDropzone.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল যোগ করতে চাপ দিন — ভিডিও, অডিও, ছবি বা চ্যাট লগ'**
  String get rbFormDropzone;

  /// No description provided for @rbFormDropzoneHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি ফাইল সর্বোচ্চ 100 MB'**
  String get rbFormDropzoneHint;

  /// No description provided for @rbFormDueDate.
  ///
  /// In bn, this message translates to:
  /// **'শেষ তারিখ (ঐচ্ছিক)'**
  String get rbFormDueDate;

  /// No description provided for @rbFormDuplicateNo.
  ///
  /// In bn, this message translates to:
  /// **'এই সভা নম্বরটি ইতিমধ্যে ব্যবহৃত। অন্য নম্বর দিন।'**
  String get rbFormDuplicateNo;

  /// No description provided for @rbFormEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'সভা সম্পাদনা'**
  String get rbFormEditTitle;

  /// No description provided for @rbFormFileTooLarge.
  ///
  /// In bn, this message translates to:
  /// **'একটি ফাইল 100 MB সীমা ছাড়িয়ে গেছে।'**
  String get rbFormFileTooLarge;

  /// No description provided for @rbFormMarkAllPresent.
  ///
  /// In bn, this message translates to:
  /// **'সবাই উপস্থিত'**
  String get rbFormMarkAllPresent;

  /// No description provided for @rbFormMeetingInfo.
  ///
  /// In bn, this message translates to:
  /// **'সভার তথ্য'**
  String get rbFormMeetingInfo;

  /// No description provided for @rbFormMeetingNo.
  ///
  /// In bn, this message translates to:
  /// **'সভা নম্বর'**
  String get rbFormMeetingNo;

  /// No description provided for @rbFormNextMeeting.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী সভার তারিখ (ঐচ্ছিক)'**
  String get rbFormNextMeeting;

  /// No description provided for @rbFormNotify.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের জন্য নোটিশ প্রকাশ করুন'**
  String get rbFormNotify;

  /// No description provided for @rbFormPresentCount.
  ///
  /// In bn, this message translates to:
  /// **'{present}/{total} উপস্থিত'**
  String rbFormPresentCount(Object present, Object total);

  /// No description provided for @rbFormRemoveFile.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দিন'**
  String get rbFormRemoveFile;

  /// No description provided for @rbFormRemoveResolution.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দিন'**
  String get rbFormRemoveResolution;

  /// No description provided for @rbFormResolutions.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত সিদ্ধান্ত'**
  String get rbFormResolutions;

  /// No description provided for @rbFormSave.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করুন'**
  String get rbFormSave;

  /// No description provided for @rbFormStatus.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get rbFormStatus;

  /// No description provided for @rbFormSubmit.
  ///
  /// In bn, this message translates to:
  /// **'সভার রেকর্ড সংরক্ষণ করুন'**
  String get rbFormSubmit;

  /// No description provided for @rbFormSaved.
  ///
  /// In bn, this message translates to:
  /// **'সভার রেকর্ড সংরক্ষিত হয়েছে।'**
  String get rbFormSaved;

  /// No description provided for @rbFormIncomplete.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ, সভাপতি, আলোচ্যসূচি ও প্রতিটি সিদ্ধান্ত লিখুন।'**
  String get rbFormIncomplete;

  /// No description provided for @rbFormSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সভা, উপস্থিতি ও সিদ্ধান্ত একসাথে এক বার জমা দিলেই সংরক্ষিত হবে।'**
  String get rbFormSubtitle;

  /// No description provided for @rbFormSummary.
  ///
  /// In bn, this message translates to:
  /// **'আলোচনার সারসংক্ষেপ'**
  String get rbFormSummary;

  /// No description provided for @rbFormTask.
  ///
  /// In bn, this message translates to:
  /// **'কাজ (ঐচ্ছিক)'**
  String get rbFormTask;

  /// No description provided for @rbFormTime.
  ///
  /// In bn, this message translates to:
  /// **'সময়'**
  String get rbFormTime;

  /// No description provided for @rbFormTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সভার রেকর্ড'**
  String get rbFormTitle;

  /// No description provided for @rbFormType.
  ///
  /// In bn, this message translates to:
  /// **'সভার ধরন'**
  String get rbFormType;

  /// No description provided for @rbFormVotesExceedInline.
  ///
  /// In bn, this message translates to:
  /// **'একটি সিদ্ধান্তের মোট ভোট উপস্থিত সদস্য সংখ্যা ({present}) এর বেশি হতে পারে না।'**
  String rbFormVotesExceedInline(Object present);

  /// No description provided for @rbListAttendance.
  ///
  /// In bn, this message translates to:
  /// **'{present}/{total} উপস্থিত'**
  String rbListAttendance(Object present, Object total);

  /// No description provided for @rbListEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো সভার রেকর্ড নেই।'**
  String get rbListEmpty;

  /// No description provided for @rbListEmptyFiltered.
  ///
  /// In bn, this message translates to:
  /// **'আপনার খোঁজার সাথে মেলে এমন কোনো সভা পাওয়া যায়নি।'**
  String get rbListEmptyFiltered;

  /// No description provided for @rbListResolutions.
  ///
  /// In bn, this message translates to:
  /// **'{count} টি সিদ্ধান্ত'**
  String rbListResolutions(Object count);

  /// No description provided for @rbListTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক সভা'**
  String get rbListTitle;

  /// No description provided for @rbLoadError.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get rbLoadError;

  /// No description provided for @rbNavNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get rbNavNext;

  /// No description provided for @rbNavPrevious.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ববর্তী'**
  String get rbNavPrevious;

  /// No description provided for @rbRecordingsDownload.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড'**
  String get rbRecordingsDownload;

  /// No description provided for @rbRecordingsDownloadError.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড ব্যর্থ হয়েছে।'**
  String get rbRecordingsDownloadError;

  /// No description provided for @rbRecordingsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো রেকর্ডিং বা সংযুক্তি নেই।'**
  String get rbRecordingsEmpty;

  /// No description provided for @rbRecordingsTitle.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ডিং ও সংযুক্তি'**
  String get rbRecordingsTitle;

  /// No description provided for @rbRecordingTypeVideo.
  ///
  /// In bn, this message translates to:
  /// **'ভিডিও'**
  String get rbRecordingTypeVideo;

  /// No description provided for @rbRecordingTypeAudio.
  ///
  /// In bn, this message translates to:
  /// **'অডিও'**
  String get rbRecordingTypeAudio;

  /// No description provided for @rbRecordingTypeScreenshot.
  ///
  /// In bn, this message translates to:
  /// **'স্ক্রিনশট'**
  String get rbRecordingTypeScreenshot;

  /// No description provided for @rbRecordingTypeChatLog.
  ///
  /// In bn, this message translates to:
  /// **'চ্যাট লগ'**
  String get rbRecordingTypeChatLog;

  /// No description provided for @rbRecordingsUpload.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল আপলোড'**
  String get rbRecordingsUpload;

  /// No description provided for @rbRecordingsUploadError.
  ///
  /// In bn, this message translates to:
  /// **'আপলোড ব্যর্থ হয়েছে। ফাইলের ধরন ও আকার দেখুন।'**
  String get rbRecordingsUploadError;

  /// No description provided for @rbResolutionDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get rbResolutionDone;

  /// No description provided for @rbResolutionInProgress.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get rbResolutionInProgress;

  /// No description provided for @rbResolutionPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get rbResolutionPending;

  /// No description provided for @rbStatusCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get rbStatusCancelled;

  /// No description provided for @rbStatusCompleted.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get rbStatusCompleted;

  /// No description provided for @rbStatusScheduled.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত'**
  String get rbStatusScheduled;

  /// No description provided for @rbSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সভার রেকর্ড, সিদ্ধান্ত ও উপস্থিতি — সব এক জায়গায়'**
  String get rbSubtitle;

  /// No description provided for @rbSummaryAvgAttendance.
  ///
  /// In bn, this message translates to:
  /// **'গড় উপস্থিতি'**
  String get rbSummaryAvgAttendance;

  /// No description provided for @rbSummaryOpenActions.
  ///
  /// In bn, this message translates to:
  /// **'অসম্পন্ন কাজ'**
  String get rbSummaryOpenActions;

  /// No description provided for @rbSummaryThisYear.
  ///
  /// In bn, this message translates to:
  /// **'এই বছরের সভা'**
  String get rbSummaryThisYear;

  /// No description provided for @rbSummaryTotalMeetings.
  ///
  /// In bn, this message translates to:
  /// **'মোট সভা'**
  String get rbSummaryTotalMeetings;

  /// No description provided for @rbTabsAttendance.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিতি'**
  String get rbTabsAttendance;

  /// No description provided for @rbTabsOverview.
  ///
  /// In bn, this message translates to:
  /// **'সংক্ষিপ্ত বিবরণ'**
  String get rbTabsOverview;

  /// No description provided for @rbTabsRecordings.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ডিং'**
  String get rbTabsRecordings;

  /// No description provided for @rbTabsResolutions.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত'**
  String get rbTabsResolutions;

  /// No description provided for @rbTitle.
  ///
  /// In bn, this message translates to:
  /// **'রেজোলিউশন বুক'**
  String get rbTitle;

  /// No description provided for @rbTypeOffline.
  ///
  /// In bn, this message translates to:
  /// **'অফলাইন'**
  String get rbTypeOffline;

  /// No description provided for @rbTypeOnline.
  ///
  /// In bn, this message translates to:
  /// **'অনলাইন'**
  String get rbTypeOnline;

  /// No description provided for @rbUpcomingLabel.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী সভা'**
  String get rbUpcomingLabel;

  /// No description provided for @rbVoteAgainst.
  ///
  /// In bn, this message translates to:
  /// **'বিপক্ষে'**
  String get rbVoteAgainst;

  /// No description provided for @rbVoteFor.
  ///
  /// In bn, this message translates to:
  /// **'পক্ষে'**
  String get rbVoteFor;

  /// No description provided for @rbVoteNeutral.
  ///
  /// In bn, this message translates to:
  /// **'নিরপেক্ষ'**
  String get rbVoteNeutral;

  /// No description provided for @registrationAddressInfoCurrentAddressTitle.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানা'**
  String get registrationAddressInfoCurrentAddressTitle;

  /// No description provided for @registrationAddressInfoDistrictLabel.
  ///
  /// In bn, this message translates to:
  /// **'জেলা'**
  String get registrationAddressInfoDistrictLabel;

  /// No description provided for @registrationAddressInfoDistrictRequired.
  ///
  /// In bn, this message translates to:
  /// **'জেলা আবশ্যক'**
  String get registrationAddressInfoDistrictRequired;

  /// No description provided for @registrationAddressInfoDivisionLabel.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ'**
  String get registrationAddressInfoDivisionLabel;

  /// No description provided for @registrationAddressInfoDivisionRequired.
  ///
  /// In bn, this message translates to:
  /// **'বিভাগ আবশ্যক'**
  String get registrationAddressInfoDivisionRequired;

  /// No description provided for @registrationAddressInfoHouseLabel.
  ///
  /// In bn, this message translates to:
  /// **'বাসা/হোল্ডিং নং'**
  String get registrationAddressInfoHouseLabel;

  /// No description provided for @registrationAddressInfoHouseRequired.
  ///
  /// In bn, this message translates to:
  /// **'বাসা/হোল্ডিং নং আবশ্যক'**
  String get registrationAddressInfoHouseRequired;

  /// No description provided for @registrationAddressInfoPermanentAddressTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা'**
  String get registrationAddressInfoPermanentAddressTitle;

  /// No description provided for @registrationAddressInfoPostOfficeLabel.
  ///
  /// In bn, this message translates to:
  /// **'ডাকঘর'**
  String get registrationAddressInfoPostOfficeLabel;

  /// No description provided for @registrationAddressInfoPostOfficeRequired.
  ///
  /// In bn, this message translates to:
  /// **'ডাকঘর আবশ্যক'**
  String get registrationAddressInfoPostOfficeRequired;

  /// No description provided for @registrationAddressInfoRoadLabel.
  ///
  /// In bn, this message translates to:
  /// **'রাস্তা/গ্রাম'**
  String get registrationAddressInfoRoadLabel;

  /// No description provided for @registrationAddressInfoRoadRequired.
  ///
  /// In bn, this message translates to:
  /// **'রাস্তা/গ্রাম আবশ্যক'**
  String get registrationAddressInfoRoadRequired;

  /// No description provided for @registrationAddressInfoSameAsCurrentLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানার সাথে একই'**
  String get registrationAddressInfoSameAsCurrentLabel;

  /// No description provided for @registrationAddressInfoSelectPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন করুন'**
  String get registrationAddressInfoSelectPlaceholder;

  /// No description provided for @registrationAddressInfoUpazilaLabel.
  ///
  /// In bn, this message translates to:
  /// **'উপজেলা/থানা'**
  String get registrationAddressInfoUpazilaLabel;

  /// No description provided for @registrationAddressInfoUpazilaRequired.
  ///
  /// In bn, this message translates to:
  /// **'উপজেলা/থানা আবশ্যক'**
  String get registrationAddressInfoUpazilaRequired;

  /// No description provided for @registrationConfirmationMessage.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদন সফলভাবে জমা হয়েছে। অনুগ্রহ করে যাচাই ও অনুমোদনের জন্য অপেক্ষা করুন।'**
  String get registrationConfirmationMessage;

  /// No description provided for @registrationConfirmationOkButton.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক আছে'**
  String get registrationConfirmationOkButton;

  /// No description provided for @registrationConfirmationReferenceLabel.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন নং:'**
  String get registrationConfirmationReferenceLabel;

  /// No description provided for @registrationConfirmationTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাবমিট সফল হয়েছে!'**
  String get registrationConfirmationTitle;

  /// No description provided for @registrationDeclarationConsentLabel.
  ///
  /// In bn, this message translates to:
  /// **'আমি সকল শর্তাবলীতে সম্মতি প্রদান করছি।'**
  String get registrationDeclarationConsentLabel;

  /// No description provided for @registrationDeclarationConsentRequired.
  ///
  /// In bn, this message translates to:
  /// **'অঙ্গীকারনামায় সম্মতি প্রদান আবশ্যক'**
  String get registrationDeclarationConsentRequired;

  /// No description provided for @registrationDeclarationText.
  ///
  /// In bn, this message translates to:
  /// **'আমি অঙ্গীকার করছি যে, উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটির গঠনতন্ত্র, নিয়ম-শৃঙ্খলা ও বিধি সংক্রান্ত সিদ্ধান্তসমূহ মেনে চলবো এবং সংগঠনের উদ্দেশ্য ও স্বার্থবিরোধী কোনো কর্মকাণ্ডে অংশগ্রহণ করবো না। সংগঠনের সিদ্ধান্তসমূহে সদস্যদের অধিকার, সম্পত্তির নিরাপত্তা, পারস্পরিক সহযোগিতা, সামাজিক কল্যাণ ও এলাকার উন্নয়নে দায়িত্বশীলভাবে সহযোগিতা করবো। উপরোক্ত তথ্যসমূহ আমার জ্ঞান ও বিশ্বাস অনুযায়ী সঠিক।'**
  String get registrationDeclarationText;

  /// No description provided for @registrationDeclarationTitle.
  ///
  /// In bn, this message translates to:
  /// **'অঙ্গীকারনামা'**
  String get registrationDeclarationTitle;

  /// No description provided for @registrationDraftDiscardDraft.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করে নতুন করে শুরু করুন'**
  String get registrationDraftDiscardDraft;

  /// No description provided for @registrationDraftDraftRestoredToast.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আগের অসম্পূর্ণ ফর্ম পুনরুদ্ধার করা হয়েছে'**
  String get registrationDraftDraftRestoredToast;

  /// No description provided for @registrationDraftDraftSaved.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া সংরক্ষিত'**
  String get registrationDraftDraftSaved;

  /// No description provided for @registrationDraftReattachFilesNotice.
  ///
  /// In bn, this message translates to:
  /// **'পুনরুদ্ধার করা ফর্মে সংযুক্ত ফাইলগুলো আবার সংযুক্ত করুন'**
  String get registrationDraftReattachFilesNotice;

  /// No description provided for @registrationHeaderFormBadge.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নিবন্ধন ও মালিকানা তথ্য ফরম'**
  String get registrationHeaderFormBadge;

  /// No description provided for @registrationHeaderLoginLink.
  ///
  /// In bn, this message translates to:
  /// **'লগইন'**
  String get registrationHeaderLoginLink;

  /// No description provided for @registrationHeaderLogoAlt.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠনের লোগো'**
  String get registrationHeaderLogoAlt;

  /// No description provided for @registrationHeaderOrgLocation.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া, সাভার, ঢাকা। | স্থাপিত : ২০২৬ ইং'**
  String get registrationHeaderOrgLocation;

  /// No description provided for @registrationHeaderOrgName.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি'**
  String get registrationHeaderOrgName;

  /// No description provided for @registrationHeaderOrgSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'(সকল জমি, বাড়ি ও ফ্ল্যাট মালিকদের ঐক্যবদ্ধ অরাজনৈতিক আবাসন সংগঠন)'**
  String get registrationHeaderOrgSubtitle;

  /// No description provided for @registrationHeaderStepperAriaLabel.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধন ধাপসমূহ'**
  String get registrationHeaderStepperAriaLabel;

  /// No description provided for @registrationHeaderSubmissionDateLabel.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধনের তারিখ'**
  String get registrationHeaderSubmissionDateLabel;

  /// No description provided for @registrationMemberInfoClearPhotoButton.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get registrationMemberInfoClearPhotoButton;

  /// No description provided for @registrationMemberInfoDobLabel.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get registrationMemberInfoDobLabel;

  /// No description provided for @registrationMemberInfoEmailLabel.
  ///
  /// In bn, this message translates to:
  /// **'ই-মেইল'**
  String get registrationMemberInfoEmailLabel;

  /// No description provided for @registrationMemberInfoFatherOrHusbandLabel.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী'**
  String get registrationMemberInfoFatherOrHusbandLabel;

  /// No description provided for @registrationMemberInfoFullNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get registrationMemberInfoFullNameLabel;

  /// No description provided for @registrationMemberInfoGenderFemale.
  ///
  /// In bn, this message translates to:
  /// **'মহিলা'**
  String get registrationMemberInfoGenderFemale;

  /// No description provided for @registrationMemberInfoGenderLabel.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get registrationMemberInfoGenderLabel;

  /// No description provided for @registrationMemberInfoGenderMale.
  ///
  /// In bn, this message translates to:
  /// **'পুরুষ'**
  String get registrationMemberInfoGenderMale;

  /// No description provided for @registrationMemberInfoMemberPhotoRequired.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি আবশ্যক'**
  String get registrationMemberInfoMemberPhotoRequired;

  /// No description provided for @registrationMemberInfoMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল (WhatsApp)'**
  String get registrationMemberInfoMobileLabel;

  /// No description provided for @registrationMemberInfoMotherLabel.
  ///
  /// In bn, this message translates to:
  /// **'মাতা'**
  String get registrationMemberInfoMotherLabel;

  /// No description provided for @registrationMemberInfoNationalityLabel.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয়তা'**
  String get registrationMemberInfoNationalityLabel;

  /// No description provided for @registrationMemberInfoNidLabel.
  ///
  /// In bn, this message translates to:
  /// **'NID নং'**
  String get registrationMemberInfoNidLabel;

  /// No description provided for @registrationMemberInfoNidPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'১০-১৭ সংখ্যা'**
  String get registrationMemberInfoNidPlaceholder;

  /// No description provided for @registrationMemberInfoOccupationLabel.
  ///
  /// In bn, this message translates to:
  /// **'পেশা'**
  String get registrationMemberInfoOccupationLabel;

  /// No description provided for @registrationMemberInfoPhotoAlt.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get registrationMemberInfoPhotoAlt;

  /// No description provided for @registrationMemberInfoPhotoPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get registrationMemberInfoPhotoPlaceholder;

  /// No description provided for @registrationNavNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get registrationNavNext;

  /// No description provided for @registrationNavPrevious.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ববর্তী'**
  String get registrationNavPrevious;

  /// No description provided for @registrationNavSubmit.
  ///
  /// In bn, this message translates to:
  /// **'ফর্ম সাবমিট করুন'**
  String get registrationNavSubmit;

  /// No description provided for @registrationNavSubmitting.
  ///
  /// In bn, this message translates to:
  /// **'সাবমিট হচ্ছে...'**
  String get registrationNavSubmitting;

  /// No description provided for @registrationNomineeAddMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও মনোনীত ব্যক্তি যোগ করুন'**
  String get registrationNomineeAddMore;

  /// No description provided for @registrationNomineeAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get registrationNomineeAddressLabel;

  /// No description provided for @registrationNomineeMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get registrationNomineeMobileLabel;

  /// No description provided for @registrationNomineeNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get registrationNomineeNameLabel;

  /// No description provided for @registrationNomineeNomineeNumberTitle.
  ///
  /// In bn, this message translates to:
  /// **'মনোনীত ব্যক্তি {number}'**
  String registrationNomineeNomineeNumberTitle(Object number);

  /// No description provided for @registrationNomineeRelationLabel.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী / সম্পর্ক'**
  String get registrationNomineeRelationLabel;

  /// No description provided for @registrationNomineeRemove.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get registrationNomineeRemove;

  /// No description provided for @registrationNomineeSameAsUrgentContactLabel.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের তথ্য থেকে একই তথ্য ব্যবহার করুন'**
  String get registrationNomineeSameAsUrgentContactLabel;

  /// No description provided for @registrationPaymentAdmissionFeeHint.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ভর্তি ফি — সংগঠন কর্তৃক নির্ধারিত, এখানে পরিবর্তনযোগ্য নয়'**
  String get registrationPaymentAdmissionFeeHint;

  /// No description provided for @registrationPaymentAdmissionFeeLabel.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি (টাকা)'**
  String get registrationPaymentAdmissionFeeLabel;

  /// No description provided for @registrationPaymentAdmissionFeeLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ভর্তি ফি লোড করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get registrationPaymentAdmissionFeeLoadFailed;

  /// No description provided for @registrationPaymentAdmissionFeeLoading.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ভর্তি ফি লোড হচ্ছে…'**
  String get registrationPaymentAdmissionFeeLoading;

  /// No description provided for @registrationPaymentAdmissionFeeRequired.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি আবশ্যক'**
  String get registrationPaymentAdmissionFeeRequired;

  /// No description provided for @registrationPaymentAdmissionFeeRetry.
  ///
  /// In bn, this message translates to:
  /// **'পুনরায় চেষ্টা'**
  String get registrationPaymentAdmissionFeeRetry;

  /// No description provided for @registrationPaymentAttachReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদের ছবি সংযুক্ত করুন'**
  String get registrationPaymentAttachReceipt;

  /// No description provided for @registrationPaymentFileSizeError.
  ///
  /// In bn, this message translates to:
  /// **'ফাইলের সাইজ সর্বোচ্চ {maxMb} এমবি হতে হবে'**
  String registrationPaymentFileSizeError(Object maxMb);

  /// No description provided for @registrationPaymentFileTypeError.
  ///
  /// In bn, this message translates to:
  /// **'শুধুমাত্র JPG, PNG বা PDF ফাইল গ্রহণযোগ্য'**
  String get registrationPaymentFileTypeError;

  /// No description provided for @registrationPaymentMaxFileSizeHint.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ {maxMb} এমবি (JPG/PNG/PDF)'**
  String registrationPaymentMaxFileSizeHint(Object maxMb);

  /// No description provided for @registrationPaymentMethodLabel.
  ///
  /// In bn, this message translates to:
  /// **'মাধ্যম'**
  String get registrationPaymentMethodLabel;

  /// No description provided for @registrationPaymentPaymentMethodRequired.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট মাধ্যম আবশ্যক'**
  String get registrationPaymentPaymentMethodRequired;

  /// No description provided for @registrationPaymentReceiptImageLabel.
  ///
  /// In bn, this message translates to:
  /// **'মানি রসিদের ছবি'**
  String get registrationPaymentReceiptImageLabel;

  /// No description provided for @registrationPaymentReceiptNoLabel.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ নং/Transaction ID'**
  String get registrationPaymentReceiptNoLabel;

  /// No description provided for @registrationPaymentRemoveFile.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get registrationPaymentRemoveFile;

  /// No description provided for @registrationPaymentRoutingNumberLabel.
  ///
  /// In bn, this message translates to:
  /// **'রাউটিং নং'**
  String get registrationPaymentRoutingNumberLabel;

  /// No description provided for @registrationPaymentSubscriptionBaseSummary.
  ///
  /// In bn, this message translates to:
  /// **'ভিত্তি: {amount} টাকা'**
  String registrationPaymentSubscriptionBaseSummary(Object amount);

  /// No description provided for @registrationPaymentSubscriptionExtraSummary.
  ///
  /// In bn, this message translates to:
  /// **'+ অতিরিক্ত {extra}টি শতাংশ (আংশিক শতাংশও পূর্ণ ধরা হয়) = {amount} টাকা'**
  String registrationPaymentSubscriptionExtraSummary(
      Object amount, Object extra);

  /// No description provided for @registrationPaymentSubscriptionHint.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠন কর্তৃক নির্ধারিত, এখানে পরিবর্তনযোগ্য নয়'**
  String get registrationPaymentSubscriptionHint;

  /// No description provided for @registrationPaymentSubscriptionLabel.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা (টাকা)'**
  String get registrationPaymentSubscriptionLabel;

  /// No description provided for @registrationPaymentSubscriptionLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার পরিমাণ হিসাব করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get registrationPaymentSubscriptionLoadFailed;

  /// No description provided for @registrationPaymentSubscriptionLoading.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদার পরিমাণ হিসাব করা হচ্ছে…'**
  String get registrationPaymentSubscriptionLoading;

  /// No description provided for @registrationPaymentSubscriptionRequired.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা আবশ্যক'**
  String get registrationPaymentSubscriptionRequired;

  /// No description provided for @registrationPaymentSubscriptionRetry.
  ///
  /// In bn, this message translates to:
  /// **'পুনরায় চেষ্টা'**
  String get registrationPaymentSubscriptionRetry;

  /// No description provided for @registrationPaymentTotalAmountSummary.
  ///
  /// In bn, this message translates to:
  /// **'= মোট {amount}৳'**
  String registrationPaymentTotalAmountSummary(Object amount);

  /// No description provided for @registrationPropertyApplicableDocsLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রযোজ্য কাগজ'**
  String get registrationPropertyApplicableDocsLabel;

  /// No description provided for @registrationPropertyAttachFileButton.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল সংযুক্ত করুন'**
  String get registrationPropertyAttachFileButton;

  /// No description provided for @registrationPropertyCountLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির সংখ্যা'**
  String get registrationPropertyCountLabel;

  /// No description provided for @registrationPropertyDagNoCsRequired.
  ///
  /// In bn, this message translates to:
  /// **'CS দাগ নং আবশ্যক'**
  String get registrationPropertyDagNoCsRequired;

  /// No description provided for @registrationPropertyDagNoLabel.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নং'**
  String get registrationPropertyDagNoLabel;

  /// No description provided for @registrationPropertyDagNoRsRequired.
  ///
  /// In bn, this message translates to:
  /// **'RS দাগ নং আবশ্যক'**
  String get registrationPropertyDagNoRsRequired;

  /// No description provided for @registrationPropertyDocFileMissing.
  ///
  /// In bn, this message translates to:
  /// **'এই কাগজের ফাইল সংযুক্ত করা আবশ্যক'**
  String get registrationPropertyDocFileMissing;

  /// No description provided for @registrationPropertyDocFileSizeError.
  ///
  /// In bn, this message translates to:
  /// **'ফাইলের সাইজ সর্বোচ্চ {maxMb} এমবি হতে হবে'**
  String registrationPropertyDocFileSizeError(Object maxMb);

  /// No description provided for @registrationPropertyDocFileTypeError.
  ///
  /// In bn, this message translates to:
  /// **'শুধুমাত্র JPG, PNG বা PDF ফাইল গ্রহণযোগ্য'**
  String get registrationPropertyDocFileTypeError;

  /// No description provided for @registrationPropertyHoldingNumberLabel.
  ///
  /// In bn, this message translates to:
  /// **'হোল্ডিং নম্বর'**
  String get registrationPropertyHoldingNumberLabel;

  /// No description provided for @registrationPropertyItemTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get registrationPropertyItemTitle;

  /// No description provided for @registrationPropertyJointOwnerCountLabel.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিকগণের সংখ্যা'**
  String get registrationPropertyJointOwnerCountLabel;

  /// No description provided for @registrationPropertyJointOwnerCountRequired.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিকগণের সংখ্যা আবশ্যক'**
  String get registrationPropertyJointOwnerCountRequired;

  /// No description provided for @registrationPropertyKhatianNoLabel.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get registrationPropertyKhatianNoLabel;

  /// No description provided for @registrationPropertyKhatianNoRequired.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং আবশ্যক'**
  String get registrationPropertyKhatianNoRequired;

  /// No description provided for @registrationPropertyLandQuantityInvalid.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ শূন্যের চেয়ে বেশি হতে হবে'**
  String get registrationPropertyLandQuantityInvalid;

  /// No description provided for @registrationPropertyLandQuantityLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ (শতাংশ):'**
  String get registrationPropertyLandQuantityLabel;

  /// No description provided for @registrationPropertyLandQuantityPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: ২.৫'**
  String get registrationPropertyLandQuantityPlaceholder;

  /// No description provided for @registrationPropertyLandQuantityRequired.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ আবশ্যক'**
  String get registrationPropertyLandQuantityRequired;

  /// No description provided for @registrationPropertyMaxFileSizeNote.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ {maxMb} এমবি (JPG/PNG/PDF)'**
  String registrationPropertyMaxFileSizeNote(Object maxMb);

  /// No description provided for @registrationPropertyMyShareQuantityInvalid.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ শূন্যের চেয়ে বেশি হতে হবে'**
  String get registrationPropertyMyShareQuantityInvalid;

  /// No description provided for @registrationPropertyMyShareQuantityLabel.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ (শতাংশ):'**
  String get registrationPropertyMyShareQuantityLabel;

  /// No description provided for @registrationPropertyMyShareQuantityPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: ১.২৫'**
  String get registrationPropertyMyShareQuantityPlaceholder;

  /// No description provided for @registrationPropertyMyShareQuantityRequired.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ আবশ্যক'**
  String get registrationPropertyMyShareQuantityRequired;

  /// No description provided for @registrationPropertyOwnershipLabel.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা'**
  String get registrationPropertyOwnershipLabel;

  /// No description provided for @registrationPropertyOwnershipRequired.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা আবশ্যক'**
  String get registrationPropertyOwnershipRequired;

  /// No description provided for @registrationPropertyRemoveFileButton.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get registrationPropertyRemoveFileButton;

  /// No description provided for @registrationPropertyTypeLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির ধরন'**
  String get registrationPropertyTypeLabel;

  /// No description provided for @registrationPropertyTypeOtherPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত লিখুন'**
  String get registrationPropertyTypeOtherPlaceholder;

  /// No description provided for @registrationPropertyTypeRequired.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির ধরন আবশ্যক'**
  String get registrationPropertyTypeRequired;

  /// No description provided for @registrationReviewDeclarationAccepted.
  ///
  /// In bn, this message translates to:
  /// **'সম্মতি প্রদান করা হয়েছে'**
  String get registrationReviewDeclarationAccepted;

  /// No description provided for @registrationReviewDeclarationNotAccepted.
  ///
  /// In bn, this message translates to:
  /// **'সম্মতি প্রদান করা হয়নি'**
  String get registrationReviewDeclarationNotAccepted;

  /// No description provided for @registrationReviewDeclarationTitle.
  ///
  /// In bn, this message translates to:
  /// **'অঙ্গীকার'**
  String get registrationReviewDeclarationTitle;

  /// No description provided for @registrationReviewEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা করুন'**
  String get registrationReviewEdit;

  /// No description provided for @registrationReviewFatherOrHusbandLabel.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী'**
  String get registrationReviewFatherOrHusbandLabel;

  /// No description provided for @registrationReviewIntro.
  ///
  /// In bn, this message translates to:
  /// **'সাবমিট করার আগে নিচের তথ্যগুলো যাচাই করে নিন।'**
  String get registrationReviewIntro;

  /// No description provided for @registrationReviewMemberInfoTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের তথ্য'**
  String get registrationReviewMemberInfoTitle;

  /// No description provided for @registrationReviewMethodLabel.
  ///
  /// In bn, this message translates to:
  /// **'মাধ্যম'**
  String get registrationReviewMethodLabel;

  /// No description provided for @registrationReviewMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get registrationReviewMobileLabel;

  /// No description provided for @registrationReviewNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get registrationReviewNameLabel;

  /// No description provided for @registrationReviewNomineeCountSummary.
  ///
  /// In bn, this message translates to:
  /// **'{count} জন'**
  String registrationReviewNomineeCountSummary(Object count);

  /// No description provided for @registrationReviewPaymentInfoTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট তথ্য'**
  String get registrationReviewPaymentInfoTitle;

  /// No description provided for @registrationReviewPropertyInfoTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির তথ্য'**
  String get registrationReviewPropertyInfoTitle;

  /// No description provided for @registrationReviewTotalPropertiesSummary.
  ///
  /// In bn, this message translates to:
  /// **'মোট সম্পত্তি: {count} টি'**
  String registrationReviewTotalPropertiesSummary(Object count);

  /// No description provided for @registrationReviewUrgentContactAndNomineeTitle.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ ও নমিনি'**
  String get registrationReviewUrgentContactAndNomineeTitle;

  /// No description provided for @registrationReviewUrgentContactLabel.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get registrationReviewUrgentContactLabel;

  /// No description provided for @registrationSignatureSectionTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর'**
  String get registrationSignatureSectionTitle;

  /// No description provided for @registrationSignatureHint.
  ///
  /// In bn, this message translates to:
  /// **'নিচের বাক্সে স্বাক্ষর আঁকুন'**
  String get registrationSignatureHint;

  /// No description provided for @registrationSignatureClearButton.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলুন'**
  String get registrationSignatureClearButton;

  /// No description provided for @registrationSignatureSaveButton.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর সংরক্ষণ'**
  String get registrationSignatureSaveButton;

  /// No description provided for @registrationSignatureSavedButton.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর সংরক্ষিত'**
  String get registrationSignatureSavedButton;

  /// No description provided for @registrationStepShortLabelsMemberInfo.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get registrationStepShortLabelsMemberInfo;

  /// No description provided for @registrationStepShortLabelsNominee.
  ///
  /// In bn, this message translates to:
  /// **'নমিনি'**
  String get registrationStepShortLabelsNominee;

  /// No description provided for @registrationStepShortLabelsPayment.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট'**
  String get registrationStepShortLabelsPayment;

  /// No description provided for @registrationStepShortLabelsProperty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get registrationStepShortLabelsProperty;

  /// No description provided for @registrationStepShortLabelsReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনা'**
  String get registrationStepShortLabelsReview;

  /// No description provided for @registrationStepShortLabelsSignature.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর'**
  String get registrationStepShortLabelsSignature;

  /// No description provided for @registrationStepTitlesAddressInfo.
  ///
  /// In bn, this message translates to:
  /// **'২. ঠিকানার তথ্য'**
  String get registrationStepTitlesAddressInfo;

  /// No description provided for @registrationStepTitlesDeclarationAndSignature.
  ///
  /// In bn, this message translates to:
  /// **'অঙ্গীকার ও স্বাক্ষর'**
  String get registrationStepTitlesDeclarationAndSignature;

  /// No description provided for @registrationStepTitlesMemberInfo.
  ///
  /// In bn, this message translates to:
  /// **'১. সদস্যের ব্যক্তিগত তথ্য'**
  String get registrationStepTitlesMemberInfo;

  /// No description provided for @registrationStepTitlesNominee.
  ///
  /// In bn, this message translates to:
  /// **'৫. নমিনি'**
  String get registrationStepTitlesNominee;

  /// No description provided for @registrationStepTitlesPayment.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্টের তথ্য'**
  String get registrationStepTitlesPayment;

  /// No description provided for @registrationStepTitlesProperty.
  ///
  /// In bn, this message translates to:
  /// **'৩. আবাসন / সম্পত্তির মালিকানা তথ্য'**
  String get registrationStepTitlesProperty;

  /// No description provided for @registrationStepTitlesUrgentContact.
  ///
  /// In bn, this message translates to:
  /// **'৪. জরুরি যোগাযোগ'**
  String get registrationStepTitlesUrgentContact;

  /// No description provided for @registrationSubmitDuplicateApproved.
  ///
  /// In bn, this message translates to:
  /// **'আপনি ইতিমধ্যে সদস্য হিসেবে নিবন্ধিত। অনুগ্রহ করে লগইন করুন।'**
  String get registrationSubmitDuplicateApproved;

  /// No description provided for @registrationSubmitDuplicatePending.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদনটি অপেক্ষমাণ। অনুগ্রহ করে নিশ্চিতকরণের জন্য অপেক্ষা করুন।'**
  String get registrationSubmitDuplicatePending;

  /// No description provided for @registrationSubmitDuplicateTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন ইতিমধ্যে বিদ্যমান'**
  String get registrationSubmitDuplicateTitle;

  /// No description provided for @registrationSubmitErrorCode.
  ///
  /// In bn, this message translates to:
  /// **'কোড {status}'**
  String registrationSubmitErrorCode(Object status);

  /// No description provided for @registrationSubmitFeeNotConfigured.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি এখনো নির্ধারণ করা হয়নি। অনুগ্রহ করে অফিসে যোগাযোগ করুন।'**
  String get registrationSubmitFeeNotConfigured;

  /// No description provided for @registrationSubmitFieldsAdmissionFee.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি'**
  String get registrationSubmitFieldsAdmissionFee;

  /// No description provided for @registrationSubmitFieldsCurrentAddress.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানা'**
  String get registrationSubmitFieldsCurrentAddress;

  /// No description provided for @registrationSubmitFieldsDob.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get registrationSubmitFieldsDob;

  /// No description provided for @registrationSubmitFieldsEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get registrationSubmitFieldsEmail;

  /// No description provided for @registrationSubmitFieldsFatherOrHusband.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামীর নাম'**
  String get registrationSubmitFieldsFatherOrHusband;

  /// No description provided for @registrationSubmitFieldsFullName.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get registrationSubmitFieldsFullName;

  /// No description provided for @registrationSubmitFieldsGender.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ'**
  String get registrationSubmitFieldsGender;

  /// No description provided for @registrationSubmitFieldsMemberSignature.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের স্বাক্ষর'**
  String get registrationSubmitFieldsMemberSignature;

  /// No description provided for @registrationSubmitFieldsMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get registrationSubmitFieldsMobile;

  /// No description provided for @registrationSubmitFieldsMother.
  ///
  /// In bn, this message translates to:
  /// **'মাতার নাম'**
  String get registrationSubmitFieldsMother;

  /// No description provided for @registrationSubmitFieldsNationality.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয়তা'**
  String get registrationSubmitFieldsNationality;

  /// No description provided for @registrationSubmitFieldsNid.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্র নম্বর'**
  String get registrationSubmitFieldsNid;

  /// No description provided for @registrationSubmitFieldsNominees.
  ///
  /// In bn, this message translates to:
  /// **'নমিনি'**
  String get registrationSubmitFieldsNominees;

  /// No description provided for @registrationSubmitFieldsOccupation.
  ///
  /// In bn, this message translates to:
  /// **'পেশা'**
  String get registrationSubmitFieldsOccupation;

  /// No description provided for @registrationSubmitFieldsPaymentMethod.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের মাধ্যম'**
  String get registrationSubmitFieldsPaymentMethod;

  /// No description provided for @registrationSubmitFieldsPermanentAddress.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা'**
  String get registrationSubmitFieldsPermanentAddress;

  /// No description provided for @registrationSubmitFieldsProperties.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get registrationSubmitFieldsProperties;

  /// No description provided for @registrationSubmitFieldsReceiptNo.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ নম্বর'**
  String get registrationSubmitFieldsReceiptNo;

  /// No description provided for @registrationSubmitFieldsSubmissionDate.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধনের তারিখ'**
  String get registrationSubmitFieldsSubmissionDate;

  /// No description provided for @registrationSubmitFieldsSubscription.
  ///
  /// In bn, this message translates to:
  /// **'মাসিক চাঁদা'**
  String get registrationSubmitFieldsSubscription;

  /// No description provided for @registrationSubmitFieldsUrgentContactAddress.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের ঠিকানা'**
  String get registrationSubmitFieldsUrgentContactAddress;

  /// No description provided for @registrationSubmitFieldsUrgentContactMobile.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের মোবাইল'**
  String get registrationSubmitFieldsUrgentContactMobile;

  /// No description provided for @registrationSubmitFieldsUrgentContactName.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের নাম'**
  String get registrationSubmitFieldsUrgentContactName;

  /// No description provided for @registrationSubmitFieldsUrgentContactRelation.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের সম্পর্ক'**
  String get registrationSubmitFieldsUrgentContactRelation;

  /// No description provided for @registrationSubmitFileTooLarge.
  ///
  /// In bn, this message translates to:
  /// **'আপলোড করা ছবি বা ফাইল খুব বড়। ছোট ফাইল দিন (সর্বোচ্চ ১০ MB)।'**
  String get registrationSubmitFileTooLarge;

  /// No description provided for @registrationSubmitGenericError.
  ///
  /// In bn, this message translates to:
  /// **'সাবমিটে সমস্যা হয়েছে'**
  String get registrationSubmitGenericError;

  /// No description provided for @registrationSubmitInvalidData.
  ///
  /// In bn, this message translates to:
  /// **'কিছু তথ্য বা আপলোড করা ফাইল সঠিক নয়। যাচাই করে আবার চেষ্টা করুন।'**
  String get registrationSubmitInvalidData;

  /// No description provided for @registrationSubmitInvalidShareQuantity.
  ///
  /// In bn, this message translates to:
  /// **'জমির অংশের পরিমাণ সঠিক নয়। সম্পত্তির ধাপটি যাচাই করুন।'**
  String get registrationSubmitInvalidShareQuantity;

  /// No description provided for @registrationSubmitNetworkError.
  ///
  /// In bn, this message translates to:
  /// **'নেটওয়ার্কে সমস্যা। অনুগ্রহ করে আবার চেষ্টা করুন।'**
  String get registrationSubmitNetworkError;

  /// No description provided for @registrationSubmitReasonsInvalid.
  ///
  /// In bn, this message translates to:
  /// **'তথ্যটি সঠিক নয়'**
  String get registrationSubmitReasonsInvalid;

  /// No description provided for @registrationSubmitReasonsRequired.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্যটি আবশ্যক'**
  String get registrationSubmitReasonsRequired;

  /// No description provided for @registrationSubmitServerError.
  ///
  /// In bn, this message translates to:
  /// **'সার্ভারে সমস্যা হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get registrationSubmitServerError;

  /// No description provided for @registrationUrgentContactAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get registrationUrgentContactAddressLabel;

  /// No description provided for @registrationUrgentContactMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get registrationUrgentContactMobileLabel;

  /// No description provided for @registrationUrgentContactNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get registrationUrgentContactNameLabel;

  /// No description provided for @registrationUrgentContactRelationLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পর্ক'**
  String get registrationUrgentContactRelationLabel;

  /// No description provided for @registrationValidationApplicableDocsRequired.
  ///
  /// In bn, this message translates to:
  /// **'প্রযোজ্য কাগজ নির্বাচন আবশ্যক'**
  String get registrationValidationApplicableDocsRequired;

  /// No description provided for @registrationValidationCurrentAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ঠিকানা'**
  String get registrationValidationCurrentAddressLabel;

  /// No description provided for @registrationValidationDobRequired.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ আবশ্যক'**
  String get registrationValidationDobRequired;

  /// No description provided for @registrationValidationDocFileRequired.
  ///
  /// In bn, this message translates to:
  /// **'\"{docType}\" এর জন্য ফাইল সংযুক্ত করা আবশ্যক'**
  String registrationValidationDocFileRequired(Object docType);

  /// No description provided for @registrationValidationEmailInvalid.
  ///
  /// In bn, this message translates to:
  /// **'ই-মেইল সঠিক নয়'**
  String get registrationValidationEmailInvalid;

  /// No description provided for @registrationValidationFatherOrHusbandRequired.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী আবশ্যক'**
  String get registrationValidationFatherOrHusbandRequired;

  /// No description provided for @registrationValidationFullNameRequired.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম আবশ্যক'**
  String get registrationValidationFullNameRequired;

  /// No description provided for @registrationValidationGenderRequired.
  ///
  /// In bn, this message translates to:
  /// **'লিঙ্গ নির্বাচন করুন'**
  String get registrationValidationGenderRequired;

  /// No description provided for @registrationValidationJointOwnerCountRequired.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিকগণের সংখ্যা আবশ্যক'**
  String get registrationValidationJointOwnerCountRequired;

  /// No description provided for @registrationValidationLandQuantityInvalid.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ শূন্যের চেয়ে বেশি হতে হবে'**
  String get registrationValidationLandQuantityInvalid;

  /// No description provided for @registrationValidationLandQuantityRequired.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমির পরিমাণ আবশ্যক'**
  String get registrationValidationLandQuantityRequired;

  /// No description provided for @registrationValidationMobileInvalid.
  ///
  /// In bn, this message translates to:
  /// **'নম্বরটি ঠিক নয়। দেশ বেছে নিয়ে পুরো নম্বর লিখুন।'**
  String get registrationValidationMobileInvalid;

  /// No description provided for @registrationValidationMobileRequired.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল আবশ্যক'**
  String get registrationValidationMobileRequired;

  /// No description provided for @registrationValidationMotherRequired.
  ///
  /// In bn, this message translates to:
  /// **'মাতা আবশ্যক'**
  String get registrationValidationMotherRequired;

  /// No description provided for @registrationValidationMyShareQuantityExceedsTotal.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ মোট জমির পরিমাণের চেয়ে বেশি হতে পারবে না'**
  String get registrationValidationMyShareQuantityExceedsTotal;

  /// No description provided for @registrationValidationMyShareQuantityInvalid.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ শূন্যের চেয়ে বেশি হতে হবে'**
  String get registrationValidationMyShareQuantityInvalid;

  /// No description provided for @registrationValidationMyShareQuantityRequired.
  ///
  /// In bn, this message translates to:
  /// **'আমার অংশের পরিমাণ আবশ্যক'**
  String get registrationValidationMyShareQuantityRequired;

  /// No description provided for @registrationValidationNameRequired.
  ///
  /// In bn, this message translates to:
  /// **'নাম আবশ্যক'**
  String get registrationValidationNameRequired;

  /// No description provided for @registrationValidationNidInvalid.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্রের নম্বর ১০, ১৩ বা ১৭ সংখ্যার হতে হবে'**
  String get registrationValidationNidInvalid;

  /// No description provided for @registrationValidationNomineeLabel.
  ///
  /// In bn, this message translates to:
  /// **'মনোনীত ব্যক্তি #{number}'**
  String registrationValidationNomineeLabel(Object number);

  /// No description provided for @registrationValidationOwnershipRequired.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা আবশ্যক'**
  String get registrationValidationOwnershipRequired;

  /// No description provided for @registrationValidationPermanentAddressLabel.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা'**
  String get registrationValidationPermanentAddressLabel;

  /// No description provided for @registrationValidationPropertyCountRequired.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির সংখ্যা নির্বাচন করুন'**
  String get registrationValidationPropertyCountRequired;

  /// No description provided for @registrationValidationPropertyLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি #{number}'**
  String registrationValidationPropertyLabel(Object number);

  /// No description provided for @registrationValidationPropertyTypeRequired.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির ধরন আবশ্যক'**
  String get registrationValidationPropertyTypeRequired;

  /// No description provided for @registrationValidationUrgentContactLabel.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get registrationValidationUrgentContactLabel;

  /// No description provided for @brandOrgName.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সমিতি'**
  String get brandOrgName;

  /// No description provided for @commonLogout.
  ///
  /// In bn, this message translates to:
  /// **'লগ আউট'**
  String get commonLogout;

  /// No description provided for @commonLanguage.
  ///
  /// In bn, this message translates to:
  /// **'ভাষা'**
  String get commonLanguage;

  /// No description provided for @commonTheme.
  ///
  /// In bn, this message translates to:
  /// **'থিম'**
  String get commonTheme;

  /// No description provided for @commonStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get commonStatusPending;

  /// No description provided for @commonStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get commonStatusApproved;

  /// No description provided for @commonStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get commonStatusRejected;

  /// No description provided for @commonNoData.
  ///
  /// In bn, this message translates to:
  /// **'কোনো তথ্য পাওয়া যায়নি'**
  String get commonNoData;

  /// No description provided for @commonNetworkError.
  ///
  /// In bn, this message translates to:
  /// **'নেটওয়ার্ক সমস্যা — আবার চেষ্টা করুন'**
  String get commonNetworkError;

  /// No description provided for @commonServerError.
  ///
  /// In bn, this message translates to:
  /// **'সার্ভারে সমস্যা হয়েছে — কিছুক্ষণ পরে চেষ্টা করুন'**
  String get commonServerError;

  /// No description provided for @commonConfirmAction.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get commonConfirmAction;

  /// No description provided for @superadminTabsRoles.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা'**
  String get superadminTabsRoles;

  /// No description provided for @superadminTabsUsers.
  ///
  /// In bn, this message translates to:
  /// **'ব্যবহারকারী'**
  String get superadminTabsUsers;

  /// No description provided for @superadminRolesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো ভূমিকা পাওয়া যায়নি।'**
  String get superadminRolesEmpty;

  /// No description provided for @superadminUsersEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনও কোনো অ্যাডমিনিস্ট্রেটর নেই।'**
  String get superadminUsersEmpty;

  /// No description provided for @superadminRoleAdministrator.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিনিস্ট্রেটর'**
  String get superadminRoleAdministrator;

  /// No description provided for @superadminRoleExecutiveCommittee.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাহী কমিটি'**
  String get superadminRoleExecutiveCommittee;

  /// No description provided for @superadminRoleSuperAdmin.
  ///
  /// In bn, this message translates to:
  /// **'সুপার অ্যাডমিন'**
  String get superadminRoleSuperAdmin;

  /// No description provided for @superadminAuditClearFilters.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার সরিয়ে ফেলুন'**
  String get superadminAuditClearFilters;

  /// No description provided for @memberProfileCurrentHouseLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান বাড়ি'**
  String get memberProfileCurrentHouseLabel;

  /// No description provided for @memberProfileCurrentRoadLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান রাস্তা'**
  String get memberProfileCurrentRoadLabel;

  /// No description provided for @memberProfileCurrentPostOfficeLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ডাকঘর'**
  String get memberProfileCurrentPostOfficeLabel;

  /// No description provided for @memberProfileCurrentUpazilaLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান উপজেলা'**
  String get memberProfileCurrentUpazilaLabel;

  /// No description provided for @memberProfileCurrentDistrictLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান জেলা'**
  String get memberProfileCurrentDistrictLabel;

  /// No description provided for @memberProfileCurrentDivisionLabel.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান বিভাগ'**
  String get memberProfileCurrentDivisionLabel;

  /// No description provided for @memberProfileUrgentNameLabel.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগের নাম'**
  String get memberProfileUrgentNameLabel;

  /// No description provided for @memberProfileUrgentMobileLabel.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগের মোবাইল'**
  String get memberProfileUrgentMobileLabel;

  /// No description provided for @memberProfileMobileInvalid.
  ///
  /// In bn, this message translates to:
  /// **'নম্বরটি ঠিক নয়। দেশ বেছে নিয়ে পুরো নম্বর লিখুন।'**
  String get memberProfileMobileInvalid;

  /// No description provided for @memberProfilePropertyTypesLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির ধরন'**
  String get memberProfilePropertyTypesLabel;

  /// No description provided for @attachmentViewerMissing.
  ///
  /// In bn, this message translates to:
  /// **'ফাইলটি সার্ভারে নেই।'**
  String get attachmentViewerMissing;

  /// No description provided for @attachmentViewerDownloadFailed.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড ব্যর্থ হয়েছে। আবার চেষ্টা করুন।'**
  String get attachmentViewerDownloadFailed;

  /// No description provided for @attachmentViewerDownloadStarted.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড শুরু হয়েছে।'**
  String get attachmentViewerDownloadStarted;

  /// No description provided for @attachmentViewerPreviewUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'এই ফাইল ধরনটি অ্যাপে প্রিভিউ করা যায় না।'**
  String get attachmentViewerPreviewUnavailable;

  /// No description provided for @attachmentViewerDownloadOpen.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড করে খুলুন'**
  String get attachmentViewerDownloadOpen;

  /// No description provided for @memberFundTransparencyFiltersDateFrom.
  ///
  /// In bn, this message translates to:
  /// **'শুরুর তারিখ'**
  String get memberFundTransparencyFiltersDateFrom;

  /// No description provided for @memberFundTransparencyFiltersDateTo.
  ///
  /// In bn, this message translates to:
  /// **'শেষ তারিখ'**
  String get memberFundTransparencyFiltersDateTo;

  /// No description provided for @adminRoadmapStatusPlanned.
  ///
  /// In bn, this message translates to:
  /// **'পরিকল্পিত'**
  String get adminRoadmapStatusPlanned;

  /// No description provided for @adminRoadmapStatusInProgress.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get adminRoadmapStatusInProgress;

  /// No description provided for @adminRoadmapStatusDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get adminRoadmapStatusDone;

  /// No description provided for @adminPropertyRequestsPayloadCoOwners.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিক'**
  String get adminPropertyRequestsPayloadCoOwners;

  /// No description provided for @adminPropertyRequestsPayloadDocs.
  ///
  /// In bn, this message translates to:
  /// **'দলিলপত্র'**
  String get adminPropertyRequestsPayloadDocs;

  /// No description provided for @adminSocietyCostsSummaryMemberBilled.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের কাছে বিল'**
  String get adminSocietyCostsSummaryMemberBilled;

  /// No description provided for @adminFinanceManagementFiltersApply.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ করুন'**
  String get adminFinanceManagementFiltersApply;

  /// No description provided for @navNeighbours.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিবেশী তথ্য'**
  String get navNeighbours;

  /// No description provided for @memberNeighboursTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিবেশী তথ্য'**
  String get memberNeighboursTitle;

  /// No description provided for @memberNeighboursSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার দাগ ও আশেপাশের নিকটতম {count}টি দাগের মালিকদের সাথে সহজে যোগাযোগ করুন'**
  String memberNeighboursSubtitle(Object count);

  /// No description provided for @memberNeighboursPrivacyNote.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্য শুধুমাত্র প্রতিবেশীদের সাথে যোগাযোগের জন্য — অন্য কারো সাথে শেয়ার করবেন না।'**
  String get memberNeighboursPrivacyNote;

  /// No description provided for @memberNeighboursDagTypeLabel.
  ///
  /// In bn, this message translates to:
  /// **'দাগের ধরন'**
  String get memberNeighboursDagTypeLabel;

  /// No description provided for @memberNeighboursDagTypeRs.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ'**
  String get memberNeighboursDagTypeRs;

  /// No description provided for @memberNeighboursDagTypeCs.
  ///
  /// In bn, this message translates to:
  /// **'সিএস দাগ'**
  String get memberNeighboursDagTypeCs;

  /// No description provided for @memberNeighboursOwnDag.
  ///
  /// In bn, this message translates to:
  /// **'আপনার দাগ'**
  String get memberNeighboursOwnDag;

  /// No description provided for @memberNeighboursTableMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল নম্বর'**
  String get memberNeighboursTableMobile;

  /// No description provided for @memberNeighboursTableLandQuantity.
  ///
  /// In bn, this message translates to:
  /// **'জমির পরিমাণ'**
  String get memberNeighboursTableLandQuantity;

  /// No description provided for @memberNeighboursTableRsDag.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ'**
  String get memberNeighboursTableRsDag;

  /// No description provided for @memberNeighboursTableCsDag.
  ///
  /// In bn, this message translates to:
  /// **'সিএস দাগ'**
  String get memberNeighboursTableCsDag;

  /// No description provided for @memberNeighboursPositionSameDag.
  ///
  /// In bn, this message translates to:
  /// **'আপনার দাগে'**
  String get memberNeighboursPositionSameDag;

  /// No description provided for @memberNeighboursPositionAdjacent.
  ///
  /// In bn, this message translates to:
  /// **'পাশের দাগ'**
  String get memberNeighboursPositionAdjacent;

  /// No description provided for @memberNeighboursPositionNear.
  ///
  /// In bn, this message translates to:
  /// **'কাছাকাছি দাগ'**
  String get memberNeighboursPositionNear;

  /// No description provided for @memberNeighboursLandUnit.
  ///
  /// In bn, this message translates to:
  /// **'{value} শতাংশ'**
  String memberNeighboursLandUnit(Object value);

  /// No description provided for @memberNeighboursCall.
  ///
  /// In bn, this message translates to:
  /// **'কল'**
  String get memberNeighboursCall;

  /// No description provided for @memberNeighboursCallAria.
  ///
  /// In bn, this message translates to:
  /// **'{name}-কে কল করুন'**
  String memberNeighboursCallAria(Object name);

  /// No description provided for @memberNeighboursWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ'**
  String get memberNeighboursWhatsapp;

  /// No description provided for @memberNeighboursWhatsappAria.
  ///
  /// In bn, this message translates to:
  /// **'{name}-কে হোয়াটসঅ্যাপে বার্তা পাঠান'**
  String memberNeighboursWhatsappAria(Object name);

  /// No description provided for @memberNeighboursContactHidden.
  ///
  /// In bn, this message translates to:
  /// **'নম্বর গোপন রাখা হয়েছে'**
  String get memberNeighboursContactHidden;

  /// No description provided for @memberNeighboursEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'আপনার দাগের আশেপাশে কোনো নিবন্ধিত সদস্য পাওয়া যায়নি'**
  String get memberNeighboursEmptyState;

  /// No description provided for @memberNeighboursEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সদস্য যুক্ত হলে এখানে দেখা যাবে।'**
  String get memberNeighboursEmptyHint;

  /// No description provided for @memberNeighboursNoProperties.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্রোফাইলে কোনো সম্পত্তি যুক্ত নেই।'**
  String get memberNeighboursNoProperties;

  /// No description provided for @memberNeighboursNoDag.
  ///
  /// In bn, this message translates to:
  /// **'এই সম্পত্তিতে {type} নম্বর নেই — অন্য দাগের ধরন বেছে নিন।'**
  String memberNeighboursNoDag(Object type);

  /// No description provided for @memberNeighboursLoadError.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিবেশী তথ্য লোড করা যায়নি।'**
  String get memberNeighboursLoadError;

  /// No description provided for @memberNeighboursRateLimited.
  ///
  /// In bn, this message translates to:
  /// **'অনেকবার খোঁজা হয়েছে। কিছুক্ষণ পরে আবার চেষ্টা করুন।'**
  String get memberNeighboursRateLimited;

  /// No description provided for @memberNeighboursApprovedOnly.
  ///
  /// In bn, this message translates to:
  /// **'শুধুমাত্র অনুমোদিত সদস্যরা প্রতিবেশী তথ্য দেখতে পারেন।'**
  String get memberNeighboursApprovedOnly;

  /// No description provided for @memberNeighboursDialerUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'এই ডিভাইসে কল করা যাচ্ছে না।'**
  String get memberNeighboursDialerUnavailable;

  /// No description provided for @memberNeighboursWhatsappUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ খোলা যাচ্ছে না।'**
  String get memberNeighboursWhatsappUnavailable;

  /// No description provided for @memberProfileNeighbourDirectoryLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিবেশী তথ্যে আমার মোবাইল নম্বর দেখান'**
  String get memberProfileNeighbourDirectoryLabel;

  /// No description provided for @memberProfileNeighbourDirectoryHint.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করলে প্রতিবেশীরা শুধু আপনার নাম, জমির পরিমাণ ও দাগ দেখবেন।'**
  String get memberProfileNeighbourDirectoryHint;

  /// No description provided for @navPlotMap.
  ///
  /// In bn, this message translates to:
  /// **'জমির সীমানা ম্যাপ'**
  String get navPlotMap;

  /// No description provided for @boundaryDisclaimer.
  ///
  /// In bn, this message translates to:
  /// **'এটি সদস্য-চিহ্নিত আনুমানিক সীমানা; সরকারি জরিপ বা দলিলের বিকল্প নয়।'**
  String get boundaryDisclaimer;

  /// No description provided for @boundaryStatusPendingReview.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের অপেক্ষায়'**
  String get boundaryStatusPendingReview;

  /// No description provided for @boundaryStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get boundaryStatusApproved;

  /// No description provided for @boundaryStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get boundaryStatusRejected;

  /// No description provided for @boundaryStatusDisputed.
  ///
  /// In bn, this message translates to:
  /// **'মতবিরোধ'**
  String get boundaryStatusDisputed;

  /// No description provided for @boundaryStatusMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার সীমানা'**
  String get boundaryStatusMine;

  /// No description provided for @boundaryOwnerTitle.
  ///
  /// In bn, this message translates to:
  /// **'মালিকের তথ্য'**
  String get boundaryOwnerTitle;

  /// No description provided for @boundaryOwnerContactHidden.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ গোপন রাখা হয়েছে'**
  String get boundaryOwnerContactHidden;

  /// No description provided for @boundaryCall.
  ///
  /// In bn, this message translates to:
  /// **'কল'**
  String get boundaryCall;

  /// No description provided for @boundaryWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ'**
  String get boundaryWhatsapp;

  /// No description provided for @boundaryRsDag.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ'**
  String get boundaryRsDag;

  /// No description provided for @boundaryCsDag.
  ///
  /// In bn, this message translates to:
  /// **'সিএস দাগ'**
  String get boundaryCsDag;

  /// No description provided for @boundaryLandQuantity.
  ///
  /// In bn, this message translates to:
  /// **'জমির পরিমাণ'**
  String get boundaryLandQuantity;

  /// No description provided for @boundaryAreaLabel.
  ///
  /// In bn, this message translates to:
  /// **'এলাকা'**
  String get boundaryAreaLabel;

  /// No description provided for @boundaryAreaValues.
  ///
  /// In bn, this message translates to:
  /// **'{sqm} বর্গমিটার · {shotangsho} শতাংশ'**
  String boundaryAreaValues(Object sqm, Object shotangsho);

  /// No description provided for @boundaryAreaEstimateTag.
  ///
  /// In bn, this message translates to:
  /// **'আনুমানিক'**
  String get boundaryAreaEstimateTag;

  /// No description provided for @boundaryOwnerLoadError.
  ///
  /// In bn, this message translates to:
  /// **'মালিকের তথ্য আনা যায়নি।'**
  String get boundaryOwnerLoadError;

  /// No description provided for @boundaryLoadError.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপের তথ্য আনা যায়নি।'**
  String get boundaryLoadError;

  /// No description provided for @boundarySearchDagHint.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নম্বর দিয়ে খুঁজুন'**
  String get boundarySearchDagHint;

  /// No description provided for @boundaryMyLocation.
  ///
  /// In bn, this message translates to:
  /// **'আমার অবস্থান'**
  String get boundaryMyLocation;

  /// No description provided for @boundaryLayerStreet.
  ///
  /// In bn, this message translates to:
  /// **'স্ট্রিট'**
  String get boundaryLayerStreet;

  /// No description provided for @boundaryLayerSatellite.
  ///
  /// In bn, this message translates to:
  /// **'স্যাটেলাইট'**
  String get boundaryLayerSatellite;

  /// No description provided for @boundaryReport.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট করুন'**
  String get boundaryReport;

  /// No description provided for @boundaryReportNoteHint.
  ///
  /// In bn, this message translates to:
  /// **'সমস্যাটি লিখুন'**
  String get boundaryReportNoteHint;

  /// No description provided for @boundaryReportSubmit.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট পাঠান'**
  String get boundaryReportSubmit;

  /// No description provided for @boundaryReportSent.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট গৃহীত হয়েছে।'**
  String get boundaryReportSent;

  /// No description provided for @boundaryReportError.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট পাঠানো যায়নি।'**
  String get boundaryReportError;

  /// No description provided for @boundaryEditorTitle.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা আঁকুন'**
  String get boundaryEditorTitle;

  /// No description provided for @boundaryEditorAddHint.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপে ট্যাপ করে পয়েন্ট যোগ করুন; পয়েন্ট ড্র্যাগ করে সরান।'**
  String get boundaryEditorAddHint;

  /// No description provided for @boundaryEditorUndo.
  ///
  /// In bn, this message translates to:
  /// **'আনডু'**
  String get boundaryEditorUndo;

  /// No description provided for @boundaryEditorClear.
  ///
  /// In bn, this message translates to:
  /// **'মুছুন'**
  String get boundaryEditorClear;

  /// No description provided for @boundaryEditorSave.
  ///
  /// In bn, this message translates to:
  /// **'জমা দিন'**
  String get boundaryEditorSave;

  /// No description provided for @boundaryEditorPropertyLabel.
  ///
  /// In bn, this message translates to:
  /// **'নিজের প্লট'**
  String get boundaryEditorPropertyLabel;

  /// No description provided for @boundaryEditorNoProperty.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা ছাড়া কোনো প্লট পাওয়া যায়নি।'**
  String get boundaryEditorNoProperty;

  /// No description provided for @boundaryEditorVertices.
  ///
  /// In bn, this message translates to:
  /// **'পয়েন্ট: {count}'**
  String boundaryEditorVertices(Object count);

  /// No description provided for @boundarySaveSuccess.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা জমা হয়েছে; এখন অনুমোদনের অপেক্ষায় আছে।'**
  String get boundarySaveSuccess;

  /// No description provided for @boundaryErrorTooFewPoints.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে ৩টি পয়েন্ট প্রয়োজন।'**
  String get boundaryErrorTooFewPoints;

  /// No description provided for @boundaryErrorSelfIntersecting.
  ///
  /// In bn, this message translates to:
  /// **'সীমানার রেখা নিজেকে ছেদ করছে।'**
  String get boundaryErrorSelfIntersecting;

  /// No description provided for @boundaryErrorOutsideSociety.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা সমিতির এলাকার বাইরে চলে গেছে।'**
  String get boundaryErrorOutsideSociety;

  /// No description provided for @boundaryErrorZeroArea.
  ///
  /// In bn, this message translates to:
  /// **'এলাকা প্রায় শূন্য; পয়েন্টগুলো আরও ছড়িয়ে দিন।'**
  String get boundaryErrorZeroArea;

  /// No description provided for @boundaryErrorTooManyVertices.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ পয়েন্ট সংখ্যা অতিক্রম হয়েছে।'**
  String get boundaryErrorTooManyVertices;

  /// No description provided for @boundaryErrorInvalidGeometry.
  ///
  /// In bn, this message translates to:
  /// **'সীমানার আকার অবৈধ।'**
  String get boundaryErrorInvalidGeometry;

  /// No description provided for @boundaryErrorNotYourProperty.
  ///
  /// In bn, this message translates to:
  /// **'অন্যের প্লটের সীমানা আঁকা যাবে না।'**
  String get boundaryErrorNotYourProperty;

  /// No description provided for @boundaryErrorBoundaryExists.
  ///
  /// In bn, this message translates to:
  /// **'এই প্লটের সীমানা আগেই আছে।'**
  String get boundaryErrorBoundaryExists;

  /// No description provided for @boundaryErrorRateLimited.
  ///
  /// In bn, this message translates to:
  /// **'অনেকবার চেষ্টা হয়েছে; কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get boundaryErrorRateLimited;

  /// No description provided for @boundaryErrorNotApproved.
  ///
  /// In bn, this message translates to:
  /// **'এই সীমানা এখনো অনুমোদিত হয়নি।'**
  String get boundaryErrorNotApproved;

  /// No description provided for @boundaryErrorGeneric.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা সংরক্ষণ করা যায়নি।'**
  String get boundaryErrorGeneric;

  /// No description provided for @boundaryMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get boundaryMobile;

  /// No description provided for @plotMapLocationError.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অবস্থান নির্ধারণ করা যায়নি।'**
  String get plotMapLocationError;

  /// No description provided for @plotMapOutsideSociety.
  ///
  /// In bn, this message translates to:
  /// **'আপনি উত্তর কাউন্দিয়া এলাকার বাইরে আছেন — পরিবর্তে সোসাইটির মানচিত্র দেখানো হচ্ছে।'**
  String get plotMapOutsideSociety;

  /// No description provided for @plotMapLegend.
  ///
  /// In bn, this message translates to:
  /// **'রংয়ের নির্দেশ'**
  String get plotMapLegend;

  /// No description provided for @plotMapStatusDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get plotMapStatusDraft;

  /// No description provided for @plotMapStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get plotMapStatusApproved;

  /// No description provided for @plotMapStatusMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার'**
  String get plotMapStatusMine;

  /// No description provided for @plotMapStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get plotMapStatusRejected;

  /// No description provided for @plotMapStatusDisputed.
  ///
  /// In bn, this message translates to:
  /// **'মতবিরোধ'**
  String get plotMapStatusDisputed;

  /// No description provided for @plotMapStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের অপেক্ষায়'**
  String get plotMapStatusPending;

  /// No description provided for @plotMapStatusSuperseded.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তিত'**
  String get plotMapStatusSuperseded;

  /// No description provided for @plotMapStatusWithdrawn.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহৃত'**
  String get plotMapStatusWithdrawn;

  /// No description provided for @plotMapStatusDeleted.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলা'**
  String get plotMapStatusDeleted;

  /// No description provided for @plotMapDetailsLandQuantity.
  ///
  /// In bn, this message translates to:
  /// **'ঘোষিত জমি'**
  String get plotMapDetailsLandQuantity;

  /// No description provided for @plotMapDetailsArea.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত আয়তন'**
  String get plotMapDetailsArea;

  /// No description provided for @plotMapDetailsShotangsho.
  ///
  /// In bn, this message translates to:
  /// **'শতাংশ'**
  String get plotMapDetailsShotangsho;

  /// No description provided for @plotMapOwnerRateLimited.
  ///
  /// In bn, this message translates to:
  /// **'অনেক বেশি অনুরোধ - কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get plotMapOwnerRateLimited;

  /// No description provided for @plotMapOwnerNotApproved.
  ///
  /// In bn, this message translates to:
  /// **'এই সীমানা এখনো অনুমোদিত নয়, তাই মালিকের তথ্য দেখা যাচ্ছে না।'**
  String get plotMapOwnerNotApproved;

  /// No description provided for @plotMapOwnerLoadError.
  ///
  /// In bn, this message translates to:
  /// **'মালিকের তথ্য লোড করা যায়নি।'**
  String get plotMapOwnerLoadError;

  /// No description provided for @plotMapDrawOpen.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা আঁকুন'**
  String get plotMapDrawOpen;

  /// No description provided for @plotMapDrawTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্লটের সীমানা আঁকুন'**
  String get plotMapDrawTitle;

  /// No description provided for @plotMapDrawPickHint.
  ///
  /// In bn, this message translates to:
  /// **'যে সম্পত্তিতে এখনো সীমানা নেই সেটি বেছে নিয়ে ম্যাপে সীমানা আঁকুন।'**
  String get plotMapDrawPickHint;

  /// No description provided for @plotMapDrawNoProperties.
  ///
  /// In bn, this message translates to:
  /// **'আঁকার জন্য কোনো সম্পত্তি পাওয়া যায়নি - সবগুলোতেই সীমানা আছে অথবা কোনো সম্পত্তি নিবন্ধিত নয়।'**
  String get plotMapDrawNoProperties;

  /// No description provided for @plotMapDrawStart.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপে আঁকুন'**
  String get plotMapDrawStart;

  /// No description provided for @plotMapDrawMyBoundaries.
  ///
  /// In bn, this message translates to:
  /// **'আমার সীমানাসমূহ'**
  String get plotMapDrawMyBoundaries;

  /// No description provided for @plotMapDrawEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা'**
  String get plotMapDrawEdit;

  /// No description provided for @plotMapDrawErrorsGeneric.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।'**
  String get plotMapDrawErrorsGeneric;

  /// No description provided for @plotMapDrawWithdraw.
  ///
  /// In bn, this message translates to:
  /// **'জমা প্রত্যাহার'**
  String get plotMapDrawWithdraw;

  /// No description provided for @plotMapDrawWithdrawTitle.
  ///
  /// In bn, this message translates to:
  /// **'জমা প্রত্যাহার করবেন?'**
  String get plotMapDrawWithdrawTitle;

  /// No description provided for @plotMapDrawWithdrawMessage.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ জমাটি প্রত্যাহৃত হিসেবে চিহ্নিত হবে। অনুমোদিত সীমানা অপরিবর্তিত থাকবে।'**
  String get plotMapDrawWithdrawMessage;

  /// No description provided for @plotMapDrawReplaceTitle.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ জমা প্রতিস্থাপন করবেন?'**
  String get plotMapDrawReplaceTitle;

  /// No description provided for @plotMapDrawReplaceMessage.
  ///
  /// In bn, this message translates to:
  /// **'একটি জমা ইতিমধ্যে যাচাইয়ের অপেক্ষায় আছে। এখন সংরক্ষণ করলে এই আকার তা প্রতিস্থাপন করবে।'**
  String get plotMapDrawReplaceMessage;

  /// No description provided for @plotMapValidationAreaMismatch.
  ///
  /// In bn, this message translates to:
  /// **'আঁকা এলাকা আপনার ঘোষিত জমির পরিমাণের সাথে অনেক মিলছে না।'**
  String get plotMapValidationAreaMismatch;

  /// No description provided for @plotMapValidationArea.
  ///
  /// In bn, this message translates to:
  /// **'আঁকা এলাকা'**
  String get plotMapValidationArea;

  /// No description provided for @plotMapValidationOk.
  ///
  /// In bn, this message translates to:
  /// **'সীমারেখাটি ঠিক আছে।'**
  String get plotMapValidationOk;

  /// No description provided for @plotMapViewsTitle.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপ ভিউ'**
  String get plotMapViewsTitle;

  /// No description provided for @plotMapViewsBoundaries.
  ///
  /// In bn, this message translates to:
  /// **'আমার প্লট সীমানা ম্যাপ'**
  String get plotMapViewsBoundaries;

  /// No description provided for @plotMapViewsBoundariesHint.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য চিহ্নিত সীমানা'**
  String get plotMapViewsBoundariesHint;

  /// No description provided for @plotMapViewsBds.
  ///
  /// In bn, this message translates to:
  /// **'বিডিএস ড্যাগ ম্যাপ'**
  String get plotMapViewsBds;

  /// No description provided for @plotMapViewsBdsHint.
  ///
  /// In bn, this message translates to:
  /// **'সরকারি মৌজা প্লট ম্যাপ'**
  String get plotMapViewsBdsHint;

  /// No description provided for @plotMapViewsRajuk.
  ///
  /// In bn, this message translates to:
  /// **'রাজউক মাস্টারপ্ল্যান (ডিএপি)'**
  String get plotMapViewsRajuk;

  /// No description provided for @plotMapViewsRajukHint.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়ার ডিএপি আরএস প্লট'**
  String get plotMapViewsRajukHint;

  /// No description provided for @plotMapViewsLoading.
  ///
  /// In bn, this message translates to:
  /// **'সরকারি ম্যাপ ডেটা লোড হচ্ছে…'**
  String get plotMapViewsLoading;

  /// No description provided for @plotMapViewsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'সরকারি ম্যাপ ডেটা লোড করা যায়নি। পরে আবার চেষ্টা করুন।'**
  String get plotMapViewsLoadError;

  /// No description provided for @plotMapViewsPartialData.
  ///
  /// In bn, this message translates to:
  /// **'এই ভিউতে সব প্লট লোড হয়নি — বাকিগুলো দেখতে ম্যাপে জুম ইন করুন।'**
  String get plotMapViewsPartialData;

  /// No description provided for @plotMapViewsBdsSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'বিডিএস দাগ নম্বর দিয়ে খুঁজুন'**
  String get plotMapViewsBdsSearchPlaceholder;

  /// No description provided for @plotMapViewsRsSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ নম্বর দিয়ে খুঁজুন'**
  String get plotMapViewsRsSearchPlaceholder;

  /// No description provided for @plotMapViewsDagNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই দাগ নম্বরে কোনো প্লট পাওয়া যায়নি।'**
  String get plotMapViewsDagNotFound;

  /// No description provided for @plotMapViewsMouzaLabel.
  ///
  /// In bn, this message translates to:
  /// **'মৌজা: উত্তর কাউন্দিয়া'**
  String get plotMapViewsMouzaLabel;

  /// No description provided for @plotMapViewsThanaLabel.
  ///
  /// In bn, this message translates to:
  /// **'সাভার উপজেলা, ঢাকা'**
  String get plotMapViewsThanaLabel;

  /// No description provided for @plotMapViewsRsPlotNo.
  ///
  /// In bn, this message translates to:
  /// **'আরএস প্লট নং'**
  String get plotMapViewsRsPlotNo;

  /// No description provided for @plotMapViewsRsJlNo.
  ///
  /// In bn, this message translates to:
  /// **'আরএস জেএল নং'**
  String get plotMapViewsRsJlNo;

  /// No description provided for @plotMapViewsStreetView.
  ///
  /// In bn, this message translates to:
  /// **'গুগল স্ট্রিট ভিউ'**
  String get plotMapViewsStreetView;

  /// No description provided for @plotMapTimelineSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা দেওয়া হয়েছে'**
  String get plotMapTimelineSubmitted;

  /// No description provided for @plotMapTimelineUnderReview.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get plotMapTimelineUnderReview;

  /// No description provided for @plotMapTimelineApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get plotMapTimelineApproved;

  /// No description provided for @plotMapTimelinePendingHint.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিন যাচাই করার পর অন্যরা এটি দেখতে পারবেন।'**
  String get plotMapTimelinePendingHint;

  /// No description provided for @plotMapTimelineRejectionNote.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিনের মন্তব্য'**
  String get plotMapTimelineRejectionNote;

  /// No description provided for @plotMapDrawLoadError.
  ///
  /// In bn, this message translates to:
  /// **'আপনার প্লট ও সীমানা লোড করা যায়নি।'**
  String get plotMapDrawLoadError;

  /// No description provided for @plotMapSearchClear.
  ///
  /// In bn, this message translates to:
  /// **'অনুসন্ধান মুছুন'**
  String get plotMapSearchClear;

  /// No description provided for @dagInfoTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্লট/দাগ নাম্বার {dag} তথ্য বিবরণঃ'**
  String dagInfoTitle(String dag);

  /// No description provided for @dagInfoLandHeading.
  ///
  /// In bn, this message translates to:
  /// **'ভূমি তথ্য বিবরণঃ'**
  String get dagInfoLandHeading;

  /// No description provided for @dagInfoKhatianHeading.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ানের তথ্যঃ'**
  String get dagInfoKhatianHeading;

  /// No description provided for @dagInfoPlotNo.
  ///
  /// In bn, this message translates to:
  /// **'প্লট/দাগ নাম্বার'**
  String get dagInfoPlotNo;

  /// No description provided for @dagInfoSurveyType.
  ///
  /// In bn, this message translates to:
  /// **'সার্ভের ধরণ'**
  String get dagInfoSurveyType;

  /// No description provided for @dagInfoSurveyBds.
  ///
  /// In bn, this message translates to:
  /// **'বিডিএস'**
  String get dagInfoSurveyBds;

  /// No description provided for @dagInfoMouza.
  ///
  /// In bn, this message translates to:
  /// **'মৌজা'**
  String get dagInfoMouza;

  /// No description provided for @dagInfoTotalLand.
  ///
  /// In bn, this message translates to:
  /// **'মোট জমি'**
  String get dagInfoTotalLand;

  /// No description provided for @dagInfoUnitAcre.
  ///
  /// In bn, this message translates to:
  /// **'একর'**
  String get dagInfoUnitAcre;

  /// No description provided for @dagInfoShatangsho.
  ///
  /// In bn, this message translates to:
  /// **'≈ {value} শতাংশ'**
  String dagInfoShatangsho(String value);

  /// No description provided for @dagInfoKhatianNo.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get dagInfoKhatianNo;

  /// No description provided for @dagInfoOwnerName.
  ///
  /// In bn, this message translates to:
  /// **'মালিকের নাম'**
  String get dagInfoOwnerName;

  /// No description provided for @dagInfoCurrentStage.
  ///
  /// In bn, this message translates to:
  /// **'চলমান স্তর'**
  String get dagInfoCurrentStage;

  /// No description provided for @dagInfoStageObjection.
  ///
  /// In bn, this message translates to:
  /// **'আপত্তি স্তর'**
  String get dagInfoStageObjection;

  /// No description provided for @dagInfoStageAppeal.
  ///
  /// In bn, this message translates to:
  /// **'আপিল স্তর'**
  String get dagInfoStageAppeal;

  /// No description provided for @dagInfoNoKhatian.
  ///
  /// In bn, this message translates to:
  /// **'এই দাগের খতিয়ান তথ্য পাওয়া যায়নি'**
  String get dagInfoNoKhatian;

  /// No description provided for @dagInfoSource.
  ///
  /// In bn, this message translates to:
  /// **'তথ্যসূত্র: {source} · সংগৃহীত: {date}'**
  String dagInfoSource(String source, String date);

  /// No description provided for @dagInfoClose.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get dagInfoClose;

  /// No description provided for @dagInfoCloseSemantics.
  ///
  /// In bn, this message translates to:
  /// **'দাগের তথ্য বন্ধ করুন'**
  String get dagInfoCloseSemantics;

  /// No description provided for @dagInfoRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get dagInfoRetry;

  /// No description provided for @dagInfoRetrySemantics.
  ///
  /// In bn, this message translates to:
  /// **'দাগের তথ্য আবার লোড করুন'**
  String get dagInfoRetrySemantics;

  /// No description provided for @dagInfoFailure.
  ///
  /// In bn, this message translates to:
  /// **'দাগের তথ্য লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get dagInfoFailure;

  /// No description provided for @dagInfoNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই দাগের কোনো সরকারি তথ্য পাওয়া যায়নি।'**
  String get dagInfoNotFound;

  /// No description provided for @dagInfoRateLimited.
  ///
  /// In bn, this message translates to:
  /// **'অনেক বেশি অনুরোধ। কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get dagInfoRateLimited;

  /// No description provided for @validationFieldRequired.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্যটি দিতে হবে।'**
  String get validationFieldRequired;

  /// No description provided for @validationMobileRequired.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল নম্বর দিন, যেমন ০১৭XXXXXXXX।'**
  String get validationMobileRequired;

  /// No description provided for @validationMobileInvalid.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল নম্বর ১১ সংখ্যার হতে হবে, যেমন ০১৭XXXXXXXX। নম্বরটি আবার দেখে লিখুন।'**
  String get validationMobileInvalid;

  /// No description provided for @validationNidRequired.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্রের নম্বর দিন।'**
  String get validationNidRequired;

  /// No description provided for @validationNidInvalid.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্রের নম্বর ১০, ১৩ বা ১৭ সংখ্যার হতে হবে। কার্ডের নম্বরটি দেখে আবার লিখুন।'**
  String get validationNidInvalid;

  /// No description provided for @apiErrorOffline.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট সংযোগ পাওয়া যাচ্ছে না। সংযোগ দেখে আবার চেষ্টা করুন।'**
  String get apiErrorOffline;

  /// No description provided for @apiErrorSessionExpired.
  ///
  /// In bn, this message translates to:
  /// **'আপনার লগইনের সময় শেষ হয়েছে। আবার লগইন করুন।'**
  String get apiErrorSessionExpired;

  /// No description provided for @apiErrorForbidden.
  ///
  /// In bn, this message translates to:
  /// **'এই কাজটি করার অনুমতি আপনার নেই। প্রয়োজনে প্রশাসকের সাথে যোগাযোগ করুন।'**
  String get apiErrorForbidden;

  /// No description provided for @apiErrorNotFound.
  ///
  /// In bn, this message translates to:
  /// **'যে তথ্যটি খুঁজছেন তা পাওয়া যায়নি। পৃষ্ঠাটি রিফ্রেশ করে আবার চেষ্টা করুন।'**
  String get apiErrorNotFound;

  /// No description provided for @apiErrorConflict.
  ///
  /// In bn, this message translates to:
  /// **'এই তথ্য আগে থেকেই আছে, অথবা অন্য কেউ বদলে দিয়েছে। পৃষ্ঠাটি রিফ্রেশ করে আবার দেখুন।'**
  String get apiErrorConflict;

  /// No description provided for @apiErrorFileTooLarge.
  ///
  /// In bn, this message translates to:
  /// **'ফাইলটি অনেক বড়। ছোট ফাইল বা ছবি বেছে নিন (সর্বোচ্চ ৫ এমবি)।'**
  String get apiErrorFileTooLarge;

  /// No description provided for @apiErrorInvalidInput.
  ///
  /// In bn, this message translates to:
  /// **'দেওয়া তথ্যে ভুল আছে। তথ্যগুলো দেখে ঠিক করে আবার চেষ্টা করুন।'**
  String get apiErrorInvalidInput;

  /// No description provided for @apiErrorTooManyRequests.
  ///
  /// In bn, this message translates to:
  /// **'অনেকবার চেষ্টা করা হয়েছে। কিছুক্ষণ অপেক্ষা করে আবার চেষ্টা করুন।'**
  String get apiErrorTooManyRequests;

  /// No description provided for @apiErrorServer.
  ///
  /// In bn, this message translates to:
  /// **'সার্ভারে সমস্যা হয়েছে। কিছুক্ষণ পর আবার চেষ্টা করুন।'**
  String get apiErrorServer;

  /// No description provided for @apiErrorUnknown.
  ///
  /// In bn, this message translates to:
  /// **'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।'**
  String get apiErrorUnknown;

  /// No description provided for @phoneFieldSearchCountry.
  ///
  /// In bn, this message translates to:
  /// **'দেশের নাম বা কোড লিখে খুঁজুন'**
  String get phoneFieldSearchCountry;

  /// No description provided for @phoneFieldNoCountry.
  ///
  /// In bn, this message translates to:
  /// **'কোনো দেশ পাওয়া যায়নি'**
  String get phoneFieldNoCountry;

  /// No description provided for @phoneFieldSectionFrequent.
  ///
  /// In bn, this message translates to:
  /// **'সচরাচর ব্যবহৃত দেশ'**
  String get phoneFieldSectionFrequent;

  /// No description provided for @phoneFieldSectionAll.
  ///
  /// In bn, this message translates to:
  /// **'সব দেশ'**
  String get phoneFieldSectionAll;

  /// No description provided for @phoneFieldCountrySemantics.
  ///
  /// In bn, this message translates to:
  /// **'দেশ: {country}, কোড {dialCode}। পরিবর্তন করতে ট্যাপ করুন'**
  String phoneFieldCountrySemantics(Object country, Object dialCode);

  /// No description provided for @phoneFieldInvalid.
  ///
  /// In bn, this message translates to:
  /// **'নম্বরটি সঠিক নয়। দেশ ঠিক আছে কিনা দেখে সংখ্যাগুলো আবার লিখুন, অথবা + দিয়ে শুরু করে পুরো নম্বর দিন।'**
  String get phoneFieldInvalid;

  /// No description provided for @phoneFieldPossibleWarning.
  ///
  /// In bn, this message translates to:
  /// **'নম্বরটি পরিচিত কোনো নম্বর-সিরিজের সাথে মেলেনি। নম্বর ঠিক থাকলে এগিয়ে যান, না হলে একবার দেখে নিন।'**
  String get phoneFieldPossibleWarning;

  /// No description provided for @phoneDisplayCall.
  ///
  /// In bn, this message translates to:
  /// **'কল করুন'**
  String get phoneDisplayCall;

  /// No description provided for @phoneDisplayWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ'**
  String get phoneDisplayWhatsapp;

  /// No description provided for @phoneDisplayCopy.
  ///
  /// In bn, this message translates to:
  /// **'নম্বর কপি করুন'**
  String get phoneDisplayCopy;

  /// No description provided for @phoneDisplayCopied.
  ///
  /// In bn, this message translates to:
  /// **'কপি হয়েছে'**
  String get phoneDisplayCopied;

  /// No description provided for @phoneDisplayOpenFailed.
  ///
  /// In bn, this message translates to:
  /// **'কল বা হোয়াটসঅ্যাপ খোলা যাচ্ছে না।'**
  String get phoneDisplayOpenFailed;

  /// No description provided for @phoneDisplayCallAria.
  ///
  /// In bn, this message translates to:
  /// **'{number}-এ কল করুন'**
  String phoneDisplayCallAria(Object number);

  /// No description provided for @phoneDisplayWhatsappAria.
  ///
  /// In bn, this message translates to:
  /// **'{number}-এ হোয়াটসঅ্যাপে বার্তা পাঠান'**
  String phoneDisplayWhatsappAria(Object number);

  /// No description provided for @regStepWord.
  ///
  /// In bn, this message translates to:
  /// **'ধাপ'**
  String get regStepWord;

  /// No description provided for @regOptionalSuffix.
  ///
  /// In bn, this message translates to:
  /// **'(ঐচ্ছিক)'**
  String get regOptionalSuffix;

  /// No description provided for @regNationalityOtherCheckbox.
  ///
  /// In bn, this message translates to:
  /// **'আমি অন্য দেশের নাগরিক'**
  String get regNationalityOtherCheckbox;

  /// No description provided for @regWhatsappSwitch.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বরে হোয়াটসঅ্যাপ আছে'**
  String get regWhatsappSwitch;

  /// No description provided for @regNidHint.
  ///
  /// In bn, this message translates to:
  /// **'১০, ১৩ বা ১৭ সংখ্যা'**
  String get regNidHint;

  /// No description provided for @regValidationEmailRequired.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল লিখুন'**
  String get regValidationEmailRequired;

  /// No description provided for @regValidationNidRequired.
  ///
  /// In bn, this message translates to:
  /// **'NID নম্বর লিখুন'**
  String get regValidationNidRequired;

  /// No description provided for @regValidationNidInvalidSimple.
  ///
  /// In bn, this message translates to:
  /// **'NID নম্বর ১০, ১৩ বা ১৭ সংখ্যার হতে হবে'**
  String get regValidationNidInvalidSimple;

  /// No description provided for @regDobDay.
  ///
  /// In bn, this message translates to:
  /// **'দিন'**
  String get regDobDay;

  /// No description provided for @regDobMonth.
  ///
  /// In bn, this message translates to:
  /// **'মাস'**
  String get regDobMonth;

  /// No description provided for @regDobYear.
  ///
  /// In bn, this message translates to:
  /// **'বছর'**
  String get regDobYear;

  /// No description provided for @regAbroadSwitch.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশে থাকি'**
  String get regAbroadSwitch;

  /// No description provided for @regAbroadCountry.
  ///
  /// In bn, this message translates to:
  /// **'দেশ'**
  String get regAbroadCountry;

  /// No description provided for @regAbroadCountryPick.
  ///
  /// In bn, this message translates to:
  /// **'দেশ বেছে নিন'**
  String get regAbroadCountryPick;

  /// No description provided for @regAbroadCity.
  ///
  /// In bn, this message translates to:
  /// **'শহর'**
  String get regAbroadCity;

  /// No description provided for @regAbroadAddressText.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা (বিস্তারিত লিখুন)'**
  String get regAbroadAddressText;

  /// No description provided for @regAbroadPermanentNote.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী ঠিকানা বাংলাদেশের হতে হবে।'**
  String get regAbroadPermanentNote;

  /// No description provided for @regValidationAbroadCountry.
  ///
  /// In bn, this message translates to:
  /// **'দেশ বেছে নিন (বাংলাদেশ নয়)'**
  String get regValidationAbroadCountry;

  /// No description provided for @regValidationAbroadCity.
  ///
  /// In bn, this message translates to:
  /// **'শহরের নাম লিখুন'**
  String get regValidationAbroadCity;

  /// No description provided for @regValidationAbroadAddress.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশের ঠিকানা লিখুন'**
  String get regValidationAbroadAddress;

  /// No description provided for @regAddProperty.
  ///
  /// In bn, this message translates to:
  /// **'+ আরেকটি সম্পত্তি যোগ করুন'**
  String get regAddProperty;

  /// No description provided for @regRemoveProperty.
  ///
  /// In bn, this message translates to:
  /// **'এই সম্পত্তি মুছুন'**
  String get regRemoveProperty;

  /// No description provided for @regDagUnknownCheckbox.
  ///
  /// In bn, this message translates to:
  /// **'আমি দাগ জানি না — অফিস সাহায্য করবে'**
  String get regDagUnknownCheckbox;

  /// No description provided for @regDagHelpLink.
  ///
  /// In bn, this message translates to:
  /// **'আমার দাগ কোথায় পাব?'**
  String get regDagHelpLink;

  /// No description provided for @regDagHelpIntro.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান বা পর্চা (জমির কাগজ) দেখুন। সেখানে খতিয়ান নম্বর আর দাগ নম্বর লেখা থাকে। পুরনো জরিপের নম্বরকে সিএস দাগ, পরের জরিপের নম্বরকে আরএস দাগ বলে।'**
  String get regDagHelpIntro;

  /// No description provided for @regDagHelpSchemaTitle.
  ///
  /// In bn, this message translates to:
  /// **'নমুনা খতিয়ান (শুধু বোঝানোর জন্য)'**
  String get regDagHelpSchemaTitle;

  /// No description provided for @regDagHelpKhatian.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get regDagHelpKhatian;

  /// No description provided for @regDagHelpCs.
  ///
  /// In bn, this message translates to:
  /// **'সিএস দাগ'**
  String get regDagHelpCs;

  /// No description provided for @regDagHelpRs.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ'**
  String get regDagHelpRs;

  /// No description provided for @regDagHelpTip.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজে না পেলে \"আমি দাগ জানি না\" টিক দিন। অফিস আপনার কাগজ দেখে দাগ বসিয়ে দেবে।'**
  String get regDagHelpTip;

  /// No description provided for @regDagHelpClose.
  ///
  /// In bn, this message translates to:
  /// **'বুঝেছি'**
  String get regDagHelpClose;

  /// No description provided for @regDagExample.
  ///
  /// In bn, this message translates to:
  /// **'যেমন: ২২১৪'**
  String get regDagExample;

  /// No description provided for @regProofTitle.
  ///
  /// In bn, this message translates to:
  /// **'জমির প্রমাণ (কমপক্ষে একটি)'**
  String get regProofTitle;

  /// No description provided for @regProofHelp.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান, নামজারি, খাজনার রসিদ বা উত্তরাধিকার সনদের যেকোনো একটি দিন। ছবি বা পিডিএফ চলবে।'**
  String get regProofHelp;

  /// No description provided for @regProofAttach.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল বা ছবি দিন'**
  String get regProofAttach;

  /// No description provided for @regValidationProofRequired.
  ///
  /// In bn, this message translates to:
  /// **'অন্তত একটি প্রমাণের কাগজ দিন'**
  String get regValidationProofRequired;

  /// No description provided for @regPayCash.
  ///
  /// In bn, this message translates to:
  /// **'নগদ টাকা'**
  String get regPayCash;

  /// No description provided for @regPayBkash.
  ///
  /// In bn, this message translates to:
  /// **'বিকাশ'**
  String get regPayBkash;

  /// No description provided for @regPayNagad.
  ///
  /// In bn, this message translates to:
  /// **'নগদ (MFS)'**
  String get regPayNagad;

  /// No description provided for @regPayRocket.
  ///
  /// In bn, this message translates to:
  /// **'রকেট'**
  String get regPayRocket;

  /// No description provided for @regPayBank.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক'**
  String get regPayBank;

  /// No description provided for @regPayOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get regPayOther;

  /// No description provided for @regPayAccountTitle.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বরে টাকা পাঠান'**
  String get regPayAccountTitle;

  /// No description provided for @regPayAccountName.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্টের নাম'**
  String get regPayAccountName;

  /// No description provided for @regPayAccountNumber.
  ///
  /// In bn, this message translates to:
  /// **'নম্বর'**
  String get regPayAccountNumber;

  /// No description provided for @regPayCopy.
  ///
  /// In bn, this message translates to:
  /// **'কপি'**
  String get regPayCopy;

  /// No description provided for @regPayCopied.
  ///
  /// In bn, this message translates to:
  /// **'কপি হয়েছে'**
  String get regPayCopied;

  /// No description provided for @regPayRefTrx.
  ///
  /// In bn, this message translates to:
  /// **'ট্রানজেকশন আইডি (TrxID)'**
  String get regPayRefTrx;

  /// No description provided for @regPayRefReceipt.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ নম্বর'**
  String get regPayRefReceipt;

  /// No description provided for @regPayScreenshot.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্টের স্ক্রিনশট দিন'**
  String get regPayScreenshot;

  /// No description provided for @regPayAbroadNote.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশে থাকলে বাংলাদেশে থাকা কোনো আত্মীয় আপনার হয়ে টাকা দিতে পারেন। ট্রানজেকশন আইডি বা রসিদ নম্বর আর স্ক্রিনশট দিন।'**
  String get regPayAbroadNote;

  /// No description provided for @regConsentLabel.
  ///
  /// In bn, this message translates to:
  /// **'আমি গঠনতন্ত্র ও শর্তে সম্মত'**
  String get regConsentLabel;

  /// No description provided for @regSignatureOptional.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর (ঐচ্ছিক)'**
  String get regSignatureOptional;

  /// No description provided for @regSignatureOptionalHint.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর না দিলেও আবেদন জমা হবে। ছবি দিলেই যথেষ্ট।'**
  String get regSignatureOptionalHint;

  /// No description provided for @regDraftSaved.
  ///
  /// In bn, this message translates to:
  /// **'আপনার তথ্য সংরক্ষিত আছে, পরে আবার এসে শেষ করতে পারেন।'**
  String get regDraftSaved;

  /// No description provided for @regReviewChange.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন করুন'**
  String get regReviewChange;

  /// No description provided for @regReviewWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ'**
  String get regReviewWhatsapp;

  /// No description provided for @regReviewYes.
  ///
  /// In bn, this message translates to:
  /// **'আছে'**
  String get regReviewYes;

  /// No description provided for @regReviewNo.
  ///
  /// In bn, this message translates to:
  /// **'নেই'**
  String get regReviewNo;

  /// No description provided for @regReviewDagUnknown.
  ///
  /// In bn, this message translates to:
  /// **'দাগ জানা নেই — অফিস সাহায্য করবে'**
  String get regReviewDagUnknown;

  /// No description provided for @regReviewAbroadAddress.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশের ঠিকানা'**
  String get regReviewAbroadAddress;

  /// No description provided for @regSuccessTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা হয়েছে'**
  String get regSuccessTitle;

  /// No description provided for @regSuccessLine2.
  ///
  /// In bn, this message translates to:
  /// **'অফিস আপনার তথ্য যাচাই করবে'**
  String get regSuccessLine2;

  /// No description provided for @regSuccessLine3.
  ///
  /// In bn, this message translates to:
  /// **'আনুমানিক ২০ কর্মদিবসের মধ্যে জানানো হবে'**
  String get regSuccessLine3;

  /// No description provided for @regSuccessReference.
  ///
  /// In bn, this message translates to:
  /// **'আপনার রেফারেন্স নম্বর'**
  String get regSuccessReference;

  /// No description provided for @regSuccessCopyRef.
  ///
  /// In bn, this message translates to:
  /// **'কপি করুন'**
  String get regSuccessCopyRef;

  /// No description provided for @regSuccessHome.
  ///
  /// In bn, this message translates to:
  /// **'হোম পেজে যান'**
  String get regSuccessHome;

  /// No description provided for @apiErrorPhotoRequired.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি দিতে হবে। ছবি দিয়ে আবার চেষ্টা করুন।'**
  String get apiErrorPhotoRequired;

  /// No description provided for @apiErrorPropertyProofRequired.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি সম্পত্তির জন্য কমপক্ষে একটি প্রমাণের কাগজ দিন।'**
  String get apiErrorPropertyProofRequired;

  /// No description provided for @apiErrorDagRequired.
  ///
  /// In bn, this message translates to:
  /// **'আগে দাগ নম্বর লিখুন, তারপর অনুমোদন করা যাবে।'**
  String get apiErrorDagRequired;

  /// No description provided for @registrationSubmitPhotoRequired.
  ///
  /// In bn, this message translates to:
  /// **'ছবি দেওয়া জরুরি। প্রথম ধাপে আপনার ছবি দিন।'**
  String get registrationSubmitPhotoRequired;

  /// No description provided for @registrationSubmitProofRequired.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি সম্পত্তির জন্য অন্তত একটি কাগজের ছবি দিন।'**
  String get registrationSubmitProofRequired;

  /// No description provided for @adminNeedsDagBadge.
  ///
  /// In bn, this message translates to:
  /// **'দাগ দরকার'**
  String get adminNeedsDagBadge;

  /// No description provided for @adminDagFillButton.
  ///
  /// In bn, this message translates to:
  /// **'দাগ লিখুন'**
  String get adminDagFillButton;

  /// No description provided for @adminDagFillTitle.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নম্বর লিখুন'**
  String get adminDagFillTitle;

  /// No description provided for @adminDagFillHint.
  ///
  /// In bn, this message translates to:
  /// **'অন্তত একটি দাগ নম্বর দিন।'**
  String get adminDagFillHint;

  /// No description provided for @adminDagCsLabel.
  ///
  /// In bn, this message translates to:
  /// **'সিএস দাগ'**
  String get adminDagCsLabel;

  /// No description provided for @adminDagRsLabel.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ'**
  String get adminDagRsLabel;

  /// No description provided for @adminDagSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get adminDagSave;

  /// No description provided for @adminPhotoUploadButton.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি আপলোড করুন'**
  String get adminPhotoUploadButton;

  /// No description provided for @regPickCamera.
  ///
  /// In bn, this message translates to:
  /// **'ক্যামেরায় ছবি তুলুন'**
  String get regPickCamera;

  /// No description provided for @regPickFile.
  ///
  /// In bn, this message translates to:
  /// **'গ্যালারি বা ফাইল থেকে নিন'**
  String get regPickFile;

  /// No description provided for @apiErrorAbroadAddressRequired.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশের ঠিকানা (দেশ, শহর ও ঠিকানা) দিন।'**
  String get apiErrorAbroadAddressRequired;

  /// No description provided for @mpayTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট'**
  String get mpayTitle;

  /// No description provided for @mpayMyDue.
  ///
  /// In bn, this message translates to:
  /// **'আমার বকেয়া'**
  String get mpayMyDue;

  /// No description provided for @mpayPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ করেছি'**
  String get mpayPaid;

  /// No description provided for @mpayVerifying.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get mpayVerifying;

  /// No description provided for @mpayPayNow.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট করুন'**
  String get mpayPayNow;

  /// No description provided for @mpayForWhat.
  ///
  /// In bn, this message translates to:
  /// **'কিসের জন্য দিচ্ছেন?'**
  String get mpayForWhat;

  /// No description provided for @mpayHow.
  ///
  /// In bn, this message translates to:
  /// **'কীভাবে দিলেন?'**
  String get mpayHow;

  /// No description provided for @mpaySubmit.
  ///
  /// In bn, this message translates to:
  /// **'জমা দিন'**
  String get mpaySubmit;

  /// No description provided for @mpayNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get mpayNext;

  /// No description provided for @mpayBack.
  ///
  /// In bn, this message translates to:
  /// **'পেছনে'**
  String get mpayBack;

  /// No description provided for @mpayTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট'**
  String get mpayTotal;

  /// No description provided for @mpayEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখন কোনো বকেয়া নেই'**
  String get mpayEmpty;

  /// No description provided for @mpayHistoryEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো পেমেন্ট নেই'**
  String get mpayHistoryEmpty;

  /// No description provided for @mpayHistoryTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্টের ইতিহাস'**
  String get mpayHistoryTitle;

  /// No description provided for @mpayLoadMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও দেখুন'**
  String get mpayLoadMore;

  /// No description provided for @mpayStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get mpayStatusPending;

  /// No description provided for @mpayStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত'**
  String get mpayStatusApproved;

  /// No description provided for @mpayStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল — কারণ: {reason}'**
  String mpayStatusRejected(String reason);

  /// No description provided for @mpayStatusRecorded.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get mpayStatusRecorded;

  /// No description provided for @mpayKindAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get mpayKindAll;

  /// No description provided for @mpayKindInstallment.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি'**
  String get mpayKindInstallment;

  /// No description provided for @mpayKindOtherFee.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য ফি'**
  String get mpayKindOtherFee;

  /// No description provided for @mpayKindCostShare.
  ///
  /// In bn, this message translates to:
  /// **'খরচের ভাগ'**
  String get mpayKindCostShare;

  /// No description provided for @mpayPaidOn.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্টের তারিখ'**
  String get mpayPaidOn;

  /// No description provided for @mpayFeeAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ (৳)'**
  String get mpayFeeAmount;

  /// No description provided for @mpayPicnicExtra.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত জন'**
  String get mpayPicnicExtra;

  /// No description provided for @mpayRefRequired.
  ///
  /// In bn, this message translates to:
  /// **'ট্রানজেকশন আইডি বা রসিদ নম্বর দিন (কমপক্ষে ৪ অক্ষর)'**
  String get mpayRefRequired;

  /// No description provided for @mpayProofTooLarge.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল ৫ এমবির বেশি হতে পারবে না'**
  String get mpayProofTooLarge;

  /// No description provided for @mpaySubmitted.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট জমা হয়েছে। যাচাইয়ের অপেক্ষায়।'**
  String get mpaySubmitted;

  /// No description provided for @mpayPartial.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {ok}টি জমা হয়েছে'**
  String mpayPartial(String ok, String total);

  /// No description provided for @mpayRetryRest.
  ///
  /// In bn, this message translates to:
  /// **'বাকিগুলো আবার চেষ্টা করুন'**
  String get mpayRetryRest;

  /// No description provided for @navAreaHome.
  ///
  /// In bn, this message translates to:
  /// **'হোম'**
  String get navAreaHome;

  /// No description provided for @navAreaPayments.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট'**
  String get navAreaPayments;

  /// No description provided for @navAreaLand.
  ///
  /// In bn, this message translates to:
  /// **'আমার জমি'**
  String get navAreaLand;

  /// No description provided for @navAreaOrganisation.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠন'**
  String get navAreaOrganisation;

  /// No description provided for @navAreaProfile.
  ///
  /// In bn, this message translates to:
  /// **'আমার প্রোফাইল'**
  String get navAreaProfile;

  /// No description provided for @navPropertyRequest.
  ///
  /// In bn, this message translates to:
  /// **'জমির আবেদন'**
  String get navPropertyRequest;

  /// No description provided for @helpFab.
  ///
  /// In bn, this message translates to:
  /// **'সাহায্য দরকার?'**
  String get helpFab;

  /// No description provided for @helpCall.
  ///
  /// In bn, this message translates to:
  /// **'ফোন করুন'**
  String get helpCall;

  /// No description provided for @helpWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ'**
  String get helpWhatsapp;

  /// No description provided for @helpHours.
  ///
  /// In bn, this message translates to:
  /// **'সময়: {hours}'**
  String helpHours(String hours);

  /// No description provided for @homeMyStatus.
  ///
  /// In bn, this message translates to:
  /// **'আমার অবস্থা'**
  String get homeMyStatus;

  /// No description provided for @homeNextStep.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী ধাপ'**
  String get homeNextStep;

  /// No description provided for @homeLatestNotice.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ নোটিশ'**
  String get homeLatestNotice;

  /// No description provided for @homeNextEvent.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী অনুষ্ঠান'**
  String get homeNextEvent;

  /// No description provided for @homeStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অফিস যাচাই করছে'**
  String get homeStatusPending;

  /// No description provided for @homeStatusNeedsDag.
  ///
  /// In bn, this message translates to:
  /// **'অফিসে দাগ নম্বর দিন'**
  String get homeStatusNeedsDag;

  /// No description provided for @homeStatusDues.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া {amount} — পেমেন্ট করুন'**
  String homeStatusDues(String amount);

  /// No description provided for @homeStatusAllGood.
  ///
  /// In bn, this message translates to:
  /// **'সব ঠিক আছে'**
  String get homeStatusAllGood;

  /// No description provided for @homeNoNotice.
  ///
  /// In bn, this message translates to:
  /// **'এখন কোনো নোটিশ নেই'**
  String get homeNoNotice;

  /// No description provided for @homeNoEvent.
  ///
  /// In bn, this message translates to:
  /// **'কোনো অনুষ্ঠান ঠিক হয়নি'**
  String get homeNoEvent;

  /// No description provided for @homeCardError.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য আনা যায়নি'**
  String get homeCardError;

  /// No description provided for @profileDisplay.
  ///
  /// In bn, this message translates to:
  /// **'প্রদর্শন'**
  String get profileDisplay;

  /// No description provided for @apiErrorShareNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই খরচের ভাগ পাওয়া যায়নি।'**
  String get apiErrorShareNotFound;

  /// No description provided for @apiErrorShareAlreadyPaid.
  ///
  /// In bn, this message translates to:
  /// **'এই খরচের ভাগ আগেই পরিশোধ হয়েছে।'**
  String get apiErrorShareAlreadyPaid;

  /// No description provided for @apiErrorDuplicateTransactionRef.
  ///
  /// In bn, this message translates to:
  /// **'এই ট্রানজেকশন আইডি বা রসিদ নম্বর আগে ব্যবহার হয়েছে।'**
  String get apiErrorDuplicateTransactionRef;

  /// No description provided for @apiErrorAmountExceedsRemaining.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ বাকি টাকার চেয়ে বেশি।'**
  String get apiErrorAmountExceedsRemaining;

  /// No description provided for @apiErrorFeatureDisabled.
  ///
  /// In bn, this message translates to:
  /// **'এই সুবিধা এখন চালু নেই।'**
  String get apiErrorFeatureDisabled;

  /// No description provided for @apiErrorInvalidBdMobile.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক বাংলাদেশি মোবাইল নম্বর দিন।'**
  String get apiErrorInvalidBdMobile;

  /// No description provided for @mpayStatusRejectedShort.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get mpayStatusRejectedShort;

  /// No description provided for @mapWizardMoreLayers.
  ///
  /// In bn, this message translates to:
  /// **'আরও লেয়ার'**
  String get mapWizardMoreLayers;

  /// No description provided for @mapWizardLayersTitle.
  ///
  /// In bn, this message translates to:
  /// **'মানচিত্রের লেয়ার'**
  String get mapWizardLayersTitle;

  /// No description provided for @mapWizardLayerMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার জমি'**
  String get mapWizardLayerMine;

  /// No description provided for @mapWizardLayerBds.
  ///
  /// In bn, this message translates to:
  /// **'সরকারি মৌজা ম্যাপ (BDS)'**
  String get mapWizardLayerBds;

  /// No description provided for @mapWizardLayerRajuk.
  ///
  /// In bn, this message translates to:
  /// **'রাজউক RS দাগ'**
  String get mapWizardLayerRajuk;

  /// No description provided for @mapWizardLayerSatellite.
  ///
  /// In bn, this message translates to:
  /// **'স্যাটেলাইট'**
  String get mapWizardLayerSatellite;

  /// No description provided for @mapWizardShowMap.
  ///
  /// In bn, this message translates to:
  /// **'মানচিত্র দেখুন'**
  String get mapWizardShowMap;

  /// No description provided for @mapWizardShowMapHint.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট ডেটা খরচ হবে'**
  String get mapWizardShowMapHint;

  /// No description provided for @mapWizardLegendApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get mapWizardLegendApproved;

  /// No description provided for @mapWizardLegendMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার'**
  String get mapWizardLegendMine;

  /// No description provided for @mapWizardLegendPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষায়'**
  String get mapWizardLegendPending;

  /// No description provided for @mapWizardDisputeNote.
  ///
  /// In bn, this message translates to:
  /// **'⚠ বিরোধ চলছে'**
  String get mapWizardDisputeNote;

  /// No description provided for @mapWizardShortNotice.
  ///
  /// In bn, this message translates to:
  /// **'এটি আনুমানিক সীমানা — সরকারি জরিপ বা দলিলের বিকল্প নয়।'**
  String get mapWizardShortNotice;

  /// No description provided for @mapWizardNoticeMore.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get mapWizardNoticeMore;

  /// No description provided for @mapWizardHelpTooltip.
  ///
  /// In bn, this message translates to:
  /// **'সাহায্য'**
  String get mapWizardHelpTooltip;

  /// No description provided for @mapWizardTourAgain.
  ///
  /// In bn, this message translates to:
  /// **'আবার দেখুন'**
  String get mapWizardTourAgain;

  /// No description provided for @mapWizardTourSkip.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দিন'**
  String get mapWizardTourSkip;

  /// No description provided for @mapWizardTourNext.
  ///
  /// In bn, this message translates to:
  /// **'পরের'**
  String get mapWizardTourNext;

  /// No description provided for @mapWizardTourDone.
  ///
  /// In bn, this message translates to:
  /// **'বুঝেছি'**
  String get mapWizardTourDone;

  /// No description provided for @mapWizardTourCounter.
  ///
  /// In bn, this message translates to:
  /// **'{n} / {total}'**
  String mapWizardTourCounter(String n, String total);

  /// No description provided for @mapWizardTourLayers.
  ///
  /// In bn, this message translates to:
  /// **'এখানে চাপলে সরকারি মৌজা ম্যাপ, রাজউক দাগ ও স্যাটেলাইট দেখতে পারবেন।'**
  String get mapWizardTourLayers;

  /// No description provided for @mapWizardTourLegend.
  ///
  /// In bn, this message translates to:
  /// **'রঙের অর্থ এখানে দেখুন: সবুজ অনুমোদিত, নীল আপনার, হলুদ অপেক্ষায়।'**
  String get mapWizardTourLegend;

  /// No description provided for @mapWizardTourDraw.
  ///
  /// In bn, this message translates to:
  /// **'নিজের জমির সীমানা আঁকতে এখানে চাপুন।'**
  String get mapWizardTourDraw;

  /// No description provided for @mapWizardTourHelp.
  ///
  /// In bn, this message translates to:
  /// **'সাহায্য লাগলে এই ? বোতাম চাপুন; এখান থেকে এই পরিচিতি আবার দেখা যাবে।'**
  String get mapWizardTourHelp;

  /// No description provided for @mapWizardStepHeader.
  ///
  /// In bn, this message translates to:
  /// **'ধাপ {n} / ৩ — {title}'**
  String mapWizardStepHeader(String n, String title);

  /// No description provided for @mapWizardStepFind.
  ///
  /// In bn, this message translates to:
  /// **'দাগ খুঁজুন'**
  String get mapWizardStepFind;

  /// No description provided for @mapWizardStepAdjust.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা ঠিক করুন'**
  String get mapWizardStepAdjust;

  /// No description provided for @mapWizardStepSubmit.
  ///
  /// In bn, this message translates to:
  /// **'জমা দিন'**
  String get mapWizardStepSubmit;

  /// No description provided for @mapWizardSearching.
  ///
  /// In bn, this message translates to:
  /// **'দাগ খোঁজা হচ্ছে…'**
  String get mapWizardSearching;

  /// No description provided for @mapWizardNoDagOnPlot.
  ///
  /// In bn, this message translates to:
  /// **'এই সম্পত্তির আরএস দাগ নম্বর দেওয়া নেই। অন্য দাগ খুঁজুন অথবা নিজে আঁকুন।'**
  String get mapWizardNoDagOnPlot;

  /// No description provided for @mapWizardFoundOne.
  ///
  /// In bn, this message translates to:
  /// **'দাগটি মানচিত্রে চিহ্নিত করা হয়েছে।'**
  String get mapWizardFoundOne;

  /// No description provided for @mapWizardFoundMany.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি দাগ পাওয়া গেছে — আপনারটি বেছে নিন।'**
  String mapWizardFoundMany(String count);

  /// No description provided for @mapWizardLookupFailed.
  ///
  /// In bn, this message translates to:
  /// **'দাগ খোঁজা যায়নি। আবার চেষ্টা করুন বা নিজে আঁকুন।'**
  String get mapWizardLookupFailed;

  /// No description provided for @mapWizardCandidate.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ {dag} · শীট {sheet}'**
  String mapWizardCandidate(String dag, String sheet);

  /// No description provided for @mapWizardCandidateNoSheet.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ {dag}'**
  String mapWizardCandidateNoSheet(String dag);

  /// No description provided for @mapWizardThisIsMine.
  ///
  /// In bn, this message translates to:
  /// **'এটাই আমার দাগ'**
  String get mapWizardThisIsMine;

  /// No description provided for @mapWizardOtherDag.
  ///
  /// In bn, this message translates to:
  /// **'অন্য দাগ খুঁজুন'**
  String get mapWizardOtherDag;

  /// No description provided for @mapWizardNotFoundDraw.
  ///
  /// In bn, this message translates to:
  /// **'দাগ পাওয়া যায়নি — নিজে আঁকুন'**
  String get mapWizardNotFoundDraw;

  /// No description provided for @mapWizardDagFieldLabel.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগ নম্বর'**
  String get mapWizardDagFieldLabel;

  /// No description provided for @mapWizardSearchButton.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজুন'**
  String get mapWizardSearchButton;

  /// No description provided for @mapWizardStartFromDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ থেকে শুরু করুন'**
  String get mapWizardStartFromDag;

  /// No description provided for @mapWizardDrawMyself.
  ///
  /// In bn, this message translates to:
  /// **'নিজে আঁকুন'**
  String get mapWizardDrawMyself;

  /// No description provided for @mapWizardUndoText.
  ///
  /// In bn, this message translates to:
  /// **'এক ধাপ পেছনে'**
  String get mapWizardUndoText;

  /// No description provided for @mapWizardRedoText.
  ///
  /// In bn, this message translates to:
  /// **'আবার করুন'**
  String get mapWizardRedoText;

  /// No description provided for @mapWizardClearAll.
  ///
  /// In bn, this message translates to:
  /// **'সব মুছে নতুন করে'**
  String get mapWizardClearAll;

  /// No description provided for @mapWizardNext.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get mapWizardNext;

  /// No description provided for @mapWizardBack.
  ///
  /// In bn, this message translates to:
  /// **'পেছনে'**
  String get mapWizardBack;

  /// No description provided for @mapWizardDeclaredLand.
  ///
  /// In bn, this message translates to:
  /// **'ঘোষিত জমি: {amount} শতাংশ'**
  String mapWizardDeclaredLand(String amount);

  /// No description provided for @mapWizardSummaryProperty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি'**
  String get mapWizardSummaryProperty;

  /// No description provided for @mapWizardSummaryDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ'**
  String get mapWizardSummaryDag;

  /// No description provided for @mapWizardSummaryArea.
  ///
  /// In bn, this message translates to:
  /// **'আঁকা এলাকা'**
  String get mapWizardSummaryArea;

  /// No description provided for @mapWizardSummaryMatch.
  ///
  /// In bn, this message translates to:
  /// **'আরএস দাগের সাথে মিল'**
  String get mapWizardSummaryMatch;

  /// No description provided for @mapWizardMatchValue.
  ///
  /// In bn, this message translates to:
  /// **'{pct}% (আরএস দাগ {dag})'**
  String mapWizardMatchValue(String pct, String dag);

  /// No description provided for @mapWizardMatchLow.
  ///
  /// In bn, this message translates to:
  /// **'মিল কম — অফিস যাচাই করবে।'**
  String get mapWizardMatchLow;

  /// No description provided for @mapWizardNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'তুলনা করার মতো আরএস দাগ নেই।'**
  String get mapWizardNoMatch;

  /// No description provided for @todayTitle.
  ///
  /// In bn, this message translates to:
  /// **'আজকের কাজ'**
  String get todayTitle;

  /// No description provided for @todayEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আজ কোনো জমে থাকা কাজ নেই'**
  String get todayEmpty;

  /// No description provided for @todayLoadError.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য আনা যায়নি'**
  String get todayLoadError;

  /// No description provided for @todayRegistrations.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নিবন্ধন'**
  String get todayRegistrations;

  /// No description provided for @todayMembershipApplications.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন'**
  String get todayMembershipApplications;

  /// No description provided for @todayNeedsDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ দরকার'**
  String get todayNeedsDag;

  /// No description provided for @todayPaymentVerifications.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট যাচাই'**
  String get todayPaymentVerifications;

  /// No description provided for @todayComplaints.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ'**
  String get todayComplaints;

  /// No description provided for @todayOverdue.
  ///
  /// In bn, this message translates to:
  /// **'দেরি হয়েছে'**
  String get todayOverdue;

  /// No description provided for @todayDueSoon.
  ///
  /// In bn, this message translates to:
  /// **'শীঘ্রই সময় শেষ'**
  String get todayDueSoon;

  /// No description provided for @todayPropertyRequests.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তির অনুরোধ'**
  String get todayPropertyRequests;

  /// No description provided for @todayBoundaries.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা যাচাই'**
  String get todayBoundaries;

  /// No description provided for @todayCommitteeTerms.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির মেয়াদ শেষ হচ্ছে'**
  String get todayCommitteeTerms;

  /// No description provided for @todayPhoneFixes.
  ///
  /// In bn, this message translates to:
  /// **'ফোন নম্বর ঠিক করুন'**
  String get todayPhoneFixes;

  /// No description provided for @adminSearchHint.
  ///
  /// In bn, this message translates to:
  /// **'নাম / মোবাইল / সদস্য আইডি'**
  String get adminSearchHint;

  /// No description provided for @bulkSelectRow.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন করুন'**
  String get bulkSelectRow;

  /// No description provided for @bulkSelectedBar.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি নির্বাচিত · মোট {total}'**
  String bulkSelectedBar(String count, String total);

  /// No description provided for @bulkApproveAction.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচিতগুলো অনুমোদন করুন'**
  String get bulkApproveAction;

  /// No description provided for @bulkConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি পেমেন্ট, মোট {total} অনুমোদন করবেন?'**
  String bulkConfirmTitle(String count, String total);

  /// No description provided for @bulkConfirmYes.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get bulkConfirmYes;

  /// No description provided for @bulkResultAllOk.
  ///
  /// In bn, this message translates to:
  /// **'{ok}টি অনুমোদিত'**
  String bulkResultAllOk(String ok);

  /// No description provided for @bulkResultPartial.
  ///
  /// In bn, this message translates to:
  /// **'{ok}টি অনুমোদিত, {failed}টি হয়নি — কারণ: {reasons}'**
  String bulkResultPartial(String ok, String failed, String reasons);

  /// No description provided for @bulkStale.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা বদলে গেছে, আবার দেখুন'**
  String get bulkStale;

  /// No description provided for @bulkFailNoLongerDue.
  ///
  /// In bn, this message translates to:
  /// **'আর বকেয়া নেই'**
  String get bulkFailNoLongerDue;

  /// No description provided for @bulkFailAlreadyReviewed.
  ///
  /// In bn, this message translates to:
  /// **'আগেই যাচাই হয়েছে'**
  String get bulkFailAlreadyReviewed;

  /// No description provided for @bulkFailNotFound.
  ///
  /// In bn, this message translates to:
  /// **'খুঁজে পাওয়া যায়নি'**
  String get bulkFailNotFound;

  /// No description provided for @bulkFailOther.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন করা যায়নি'**
  String get bulkFailOther;

  /// No description provided for @reasonPickerLabel.
  ///
  /// In bn, this message translates to:
  /// **'কারণ বেছে নিন বা লিখুন'**
  String get reasonPickerLabel;

  /// No description provided for @adminGroupApplications.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন ও সদস্য'**
  String get adminGroupApplications;

  /// No description provided for @adminGroupMoney.
  ///
  /// In bn, this message translates to:
  /// **'টাকা-পয়সা'**
  String get adminGroupMoney;

  /// No description provided for @adminGroupOrganisation.
  ///
  /// In bn, this message translates to:
  /// **'সংগঠন'**
  String get adminGroupOrganisation;

  /// No description provided for @adminGroupSettings.
  ///
  /// In bn, this message translates to:
  /// **'সেটিংস'**
  String get adminGroupSettings;

  /// No description provided for @adminGroupAdvanced.
  ///
  /// In bn, this message translates to:
  /// **'Advanced'**
  String get adminGroupAdvanced;

  /// No description provided for @authLoginIdentifierLabelV2.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল / ইমেইল / সদস্য আইডি'**
  String get authLoginIdentifierLabelV2;

  /// No description provided for @authLoginIdentifierHelperV2.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি নম্বর হলে + ও দেশের কোড সহ লিখুন'**
  String get authLoginIdentifierHelperV2;

  /// No description provided for @authLoginFailedV2.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল/ইমেইল/সদস্য আইডি অথবা পাসওয়ার্ড সঠিক নয়'**
  String get authLoginFailedV2;

  /// No description provided for @authLoginTooManyAttempts.
  ///
  /// In bn, this message translates to:
  /// **'অনেকবার চেষ্টা হয়েছে, ১৫ মিনিট পরে আবার চেষ্টা করুন'**
  String get authLoginTooManyAttempts;

  /// No description provided for @apiErrorLoginAmbiguous.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বরে একাধিক অ্যাকাউন্ট আছে — ইমেইল বা সদস্য আইডি দিয়ে লগইন করুন'**
  String get apiErrorLoginAmbiguous;

  /// No description provided for @apiErrorPasswordTooShort.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড কমপক্ষে ৮ অক্ষরের হতে হবে'**
  String get apiErrorPasswordTooShort;

  /// No description provided for @apiErrorPasswordTooCommon.
  ///
  /// In bn, this message translates to:
  /// **'এই পাসওয়ার্ডটি খুব সাধারণ, অন্য একটি দিন'**
  String get apiErrorPasswordTooCommon;

  /// No description provided for @apiErrorPasswordBreached.
  ///
  /// In bn, this message translates to:
  /// **'এই পাসওয়ার্ডটি কোনো তথ্য ফাঁসের ঘটনায় প্রকাশিত হয়েছে, অন্য একটি দিন'**
  String get apiErrorPasswordBreached;

  /// No description provided for @apiErrorPasswordSameAsCurrent.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পাসওয়ার্ড আগেরটির মতো হতে পারবে না'**
  String get apiErrorPasswordSameAsCurrent;

  /// No description provided for @settingsDataSaver.
  ///
  /// In bn, this message translates to:
  /// **'ডেটা সাশ্রয়'**
  String get settingsDataSaver;

  /// No description provided for @settingsDataSaverHint.
  ///
  /// In bn, this message translates to:
  /// **'ছবি ও মানচিত্র চাইলে তবেই লোড হবে'**
  String get settingsDataSaverHint;

  /// No description provided for @netOffline.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট সংযোগ নেই — সংযোগ ফিরলে আবার চেষ্টা করুন'**
  String get netOffline;

  /// No description provided for @netSlow.
  ///
  /// In bn, this message translates to:
  /// **'ইন্টারনেট ধীর — একটু অপেক্ষা করুন'**
  String get netSlow;

  /// No description provided for @netReconnected.
  ///
  /// In bn, this message translates to:
  /// **'আবার সংযুক্ত'**
  String get netReconnected;

  /// No description provided for @plainConfirmYes.
  ///
  /// In bn, this message translates to:
  /// **'হ্যাঁ, {action}'**
  String plainConfirmYes(String action);

  /// No description provided for @plainConfirmNo.
  ///
  /// In bn, this message translates to:
  /// **'না, ফিরে যান'**
  String get plainConfirmNo;

  /// No description provided for @tapToLoadImage.
  ///
  /// In bn, this message translates to:
  /// **'ছবি দেখুন'**
  String get tapToLoadImage;

  /// No description provided for @regHelpTooltip.
  ///
  /// In bn, this message translates to:
  /// **'এই ধাপে সাহায্য'**
  String get regHelpTooltip;

  /// No description provided for @regHelpStep1.
  ///
  /// In bn, this message translates to:
  /// **'আপনার নাম, জন্মতারিখ ও মোবাইল নম্বর ঠিকভাবে লিখুন। জাতীয় পরিচয়পত্রের সাথে মিল রাখুন।'**
  String get regHelpStep1;

  /// No description provided for @regHelpStep3.
  ///
  /// In bn, this message translates to:
  /// **'যাকে আপনার পরে সদস্যপদের দায়িত্ব দিতে চান, তার নাম, সম্পর্ক ও মোবাইল নম্বর দিন।'**
  String get regHelpStep3;

  /// No description provided for @regHelpStep4.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি পাঠিয়ে কোন মাধ্যমে পাঠিয়েছেন তা বেছে নিন, তারপর ট্রানজেকশন আইডি বা রসিদ নম্বর লিখুন।'**
  String get regHelpStep4;

  /// No description provided for @regHelpStep5.
  ///
  /// In bn, this message translates to:
  /// **'ঘোষণাটি পড়ে টিক দিন এবং নিজের স্বাক্ষর দিন।'**
  String get regHelpStep5;

  /// No description provided for @regHelpStep6.
  ///
  /// In bn, this message translates to:
  /// **'সব তথ্য আবার দেখে নিন। ভুল থাকলে পেছনে গিয়ে ঠিক করুন, তারপর জমা দিন।'**
  String get regHelpStep6;

  /// No description provided for @navElections.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন'**
  String get navElections;

  /// No description provided for @navWelfareFund.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণ তহবিল'**
  String get navWelfareFund;

  /// No description provided for @navComplaints.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ'**
  String get navComplaints;

  /// No description provided for @navLandProtection.
  ///
  /// In bn, this message translates to:
  /// **'জমি রক্ষার অভিযোগ'**
  String get navLandProtection;

  /// No description provided for @navServiceStandard.
  ///
  /// In bn, this message translates to:
  /// **'সেবা মান'**
  String get navServiceStandard;

  /// No description provided for @navEmergencyHelp.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি নিরাপদ পদক্ষেপ'**
  String get navEmergencyHelp;

  /// No description provided for @navPetitions.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশন'**
  String get navPetitions;

  /// No description provided for @navAmendments.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র সংশোধনী'**
  String get navAmendments;

  /// No description provided for @helpDeskTile.
  ///
  /// In bn, this message translates to:
  /// **'হেল্প ডেস্ক (জরুরি নিরাপদ পদক্ষেপ)'**
  String get helpDeskTile;

  /// No description provided for @govErrVoteForbidden.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এই নির্বাচনে ভোট দিতে যোগ্য নন। প্রয়োজনে কমিটির সাথে কথা বলুন।'**
  String get govErrVoteForbidden;

  /// No description provided for @govErrVoteConflict.
  ///
  /// In bn, this message translates to:
  /// **'ভোট নেওয়া হয়নি। ভোটের সময় নেই, অথবা এই পদে আপনি আগেই ভোট দিয়েছেন। পাতাটি নতুন করে খুলে দেখুন।'**
  String get govErrVoteConflict;

  /// No description provided for @govErrNominateForbidden.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এই নির্বাচনে প্রার্থী হতে যোগ্য নন। প্রয়োজনে কমিটির সাথে কথা বলুন।'**
  String get govErrNominateForbidden;

  /// No description provided for @govErrNominateConflict.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন নেওয়া হয়নি। মনোনয়নের সময় নেই, অথবা এই পদে আপনি আগেই মনোনয়ন দিয়েছেন।'**
  String get govErrNominateConflict;

  /// No description provided for @govErrSignForbidden.
  ///
  /// In bn, this message translates to:
  /// **'শুধু যোগ্য সদস্য স্বাক্ষর করতে পারেন। আপনার সদস্যপদ যোগ্য কি না কমিটির কাছে জানুন।'**
  String get govErrSignForbidden;

  /// No description provided for @govErrSignConflict.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর হয়নি। আপনি আগেই স্বাক্ষর করেছেন, অথবা পিটিশনটি আর স্বাক্ষর নিচ্ছে না।'**
  String get govErrSignConflict;

  /// No description provided for @govErrSignNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই আইডির কোনো পিটিশন পাওয়া যায়নি। আইডিটি আবার দেখে নিন।'**
  String get govErrSignNotFound;

  /// No description provided for @govErrPetitionForbidden.
  ///
  /// In bn, this message translates to:
  /// **'শুধু যোগ্য সদস্য পিটিশন দাখিল করতে পারেন। প্রয়োজনে কমিটির সাথে কথা বলুন।'**
  String get govErrPetitionForbidden;

  /// No description provided for @govErrWelfareConflict.
  ///
  /// In bn, this message translates to:
  /// **'আপনার একটি আবেদন আগে থেকেই চলছে। সেটির সিদ্ধান্ত হলে নতুন আবেদন করুন।'**
  String get govErrWelfareConflict;

  /// No description provided for @govErrLandMissing.
  ///
  /// In bn, this message translates to:
  /// **'ফর্মের কিছু আবশ্যক ঘর ফাঁকা আছে। সব ঘর পূরণ করে আবার জমা দিন।'**
  String get govErrLandMissing;

  /// No description provided for @govErrWithdrawConflict.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাবটি আর প্রত্যাহার করা যাচ্ছে না। পাতাটি নতুন করে খুলে অবস্থা দেখুন।'**
  String get govErrWithdrawConflict;

  /// No description provided for @govEmergencySubtitle.
  ///
  /// In bn, this message translates to:
  /// **'বিপদে আগে নিজের নিরাপত্তা, তারপর কাগজপত্র।'**
  String get govEmergencySubtitle;

  /// No description provided for @govEmergencyContacts.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি নম্বর'**
  String get govEmergencyContacts;

  /// No description provided for @govEmergencyCall.
  ///
  /// In bn, this message translates to:
  /// **'কল করুন'**
  String get govEmergencyCall;

  /// No description provided for @govEmergencyStepsTitle.
  ///
  /// In bn, this message translates to:
  /// **'এখনই যা করবেন'**
  String get govEmergencyStepsTitle;

  /// No description provided for @govEmergencyStep1.
  ///
  /// In bn, this message translates to:
  /// **'নিজে ও পরিবারকে নিরাপদে সরিয়ে নিন। দরকার হলে ৯৯৯ নম্বরে ফোন করুন।'**
  String get govEmergencyStep1;

  /// No description provided for @govEmergencyStep2.
  ///
  /// In bn, this message translates to:
  /// **'নারী ও শিশুর বিষয় হলে ১০৯ নম্বরে ফোন করুন।'**
  String get govEmergencyStep2;

  /// No description provided for @govEmergencyStep3.
  ///
  /// In bn, this message translates to:
  /// **'ঘটনাস্থলের ছবি, ভিডিও ও সাক্ষীর নাম রেখে দিন।'**
  String get govEmergencyStep3;

  /// No description provided for @govEmergencyStep4.
  ///
  /// In bn, this message translates to:
  /// **'দাগ ও খতিয়ানের কাগজ হাতের কাছে রাখুন।'**
  String get govEmergencyStep4;

  /// No description provided for @govEmergencyStep5.
  ///
  /// In bn, this message translates to:
  /// **'নিরাপদ হলে সোসাইটিতে লিখিত অভিযোগ দিন।'**
  String get govEmergencyStep5;

  /// No description provided for @govEmergencyFileLand.
  ///
  /// In bn, this message translates to:
  /// **'জমি সুরক্ষা অভিযোগ করুন'**
  String get govEmergencyFileLand;

  /// No description provided for @govEmergencyFileComplaint.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ অভিযোগ করুন'**
  String get govEmergencyFileComplaint;

  /// No description provided for @govComplaintsTitle.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ ব্যবস্থা'**
  String get govComplaintsTitle;

  /// No description provided for @govComplaintsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ জানান ও অগ্রগতি দেখুন। ৩ কার্যদিবসে স্বীকৃতি, ১৫ কার্যদিবসে প্রথম খবর।'**
  String get govComplaintsSubtitle;

  /// No description provided for @govComplaintsNewTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অভিযোগ'**
  String get govComplaintsNewTitle;

  /// No description provided for @govComplaintsCategory.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get govComplaintsCategory;

  /// No description provided for @govComplaintsSubject.
  ///
  /// In bn, this message translates to:
  /// **'বিষয়'**
  String get govComplaintsSubject;

  /// No description provided for @govComplaintsDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get govComplaintsDetails;

  /// No description provided for @govComplaintsSubmit.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ জমা দিন'**
  String get govComplaintsSubmit;

  /// No description provided for @govComplaintsSuccess.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ জমা হয়েছে।'**
  String get govComplaintsSuccess;

  /// No description provided for @govComplaintsMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার অভিযোগ'**
  String get govComplaintsMine;

  /// No description provided for @govComplaintsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এখনো কোনো অভিযোগ করেননি।'**
  String get govComplaintsEmpty;

  /// No description provided for @govComplaintsSlaAck.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতির সময়'**
  String get govComplaintsSlaAck;

  /// No description provided for @govComplaintsSlaUpdate.
  ///
  /// In bn, this message translates to:
  /// **'প্রথম খবরের সময়'**
  String get govComplaintsSlaUpdate;

  /// No description provided for @govComplaintsResolution.
  ///
  /// In bn, this message translates to:
  /// **'সমাধান'**
  String get govComplaintsResolution;

  /// No description provided for @govComplaintsLandLink.
  ///
  /// In bn, this message translates to:
  /// **'জমি সুরক্ষা ফর্ম (সংযুক্তি-৩)'**
  String get govComplaintsLandLink;

  /// No description provided for @govComplaintsEmergencyLink.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি নিরাপদ পদক্ষেপ'**
  String get govComplaintsEmergencyLink;

  /// No description provided for @govFieldRequired.
  ///
  /// In bn, this message translates to:
  /// **'এই ঘরটি পূরণ করুন।'**
  String get govFieldRequired;

  /// No description provided for @govComplaintStatus_submitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get govComplaintStatus_submitted;

  /// No description provided for @govComplaintStatus_acknowledged.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃত'**
  String get govComplaintStatus_acknowledged;

  /// No description provided for @govComplaintStatus_investigating.
  ///
  /// In bn, this message translates to:
  /// **'তদন্ত চলছে'**
  String get govComplaintStatus_investigating;

  /// No description provided for @govComplaintStatus_resolved.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি হয়েছে'**
  String get govComplaintStatus_resolved;

  /// No description provided for @govComplaintStatus_rejected.
  ///
  /// In bn, this message translates to:
  /// **'খারিজ'**
  String get govComplaintStatus_rejected;

  /// No description provided for @govComplaintStatus_closed.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ'**
  String get govComplaintStatus_closed;

  /// No description provided for @govComplaintStatusOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্য অবস্থা'**
  String get govComplaintStatusOther;

  /// No description provided for @govComplaintEvent_submitted.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ জমা হয়েছে'**
  String get govComplaintEvent_submitted;

  /// No description provided for @govComplaintEvent_acknowledged.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতি দেওয়া হয়েছে'**
  String get govComplaintEvent_acknowledged;

  /// No description provided for @govComplaintEvent_assigned.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব দেওয়া হয়েছে'**
  String get govComplaintEvent_assigned;

  /// No description provided for @govComplaintEvent_updated.
  ///
  /// In bn, this message translates to:
  /// **'নতুন খবর'**
  String get govComplaintEvent_updated;

  /// No description provided for @govComplaintEvent_resolved.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি হয়েছে'**
  String get govComplaintEvent_resolved;

  /// No description provided for @govComplaintEvent_closed.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ হয়েছে'**
  String get govComplaintEvent_closed;

  /// No description provided for @govComplaintEvent_rejected.
  ///
  /// In bn, this message translates to:
  /// **'খারিজ হয়েছে'**
  String get govComplaintEvent_rejected;

  /// No description provided for @govComplaintEventOther.
  ///
  /// In bn, this message translates to:
  /// **'নতুন খবর'**
  String get govComplaintEventOther;

  /// No description provided for @govSla_met.
  ///
  /// In bn, this message translates to:
  /// **'সময়মতো'**
  String get govSla_met;

  /// No description provided for @govSla_on_track.
  ///
  /// In bn, this message translates to:
  /// **'সময় আছে'**
  String get govSla_on_track;

  /// No description provided for @govSla_due_soon.
  ///
  /// In bn, this message translates to:
  /// **'শিগগির শেষ হবে'**
  String get govSla_due_soon;

  /// No description provided for @govSla_overdue.
  ///
  /// In bn, this message translates to:
  /// **'সময় শেষ'**
  String get govSla_overdue;

  /// No description provided for @govSlaDays.
  ///
  /// In bn, this message translates to:
  /// **'{state} ({days})'**
  String govSlaDays(String state, String days);

  /// No description provided for @govLandTitle.
  ///
  /// In bn, this message translates to:
  /// **'জমি সুরক্ষা অভিযোগ (সংযুক্তি-৩)'**
  String get govLandTitle;

  /// No description provided for @govLandSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'জমি দখল বা হুমকির ক্ষেত্রে এই ফর্মটি পূরণ করুন।'**
  String get govLandSubtitle;

  /// No description provided for @govLandEmergencyTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনি বিপদে থাকলে আগে ফোন করুন'**
  String get govLandEmergencyTitle;

  /// No description provided for @govLandSectionComplainant.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগকারীর তথ্য'**
  String get govLandSectionComplainant;

  /// No description provided for @govLandName.
  ///
  /// In bn, this message translates to:
  /// **'নাম'**
  String get govLandName;

  /// No description provided for @govLandContact.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগের নম্বর বা ঠিকানা'**
  String get govLandContact;

  /// No description provided for @govLandSectionLand.
  ///
  /// In bn, this message translates to:
  /// **'জমির তথ্য'**
  String get govLandSectionLand;

  /// No description provided for @govLandLocation.
  ///
  /// In bn, this message translates to:
  /// **'জমির অবস্থান'**
  String get govLandLocation;

  /// No description provided for @govLandDagNo.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নম্বর'**
  String get govLandDagNo;

  /// No description provided for @govLandKhatianNo.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নম্বর'**
  String get govLandKhatianNo;

  /// No description provided for @govLandSectionIncident.
  ///
  /// In bn, this message translates to:
  /// **'ঘটনার বিবরণ'**
  String get govLandSectionIncident;

  /// No description provided for @govLandAccused.
  ///
  /// In bn, this message translates to:
  /// **'অভিযুক্ত পক্ষ'**
  String get govLandAccused;

  /// No description provided for @govLandIncidentDate.
  ///
  /// In bn, this message translates to:
  /// **'ঘটনার তারিখ'**
  String get govLandIncidentDate;

  /// No description provided for @govLandIncidentDesc.
  ///
  /// In bn, this message translates to:
  /// **'কী ঘটেছে'**
  String get govLandIncidentDesc;

  /// No description provided for @govLandDanger.
  ///
  /// In bn, this message translates to:
  /// **'এই মুহূর্তে আমি বিপদে আছি বা নিরাপদ বোধ করছি না'**
  String get govLandDanger;

  /// No description provided for @govLandSectionEvidence.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণ'**
  String get govLandSectionEvidence;

  /// No description provided for @govLandEvidenceFile.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণের ফাইল (ঐচ্ছিক)'**
  String get govLandEvidenceFile;

  /// No description provided for @govLandPickFile.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল বাছুন'**
  String get govLandPickFile;

  /// No description provided for @govLandSectionConsent.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর ও সম্মতি'**
  String get govLandSectionConsent;

  /// No description provided for @govLandSignatureName.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর হিসেবে আপনার নাম'**
  String get govLandSignatureName;

  /// No description provided for @govLandSignatureDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get govLandSignatureDate;

  /// No description provided for @govLandDisclaimer.
  ///
  /// In bn, this message translates to:
  /// **'আমি বুঝেছি, এটি জিডি বা আদালতের বিকল্প নয়।'**
  String get govLandDisclaimer;

  /// No description provided for @govLandConsent.
  ///
  /// In bn, this message translates to:
  /// **'আমি নিশ্চিত করছি, দেওয়া তথ্য সঠিক।'**
  String get govLandConsent;

  /// No description provided for @govLandSubmit.
  ///
  /// In bn, this message translates to:
  /// **'ফর্ম জমা দিন'**
  String get govLandSubmit;

  /// No description provided for @govStandardTitle.
  ///
  /// In bn, this message translates to:
  /// **'সেবার মান'**
  String get govStandardTitle;

  /// No description provided for @govStandardSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির দেওয়া সময়ের প্রতিশ্রুতি এবং বাস্তবে কেমন হচ্ছে।'**
  String get govStandardSubtitle;

  /// No description provided for @govStandardTarget.
  ///
  /// In bn, this message translates to:
  /// **'লক্ষ্য: {target}'**
  String govStandardTarget(String target);

  /// No description provided for @govStandardMet.
  ///
  /// In bn, this message translates to:
  /// **'সময়মতো হয়েছে'**
  String get govStandardMet;

  /// No description provided for @govStandardAvgDays.
  ///
  /// In bn, this message translates to:
  /// **'গড় কার্যদিবস: {days}'**
  String govStandardAvgDays(String days);

  /// No description provided for @govStandardNoLive.
  ///
  /// In bn, this message translates to:
  /// **'এই সেবায় এখনো যথেষ্ট তথ্য জমেনি।'**
  String get govStandardNoLive;

  /// No description provided for @govElectionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন'**
  String get govElectionsTitle;

  /// No description provided for @govElectionsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন দিন, গোপনে ভোট দিন, ফল দেখুন।'**
  String get govElectionsSubtitle;

  /// No description provided for @govElectionsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো নির্বাচন ঘোষণা হয়নি।'**
  String get govElectionsEmpty;

  /// No description provided for @govElectionsEligibleYes.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এই নির্বাচনে ভোট দিতে ও প্রার্থী হতে পারবেন।'**
  String get govElectionsEligibleYes;

  /// No description provided for @govElectionsEligibleNo.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এই নির্বাচনে যোগ্য নন। শুধু অনুমোদিত সাধারণ ও প্রতিষ্ঠাতা সদস্য যোগ্য।'**
  String get govElectionsEligibleNo;

  /// No description provided for @govElectionsEligibleNoSnapshot.
  ///
  /// In bn, this message translates to:
  /// **'ভোটার তালিকা বন্ধ হওয়ার সময় আপনার নাম ছিল না, তাই এবার ভোট দেওয়া যাবে না।'**
  String get govElectionsEligibleNoSnapshot;

  /// No description provided for @govElectionsNominationWindow.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন: {start} থেকে {end}'**
  String govElectionsNominationWindow(String start, String end);

  /// No description provided for @govElectionsVotingWindow.
  ///
  /// In bn, this message translates to:
  /// **'ভোটগ্রহণ: {start} থেকে {end}'**
  String govElectionsVotingWindow(String start, String end);

  /// No description provided for @govElectionsNominateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নিজেকে মনোনীত করুন'**
  String get govElectionsNominateTitle;

  /// No description provided for @govElectionsNominateHint.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়নের সময়ের মধ্যে প্রতি পদে একবার মনোনয়ন দেওয়া যায়।'**
  String get govElectionsNominateHint;

  /// No description provided for @govElectionsPost.
  ///
  /// In bn, this message translates to:
  /// **'পদ'**
  String get govElectionsPost;

  /// No description provided for @govElectionsStatement.
  ///
  /// In bn, this message translates to:
  /// **'প্রার্থী হিসেবে আপনার কথা (ঐচ্ছিক)'**
  String get govElectionsStatement;

  /// No description provided for @govElectionsNominateSubmit.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন জমা দিন'**
  String get govElectionsNominateSubmit;

  /// No description provided for @govElectionsNominateDone.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন জমা হয়েছে।'**
  String get govElectionsNominateDone;

  /// No description provided for @govElectionsVoteTitle.
  ///
  /// In bn, this message translates to:
  /// **'গোপন ভোট'**
  String get govElectionsVoteTitle;

  /// No description provided for @govElectionsVoteHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি পদে একজন প্রার্থী বেছে ভোট দিন। আপনার ভোট গোপন থাকবে।'**
  String get govElectionsVoteHint;

  /// No description provided for @govElectionsNoCandidates.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অনুমোদিত প্রার্থী নেই।'**
  String get govElectionsNoCandidates;

  /// No description provided for @govElectionsVoted.
  ///
  /// In bn, this message translates to:
  /// **'ভোট দিয়েছেন'**
  String get govElectionsVoted;

  /// No description provided for @govElectionsAlreadyVoted.
  ///
  /// In bn, this message translates to:
  /// **'এই পদে আপনি ভোট দিয়েছেন।'**
  String get govElectionsAlreadyVoted;

  /// No description provided for @govElectionsCastVote.
  ///
  /// In bn, this message translates to:
  /// **'ভোট দিন'**
  String get govElectionsCastVote;

  /// No description provided for @govElectionsVoteConfirm.
  ///
  /// In bn, this message translates to:
  /// **'ভোট দিলে আর বদলানো যাবে না। ভোট দিতে চান?'**
  String get govElectionsVoteConfirm;

  /// No description provided for @govElectionsVoteDone.
  ///
  /// In bn, this message translates to:
  /// **'আপনার ভোট নেওয়া হয়েছে।'**
  String get govElectionsVoteDone;

  /// No description provided for @govElectionsResults.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল'**
  String get govElectionsResults;

  /// No description provided for @govElectionsVotesTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট ভোট: {total}'**
  String govElectionsVotesTotal(String total);

  /// No description provided for @govElectionsVotes.
  ///
  /// In bn, this message translates to:
  /// **'{count} ভোট'**
  String govElectionsVotes(String count);

  /// No description provided for @govElectionsMyNominations.
  ///
  /// In bn, this message translates to:
  /// **'আপনার মনোনয়ন'**
  String get govElectionsMyNominations;

  /// No description provided for @govElectionStatus_nominations_open.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন চলছে'**
  String get govElectionStatus_nominations_open;

  /// No description provided for @govElectionStatus_nominations_closed.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন বন্ধ'**
  String get govElectionStatus_nominations_closed;

  /// No description provided for @govElectionStatus_voting.
  ///
  /// In bn, this message translates to:
  /// **'ভোটগ্রহণ চলছে'**
  String get govElectionStatus_voting;

  /// No description provided for @govElectionStatus_tabulated.
  ///
  /// In bn, this message translates to:
  /// **'গণনা হয়েছে'**
  String get govElectionStatus_tabulated;

  /// No description provided for @govElectionStatus_confirmed.
  ///
  /// In bn, this message translates to:
  /// **'ফল চূড়ান্ত'**
  String get govElectionStatus_confirmed;

  /// No description provided for @govElectionStatusOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্য অবস্থা'**
  String get govElectionStatusOther;

  /// No description provided for @govNomination_pending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get govNomination_pending;

  /// No description provided for @govNomination_approved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get govNomination_approved;

  /// No description provided for @govNomination_rejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get govNomination_rejected;

  /// No description provided for @govPetitionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'বিশেষ সভার পিটিশন'**
  String get govPetitionsTitle;

  /// No description provided for @govPetitionsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'যোগ্য সদস্যরা স্বাক্ষর জোগাড় করে বিশেষ সভা ডাকার দাবি জানাতে পারেন।'**
  String get govPetitionsSubtitle;

  /// No description provided for @govPetitionsThreshold.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে {percent}% যোগ্য সদস্যের স্বাক্ষর লাগবে।'**
  String govPetitionsThreshold(String percent);

  /// No description provided for @govPetitionsResponseDays.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি {days} দিনের মধ্যে জবাব দেবে।'**
  String govPetitionsResponseDays(String days);

  /// No description provided for @govPetitionsCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পিটিশন'**
  String get govPetitionsCreateTitle;

  /// No description provided for @govPetitionsTitleField.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশনের শিরোনাম'**
  String get govPetitionsTitleField;

  /// No description provided for @govPetitionsJustification.
  ///
  /// In bn, this message translates to:
  /// **'কেন এই সভা দরকার'**
  String get govPetitionsJustification;

  /// No description provided for @govPetitionsCreate.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশন জমা দিন'**
  String get govPetitionsCreate;

  /// No description provided for @govPetitionsCreateDone.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশন জমা হয়েছে।'**
  String get govPetitionsCreateDone;

  /// No description provided for @govPetitionsSignTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর করুন'**
  String get govPetitionsSignTitle;

  /// No description provided for @govPetitionsSignHint.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশনের আইডি লিখে স্বাক্ষর করুন। আইডি পিটিশন দাখিলকারীর কাছে পাবেন।'**
  String get govPetitionsSignHint;

  /// No description provided for @govPetitionsId.
  ///
  /// In bn, this message translates to:
  /// **'পিটিশনের আইডি'**
  String get govPetitionsId;

  /// No description provided for @govPetitionsSign.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর করুন'**
  String get govPetitionsSign;

  /// No description provided for @govPetitionsSignDone.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর হয়েছে।'**
  String get govPetitionsSignDone;

  /// No description provided for @govPetitionsMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার পিটিশন'**
  String get govPetitionsMine;

  /// No description provided for @govPetitionsSigned.
  ///
  /// In bn, this message translates to:
  /// **'যেসব পিটিশনে স্বাক্ষর করেছেন'**
  String get govPetitionsSigned;

  /// No description provided for @govPetitionsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আপনি এখনো কোনো পিটিশন দাখিল করেননি।'**
  String get govPetitionsEmpty;

  /// No description provided for @govPetitionsSignatures.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর {count}/{required}'**
  String govPetitionsSignatures(String count, String required);

  /// No description provided for @govPetitionsResponseDue.
  ///
  /// In bn, this message translates to:
  /// **'জবাবের শেষ তারিখ {date}'**
  String govPetitionsResponseDue(String date);

  /// No description provided for @govPetitionsCommitteeResponse.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির জবাব'**
  String get govPetitionsCommitteeResponse;

  /// No description provided for @govPetitionStatus_submitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get govPetitionStatus_submitted;

  /// No description provided for @govPetitionStatus_under_review.
  ///
  /// In bn, this message translates to:
  /// **'দেখা হচ্ছে'**
  String get govPetitionStatus_under_review;

  /// No description provided for @govPetitionStatus_responded.
  ///
  /// In bn, this message translates to:
  /// **'জবাব দেওয়া হয়েছে'**
  String get govPetitionStatus_responded;

  /// No description provided for @govPetitionStatus_scheduled.
  ///
  /// In bn, this message translates to:
  /// **'সভা ডাকা হয়েছে'**
  String get govPetitionStatus_scheduled;

  /// No description provided for @govPetitionStatus_rejected.
  ///
  /// In bn, this message translates to:
  /// **'খারিজ'**
  String get govPetitionStatus_rejected;

  /// No description provided for @govPetitionStatusOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্য অবস্থা'**
  String get govPetitionStatusOther;

  /// No description provided for @govWelfareTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য কল্যাণ তহবিল'**
  String get govWelfareTitle;

  /// No description provided for @govWelfareSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কষ্টের সময় কল্যাণ তহবিল থেকে সাহায্য চাইতে পারেন।'**
  String get govWelfareSubtitle;

  /// No description provided for @govWelfareApplyTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন আবেদন'**
  String get govWelfareApplyTitle;

  /// No description provided for @govWelfareApplyHint.
  ///
  /// In bn, this message translates to:
  /// **'একসাথে একটির বেশি আবেদন চলতে পারে না। কমিটি নিজে সিদ্ধান্ত নেয়, কিছুই নিজে থেকে অনুমোদন হয় না।'**
  String get govWelfareApplyHint;

  /// No description provided for @govWelfareType.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের ধরন'**
  String get govWelfareType;

  /// No description provided for @govWelfareAmount.
  ///
  /// In bn, this message translates to:
  /// **'কত টাকা দরকার'**
  String get govWelfareAmount;

  /// No description provided for @govWelfareReason.
  ///
  /// In bn, this message translates to:
  /// **'কেন দরকার'**
  String get govWelfareReason;

  /// No description provided for @govWelfareApply.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা দিন'**
  String get govWelfareApply;

  /// No description provided for @govWelfareApplyDone.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা হয়েছে।'**
  String get govWelfareApplyDone;

  /// No description provided for @govWelfareMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার আবেদন'**
  String get govWelfareMine;

  /// No description provided for @govWelfareEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আপনার কোনো আবেদন নেই।'**
  String get govWelfareEmpty;

  /// No description provided for @govWelfareRequested.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন: {amount}'**
  String govWelfareRequested(String amount);

  /// No description provided for @govWelfareApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত: {amount}'**
  String govWelfareApproved(String amount);

  /// No description provided for @govWelfareCommitteeReason.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির কারণ'**
  String get govWelfareCommitteeReason;

  /// No description provided for @govWelfareAmountInvalid.
  ///
  /// In bn, this message translates to:
  /// **'টাকার পরিমাণ ০-এর বেশি হতে হবে।'**
  String get govWelfareAmountInvalid;

  /// No description provided for @govWelfareType_medical.
  ///
  /// In bn, this message translates to:
  /// **'চিকিৎসা'**
  String get govWelfareType_medical;

  /// No description provided for @govWelfareType_emergency.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি'**
  String get govWelfareType_emergency;

  /// No description provided for @govWelfareType_education.
  ///
  /// In bn, this message translates to:
  /// **'শিক্ষা'**
  String get govWelfareType_education;

  /// No description provided for @govWelfareType_other.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get govWelfareType_other;

  /// No description provided for @govWelfareStatus_submitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get govWelfareStatus_submitted;

  /// No description provided for @govWelfareStatus_under_review.
  ///
  /// In bn, this message translates to:
  /// **'দেখা হচ্ছে'**
  String get govWelfareStatus_under_review;

  /// No description provided for @govWelfareStatus_approved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get govWelfareStatus_approved;

  /// No description provided for @govWelfareStatus_rejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get govWelfareStatus_rejected;

  /// No description provided for @govWelfareStatus_disbursed.
  ///
  /// In bn, this message translates to:
  /// **'টাকা দেওয়া হয়েছে'**
  String get govWelfareStatus_disbursed;

  /// No description provided for @govWelfareStatusOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্য অবস্থা'**
  String get govWelfareStatusOther;

  /// No description provided for @govAmendTitle.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র সংশোধনী'**
  String get govAmendTitle;

  /// No description provided for @govAmendSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র বদলের প্রস্তাব দিন এবং সংস্করণগুলো দেখুন।'**
  String get govAmendSubtitle;

  /// No description provided for @govAmendProposeTitle.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনীর প্রস্তাব'**
  String get govAmendProposeTitle;

  /// No description provided for @govAmendProposeHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব কমিটির কাছে যাবে। সিদ্ধান্ত হবে নোটিশ দিয়ে ডাকা সভায়।'**
  String get govAmendProposeHint;

  /// No description provided for @govAmendTitleField.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম'**
  String get govAmendTitleField;

  /// No description provided for @govAmendRationale.
  ///
  /// In bn, this message translates to:
  /// **'কেন এই পরিবর্তন'**
  String get govAmendRationale;

  /// No description provided for @govAmendText.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাবিত লেখা'**
  String get govAmendText;

  /// No description provided for @govAmendDissolution.
  ///
  /// In bn, this message translates to:
  /// **'এটি সংগঠন বিলুপ্তির প্রস্তাব'**
  String get govAmendDissolution;

  /// No description provided for @govAmendDissolutionNotice.
  ///
  /// In bn, this message translates to:
  /// **'বিলুপ্তি আইনি পরামর্শ নিয়ে হাতে-কলমে করা হয়। এই অ্যাপে নিজে থেকে বিলুপ্তি হয় না।'**
  String get govAmendDissolutionNotice;

  /// No description provided for @govAmendSubmit.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব জমা দিন'**
  String get govAmendSubmit;

  /// No description provided for @govAmendSubmitDone.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব জমা হয়েছে।'**
  String get govAmendSubmitDone;

  /// No description provided for @govAmendMine.
  ///
  /// In bn, this message translates to:
  /// **'আমার প্রস্তাব'**
  String get govAmendMine;

  /// No description provided for @govAmendEmpty.
  ///
  /// In bn, this message translates to:
  /// **'আপনার কোনো প্রস্তাব নেই।'**
  String get govAmendEmpty;

  /// No description provided for @govAmendDissolutionTag.
  ///
  /// In bn, this message translates to:
  /// **'বিলুপ্তি'**
  String get govAmendDissolutionTag;

  /// No description provided for @govAmendAdoptedAs.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ {version} হিসেবে গৃহীত'**
  String govAmendAdoptedAs(String version);

  /// No description provided for @govAmendDecisionNote.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তের নোট'**
  String get govAmendDecisionNote;

  /// No description provided for @govAmendWithdraw.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার করুন'**
  String get govAmendWithdraw;

  /// No description provided for @govAmendWithdrawConfirm.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার করলে প্রস্তাবটি ফিরিয়ে আনা যাবে না। প্রত্যাহার করবেন?'**
  String get govAmendWithdrawConfirm;

  /// No description provided for @govAmendWithdrawDone.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব প্রত্যাহার হয়েছে।'**
  String get govAmendWithdrawDone;

  /// No description provided for @govAmendVersionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্রের সংস্করণ'**
  String get govAmendVersionsTitle;

  /// No description provided for @govAmendVersionsHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি গৃহীত সংশোধনীতে নতুন সংস্করণ যোগ হয়। পুরোনো সংস্করণ কখনো বদলায় না।'**
  String get govAmendVersionsHint;

  /// No description provided for @govAmendNoVersions.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো সংস্করণ নেই।'**
  String get govAmendNoVersions;

  /// No description provided for @govAmendVersionLabel.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ {version}'**
  String govAmendVersionLabel(String version);

  /// No description provided for @govAmendCurrent.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান'**
  String get govAmendCurrent;

  /// No description provided for @govAmendViewText.
  ///
  /// In bn, this message translates to:
  /// **'পুরো লেখা দেখুন'**
  String get govAmendViewText;

  /// No description provided for @govAmendStatus_draft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get govAmendStatus_draft;

  /// No description provided for @govAmendStatus_submitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get govAmendStatus_submitted;

  /// No description provided for @govAmendStatus_scheduled.
  ///
  /// In bn, this message translates to:
  /// **'সভায় ঠিক করা হয়েছে'**
  String get govAmendStatus_scheduled;

  /// No description provided for @govAmendStatus_adopted.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত'**
  String get govAmendStatus_adopted;

  /// No description provided for @govAmendStatus_rejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get govAmendStatus_rejected;

  /// No description provided for @govAmendStatus_withdrawn.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাহার করা হয়েছে'**
  String get govAmendStatus_withdrawn;

  /// No description provided for @govAmendStatusOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্য অবস্থা'**
  String get govAmendStatusOther;

  /// No description provided for @apiErrorReferenceRequired.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল পেমেন্টে ট্রানজেকশন আইডি দিতে হবে। আইডিটি লিখে আবার চেষ্টা করুন।'**
  String get apiErrorReferenceRequired;

  /// No description provided for @navApplications.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন'**
  String get navApplications;

  /// No description provided for @navNoticesEvents.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ ও অনুষ্ঠান'**
  String get navNoticesEvents;

  /// No description provided for @navPhoneFixes.
  ///
  /// In bn, this message translates to:
  /// **'ফোন নম্বর ঠিক করুন'**
  String get navPhoneFixes;

  /// No description provided for @navCacheStats.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাশের হিসাব'**
  String get navCacheStats;

  /// No description provided for @adminApplicationsTabRegistrations.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নিবন্ধন'**
  String get adminApplicationsTabRegistrations;

  /// No description provided for @adminApplicationsTabMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন'**
  String get adminApplicationsTabMembership;

  /// No description provided for @noticesEventsTabNotices.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ'**
  String get noticesEventsTabNotices;

  /// No description provided for @noticesEventsTabEvents.
  ///
  /// In bn, this message translates to:
  /// **'অনুষ্ঠান'**
  String get noticesEventsTabEvents;

  /// No description provided for @maEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই তালিকায় কোনো আবেদন নেই।'**
  String get maEmpty;

  /// No description provided for @maLoadError.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের তালিকা আনা যায়নি। আবার চেষ্টা করুন।'**
  String get maLoadError;

  /// No description provided for @maRejectTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন বাতিল করবেন?'**
  String get maRejectTitle;

  /// No description provided for @phoneFixesTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফোন নম্বর ঠিক করুন'**
  String get phoneFixesTitle;

  /// No description provided for @phoneFixesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'পুরোনো ভুল নম্বরগুলো এখানে ঠিক করে দিন।'**
  String get phoneFixesSubtitle;

  /// No description provided for @phoneFixesLoadError.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা আনা যায়নি। আবার চেষ্টা করুন।'**
  String get phoneFixesLoadError;

  /// No description provided for @phoneFixesRaw.
  ///
  /// In bn, this message translates to:
  /// **'আগে যা লেখা ছিল'**
  String get phoneFixesRaw;

  /// No description provided for @phoneFixesSave.
  ///
  /// In bn, this message translates to:
  /// **'নম্বর ঠিক করুন'**
  String get phoneFixesSave;

  /// No description provided for @phoneFixesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক করার মতো কোনো নম্বর নেই'**
  String get phoneFixesEmpty;

  /// No description provided for @phoneFixFieldMemberMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get phoneFixFieldMemberMobile;

  /// No description provided for @phoneFixFieldMemberUrgent.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের মোবাইল'**
  String get phoneFixFieldMemberUrgent;

  /// No description provided for @phoneFixFieldNomineeMobile.
  ///
  /// In bn, this message translates to:
  /// **'ওয়ারিশের মোবাইল'**
  String get phoneFixFieldNomineeMobile;

  /// No description provided for @phoneFixFieldCoOwnerPhone.
  ///
  /// In bn, this message translates to:
  /// **'শরিকের ফোন'**
  String get phoneFixFieldCoOwnerPhone;

  /// No description provided for @phoneFixFieldApplicationMobile.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের মোবাইল'**
  String get phoneFixFieldApplicationMobile;

  /// No description provided for @apiErrorPhoneDuplicate.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বর অন্য একজন সদস্য ব্যবহার করছেন।'**
  String get apiErrorPhoneDuplicate;

  /// No description provided for @apiErrorPhoneFixAlreadyResolved.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বর আগেই ঠিক করা হয়েছে।'**
  String get apiErrorPhoneFixAlreadyResolved;

  /// No description provided for @apiErrorPhoneFixNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই নম্বরটি তালিকায় আর নেই।'**
  String get apiErrorPhoneFixNotFound;

  /// No description provided for @apiErrorPhoneFixTargetNotFound.
  ///
  /// In bn, this message translates to:
  /// **'যার নম্বর, সেই তথ্যটি আর পাওয়া যাচ্ছে না।'**
  String get apiErrorPhoneFixTargetNotFound;

  /// No description provided for @cacheStatsTitle.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাশের হিসাব'**
  String get cacheStatsTitle;

  /// No description provided for @cacheStatsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'শুধু দেখার জন্য। এখান থেকে কিছু মুছে ফেলা যায় না।'**
  String get cacheStatsSubtitle;

  /// No description provided for @cacheStatsRefresh.
  ///
  /// In bn, this message translates to:
  /// **'নতুন করে আনুন'**
  String get cacheStatsRefresh;

  /// No description provided for @cacheStatsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব আনা যায়নি। আবার চেষ্টা করুন।'**
  String get cacheStatsLoadError;

  /// No description provided for @cacheStatsOn.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাশ চালু আছে'**
  String get cacheStatsOn;

  /// No description provided for @cacheStatsOff.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাশ বন্ধ আছে'**
  String get cacheStatsOff;

  /// No description provided for @cacheStatsEntries.
  ///
  /// In bn, this message translates to:
  /// **'জমা / সর্বোচ্চ'**
  String get cacheStatsEntries;

  /// No description provided for @cacheStatsTtl.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ (সেকেন্ড)'**
  String get cacheStatsTtl;

  /// No description provided for @cacheStatsHitRatio.
  ///
  /// In bn, this message translates to:
  /// **'কাজে লাগার হার'**
  String get cacheStatsHitRatio;

  /// No description provided for @cacheStatsInvalidations.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল হয়েছে'**
  String get cacheStatsInvalidations;

  /// No description provided for @feeWizardTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন রেট চালু করুন'**
  String get feeWizardTitle;

  /// No description provided for @feeWizardStepFee.
  ///
  /// In bn, this message translates to:
  /// **'কোন ফি-এর রেট বদলাবেন?'**
  String get feeWizardStepFee;

  /// No description provided for @feeWizardNewAmount.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পরিমাণ'**
  String get feeWizardNewAmount;

  /// No description provided for @feeWizardStepDate.
  ///
  /// In bn, this message translates to:
  /// **'কবে থেকে কার্যকর'**
  String get feeWizardStepDate;

  /// No description provided for @feeWizardDateHint.
  ///
  /// In bn, this message translates to:
  /// **'আজ থেকে এক বছরের মধ্যে একটি তারিখ বেছে নিন।'**
  String get feeWizardDateHint;

  /// No description provided for @feeWizardConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get feeWizardConfirmTitle;

  /// No description provided for @feeWizardConfirmText.
  ///
  /// In bn, this message translates to:
  /// **'পুরোনো {oldValue} → নতুন {newValue}, কার্যকর {date}'**
  String feeWizardConfirmText(String oldValue, String newValue, String date);

  /// No description provided for @feeWizardNext.
  ///
  /// In bn, this message translates to:
  /// **'পরের ধাপ'**
  String get feeWizardNext;

  /// No description provided for @feeWizardBack.
  ///
  /// In bn, this message translates to:
  /// **'পিছনে'**
  String get feeWizardBack;

  /// No description provided for @feeWizardConfirm.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get feeWizardConfirm;

  /// No description provided for @feeWizardBlocked.
  ///
  /// In bn, this message translates to:
  /// **'একটি নতুন রেট ইতিমধ্যে নির্ধারিত আছে'**
  String get feeWizardBlocked;

  /// No description provided for @feeWizardDone.
  ///
  /// In bn, this message translates to:
  /// **'নতুন রেট চালু করা হয়েছে'**
  String get feeWizardDone;

  /// No description provided for @feeWizardAdvanced.
  ///
  /// In bn, this message translates to:
  /// **'Advanced'**
  String get feeWizardAdvanced;

  /// No description provided for @apiErrorFeeAlreadyPaid.
  ///
  /// In bn, this message translates to:
  /// **'এই ফি আগেই জমা দেওয়া হয়েছে।'**
  String get apiErrorFeeAlreadyPaid;

  /// No description provided for @apiErrorAlreadyReviewed.
  ///
  /// In bn, this message translates to:
  /// **'এই পেমেন্ট আগেই যাচাই করা হয়েছে।'**
  String get apiErrorAlreadyReviewed;

  /// No description provided for @apiErrorNotPending.
  ///
  /// In bn, this message translates to:
  /// **'এই পেমেন্ট আর যাচাইয়ের অপেক্ষায় নেই।'**
  String get apiErrorNotPending;

  /// No description provided for @applicationFieldsPersonalInfo.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত তথ্য'**
  String get applicationFieldsPersonalInfo;

  /// No description provided for @applicationFieldsPhoto.
  ///
  /// In bn, this message translates to:
  /// **'ছবি'**
  String get applicationFieldsPhoto;

  /// No description provided for @applicationFieldsNid.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্র'**
  String get applicationFieldsNid;

  /// No description provided for @applicationFieldsContact.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল ও ইমেইল'**
  String get applicationFieldsContact;

  /// No description provided for @applicationFieldsAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get applicationFieldsAddress;

  /// No description provided for @applicationFieldsProperties.
  ///
  /// In bn, this message translates to:
  /// **'জমির তথ্য'**
  String get applicationFieldsProperties;

  /// No description provided for @applicationFieldsDocuments.
  ///
  /// In bn, this message translates to:
  /// **'কাগজপত্র'**
  String get applicationFieldsDocuments;

  /// No description provided for @applicationFieldsNominees.
  ///
  /// In bn, this message translates to:
  /// **'নমিনি'**
  String get applicationFieldsNominees;

  /// No description provided for @applicationFieldsUrgentContact.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get applicationFieldsUrgentContact;

  /// No description provided for @applicationFieldsPayment.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট'**
  String get applicationFieldsPayment;

  /// No description provided for @applicationFieldsSignature.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষর'**
  String get applicationFieldsSignature;

  /// No description provided for @applicationDecisionRejected.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের জন্য ফেরত'**
  String get applicationDecisionRejected;

  /// No description provided for @applicationDecisionApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get applicationDecisionApproved;

  /// No description provided for @applicationPickerLegend.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনকারীকে কী সংশোধন করতে হবে?'**
  String get applicationPickerLegend;

  /// No description provided for @applicationPickerHint.
  ///
  /// In bn, this message translates to:
  /// **'ঐচ্ছিক। চিহ্নিত অংশগুলো আবেদনকারীর জন্য হাইলাইট হবে এবং ইমেইলে উল্লেখ থাকবে।'**
  String get applicationPickerHint;

  /// No description provided for @applicationTimelineTitle.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার ইতিহাস'**
  String get applicationTimelineTitle;

  /// No description provided for @applicationTimelineEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনও পর্যালোচনা হয়নি।'**
  String get applicationTimelineEmpty;

  /// No description provided for @applicationTimelineRound.
  ///
  /// In bn, this message translates to:
  /// **'ধাপ {n}'**
  String applicationTimelineRound(Object n);

  /// No description provided for @applicationStatusKicker.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন'**
  String get applicationStatusKicker;

  /// No description provided for @applicationStatusLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন লোড করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।'**
  String get applicationStatusLoadFailed;

  /// No description provided for @applicationStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get applicationStatusPending;

  /// No description provided for @applicationStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধন প্রয়োজন'**
  String get applicationStatusRejected;

  /// No description provided for @applicationStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get applicationStatusApproved;

  /// No description provided for @applicationStatusReasonLabel.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get applicationStatusReasonLabel;

  /// No description provided for @applicationStatusNeedsCorrection.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদনে কিছু সংশোধন প্রয়োজন'**
  String get applicationStatusNeedsCorrection;

  /// No description provided for @applicationStatusCorrectCta.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধন করে পুনরায় জমা দিন'**
  String get applicationStatusCorrectCta;

  /// No description provided for @applicationStatusUnderReviewTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সংশোধিত আবেদন পর্যালোচনাধীন'**
  String get applicationStatusUnderReviewTitle;

  /// No description provided for @applicationStatusUnderReviewBody.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি আবার পর্যালোচনা করবে। সিদ্ধান্ত ইমেইলে জানানো হবে; অনুমোদিত হলে আপনি সদস্য আইডি পাবেন।'**
  String get applicationStatusUnderReviewBody;

  /// No description provided for @applicationStatusResubmittedNotice.
  ///
  /// In bn, this message translates to:
  /// **'ধন্যবাদ! আপনার সংশোধিত আবেদন পর্যালোচনার জন্য পাঠানো হয়েছে।'**
  String get applicationStatusResubmittedNotice;

  /// No description provided for @applicationStatusChangePassword.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ড পরিবর্তন'**
  String get applicationStatusChangePassword;

  /// No description provided for @applicationStatusLogout.
  ///
  /// In bn, this message translates to:
  /// **'লগআউট'**
  String get applicationStatusLogout;

  /// No description provided for @applicationStatusReviewingTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদন পর্যালোচনাধীন'**
  String get applicationStatusReviewingTitle;

  /// No description provided for @applicationStatusReviewingBody.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি আপনার আবেদন যাচাই করছে। সিদ্ধান্ত ইমেইলে জানানো হবে; অনুমোদিত হলে আপনি সদস্য আইডি পাবেন।'**
  String get applicationStatusReviewingBody;

  /// No description provided for @applicationStatusSubmittedOn.
  ///
  /// In bn, this message translates to:
  /// **'জমা: {date}'**
  String applicationStatusSubmittedOn(Object date);

  /// No description provided for @applicationEditBannerTitle.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধন ধাপ {n} — নিচের বিষয়গুলো ঠিক করুন'**
  String applicationEditBannerTitle(Object n);

  /// No description provided for @applicationEditFixThese.
  ///
  /// In bn, this message translates to:
  /// **'যা সংশোধন করতে হবে:'**
  String get applicationEditFixThese;

  /// No description provided for @applicationEditStepHint.
  ///
  /// In bn, this message translates to:
  /// **'লাল চিহ্নিত ধাপে সংশোধনের বিষয় আছে। সব ধাপ দেখে ঘোষণাটি নিশ্চিত করে পুনরায় জমা দিন।'**
  String get applicationEditStepHint;

  /// No description provided for @applicationEditResubmit.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ ও পুনরায় জমা'**
  String get applicationEditResubmit;

  /// No description provided for @applicationEditResubmitting.
  ///
  /// In bn, this message translates to:
  /// **'জমা হচ্ছে…'**
  String get applicationEditResubmitting;

  /// No description provided for @applicationEditLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন লোড করা যায়নি। পেছনে গিয়ে আবার চেষ্টা করুন।'**
  String get applicationEditLoadFailed;

  /// No description provided for @applicationEditDuplicate.
  ///
  /// In bn, this message translates to:
  /// **'এই জাতীয় পরিচয়পত্র, মোবাইল নম্বর বা ইমেইল অন্য একটি আবেদনে ব্যবহৃত হয়েছে। অনুগ্রহ করে যাচাই করুন।'**
  String get applicationEditDuplicate;

  /// No description provided for @applicationEditLocked.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনটি ইতিমধ্যে পর্যালোচনাধীন, এখন পরিবর্তন করা যাবে না।'**
  String get applicationEditLocked;

  /// No description provided for @applicationAdminHistoryTitle.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার ইতিহাস'**
  String get applicationAdminHistoryTitle;

  /// No description provided for @applicationAdminHistoryLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার ইতিহাস লোড করা যায়নি।'**
  String get applicationAdminHistoryLoadFailed;

  /// No description provided for @applicationAdminResubmittedTimes.
  ///
  /// In bn, this message translates to:
  /// **'পুনরায় জমা ×{n}'**
  String applicationAdminResubmittedTimes(Object n);

  /// No description provided for @applicationAdminResendLogin.
  ///
  /// In bn, this message translates to:
  /// **'লগইন ইমেইল আবার পাঠান'**
  String get applicationAdminResendLogin;

  /// No description provided for @applicationAdminResendingLogin.
  ///
  /// In bn, this message translates to:
  /// **'পাঠানো হচ্ছে…'**
  String get applicationAdminResendingLogin;

  /// No description provided for @applicationAdminLoginResent.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অস্থায়ী পাসওয়ার্ডসহ লগইন ইমেইল পাঠানো হয়েছে।'**
  String get applicationAdminLoginResent;

  /// No description provided for @applicationAdminLoginResendFailed.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল পাঠানো যায়নি। পরে আবার চেষ্টা করুন।'**
  String get applicationAdminLoginResendFailed;

  /// No description provided for @applicationAdminResendLoginHint.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অস্থায়ী পাসওয়ার্ড তৈরি করে প্রত্যাখ্যানের কারণ ও ওয়েবসাইট লিংকসহ ইমেইল করবে।'**
  String get applicationAdminResendLoginHint;

  /// No description provided for @applicationHistorySubmitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get applicationHistorySubmitted;

  /// No description provided for @applicationHistoryReturned.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের জন্য ফেরত'**
  String get applicationHistoryReturned;

  /// No description provided for @applicationHistoryResubmitted.
  ///
  /// In bn, this message translates to:
  /// **'পুনরায় জমা'**
  String get applicationHistoryResubmitted;

  /// No description provided for @applicationHistoryApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get applicationHistoryApproved;

  /// No description provided for @applicationHistoryUpcoming.
  ///
  /// In bn, this message translates to:
  /// **'এখনো বাকি'**
  String get applicationHistoryUpcoming;

  /// No description provided for @applicationHelpTitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রশ্ন আছে?'**
  String get applicationHelpTitle;

  /// No description provided for @applicationHelpBody.
  ///
  /// In bn, this message translates to:
  /// **'অফিসে ফোন করুন, আমরা সাহায্য করব।'**
  String get applicationHelpBody;

  /// No description provided for @paymentAccountsTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট'**
  String get paymentAccountsTitle;

  /// No description provided for @paymentAccountsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যরা যেসব ব্যাংক হিসাব ও মোবাইল ব্যাংকিং নম্বরে টাকা পাঠান সেগুলো পরিচালনা করুন'**
  String get paymentAccountsSubtitle;

  /// No description provided for @paymentAccountsNew.
  ///
  /// In bn, this message translates to:
  /// **'নতুন অ্যাকাউন্ট'**
  String get paymentAccountsNew;

  /// No description provided for @paymentAccountsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অ্যাকাউন্ট নেই। সদস্যরা যেন টাকা পাঠাতে পারেন সেজন্য একটি যোগ করুন।'**
  String get paymentAccountsEmpty;

  /// No description provided for @paymentAccountsTypeTabsAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get paymentAccountsTypeTabsAll;

  /// No description provided for @paymentAccountsTypeTabsBank.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক'**
  String get paymentAccountsTypeTabsBank;

  /// No description provided for @paymentAccountsTypeTabsMfs.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল ব্যাংকিং'**
  String get paymentAccountsTypeTabsMfs;

  /// No description provided for @paymentAccountsStatusFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get paymentAccountsStatusFiltersAll;

  /// No description provided for @paymentAccountsStatusFiltersActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get paymentAccountsStatusFiltersActive;

  /// No description provided for @paymentAccountsStatusFiltersInactive.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয়'**
  String get paymentAccountsStatusFiltersInactive;

  /// No description provided for @paymentAccountsStatusActive.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয়'**
  String get paymentAccountsStatusActive;

  /// No description provided for @paymentAccountsStatusInactive.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয়'**
  String get paymentAccountsStatusInactive;

  /// No description provided for @paymentAccountsActionsActivate.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয় করুন'**
  String get paymentAccountsActionsActivate;

  /// No description provided for @paymentAccountsActionsDeactivate.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয় করুন'**
  String get paymentAccountsActionsDeactivate;

  /// No description provided for @paymentAccountsProvidersBkash.
  ///
  /// In bn, this message translates to:
  /// **'বিকাশ'**
  String get paymentAccountsProvidersBkash;

  /// No description provided for @paymentAccountsProvidersNagad.
  ///
  /// In bn, this message translates to:
  /// **'নগদ'**
  String get paymentAccountsProvidersNagad;

  /// No description provided for @paymentAccountsProvidersRocket.
  ///
  /// In bn, this message translates to:
  /// **'রকেট'**
  String get paymentAccountsProvidersRocket;

  /// No description provided for @paymentAccountsProvidersUpay.
  ///
  /// In bn, this message translates to:
  /// **'উপায়'**
  String get paymentAccountsProvidersUpay;

  /// No description provided for @paymentAccountsProvidersOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get paymentAccountsProvidersOther;

  /// No description provided for @paymentAccountsKindsPersonal.
  ///
  /// In bn, this message translates to:
  /// **'পার্সোনাল'**
  String get paymentAccountsKindsPersonal;

  /// No description provided for @paymentAccountsKindsAgent.
  ///
  /// In bn, this message translates to:
  /// **'এজেন্ট'**
  String get paymentAccountsKindsAgent;

  /// No description provided for @paymentAccountsKindsMerchant.
  ///
  /// In bn, this message translates to:
  /// **'মার্চেন্ট'**
  String get paymentAccountsKindsMerchant;

  /// No description provided for @paymentAccountsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট লোড করা যায়নি।'**
  String get paymentAccountsLoadFailed;

  /// No description provided for @paymentAccountsRequired.
  ///
  /// In bn, this message translates to:
  /// **'যে সদস্য হিসাবে টাকা পাঠিয়েছেন তা নির্বাচন করুন।'**
  String get paymentAccountsRequired;

  /// No description provided for @paymentAccountsConfirmActivateTitle.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট সক্রিয় করুন'**
  String get paymentAccountsConfirmActivateTitle;

  /// No description provided for @paymentAccountsConfirmDeactivateTitle.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট নিষ্ক্রিয় করুন'**
  String get paymentAccountsConfirmDeactivateTitle;

  /// No description provided for @paymentAccountsConfirmActivateMessage.
  ///
  /// In bn, this message translates to:
  /// **'“{label}” সদস্যদের জন্য নতুন পেমেন্টে উন্মুক্ত করবেন?'**
  String paymentAccountsConfirmActivateMessage(Object label);

  /// No description provided for @paymentAccountsConfirmDeactivateMessage.
  ///
  /// In bn, this message translates to:
  /// **'সব পেমেন্ট স্ক্রিন থেকে “{label}” সরিয়ে ফেলবেন? পেমেন্টের ইতিহাস সংরক্ষিত থাকবে।'**
  String paymentAccountsConfirmDeactivateMessage(Object label);

  /// No description provided for @paymentAccountsConfirmDeactivateLastWarning.
  ///
  /// In bn, this message translates to:
  /// **'“{label}” এই ধরনের শেষ সক্রিয় অ্যাকাউন্ট। এটি নিষ্ক্রিয় করলে সবার জন্য এই পেমেন্ট মাধ্যমটি বন্ধ হয়ে যাবে। চালিয়ে যাবেন?'**
  String paymentAccountsConfirmDeactivateLastWarning(Object label);

  /// No description provided for @paymentAccountsFormCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন পেমেন্ট অ্যাকাউন্ট'**
  String get paymentAccountsFormCreateTitle;

  /// No description provided for @paymentAccountsFormEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট সম্পাদনা'**
  String get paymentAccountsFormEditTitle;

  /// No description provided for @paymentAccountsFormType.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্টের ধরন'**
  String get paymentAccountsFormType;

  /// No description provided for @paymentAccountsFormLabel.
  ///
  /// In bn, this message translates to:
  /// **'প্রদর্শনের নাম'**
  String get paymentAccountsFormLabel;

  /// No description provided for @paymentAccountsFormBankName.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংকের নাম'**
  String get paymentAccountsFormBankName;

  /// No description provided for @paymentAccountsFormBranchName.
  ///
  /// In bn, this message translates to:
  /// **'শাখা'**
  String get paymentAccountsFormBranchName;

  /// No description provided for @paymentAccountsFormAccountName.
  ///
  /// In bn, this message translates to:
  /// **'হিসাবের নাম'**
  String get paymentAccountsFormAccountName;

  /// No description provided for @paymentAccountsFormAccountNumber.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব নম্বর'**
  String get paymentAccountsFormAccountNumber;

  /// No description provided for @paymentAccountsFormRoutingNumber.
  ///
  /// In bn, this message translates to:
  /// **'রাউটিং নম্বর (৯ সংখ্যা)'**
  String get paymentAccountsFormRoutingNumber;

  /// No description provided for @paymentAccountsFormProvider.
  ///
  /// In bn, this message translates to:
  /// **'প্রোভাইডার'**
  String get paymentAccountsFormProvider;

  /// No description provided for @paymentAccountsFormMfsNumber.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল ব্যাংকিং নম্বর'**
  String get paymentAccountsFormMfsNumber;

  /// No description provided for @paymentAccountsFormMfsNumberHint.
  ///
  /// In bn, this message translates to:
  /// **'১১ সংখ্যা, যেমন ০১৭১২৩৪৫৬৭৮'**
  String get paymentAccountsFormMfsNumberHint;

  /// No description provided for @paymentAccountsFormAccountKind.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্টের ধরন (MFS)'**
  String get paymentAccountsFormAccountKind;

  /// No description provided for @paymentAccountsFormAccountHolder.
  ///
  /// In bn, this message translates to:
  /// **'হিসাবের নামে যার (ঐচ্ছিক)'**
  String get paymentAccountsFormAccountHolder;

  /// No description provided for @paymentAccountsFormInstructions.
  ///
  /// In bn, this message translates to:
  /// **'পাঠানোর নির্দেশনা (ঐচ্ছিক)'**
  String get paymentAccountsFormInstructions;

  /// No description provided for @paymentAccountsFormQrImage.
  ///
  /// In bn, this message translates to:
  /// **'QR ছবি (ঐচ্ছিক)'**
  String get paymentAccountsFormQrImage;

  /// No description provided for @paymentAccountsErrorsLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট লোড করা যায়নি।'**
  String get paymentAccountsErrorsLoadFailed;

  /// No description provided for @paymentAccountsErrorsSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট সংরক্ষণ করা যায়নি।'**
  String get paymentAccountsErrorsSaveFailed;

  /// No description provided for @paymentAccountsErrorsTypeInvalid.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্টের ধরন সঠিক নয়।'**
  String get paymentAccountsErrorsTypeInvalid;

  /// No description provided for @paymentAccountsErrorsBankNameRequired.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক হিসাবের জন্য ব্যাংকের নাম আবশ্যক।'**
  String get paymentAccountsErrorsBankNameRequired;

  /// No description provided for @paymentAccountsErrorsAccountNumberInvalid.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব নম্বরে শুধু সংখ্যা থাকতে হবে।'**
  String get paymentAccountsErrorsAccountNumberInvalid;

  /// No description provided for @paymentAccountsErrorsRoutingNumberInvalid.
  ///
  /// In bn, this message translates to:
  /// **'রাউটিং নম্বর ঠিক ৯ সংখ্যার হতে হবে।'**
  String get paymentAccountsErrorsRoutingNumberInvalid;

  /// No description provided for @paymentAccountsErrorsMfsNumberInvalid.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক বাংলাদেশি মোবাইল নম্বর দিন (যেমন ০১৭১২৩৪৫৬৭৮)।'**
  String get paymentAccountsErrorsMfsNumberInvalid;

  /// No description provided for @paymentAccountsErrorsDuplicate.
  ///
  /// In bn, this message translates to:
  /// **'এই বিবরণসহ একটি সক্রিয় অ্যাকাউন্ট ইতিমধ্যে আছে।'**
  String get paymentAccountsErrorsDuplicate;

  /// No description provided for @paymentAccountsErrorsNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই অ্যাকাউন্টটি আর নেই।'**
  String get paymentAccountsErrorsNotFound;

  /// No description provided for @paymentAccountsErrorsTypeMismatch.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচিত পেমেন্ট মাধ্যমের সাথে অ্যাকাউন্টটি মেলে না।'**
  String get paymentAccountsErrorsTypeMismatch;

  /// No description provided for @paymentAccountsErrorsInactive.
  ///
  /// In bn, this message translates to:
  /// **'এই অ্যাকাউন্টটি বর্তমানে নিষ্ক্রিয়।'**
  String get paymentAccountsErrorsInactive;

  /// No description provided for @registrationSimplifiedPaymentNoAccountsNote.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক ও মোবাইল পেমেন্টের তথ্য এখনো যোগ করা হয়নি। নগদে টাকা দিন বা অফিসে যোগাযোগ করুন।'**
  String get registrationSimplifiedPaymentNoAccountsNote;

  /// No description provided for @registrationSimplifiedPaymentMethodsMfs.
  ///
  /// In bn, this message translates to:
  /// **'এমএফএস'**
  String get registrationSimplifiedPaymentMethodsMfs;

  /// No description provided for @rbDetailNoticePublished.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশ'**
  String get rbDetailNoticePublished;

  /// No description provided for @rbDetailQuorumTitle.
  ///
  /// In bn, this message translates to:
  /// **'কোরাম'**
  String get rbDetailQuorumTitle;

  /// No description provided for @rbDetailQuorumRecorded.
  ///
  /// In bn, this message translates to:
  /// **'রেকর্ডকৃত কোরাম: উপস্থিত {present}, প্রয়োজন {required}'**
  String rbDetailQuorumRecorded(Object present, Object required);

  /// No description provided for @rbDetailQuorumCurrent.
  ///
  /// In bn, this message translates to:
  /// **'এখন উপস্থিত {present}, কোরাম প্রয়োজন {required}'**
  String rbDetailQuorumCurrent(Object present, Object required);

  /// No description provided for @rbDetailBelowQuorum.
  ///
  /// In bn, this message translates to:
  /// **'সতর্কতা: উপস্থিতি কোরামের নিচে — সভা সম্পন্ন করতে স্বীকৃতি দিতে হবে।'**
  String get rbDetailBelowQuorum;

  /// No description provided for @rbDetailAcknowledgeNoQuorum.
  ///
  /// In bn, this message translates to:
  /// **'কোরাম ছাড়া সম্পন্ন করা স্বীকার করছি'**
  String get rbDetailAcknowledgeNoQuorum;

  /// No description provided for @rbDetailCompleteMeeting.
  ///
  /// In bn, this message translates to:
  /// **'সভা সম্পন্ন করুন'**
  String get rbDetailCompleteMeeting;

  /// No description provided for @rbDetailNoticeTitle.
  ///
  /// In bn, this message translates to:
  /// **'সভার নোটিশ'**
  String get rbDetailNoticeTitle;

  /// No description provided for @rbDetailNoticeRule.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক সাধারণ সভায় কমপক্ষে ১৫ দিন, জরুরি সভায় কমপক্ষে ৩ দিনের নোটিশ দরকার।'**
  String get rbDetailNoticeRule;

  /// No description provided for @rbDetailNoticeOverride.
  ///
  /// In bn, this message translates to:
  /// **'সময়সীমা কম থাকলেও প্রকাশ করুন'**
  String get rbDetailNoticeOverride;

  /// No description provided for @rbDetailOverrideAuditWarning.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশের সময়সীমা না মানার সিদ্ধান্তটি নিরীক্ষার জন্য স্থায়ীভাবে নথিভুক্ত হবে।'**
  String get rbDetailOverrideAuditWarning;

  /// No description provided for @rbDetailPublishNotice.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশ করুন'**
  String get rbDetailPublishNotice;

  /// No description provided for @rbDetailCastingVoteRecorded.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তমূলক ভোট রেকর্ড হয়েছে'**
  String get rbDetailCastingVoteRecorded;

  /// No description provided for @rbDetailOpenChoices.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ্য ভোট: সদস্যভিত্তিক ফল'**
  String get rbDetailOpenChoices;

  /// No description provided for @rbDetailQuorumAcknowledged.
  ///
  /// In bn, this message translates to:
  /// **'কোরাম ছাড়াই সম্পন্ন'**
  String get rbDetailQuorumAcknowledged;

  /// No description provided for @rbDetailNoticeTooLate.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ দেওয়ার সময় পেরিয়ে গেছে। তবু প্রকাশ করতে চাইলে নিচে টিক দিন।'**
  String get rbDetailNoticeTooLate;

  /// No description provided for @rbDetailNoticeNeedsStart.
  ///
  /// In bn, this message translates to:
  /// **'আগে সভার নির্ধারিত সময় দিন, তারপর নোটিশ প্রকাশ করুন।'**
  String get rbDetailNoticeNeedsStart;

  /// No description provided for @rbDetailSecretWarning.
  ///
  /// In bn, this message translates to:
  /// **'গোপন ভোট করলে কে কী ভোট দিয়েছেন সেই তালিকা চিরতরে মুছে যাবে।'**
  String get rbDetailSecretWarning;

  /// No description provided for @rbFormCouncilType.
  ///
  /// In bn, this message translates to:
  /// **'পরিষদের ধরন'**
  String get rbFormCouncilType;

  /// No description provided for @rbFormScheduledStart.
  ///
  /// In bn, this message translates to:
  /// **'নির্ধারিত সময়'**
  String get rbFormScheduledStart;

  /// No description provided for @rbFormScheduledStartHint.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশ ও নোটিশের সময়সীমা হিসাবে ব্যবহৃত হয়।'**
  String get rbFormScheduledStartHint;

  /// No description provided for @rbFormNoticeAgm.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক সাধারণ সভার নোটিশ কমপক্ষে ১৫ দিন আগে প্রকাশ করতে হয়।'**
  String get rbFormNoticeAgm;

  /// No description provided for @rbFormNoticeEmergency.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি সভার নোটিশ কমপক্ষে ৩ দিন আগে প্রকাশ করতে হয়।'**
  String get rbFormNoticeEmergency;

  /// No description provided for @rbFormNoticeLocked.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশ হয়ে গেছে, তাই সভার ধরন ও নির্ধারিত সময় আর বদলানো যাবে না।'**
  String get rbFormNoticeLocked;

  /// No description provided for @rbFormPickMembersDone.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক আছে'**
  String get rbFormPickMembersDone;

  /// No description provided for @rbFormPickMembersEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সদস্য পাওয়া যায়নি।'**
  String get rbFormPickMembersEmpty;

  /// No description provided for @rbFormPickMembersSearch.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা সদস্য নম্বর লিখুন'**
  String get rbFormPickMembersSearch;

  /// No description provided for @rbFormQuorumShortfall.
  ///
  /// In bn, this message translates to:
  /// **'উপস্থিতি কোরাম পূরণ করছে না।'**
  String get rbFormQuorumShortfall;

  /// No description provided for @rbFormQuorumRejected.
  ///
  /// In bn, this message translates to:
  /// **'কোরাম পূরণ হয়নি — স্বীকার করে জমা দিতে হবে।'**
  String get rbFormQuorumRejected;

  /// No description provided for @rbFormAcknowledgeNoQuorum.
  ///
  /// In bn, this message translates to:
  /// **'কোরাম ছাড়া সভা সম্পন্ন করা স্বীকার করছি (স্থায়ী সতর্কতা থাকবে)'**
  String get rbFormAcknowledgeNoQuorum;

  /// No description provided for @rbFormVoteMode.
  ///
  /// In bn, this message translates to:
  /// **'ভোটের ধরন'**
  String get rbFormVoteMode;

  /// No description provided for @rbFormCastingVote.
  ///
  /// In bn, this message translates to:
  /// **'সভাপতির সিদ্ধান্তমূলক ভোট'**
  String get rbFormCastingVote;

  /// No description provided for @rbFormCastingVoteHint.
  ///
  /// In bn, this message translates to:
  /// **'সমান ভোটে সিদ্ধান্ত সম্পন্ন করতে স্পষ্ট সিদ্ধান্তমূলক ভোট দরকার।'**
  String get rbFormCastingVoteHint;

  /// No description provided for @rbFormCastingNote.
  ///
  /// In bn, this message translates to:
  /// **'ভোটের নোট (ঐচ্ছিক)'**
  String get rbFormCastingNote;

  /// No description provided for @rbCouncilTypeExecutive.
  ///
  /// In bn, this message translates to:
  /// **'কার্যনির্বাহী'**
  String get rbCouncilTypeExecutive;

  /// No description provided for @rbCouncilTypeStanding.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী'**
  String get rbCouncilTypeStanding;

  /// No description provided for @rbCouncilTypeAgm.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক সাধারণ সভা'**
  String get rbCouncilTypeAgm;

  /// No description provided for @rbCouncilTypeEmergency.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি'**
  String get rbCouncilTypeEmergency;

  /// No description provided for @rbVoteModePlain.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ (হাতে গোনা)'**
  String get rbVoteModePlain;

  /// No description provided for @rbVoteModeOpen.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশ্য'**
  String get rbVoteModeOpen;

  /// No description provided for @rbVoteModeSecret.
  ///
  /// In bn, this message translates to:
  /// **'গোপন'**
  String get rbVoteModeSecret;

  /// No description provided for @rbCastingVoteNone.
  ///
  /// In bn, this message translates to:
  /// **'নেই'**
  String get rbCastingVoteNone;

  /// No description provided for @rbCastingVoteFor.
  ///
  /// In bn, this message translates to:
  /// **'পক্ষে'**
  String get rbCastingVoteFor;

  /// No description provided for @rbCastingVoteAgainst.
  ///
  /// In bn, this message translates to:
  /// **'বিপক্ষে'**
  String get rbCastingVoteAgainst;

  /// No description provided for @rbCastingVoteNeutral.
  ///
  /// In bn, this message translates to:
  /// **'নিরপেক্ষ'**
  String get rbCastingVoteNeutral;

  /// No description provided for @rbChoiceFor.
  ///
  /// In bn, this message translates to:
  /// **'পক্ষে'**
  String get rbChoiceFor;

  /// No description provided for @rbChoiceAgainst.
  ///
  /// In bn, this message translates to:
  /// **'বিপক্ষে'**
  String get rbChoiceAgainst;

  /// No description provided for @rbChoiceNeutral.
  ///
  /// In bn, this message translates to:
  /// **'নিরপেক্ষ'**
  String get rbChoiceNeutral;

  /// No description provided for @navFeesManagement.
  ///
  /// In bn, this message translates to:
  /// **'ফি পরিশোধ'**
  String get navFeesManagement;

  /// No description provided for @navPaymentAccounts.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট অ্যাকাউন্ট'**
  String get navPaymentAccounts;

  /// No description provided for @navPlotBoundaries.
  ///
  /// In bn, this message translates to:
  /// **'প্লট সীমানা'**
  String get navPlotBoundaries;

  /// No description provided for @navMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ ও আবেদন'**
  String get navMembership;

  /// No description provided for @navMembershipReview.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আবেদন পর্যালোচনা'**
  String get navMembershipReview;

  /// No description provided for @navMembershipGovernance.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য শাসন (ছাড়/সাসপেনশন/আপিল)'**
  String get navMembershipGovernance;

  /// No description provided for @navComplaintsAdmin.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ ব্যবস্থাপনা'**
  String get navComplaintsAdmin;

  /// No description provided for @navCommitteeRegistry.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচিত কমিটি'**
  String get navCommitteeRegistry;

  /// No description provided for @navElectionsAdmin.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন ব্যবস্থাপনা'**
  String get navElectionsAdmin;

  /// No description provided for @navFundControls.
  ///
  /// In bn, this message translates to:
  /// **'তহবিল নিয়ন্ত্রণ'**
  String get navFundControls;

  /// No description provided for @navAmendmentsAdmin.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনী ট্র্যাকার'**
  String get navAmendmentsAdmin;

  /// No description provided for @navAssetRegister.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ রেজিস্টার'**
  String get navAssetRegister;

  /// No description provided for @navWelfareActivities.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণ কার্যক্রম'**
  String get navWelfareActivities;

  /// No description provided for @navNewPropertyRequest.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সম্পত্তির আবেদন'**
  String get navNewPropertyRequest;

  /// No description provided for @navMeetingDecisions.
  ///
  /// In bn, this message translates to:
  /// **'সভার সিদ্ধান্ত'**
  String get navMeetingDecisions;

  /// No description provided for @navAccounts.
  ///
  /// In bn, this message translates to:
  /// **'আয়-ব্যয়ের হিসাব'**
  String get navAccounts;

  /// No description provided for @navOurPlan.
  ///
  /// In bn, this message translates to:
  /// **'আমাদের পরিকল্পনা'**
  String get navOurPlan;

  /// No description provided for @navComplaintsHelp.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ / সাহায্য'**
  String get navComplaintsHelp;

  /// No description provided for @navMyMembership.
  ///
  /// In bn, this message translates to:
  /// **'আমার সদস্যপদ'**
  String get navMyMembership;

  /// No description provided for @navLanguage.
  ///
  /// In bn, this message translates to:
  /// **'ভাষা'**
  String get navLanguage;

  /// No description provided for @navLoginReadiness.
  ///
  /// In bn, this message translates to:
  /// **'লগইন প্রস্তুতি'**
  String get navLoginReadiness;

  /// No description provided for @navDescRoles.
  ///
  /// In bn, this message translates to:
  /// **'কে কী করতে পারে তা ঠিক করুন'**
  String get navDescRoles;

  /// No description provided for @navDescConfigLists.
  ///
  /// In bn, this message translates to:
  /// **'নকশা করা তালিকা — কারণের কথাসহ'**
  String get navDescConfigLists;

  /// No description provided for @navDescAuditLog.
  ///
  /// In bn, this message translates to:
  /// **'কে কী বদলেছে তার খাতা'**
  String get navDescAuditLog;

  /// No description provided for @navDescAmendments.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্রের পুরোনো সংস্করণ'**
  String get navDescAmendments;

  /// No description provided for @navDescCacheStats.
  ///
  /// In bn, this message translates to:
  /// **'ক্যাশে কী জমা আছে, শুধু দেখা যায়'**
  String get navDescCacheStats;

  /// No description provided for @navDescLoginReadiness.
  ///
  /// In bn, this message translates to:
  /// **'ফোন দিয়ে লগইন চালু করার আগে যাচাই'**
  String get navDescLoginReadiness;

  /// No description provided for @loginReadinessTitle.
  ///
  /// In bn, this message translates to:
  /// **'লগইন প্রস্তুতি'**
  String get loginReadinessTitle;

  /// No description provided for @loginReadinessSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ফোন নম্বর দিয়ে লগইন চালু করার আগে এগুলো ঠিক করুন। এখানে কিছু বদলানো যায় না।'**
  String get loginReadinessSubtitle;

  /// No description provided for @loginReadinessRefresh.
  ///
  /// In bn, this message translates to:
  /// **'আবার দেখুন'**
  String get loginReadinessRefresh;

  /// No description provided for @loginReadinessLoadError.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তুতির হিসাব আনা যায়নি। আবার চেষ্টা করুন।'**
  String get loginReadinessLoadError;

  /// No description provided for @loginReadinessOn.
  ///
  /// In bn, this message translates to:
  /// **'ফোন দিয়ে লগইন এখন চালু আছে।'**
  String get loginReadinessOn;

  /// No description provided for @loginReadinessOff.
  ///
  /// In bn, this message translates to:
  /// **'ফোন দিয়ে লগইন এখন বন্ধ আছে।'**
  String get loginReadinessOff;

  /// No description provided for @loginReadinessWithLogin.
  ///
  /// In bn, this message translates to:
  /// **'লগইন আছে এমন সদস্য'**
  String get loginReadinessWithLogin;

  /// No description provided for @loginReadinessOpenFixes.
  ///
  /// In bn, this message translates to:
  /// **'যেসব ফোন নম্বর ঠিক করা বাকি'**
  String get loginReadinessOpenFixes;

  /// No description provided for @loginReadinessClear.
  ///
  /// In bn, this message translates to:
  /// **'সব ঠিক আছে। ফোন দিয়ে লগইন চালু করা যাবে।'**
  String get loginReadinessClear;

  /// No description provided for @loginReadinessSharedMobiles.
  ///
  /// In bn, this message translates to:
  /// **'একই ফোন নম্বর একাধিক সদস্যের'**
  String get loginReadinessSharedMobiles;

  /// No description provided for @loginReadinessSharedEmails.
  ///
  /// In bn, this message translates to:
  /// **'একই ইমেইল একাধিক সদস্যের'**
  String get loginReadinessSharedEmails;

  /// No description provided for @loginReadinessUnreadable.
  ///
  /// In bn, this message translates to:
  /// **'যেসব নম্বর পড়া যাচ্ছে না'**
  String get loginReadinessUnreadable;

  /// No description provided for @loginReadinessHasLogin.
  ///
  /// In bn, this message translates to:
  /// **'লগইন আছে'**
  String get loginReadinessHasLogin;

  /// No description provided for @loginReadinessBlocking.
  ///
  /// In bn, this message translates to:
  /// **'লগইনে বাধা দেবে'**
  String get loginReadinessBlocking;

  /// No description provided for @adminSubmissionDetailFieldsPaymentAccount.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব'**
  String get adminSubmissionDetailFieldsPaymentAccount;

  /// No description provided for @adminSubmissionDetailReturnButton.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের জন্য ফেরত'**
  String get adminSubmissionDetailReturnButton;

  /// No description provided for @adminSubmissionDetailFeeTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট'**
  String get adminSubmissionDetailFeeTotal;

  /// No description provided for @adminSubmissionDetailApproveSummaryOutcome.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন করলে একটি নতুন সদস্য আইডি ও লগইন তথ্য তৈরি হবে।'**
  String get adminSubmissionDetailApproveSummaryOutcome;

  /// No description provided for @adminSubmissionDetailApproveSummaryConfirm.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করুন'**
  String get adminSubmissionDetailApproveSummaryConfirm;

  /// No description provided for @adminSubmissionDetailReturnModalTitle.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের জন্য ফেরত'**
  String get adminSubmissionDetailReturnModalTitle;

  /// No description provided for @adminSubmissionDetailReturnModalMessage.
  ///
  /// In bn, this message translates to:
  /// **'{name}-এর আবেদন সংশোধনের জন্য ফেরত যাবে। কারণটি আবেদনকারীকে জানানো হবে এবং অডিট লগে থাকবে।'**
  String adminSubmissionDetailReturnModalMessage(Object name);

  /// No description provided for @adminSubmissionDetailReturnModalConfirm.
  ///
  /// In bn, this message translates to:
  /// **'ফেরত পাঠান'**
  String get adminSubmissionDetailReturnModalConfirm;

  /// No description provided for @adminSubmissionDetailReturnModalReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'কারণ না লিখলে ফেরত পাঠানো যাবে না।'**
  String get adminSubmissionDetailReturnModalReasonRequired;

  /// No description provided for @adminRoleManagementRolesSuperAdmin.
  ///
  /// In bn, this message translates to:
  /// **'সুপার অ্যাডমিন'**
  String get adminRoleManagementRolesSuperAdmin;

  /// No description provided for @adminRoleManagementRolesAdministrator.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাডমিনিস্ট্রেটর'**
  String get adminRoleManagementRolesAdministrator;

  /// No description provided for @adminRoleManagementRolesExecutiveCommittee.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাহী কমিটি'**
  String get adminRoleManagementRolesExecutiveCommittee;

  /// No description provided for @adminRoleManagementRolesMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get adminRoleManagementRolesMember;

  /// No description provided for @adminRoleManagementCategoriesAccess.
  ///
  /// In bn, this message translates to:
  /// **'ব্যবহারকারী ও অ্যাক্সেস'**
  String get adminRoleManagementCategoriesAccess;

  /// No description provided for @adminRoleManagementCategoriesMembers.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য ও সদস্যপদ'**
  String get adminRoleManagementCategoriesMembers;

  /// No description provided for @adminRoleManagementCategoriesProperties.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি ও জমি'**
  String get adminRoleManagementCategoriesProperties;

  /// No description provided for @adminRoleManagementCategoriesFeesFinance.
  ///
  /// In bn, this message translates to:
  /// **'ফি ও অর্থনীতি'**
  String get adminRoleManagementCategoriesFeesFinance;

  /// No description provided for @adminRoleManagementCategoriesComplaints.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ ও আবেদন'**
  String get adminRoleManagementCategoriesComplaints;

  /// No description provided for @adminRoleManagementCategoriesContent.
  ///
  /// In bn, this message translates to:
  /// **'কনটেন্ট ও যোগাযোগ'**
  String get adminRoleManagementCategoriesContent;

  /// No description provided for @adminRoleManagementCategoriesReports.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্ট'**
  String get adminRoleManagementCategoriesReports;

  /// No description provided for @adminRoleManagementCategoriesSelfService.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য সেলফ-সার্ভিস'**
  String get adminRoleManagementCategoriesSelfService;

  /// No description provided for @adminRoleManagementCategoriesOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get adminRoleManagementCategoriesOther;

  /// No description provided for @adminRoleManagementSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'অনুমতি খুঁজুন…'**
  String get adminRoleManagementSearchPlaceholder;

  /// No description provided for @adminRoleManagementEnabledCount.
  ///
  /// In bn, this message translates to:
  /// **'{total}টির মধ্যে {enabled}টি অনুমতি সক্রিয়'**
  String adminRoleManagementEnabledCount(Object total, Object enabled);

  /// No description provided for @adminRoleManagementNoSearchResults.
  ///
  /// In bn, this message translates to:
  /// **'আপনার অনুসন্ধানের সাথে কোনো অনুমতি মেলেনি।'**
  String get adminRoleManagementNoSearchResults;

  /// No description provided for @adminRoleManagementSuperAdminNote.
  ///
  /// In bn, this message translates to:
  /// **'সুপার অ্যাডমিন সবসময় সব অনুমতি পান — এই ভূমিকাটি সম্পাদনা করা যায় না।'**
  String get adminRoleManagementSuperAdminNote;

  /// No description provided for @adminRoleManagementPageSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'কে কী করতে পারে তা ঠিক করুন'**
  String get adminRoleManagementPageSubtitle;

  /// No description provided for @adminRoleManagementRoleListLabel.
  ///
  /// In bn, this message translates to:
  /// **'ভূমিকা'**
  String get adminRoleManagementRoleListLabel;

  /// No description provided for @adminRoleManagementRoleListMemberCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} জন'**
  String adminRoleManagementRoleListMemberCount(Object count);

  /// No description provided for @adminRoleManagementRoleListLocked.
  ///
  /// In bn, this message translates to:
  /// **'লক করা'**
  String get adminRoleManagementRoleListLocked;

  /// No description provided for @adminRoleManagementGroupAllOn.
  ///
  /// In bn, this message translates to:
  /// **'সব চালু'**
  String get adminRoleManagementGroupAllOn;

  /// No description provided for @adminRoleManagementOverrideRoleNow.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান ভূমিকা: {role}'**
  String adminRoleManagementOverrideRoleNow(Object role);

  /// No description provided for @adminRoleManagementUnsavedCount.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি পরিবর্তন সংরক্ষণ হয়নি'**
  String adminRoleManagementUnsavedCount(Object count);

  /// No description provided for @adminRoleManagementUnsavedSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get adminRoleManagementUnsavedSave;

  /// No description provided for @adminRoleManagementUnsavedCancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get adminRoleManagementUnsavedCancel;

  /// No description provided for @adminRoleManagementConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তনগুলো সংরক্ষণ করবেন?'**
  String get adminRoleManagementConfirmTitle;

  /// No description provided for @adminRoleManagementConfirmMessage.
  ///
  /// In bn, this message translates to:
  /// **'নিচের পরিবর্তনগুলো সাথে সাথে কার্যকর হবে।'**
  String get adminRoleManagementConfirmMessage;

  /// No description provided for @adminRoleManagementConfirmEnabled.
  ///
  /// In bn, this message translates to:
  /// **'চালু'**
  String get adminRoleManagementConfirmEnabled;

  /// No description provided for @adminRoleManagementConfirmDisabled.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ'**
  String get adminRoleManagementConfirmDisabled;

  /// No description provided for @adminRoleManagementSaved.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ হয়েছে।'**
  String get adminRoleManagementSaved;

  /// No description provided for @adminMembersListTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count} জন'**
  String adminMembersListTotal(Object count);

  /// No description provided for @adminMembersListDueMonths.
  ///
  /// In bn, this message translates to:
  /// **'{count} মাস বকেয়া'**
  String adminMembersListDueMonths(Object count);

  /// No description provided for @adminMembersListFiltersLabel.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য ছাঁকুন'**
  String get adminMembersListFiltersLabel;

  /// No description provided for @adminMembersListFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get adminMembersListFiltersAll;

  /// No description provided for @adminMembersListFiltersHasDues.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া আছে'**
  String get adminMembersListFiltersHasDues;

  /// No description provided for @adminMembersListPaginationRange.
  ///
  /// In bn, this message translates to:
  /// **'{start}–{end} / {total}'**
  String adminMembersListPaginationRange(
      Object start, Object end, Object total);

  /// No description provided for @adminFeeSettingsKeysPicnicFee.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক ফি'**
  String get adminFeeSettingsKeysPicnicFee;

  /// No description provided for @adminFeeSettingsFormHeadFee.
  ///
  /// In bn, this message translates to:
  /// **'প্রধান ফি'**
  String get adminFeeSettingsFormHeadFee;

  /// No description provided for @adminFeeSettingsFormAdditionalHeadFee.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত প্রধান ফি'**
  String get adminFeeSettingsFormAdditionalHeadFee;

  /// No description provided for @adminFeeSettingsFormAdditionalHeadFeeHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি অতিরিক্ত প্রধানের (স্বামী/স্ত্রী, সন্তান, অতিথি) জন্য চার্জ করা হয়।'**
  String get adminFeeSettingsFormAdditionalHeadFeeHint;

  /// No description provided for @adminFeeSettingsFormBoundsHint.
  ///
  /// In bn, this message translates to:
  /// **'সর্বনিম্ন সীমা না থাকলে খালি রাখুন।'**
  String get adminFeeSettingsFormBoundsHint;

  /// No description provided for @adminFeeSettingsTableTitle.
  ///
  /// In bn, this message translates to:
  /// **'কনফিগার করা ফিসমূহ'**
  String get adminFeeSettingsTableTitle;

  /// No description provided for @adminFeeSettingsTableEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা'**
  String get adminFeeSettingsTableEdit;

  /// No description provided for @adminFeeSettingsTableSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা কী দিয়ে খুঁজুন…'**
  String get adminFeeSettingsTableSearchPlaceholder;

  /// No description provided for @adminFeeSettingsCalculatorAdditionalHeads.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত প্রধান'**
  String get adminFeeSettingsCalculatorAdditionalHeads;

  /// No description provided for @adminFeeSettingsCalculatorAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ'**
  String get adminFeeSettingsCalculatorAmount;

  /// No description provided for @adminFeeSettingsNewFeeButton.
  ///
  /// In bn, this message translates to:
  /// **'+ নতুন ফি যোগ করুন'**
  String get adminFeeSettingsNewFeeButton;

  /// No description provided for @adminFeeSettingsNewFeeTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ফি যোগ করুন'**
  String get adminFeeSettingsNewFeeTitle;

  /// No description provided for @adminFeeSettingsNewFeeSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি-টি কীভাবে গণনা ও গোষ্ঠীভুক্ত হবে তা নির্ধারণ করুন।'**
  String get adminFeeSettingsNewFeeSubtitle;

  /// No description provided for @adminFeeSettingsNewFeeLabelBn.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম (বাংলা)'**
  String get adminFeeSettingsNewFeeLabelBn;

  /// No description provided for @adminFeeSettingsNewFeeLabelEn.
  ///
  /// In bn, this message translates to:
  /// **'শিরোনাম (ইংরেজি)'**
  String get adminFeeSettingsNewFeeLabelEn;

  /// No description provided for @adminFeeSettingsNewFeeKey.
  ///
  /// In bn, this message translates to:
  /// **'কী'**
  String get adminFeeSettingsNewFeeKey;

  /// No description provided for @adminFeeSettingsNewFeeKeyHint.
  ///
  /// In bn, this message translates to:
  /// **'অনন্য শনাক্তকারী, ইংরেজি শিরোনাম থেকে স্বয়ংক্রিয়ভাবে পূরণ হয়। শুধু ছোট হাতের অক্ষর, সংখ্যা ও আন্ডারস্কোর।'**
  String get adminFeeSettingsNewFeeKeyHint;

  /// No description provided for @adminFeeSettingsNewFeeKeyTaken.
  ///
  /// In bn, this message translates to:
  /// **'এই কী দিয়ে ইতিমধ্যে একটি ফি যোগ করা আছে।'**
  String get adminFeeSettingsNewFeeKeyTaken;

  /// No description provided for @adminFeeSettingsNewFeeKeyInvalid.
  ///
  /// In bn, this message translates to:
  /// **'কী অবশ্যই অক্ষর দিয়ে শুরু হবে এবং শুধু ছোট হাতের অক্ষর, সংখ্যা ও আন্ডারস্কোর থাকবে।'**
  String get adminFeeSettingsNewFeeKeyInvalid;

  /// No description provided for @adminFeeSettingsNewFeeCalcType.
  ///
  /// In bn, this message translates to:
  /// **'হিসাবের ধরন'**
  String get adminFeeSettingsNewFeeCalcType;

  /// No description provided for @adminFeeSettingsNewFeeGroup.
  ///
  /// In bn, this message translates to:
  /// **'ফি গ্রুপ'**
  String get adminFeeSettingsNewFeeGroup;

  /// No description provided for @adminFeeSettingsNewFeeRecurring.
  ///
  /// In bn, this message translates to:
  /// **'পুনরাবৃত্ত'**
  String get adminFeeSettingsNewFeeRecurring;

  /// No description provided for @adminFeeSettingsNewFeePayOnce.
  ///
  /// In bn, this message translates to:
  /// **'একবার প্রদেয়'**
  String get adminFeeSettingsNewFeePayOnce;

  /// No description provided for @adminFeeSettingsNewFeeSubmit.
  ///
  /// In bn, this message translates to:
  /// **'ফি তৈরি করুন'**
  String get adminFeeSettingsNewFeeSubmit;

  /// No description provided for @adminFeeSettingsEditFeeTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি সম্পাদনা করুন'**
  String get adminFeeSettingsEditFeeTitle;

  /// No description provided for @adminFeeSettingsEditFeeSubmit.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তন সংরক্ষণ করুন'**
  String get adminFeeSettingsEditFeeSubmit;

  /// No description provided for @adminFeeSettingsCalcTypesFixed.
  ///
  /// In bn, this message translates to:
  /// **'নির্দিষ্ট পরিমাণ'**
  String get adminFeeSettingsCalcTypesFixed;

  /// No description provided for @adminFeeSettingsCalcTypesTiered.
  ///
  /// In bn, this message translates to:
  /// **'জমির আয়তন অনুযায়ী স্তরভিত্তিক'**
  String get adminFeeSettingsCalcTypesTiered;

  /// No description provided for @adminFeeSettingsCalcTypesHeadAdditional.
  ///
  /// In bn, this message translates to:
  /// **'প্রধান + অতিরিক্ত প্রধান'**
  String get adminFeeSettingsCalcTypesHeadAdditional;

  /// No description provided for @adminFeeSettingsCalcTypesVariable.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তনশীল পরিমাণ'**
  String get adminFeeSettingsCalcTypesVariable;

  /// No description provided for @adminFeeSettingsCalcTypesFixedHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি সদস্যের জন্য একক পরিমাণ।'**
  String get adminFeeSettingsCalcTypesFixedHint;

  /// No description provided for @adminFeeSettingsCalcTypesTieredHint.
  ///
  /// In bn, this message translates to:
  /// **'একটি থ্রেশহোল্ড পর্যন্ত বেস পরিমাণ, এরপর প্রতি অতিরিক্ত ডেসিমেলে হার - মাসিক চাঁদার মতো।'**
  String get adminFeeSettingsCalcTypesTieredHint;

  /// No description provided for @adminFeeSettingsCalcTypesHeadAdditionalHint.
  ///
  /// In bn, this message translates to:
  /// **'প্রতি প্রধান ফি এবং অতিরিক্ত প্রধানের জন্য আলাদা হার - পিকনিক ফির মতো।'**
  String get adminFeeSettingsCalcTypesHeadAdditionalHint;

  /// No description provided for @adminFeeSettingsCalcTypesVariableHint.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যরা নিজেরাই পরিমাণ লিখবেন (যেমন দান); ঐচ্ছিক সর্বনিম্ন/সর্বোচ্চ সীমা দেওয়া যায়।'**
  String get adminFeeSettingsCalcTypesVariableHint;

  /// No description provided for @adminFeeSettingsGroupsInstallment.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তির ফি'**
  String get adminFeeSettingsGroupsInstallment;

  /// No description provided for @adminFeeSettingsGroupsOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য ফি'**
  String get adminFeeSettingsGroupsOther;

  /// No description provided for @adminFeeSettingsFixedSummary.
  ///
  /// In bn, this message translates to:
  /// **'নির্দিষ্ট: ৳{value}'**
  String adminFeeSettingsFixedSummary(Object value);

  /// No description provided for @adminFeeSettingsHeadSummary.
  ///
  /// In bn, this message translates to:
  /// **'প্রধান: {head}, অতিরিক্ত: {additional}'**
  String adminFeeSettingsHeadSummary(Object head, Object additional);

  /// No description provided for @adminFeeSettingsVariableRange.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তনশীল পরিমাণ (৳{min} – ৳{max})'**
  String adminFeeSettingsVariableRange(Object min, Object max);

  /// No description provided for @adminFeeSettingsVariableMin.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তনশীল পরিমাণ (সর্বনিম্ন ৳{min})'**
  String adminFeeSettingsVariableMin(Object min);

  /// No description provided for @adminFeeSettingsVariableMax.
  ///
  /// In bn, this message translates to:
  /// **'পরিবর্তনশীল পরিমাণ (সর্বোচ্চ ৳{max})'**
  String adminFeeSettingsVariableMax(Object max);

  /// No description provided for @adminFeeSettingsNoVersion.
  ///
  /// In bn, this message translates to:
  /// **'ভার্সন নেই'**
  String get adminFeeSettingsNoVersion;

  /// No description provided for @adminFeeSettingsVersionSaved.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ফি ভার্সন সংরক্ষিত হয়েছে।'**
  String get adminFeeSettingsVersionSaved;

  /// No description provided for @adminFeeSettingsFeeTypeCreated.
  ///
  /// In bn, this message translates to:
  /// **'নতুন ফি তৈরি হয়েছে - নিচে এর প্রথম ভার্সন দিন।'**
  String get adminFeeSettingsFeeTypeCreated;

  /// No description provided for @adminFeeSettingsFeeTypeUpdated.
  ///
  /// In bn, this message translates to:
  /// **'ফি হালনাগাদ হয়েছে।'**
  String get adminFeeSettingsFeeTypeUpdated;

  /// No description provided for @adminFeeSettingsFeeActivated.
  ///
  /// In bn, this message translates to:
  /// **'ফি সক্রিয় করা হয়েছে।'**
  String get adminFeeSettingsFeeActivated;

  /// No description provided for @adminFeeSettingsFeeDeactivated.
  ///
  /// In bn, this message translates to:
  /// **'ফি নিষ্ক্রিয় করা হয়েছে।'**
  String get adminFeeSettingsFeeDeactivated;

  /// No description provided for @adminFeeSettingsDeactivateConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি নিষ্ক্রিয় করুন'**
  String get adminFeeSettingsDeactivateConfirmTitle;

  /// No description provided for @adminFeeSettingsDeactivateConfirmMessage.
  ///
  /// In bn, this message translates to:
  /// **'এই ফির জন্য {count}টি পেমেন্ট রেকর্ড আছে। নিষ্ক্রিয় করলে এটি সদস্য পেমেন্ট পৃষ্ঠা থেকে সরে যাবে, তবে ইতিহাস সংরক্ষিত থাকবে। চালিয়ে যাবেন?'**
  String adminFeeSettingsDeactivateConfirmMessage(Object count);

  /// No description provided for @adminFeeSettingsDeactivateConfirmButton.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয় করুন'**
  String get adminFeeSettingsDeactivateConfirmButton;

  /// No description provided for @adminFeeSettingsCalcMin.
  ///
  /// In bn, this message translates to:
  /// **'সর্বনিম্ন (ঐচ্ছিক)'**
  String get adminFeeSettingsCalcMin;

  /// No description provided for @adminFeeSettingsCalcMax.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ (ঐচ্ছিক)'**
  String get adminFeeSettingsCalcMax;

  /// No description provided for @adminFeeSettingsCalcButton.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব করুন'**
  String get adminFeeSettingsCalcButton;

  /// No description provided for @adminFeeSettingsCalcUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'এই ফির এখনও কোনো সক্রিয় ভার্সন নেই, তাই হিসাব করা যাচ্ছে না।'**
  String get adminFeeSettingsCalcUnavailable;

  /// No description provided for @adminFeeSettingsWizardStep.
  ///
  /// In bn, this message translates to:
  /// **'ধাপ {current} / {total}'**
  String adminFeeSettingsWizardStep(Object current, Object total);

  /// No description provided for @adminFeeSettingsWizardNoFees.
  ///
  /// In bn, this message translates to:
  /// **'রেট বদলানোর মতো কোনো সক্রিয় ফি নেই।'**
  String get adminFeeSettingsWizardNoFees;

  /// No description provided for @adminFeeSettingsWizardOtherHint.
  ///
  /// In bn, this message translates to:
  /// **'ধাপে ধাপে, মাথাপিছু বা পরিবর্তনশীল ফির রেট বদলাতে নিচের ‘আরও অপশন’ ব্যবহার করুন।'**
  String get adminFeeSettingsWizardOtherHint;

  /// No description provided for @adminFeeSettingsWizardCurrent.
  ///
  /// In bn, this message translates to:
  /// **'বর্তমান রেট: {amount} ({date} থেকে)'**
  String adminFeeSettingsWizardCurrent(Object amount, Object date);

  /// No description provided for @adminFeeSettingsWizardNoCurrent.
  ///
  /// In bn, this message translates to:
  /// **'এই ফির কোনো রেট এখনো নির্ধারিত নেই।'**
  String get adminFeeSettingsWizardNoCurrent;

  /// No description provided for @adminFeeSettingsWizardScheduled.
  ///
  /// In bn, this message translates to:
  /// **'একটি নতুন রেট আগেই নির্ধারিত আছে: {amount}, {date} থেকে কার্যকর। সেটি চালু হওয়ার পর আবার বদলাতে পারবেন।'**
  String adminFeeSettingsWizardScheduled(Object amount, Object date);

  /// No description provided for @adminFeeSettingsWizardSame.
  ///
  /// In bn, this message translates to:
  /// **'নতুন রেট বর্তমান রেটের সমান। অন্য একটি অঙ্ক লিখুন।'**
  String get adminFeeSettingsWizardSame;

  /// No description provided for @adminFeeSettingsWizardDateLabel.
  ///
  /// In bn, this message translates to:
  /// **'কার্যকর হওয়ার তারিখ'**
  String get adminFeeSettingsWizardDateLabel;

  /// No description provided for @adminFeeSettingsWizardSummaryNoOld.
  ///
  /// In bn, this message translates to:
  /// **'নতুন {newValue}, কার্যকর {date}'**
  String adminFeeSettingsWizardSummaryNoOld(Object newValue, Object date);

  /// No description provided for @adminFeeSettingsWizardDone.
  ///
  /// In bn, this message translates to:
  /// **'নতুন রেট সংরক্ষিত হয়েছে। {date} থেকে কার্যকর হবে।'**
  String adminFeeSettingsWizardDone(Object date);

  /// No description provided for @adminFeeSettingsWizardAgain.
  ///
  /// In bn, this message translates to:
  /// **'আরেকটি রেট বদলান'**
  String get adminFeeSettingsWizardAgain;

  /// No description provided for @adminFeeSettingsWizardHistoryError.
  ///
  /// In bn, this message translates to:
  /// **'রেটের তথ্য আনা যায়নি।'**
  String get adminFeeSettingsWizardHistoryError;

  /// No description provided for @adminFeeSettingsWizardRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get adminFeeSettingsWizardRetry;

  /// No description provided for @adminFeeSettingsWizardAdvancedHint.
  ///
  /// In bn, this message translates to:
  /// **'ধাপে ধাপে বা মাথাপিছু ফি এবং পুরোনো সব টুল এখানে আছে।'**
  String get adminFeeSettingsWizardAdvancedHint;

  /// No description provided for @adminFeeSettingsStatsActiveFees.
  ///
  /// In bn, this message translates to:
  /// **'সক্রিয় ফি খাত'**
  String get adminFeeSettingsStatsActiveFees;

  /// No description provided for @adminFinanceManagementFormSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদনের পর লেনদেনটি খতিয়ানে যুক্ত হবে।'**
  String get adminFinanceManagementFormSubtitle;

  /// No description provided for @adminFinanceManagementOverviewTitle.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসের আর্থিক চিত্র'**
  String get adminFinanceManagementOverviewTitle;

  /// No description provided for @adminFinanceManagementOverviewMonthIncome.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসে আয়'**
  String get adminFinanceManagementOverviewMonthIncome;

  /// No description provided for @adminFinanceManagementOverviewMonthExpense.
  ///
  /// In bn, this message translates to:
  /// **'এই মাসে ব্যয়'**
  String get adminFinanceManagementOverviewMonthExpense;

  /// No description provided for @adminFinanceManagementOverviewDeficit.
  ///
  /// In bn, this message translates to:
  /// **'ঘাটতি'**
  String get adminFinanceManagementOverviewDeficit;

  /// No description provided for @adminFinanceManagementOverviewViewPending.
  ///
  /// In bn, this message translates to:
  /// **'দেখুন'**
  String get adminFinanceManagementOverviewViewPending;

  /// No description provided for @adminFinanceManagementOverviewLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'আর্থিক সারাংশ আনা যায়নি। আবার চেষ্টা করুন।'**
  String get adminFinanceManagementOverviewLoadFailed;

  /// No description provided for @adminFinanceManagementLedgerSecondApprover.
  ///
  /// In bn, this message translates to:
  /// **'দ্বিতীয় অনুমোদনকারী'**
  String get adminFinanceManagementLedgerSecondApprover;

  /// No description provided for @adminFinanceManagementLedgerIncomeSource.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের উৎস'**
  String get adminFinanceManagementLedgerIncomeSource;

  /// No description provided for @adminFinanceManagementLedgerForeignFunding.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি অর্থায়ন'**
  String get adminFinanceManagementLedgerForeignFunding;

  /// No description provided for @adminFinanceManagementFormSectionDocs.
  ///
  /// In bn, this message translates to:
  /// **'রেফারেন্স ও সংযুক্তি'**
  String get adminFinanceManagementFormSectionDocs;

  /// No description provided for @adminFinanceManagementFormSectionIncome.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের শ্রেণিবিন্যাস'**
  String get adminFinanceManagementFormSectionIncome;

  /// No description provided for @adminFinanceManagementActionsAwaitingSecondary.
  ///
  /// In bn, this message translates to:
  /// **'দ্বিতীয় অনুমোদন অপেক্ষমাণ'**
  String get adminFinanceManagementActionsAwaitingSecondary;

  /// No description provided for @adminFinanceManagementActionsSecondaryApprove.
  ///
  /// In bn, this message translates to:
  /// **'দ্বিতীয় অনুমোদন'**
  String get adminFinanceManagementActionsSecondaryApprove;

  /// No description provided for @adminFinanceManagementModalsApproveReceiptRequired.
  ///
  /// In bn, this message translates to:
  /// **'এই ব্যয়ে রসিদ/ভাউচার সংযুক্ত নেই — অনুমোদনের আগে রসিদ আপলোড করুন।'**
  String get adminFinanceManagementModalsApproveReceiptRequired;

  /// No description provided for @adminFinanceManagementErrorsJustificationRequired.
  ///
  /// In bn, this message translates to:
  /// **'\'অন্যান্য\' আয়ের উৎসের জন্য যুক্তি লেখা আবশ্যক।'**
  String get adminFinanceManagementErrorsJustificationRequired;

  /// No description provided for @adminFinanceManagementErrorsGovRefRequired.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি অর্থায়নের জন্য সরকার অনুমোদনের রেফারেন্স আবশ্যক।'**
  String get adminFinanceManagementErrorsGovRefRequired;

  /// No description provided for @adminFinanceManagementIncomeSourceLabel.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের উৎস'**
  String get adminFinanceManagementIncomeSourceLabel;

  /// No description provided for @adminFinanceManagementIncomeSourceUnspecified.
  ///
  /// In bn, this message translates to:
  /// **'উল্লেখ নেই'**
  String get adminFinanceManagementIncomeSourceUnspecified;

  /// No description provided for @adminFinanceManagementIncomeSourceJustification.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের উৎসের যুক্তি (আবশ্যক)'**
  String get adminFinanceManagementIncomeSourceJustification;

  /// No description provided for @adminFinanceManagementIncomeSourceForeign.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি অর্থায়ন'**
  String get adminFinanceManagementIncomeSourceForeign;

  /// No description provided for @adminFinanceManagementIncomeSourceGovRef.
  ///
  /// In bn, this message translates to:
  /// **'সরকার অনুমোদনের রেফারেন্স'**
  String get adminFinanceManagementIncomeSourceGovRef;

  /// No description provided for @adminFinanceManagementTopDuesTitle.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ বকেয়া'**
  String get adminFinanceManagementTopDuesTitle;

  /// No description provided for @adminFinanceManagementTopDuesNone.
  ///
  /// In bn, this message translates to:
  /// **'কারও বকেয়া নেই।'**
  String get adminFinanceManagementTopDuesNone;

  /// No description provided for @adminPaymentVerificationsAccount.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব'**
  String get adminPaymentVerificationsAccount;

  /// No description provided for @adminPaymentVerificationsKindInstallment.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি'**
  String get adminPaymentVerificationsKindInstallment;

  /// No description provided for @adminPaymentVerificationsKindCostShare.
  ///
  /// In bn, this message translates to:
  /// **'খরচের ভাগ'**
  String get adminPaymentVerificationsKindCostShare;

  /// No description provided for @adminPaymentVerificationsKindOtherFee.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য ফি'**
  String get adminPaymentVerificationsKindOtherFee;

  /// No description provided for @adminPaymentVerificationsCostTitle.
  ///
  /// In bn, this message translates to:
  /// **'খরচ'**
  String get adminPaymentVerificationsCostTitle;

  /// No description provided for @adminPaymentVerificationsRemaining.
  ///
  /// In bn, this message translates to:
  /// **'বাকি আছে'**
  String get adminPaymentVerificationsRemaining;

  /// No description provided for @adminPaymentVerificationsSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নাম / সদস্য আইডি / TrxID'**
  String get adminPaymentVerificationsSearchPlaceholder;

  /// No description provided for @adminPaymentVerificationsStatusLabel.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get adminPaymentVerificationsStatusLabel;

  /// No description provided for @adminPaymentVerificationsMethodAll.
  ///
  /// In bn, this message translates to:
  /// **'সব মাধ্যম'**
  String get adminPaymentVerificationsMethodAll;

  /// No description provided for @adminPaymentVerificationsMethodsBkash.
  ///
  /// In bn, this message translates to:
  /// **'বিকাশ'**
  String get adminPaymentVerificationsMethodsBkash;

  /// No description provided for @adminPaymentVerificationsMethodsNagad.
  ///
  /// In bn, this message translates to:
  /// **'নগদ'**
  String get adminPaymentVerificationsMethodsNagad;

  /// No description provided for @adminPaymentVerificationsMethodsRocket.
  ///
  /// In bn, this message translates to:
  /// **'রকেট'**
  String get adminPaymentVerificationsMethodsRocket;

  /// No description provided for @adminPaymentVerificationsMethodsBank.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক'**
  String get adminPaymentVerificationsMethodsBank;

  /// No description provided for @adminPaymentVerificationsMethodsCash.
  ///
  /// In bn, this message translates to:
  /// **'নগদ টাকা'**
  String get adminPaymentVerificationsMethodsCash;

  /// No description provided for @adminPaymentVerificationsMethodsOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get adminPaymentVerificationsMethodsOther;

  /// No description provided for @adminPaymentVerificationsTrxId.
  ///
  /// In bn, this message translates to:
  /// **'TrxID'**
  String get adminPaymentVerificationsTrxId;

  /// No description provided for @adminPaymentVerificationsSubmittedOn.
  ///
  /// In bn, this message translates to:
  /// **'জমার তারিখ'**
  String get adminPaymentVerificationsSubmittedOn;

  /// No description provided for @adminPaymentVerificationsProof.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণ'**
  String get adminPaymentVerificationsProof;

  /// No description provided for @adminPaymentVerificationsNoProof.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণ নেই'**
  String get adminPaymentVerificationsNoProof;

  /// No description provided for @adminPaymentVerificationsCopyTrx.
  ///
  /// In bn, this message translates to:
  /// **'TrxID কপি করুন'**
  String get adminPaymentVerificationsCopyTrx;

  /// No description provided for @adminPaymentVerificationsCopied.
  ///
  /// In bn, this message translates to:
  /// **'TrxID কপি হয়েছে'**
  String get adminPaymentVerificationsCopied;

  /// No description provided for @adminPaymentVerificationsCopyFailed.
  ///
  /// In bn, this message translates to:
  /// **'কপি করা যায়নি — নিজে বেছে নিয়ে কপি করুন'**
  String get adminPaymentVerificationsCopyFailed;

  /// No description provided for @adminPaymentVerificationsEmptyQueue.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই করার মতো কোনো পেমেন্ট নেই'**
  String get adminPaymentVerificationsEmptyQueue;

  /// No description provided for @adminPaymentVerificationsEmptyStatus.
  ///
  /// In bn, this message translates to:
  /// **'এই অবস্থায় কোনো পেমেন্ট নেই'**
  String get adminPaymentVerificationsEmptyStatus;

  /// No description provided for @adminPaymentVerificationsNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'খোঁজ বা ফিল্টারের সাথে কোনো পেমেন্ট মেলেনি।'**
  String get adminPaymentVerificationsNoMatch;

  /// No description provided for @adminPaymentVerificationsClearFilters.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার মুছুন'**
  String get adminPaymentVerificationsClearFilters;

  /// No description provided for @adminPaymentVerificationsReview.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই করুন'**
  String get adminPaymentVerificationsReview;

  /// No description provided for @adminPaymentVerificationsDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get adminPaymentVerificationsDetails;

  /// No description provided for @adminPaymentVerificationsClearSelection.
  ///
  /// In bn, this message translates to:
  /// **'বাছাই মুছুন'**
  String get adminPaymentVerificationsClearSelection;

  /// No description provided for @adminPaymentVerificationsAcceptAction.
  ///
  /// In bn, this message translates to:
  /// **'গ্রহণ করুন'**
  String get adminPaymentVerificationsAcceptAction;

  /// No description provided for @adminPaymentVerificationsRejectAction.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get adminPaymentVerificationsRejectAction;

  /// No description provided for @adminPaymentVerificationsRejectConfirm.
  ///
  /// In bn, this message translates to:
  /// **'কারণসহ বাতিল করুন'**
  String get adminPaymentVerificationsRejectConfirm;

  /// No description provided for @adminPaymentVerificationsDrawerTitle.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট যাচাই'**
  String get adminPaymentVerificationsDrawerTitle;

  /// No description provided for @adminPaymentVerificationsDrawerProof.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্টের প্রমাণ'**
  String get adminPaymentVerificationsDrawerProof;

  /// No description provided for @adminPaymentVerificationsDrawerProofAlt.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের জমা দেওয়া পেমেন্টের স্ক্রিনশট'**
  String get adminPaymentVerificationsDrawerProofAlt;

  /// No description provided for @adminPaymentVerificationsDrawerNoProof.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য কোনো প্রমাণ জমা দেননি'**
  String get adminPaymentVerificationsDrawerNoProof;

  /// No description provided for @adminPaymentVerificationsDrawerZoomIn.
  ///
  /// In bn, this message translates to:
  /// **'বড় করুন'**
  String get adminPaymentVerificationsDrawerZoomIn;

  /// No description provided for @adminPaymentVerificationsDrawerZoomOut.
  ///
  /// In bn, this message translates to:
  /// **'ছোট করুন'**
  String get adminPaymentVerificationsDrawerZoomOut;

  /// No description provided for @adminPaymentVerificationsDrawerRotate.
  ///
  /// In bn, this message translates to:
  /// **'ঘোরান'**
  String get adminPaymentVerificationsDrawerRotate;

  /// No description provided for @adminPaymentVerificationsDrawerItems.
  ///
  /// In bn, this message translates to:
  /// **'যার জন্য পরিশোধ'**
  String get adminPaymentVerificationsDrawerItems;

  /// No description provided for @adminPaymentVerificationsDrawerMemberNote.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের নোট'**
  String get adminPaymentVerificationsDrawerMemberNote;

  /// No description provided for @adminPaymentVerificationsDrawerReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করলে কারণ আবশ্যক — সদস্য এই কারণটি দেখবেন।'**
  String get adminPaymentVerificationsDrawerReasonRequired;

  /// No description provided for @adminPaymentVerificationsChecklistTitle.
  ///
  /// In bn, this message translates to:
  /// **'মিলিয়ে দেখুন'**
  String get adminPaymentVerificationsChecklistTitle;

  /// No description provided for @adminPaymentVerificationsChecklistAidNote.
  ///
  /// In bn, this message translates to:
  /// **'শুধু আপনার সুবিধার জন্য তালিকা — এটি কোথাও সংরক্ষণ হয় না।'**
  String get adminPaymentVerificationsChecklistAidNote;

  /// No description provided for @adminPaymentVerificationsChecklistAmount.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ মিলেছে'**
  String get adminPaymentVerificationsChecklistAmount;

  /// No description provided for @adminPaymentVerificationsChecklistTrx.
  ///
  /// In bn, this message translates to:
  /// **'TrxID স্টেটমেন্টে আছে'**
  String get adminPaymentVerificationsChecklistTrx;

  /// No description provided for @adminPaymentVerificationsChecklistDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ ঠিক আছে'**
  String get adminPaymentVerificationsChecklistDate;

  /// No description provided for @adminFeesManagementTitle.
  ///
  /// In bn, this message translates to:
  /// **'ফি পরিশোধ তালিকা'**
  String get adminFeesManagementTitle;

  /// No description provided for @adminFeesManagementSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের রেকর্ড করা সকল ফি পরিশোধ (কিস্তি, পিকনিক, অতিরিক্ত ইত্যাদি) এক জায়গায়।'**
  String get adminFeesManagementSubtitle;

  /// No description provided for @adminFeesManagementLoadError.
  ///
  /// In bn, this message translates to:
  /// **'ফি পরিশোধ লোড করা যায়নি। আবার চেষ্টা করুন।'**
  String get adminFeesManagementLoadError;

  /// No description provided for @adminFeesManagementFeeTypeFilter.
  ///
  /// In bn, this message translates to:
  /// **'ফি-র ধরন'**
  String get adminFeesManagementFeeTypeFilter;

  /// No description provided for @adminFeesManagementAllTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get adminFeesManagementAllTypes;

  /// No description provided for @adminFeesManagementDateRange.
  ///
  /// In bn, this message translates to:
  /// **'তারিখের পরিসর'**
  String get adminFeesManagementDateRange;

  /// No description provided for @adminFeesManagementApply.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ করুন'**
  String get adminFeesManagementApply;

  /// No description provided for @adminFeesManagementReset.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট'**
  String get adminFeesManagementReset;

  /// No description provided for @adminFeesManagementTotalCollected.
  ///
  /// In bn, this message translates to:
  /// **'মোট আদায়'**
  String get adminFeesManagementTotalCollected;

  /// No description provided for @adminFeesManagementCount.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধ সংখ্যা'**
  String get adminFeesManagementCount;

  /// No description provided for @adminFeesManagementDateColumn.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get adminFeesManagementDateColumn;

  /// No description provided for @adminFeesManagementMethodColumn.
  ///
  /// In bn, this message translates to:
  /// **'মাধ্যম'**
  String get adminFeesManagementMethodColumn;

  /// No description provided for @adminFeesManagementReceiptColumn.
  ///
  /// In bn, this message translates to:
  /// **'রশিদ নম্বর'**
  String get adminFeesManagementReceiptColumn;

  /// No description provided for @adminFeesManagementNoteColumn.
  ///
  /// In bn, this message translates to:
  /// **'মন্তব্য'**
  String get adminFeesManagementNoteColumn;

  /// No description provided for @adminFeesManagementEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো ফি পরিশোধ পাওয়া যায়নি।'**
  String get adminFeesManagementEmptyState;

  /// No description provided for @adminFeesManagementMemberFilter.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি'**
  String get adminFeesManagementMemberFilter;

  /// No description provided for @adminHelplineTitle.
  ///
  /// In bn, this message translates to:
  /// **'হেল্পলাইন'**
  String get adminHelplineTitle;

  /// No description provided for @adminHelplineHint.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের সাহায্য বাটনে এই নম্বর দেখা যাবে। ফাঁকা রাখলে বাটন দেখা যাবে না।'**
  String get adminHelplineHint;

  /// No description provided for @adminHelplinePhone.
  ///
  /// In bn, this message translates to:
  /// **'ফোন নম্বর'**
  String get adminHelplinePhone;

  /// No description provided for @adminHelplineWhatsapp.
  ///
  /// In bn, this message translates to:
  /// **'হোয়াটসঅ্যাপ নম্বর'**
  String get adminHelplineWhatsapp;

  /// No description provided for @adminHelplineHours.
  ///
  /// In bn, this message translates to:
  /// **'কখন পাওয়া যাবে'**
  String get adminHelplineHours;

  /// No description provided for @adminHelplineSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get adminHelplineSave;

  /// No description provided for @adminHelplineSaved.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষিত হয়েছে'**
  String get adminHelplineSaved;

  /// No description provided for @adminHelplineLoadError.
  ///
  /// In bn, this message translates to:
  /// **'হেল্পলাইনের তথ্য লোড করা যায়নি।'**
  String get adminHelplineLoadError;

  /// No description provided for @idCardButton.
  ///
  /// In bn, this message translates to:
  /// **'আইডি কার্ড'**
  String get idCardButton;

  /// No description provided for @idCardTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য পরিচয়পত্র'**
  String get idCardTitle;

  /// No description provided for @idCardSocietyName.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া সোসাইটি'**
  String get idCardSocietyName;

  /// No description provided for @idCardSocietyOrg.
  ///
  /// In bn, this message translates to:
  /// **'উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি'**
  String get idCardSocietyOrg;

  /// No description provided for @idCardCardTitleEn.
  ///
  /// In bn, this message translates to:
  /// **'Member ID Card'**
  String get idCardCardTitleEn;

  /// No description provided for @idCardFooter.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য পরিচয়পত্র · ২০২৬'**
  String get idCardFooter;

  /// No description provided for @idCardVerify.
  ///
  /// In bn, this message translates to:
  /// **'কিউআর কোড দিয়ে যাচাই করা যায়'**
  String get idCardVerify;

  /// No description provided for @idCardFront.
  ///
  /// In bn, this message translates to:
  /// **'সামনের পিঠ'**
  String get idCardFront;

  /// No description provided for @idCardBack.
  ///
  /// In bn, this message translates to:
  /// **'পিছনের পিঠ'**
  String get idCardBack;

  /// No description provided for @idCardBackTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য পরিচয়পত্র'**
  String get idCardBackTitle;

  /// No description provided for @idCardDob.
  ///
  /// In bn, this message translates to:
  /// **'জন্ম তারিখ'**
  String get idCardDob;

  /// No description provided for @idCardMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get idCardMobile;

  /// No description provided for @idCardAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা'**
  String get idCardAddress;

  /// No description provided for @idCardSectionPersonal.
  ///
  /// In bn, this message translates to:
  /// **'ব্যক্তিগত তথ্য'**
  String get idCardSectionPersonal;

  /// No description provided for @idCardFather.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামী'**
  String get idCardFather;

  /// No description provided for @idCardNid.
  ///
  /// In bn, this message translates to:
  /// **'এনআইডি'**
  String get idCardNid;

  /// No description provided for @idCardSectionContact.
  ///
  /// In bn, this message translates to:
  /// **'যোগাযোগ'**
  String get idCardSectionContact;

  /// No description provided for @idCardEmergency.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগ'**
  String get idCardEmergency;

  /// No description provided for @idCardSectionMembership.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ'**
  String get idCardSectionMembership;

  /// No description provided for @idCardIssuedOn.
  ///
  /// In bn, this message translates to:
  /// **'ইস্যুর তারিখ'**
  String get idCardIssuedOn;

  /// No description provided for @idCardReceiptNo.
  ///
  /// In bn, this message translates to:
  /// **'রসিদ নম্বর'**
  String get idCardReceiptNo;

  /// No description provided for @idCardTerms.
  ///
  /// In bn, this message translates to:
  /// **'এই কার্ডটি উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটির সম্পত্তি। কর্তৃপক্ষের অনুরোধে কার্ডটি প্রদর্শন করতে হবে এবং সদস্যপদ শেষ হলে ফেরত দিতে হবে। কার্ডটি হারিয়ে গেলে দ্রুত কর্তৃপক্ষকে জানান।'**
  String get idCardTerms;

  /// No description provided for @idCardAuthority.
  ///
  /// In bn, this message translates to:
  /// **'কর্তৃপক্ষ'**
  String get idCardAuthority;

  /// No description provided for @idCardDownload.
  ///
  /// In bn, this message translates to:
  /// **'কার্ড ডাউনলোড (PNG)'**
  String get idCardDownload;

  /// No description provided for @idCardPreparing.
  ///
  /// In bn, this message translates to:
  /// **'তৈরি হচ্ছে...'**
  String get idCardPreparing;

  /// No description provided for @idCardDownloadError.
  ///
  /// In bn, this message translates to:
  /// **'কার্ড তৈরি করা যায়নি। আবার চেষ্টা করুন।'**
  String get idCardDownloadError;

  /// No description provided for @idCardLoadError.
  ///
  /// In bn, this message translates to:
  /// **'প্রোফাইল তথ্য লোড করা যায়নি।'**
  String get idCardLoadError;

  /// No description provided for @idCardStatusApproved.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get idCardStatusApproved;

  /// No description provided for @idCardStatusApplicant.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনকারী'**
  String get idCardStatusApplicant;

  /// No description provided for @idCardStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get idCardStatusPending;

  /// No description provided for @idCardStatusRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get idCardStatusRejected;

  /// No description provided for @idCardFlipHint.
  ///
  /// In bn, this message translates to:
  /// **'কার্ডে চাপ দিলে অন্য পিঠ দেখা যাবে'**
  String get idCardFlipHint;

  /// No description provided for @idCardQrAlt.
  ///
  /// In bn, this message translates to:
  /// **'যাচাইয়ের কিউআর কোড'**
  String get idCardQrAlt;

  /// No description provided for @membershipGovTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদ ও আবেদন'**
  String get membershipGovTitle;

  /// No description provided for @membershipGovSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আপনার আবেদন, আপিল, চাঁদা ছাড় ও নোটিশ — সব এক জায়গায়।'**
  String get membershipGovSubtitle;

  /// No description provided for @membershipGovMyApplications.
  ///
  /// In bn, this message translates to:
  /// **'আমার আবেদনসমূহ'**
  String get membershipGovMyApplications;

  /// No description provided for @membershipGovMyAppeals.
  ///
  /// In bn, this message translates to:
  /// **'আমার আপিল'**
  String get membershipGovMyAppeals;

  /// No description provided for @membershipGovMyWaivers.
  ///
  /// In bn, this message translates to:
  /// **'আমার ছাড়/কিস্তির আবেদন'**
  String get membershipGovMyWaivers;

  /// No description provided for @membershipGovSubmittedAt.
  ///
  /// In bn, this message translates to:
  /// **'জমার তারিখ'**
  String get membershipGovSubmittedAt;

  /// No description provided for @membershipGovRejectionReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get membershipGovRejectionReason;

  /// No description provided for @membershipGovAppealThis.
  ///
  /// In bn, this message translates to:
  /// **'এই সিদ্ধান্তের বিরুদ্ধে আপিল করুন'**
  String get membershipGovAppealThis;

  /// No description provided for @membershipGovActionNo.
  ///
  /// In bn, this message translates to:
  /// **'পদক্ষেপ'**
  String get membershipGovActionNo;

  /// No description provided for @membershipGovTabsApplications.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন'**
  String get membershipGovTabsApplications;

  /// No description provided for @membershipGovTabsAppeals.
  ///
  /// In bn, this message translates to:
  /// **'আপিল'**
  String get membershipGovTabsAppeals;

  /// No description provided for @membershipGovTabsWaivers.
  ///
  /// In bn, this message translates to:
  /// **'ছাড়/কিস্তি'**
  String get membershipGovTabsWaivers;

  /// No description provided for @membershipGovTabsNotices.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ ও জবাব'**
  String get membershipGovTabsNotices;

  /// No description provided for @membershipGovApplyTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন আবেদন'**
  String get membershipGovApplyTitle;

  /// No description provided for @membershipGovApplyFullName.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ণ নাম'**
  String get membershipGovApplyFullName;

  /// No description provided for @membershipGovApplyFatherName.
  ///
  /// In bn, this message translates to:
  /// **'পিতা/স্বামীর নাম'**
  String get membershipGovApplyFatherName;

  /// No description provided for @membershipGovApplyMotherName.
  ///
  /// In bn, this message translates to:
  /// **'মাতার নাম'**
  String get membershipGovApplyMotherName;

  /// No description provided for @membershipGovApplyMobile.
  ///
  /// In bn, this message translates to:
  /// **'মোবাইল'**
  String get membershipGovApplyMobile;

  /// No description provided for @membershipGovApplyEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get membershipGovApplyEmail;

  /// No description provided for @membershipGovApplyOwnershipType.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানার ধরন'**
  String get membershipGovApplyOwnershipType;

  /// No description provided for @membershipGovApplyAddress.
  ///
  /// In bn, this message translates to:
  /// **'ঠিকানা (বাড়ি/রোড)'**
  String get membershipGovApplyAddress;

  /// No description provided for @membershipGovApplyNidDoc.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্র (ছবি/পিডিএফ)'**
  String get membershipGovApplyNidDoc;

  /// No description provided for @membershipGovApplyOwnershipDoc.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা দলিল (ছবি/পিডিএফ)'**
  String get membershipGovApplyOwnershipDoc;

  /// No description provided for @membershipGovApplyConsent.
  ///
  /// In bn, this message translates to:
  /// **'আমি প্রদত্ত তথ্যের সঠিকতা নিশ্চিত করছি এবং সোসাইটির গঠনতন্ত্র মেনে চলার সম্মতি দিচ্ছি।'**
  String get membershipGovApplyConsent;

  /// No description provided for @membershipGovApplySubmit.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা দিন'**
  String get membershipGovApplySubmit;

  /// No description provided for @membershipGovApplySuccess.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যপদের আবেদন সফলভাবে জমা হয়েছে।'**
  String get membershipGovApplySuccess;

  /// No description provided for @membershipGovApplyDocumentsNotSent.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা হয়েছে, কিন্তু কাগজ পাঠানো যায়নি। নতুন আবেদন করবেন না, শুধু কাগজ আবার পাঠান।'**
  String get membershipGovApplyDocumentsNotSent;

  /// No description provided for @membershipGovApplyResendDocuments.
  ///
  /// In bn, this message translates to:
  /// **'কাগজ আবার পাঠান'**
  String get membershipGovApplyResendDocuments;

  /// No description provided for @membershipGovOwnershipOwner.
  ///
  /// In bn, this message translates to:
  /// **'মালিক'**
  String get membershipGovOwnershipOwner;

  /// No description provided for @membershipGovOwnershipCoOwner.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ মালিক'**
  String get membershipGovOwnershipCoOwner;

  /// No description provided for @membershipGovOwnershipInheritance.
  ///
  /// In bn, this message translates to:
  /// **'উত্তরাধিকার'**
  String get membershipGovOwnershipInheritance;

  /// No description provided for @membershipGovOwnershipPurchased.
  ///
  /// In bn, this message translates to:
  /// **'ক্রয়'**
  String get membershipGovOwnershipPurchased;

  /// No description provided for @membershipGovOwnershipOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get membershipGovOwnershipOther;

  /// No description provided for @membershipGovStatusesReceived.
  ///
  /// In bn, this message translates to:
  /// **'গৃহীত'**
  String get membershipGovStatusesReceived;

  /// No description provided for @membershipGovStatusesUnderReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get membershipGovStatusesUnderReview;

  /// No description provided for @membershipGovStatusesApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get membershipGovStatusesApproved;

  /// No description provided for @membershipGovStatusesRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipGovStatusesRejected;

  /// No description provided for @membershipGovStatusesDecided.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত হয়েছে'**
  String get membershipGovStatusesDecided;

  /// No description provided for @membershipGovAppealStatusesSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'দাখিল'**
  String get membershipGovAppealStatusesSubmitted;

  /// No description provided for @membershipGovAppealStatusesUnderReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get membershipGovAppealStatusesUnderReview;

  /// No description provided for @membershipGovAppealStatusesUpheld.
  ///
  /// In bn, this message translates to:
  /// **'মূল সিদ্ধান্ত বহাল'**
  String get membershipGovAppealStatusesUpheld;

  /// No description provided for @membershipGovAppealStatusesOverturned.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত বাতিল'**
  String get membershipGovAppealStatusesOverturned;

  /// No description provided for @membershipGovWaiverStatusesPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get membershipGovWaiverStatusesPending;

  /// No description provided for @membershipGovWaiverStatusesApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get membershipGovWaiverStatusesApproved;

  /// No description provided for @membershipGovWaiverStatusesRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get membershipGovWaiverStatusesRejected;

  /// No description provided for @membershipGovActionStatusesDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get membershipGovActionStatusesDraft;

  /// No description provided for @membershipGovActionStatusesNoticed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ দেওয়া হয়েছে'**
  String get membershipGovActionStatusesNoticed;

  /// No description provided for @membershipGovActionStatusesAwaitingResponse.
  ///
  /// In bn, this message translates to:
  /// **'জবাবের অপেক্ষায়'**
  String get membershipGovActionStatusesAwaitingResponse;

  /// No description provided for @membershipGovActionStatusesDecided.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত হয়েছে'**
  String get membershipGovActionStatusesDecided;

  /// No description provided for @membershipGovActionStatusesCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipGovActionStatusesCancelled;

  /// No description provided for @membershipGovEventsSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা'**
  String get membershipGovEventsSubmitted;

  /// No description provided for @membershipGovEventsMembershipApplicationStartReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনা শুরু'**
  String get membershipGovEventsMembershipApplicationStartReview;

  /// No description provided for @membershipGovEventsReviewedApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get membershipGovEventsReviewedApproved;

  /// No description provided for @membershipGovEventsReviewedRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipGovEventsReviewedRejected;

  /// No description provided for @membershipGovAppealsFile.
  ///
  /// In bn, this message translates to:
  /// **'আপিল দাখিল'**
  String get membershipGovAppealsFile;

  /// No description provided for @membershipGovAppealsTarget.
  ///
  /// In bn, this message translates to:
  /// **'যে সিদ্ধান্তের বিরুদ্ধে আপিল'**
  String get membershipGovAppealsTarget;

  /// No description provided for @membershipGovAppealsSelectTarget.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন করুন'**
  String get membershipGovAppealsSelectTarget;

  /// No description provided for @membershipGovAppealsGrounds.
  ///
  /// In bn, this message translates to:
  /// **'আপিলের কারণ'**
  String get membershipGovAppealsGrounds;

  /// No description provided for @membershipGovAppealsWindowNote.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তের ৩০ দিনের মধ্যে আপিল করতে হবে।'**
  String get membershipGovAppealsWindowNote;

  /// No description provided for @membershipGovAppealsWindow.
  ///
  /// In bn, this message translates to:
  /// **'আপিলের শেষ তারিখ'**
  String get membershipGovAppealsWindow;

  /// No description provided for @membershipGovAppealsDecision.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত'**
  String get membershipGovAppealsDecision;

  /// No description provided for @membershipGovAppealsReviewer.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচক'**
  String get membershipGovAppealsReviewer;

  /// No description provided for @membershipGovAppealsSubmit.
  ///
  /// In bn, this message translates to:
  /// **'আপিল জমা দিন'**
  String get membershipGovAppealsSubmit;

  /// No description provided for @membershipGovAppealsWindowClosed.
  ///
  /// In bn, this message translates to:
  /// **'আপিলের সময়সীমা পেরিয়ে গেছে।'**
  String get membershipGovAppealsWindowClosed;

  /// No description provided for @membershipGovWaiversApply.
  ///
  /// In bn, this message translates to:
  /// **'ছাড় বা কিস্তির আবেদন'**
  String get membershipGovWaiversApply;

  /// No description provided for @membershipGovWaiversType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get membershipGovWaiversType;

  /// No description provided for @membershipGovWaiversTypewaiver.
  ///
  /// In bn, this message translates to:
  /// **'ছাড়'**
  String get membershipGovWaiversTypewaiver;

  /// No description provided for @membershipGovWaiversTypeinstallment.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি'**
  String get membershipGovWaiversTypeinstallment;

  /// No description provided for @membershipGovWaiversReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ (আবশ্যক)'**
  String get membershipGovWaiversReason;

  /// No description provided for @membershipGovWaiversMonths.
  ///
  /// In bn, this message translates to:
  /// **'মাস সংখ্যা'**
  String get membershipGovWaiversMonths;

  /// No description provided for @membershipGovWaiversNote.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির মন্তব্য'**
  String get membershipGovWaiversNote;

  /// No description provided for @membershipGovWaiversSubmit.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন জমা দিন'**
  String get membershipGovWaiversSubmit;

  /// No description provided for @membershipGovWaiversReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'কারণ লিখতে হবে।'**
  String get membershipGovWaiversReasonRequired;

  /// No description provided for @membershipGovNoticesTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন/বহিষ্কার নোটিশ'**
  String get membershipGovNoticesTitle;

  /// No description provided for @membershipGovNoticesTypesuspend.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন'**
  String get membershipGovNoticesTypesuspend;

  /// No description provided for @membershipGovNoticesTypeterminate.
  ///
  /// In bn, this message translates to:
  /// **'বহিষ্কার'**
  String get membershipGovNoticesTypeterminate;

  /// No description provided for @membershipGovNoticesReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get membershipGovNoticesReason;

  /// No description provided for @membershipGovNoticesDeadline.
  ///
  /// In bn, this message translates to:
  /// **'জবাবের শেষ তারিখ'**
  String get membershipGovNoticesDeadline;

  /// No description provided for @membershipGovNoticesRespond.
  ///
  /// In bn, this message translates to:
  /// **'আপনার জবাব'**
  String get membershipGovNoticesRespond;

  /// No description provided for @membershipGovNoticesSendResponse.
  ///
  /// In bn, this message translates to:
  /// **'জবাব পাঠান'**
  String get membershipGovNoticesSendResponse;

  /// No description provided for @membershipGovNoticesResponseClosed.
  ///
  /// In bn, this message translates to:
  /// **'জবাব দেওয়ার সময় শেষ হয়েছে বা এই নোটিশের জবাব আর নেওয়া হচ্ছে না।'**
  String get membershipGovNoticesResponseClosed;

  /// No description provided for @membershipGovEmptyApplications.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো আবেদন নেই। উপরের ফর্ম থেকে আবেদন করুন।'**
  String get membershipGovEmptyApplications;

  /// No description provided for @membershipGovEmptyAppeals.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আপিল নেই।'**
  String get membershipGovEmptyAppeals;

  /// No description provided for @membershipGovEmptyWaivers.
  ///
  /// In bn, this message translates to:
  /// **'কোনো ছাড়ের আবেদন নেই।'**
  String get membershipGovEmptyWaivers;

  /// No description provided for @membershipGovEmptyNotices.
  ///
  /// In bn, this message translates to:
  /// **'আপনার বিরুদ্ধে কোনো নোটিশ নেই।'**
  String get membershipGovEmptyNotices;

  /// No description provided for @complaintsModuleSlaAck.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতির সময়সীমা'**
  String get complaintsModuleSlaAck;

  /// No description provided for @complaintsModuleSlaUpdate.
  ///
  /// In bn, this message translates to:
  /// **'আপডেটের সময়সীমা'**
  String get complaintsModuleSlaUpdate;

  /// No description provided for @complaintsModuleResolution.
  ///
  /// In bn, this message translates to:
  /// **'সমাধান'**
  String get complaintsModuleResolution;

  /// No description provided for @complaintsModuleDownloadFormCopy.
  ///
  /// In bn, this message translates to:
  /// **'ফর্মের কপি (পিডিএফ)'**
  String get complaintsModuleDownloadFormCopy;

  /// No description provided for @complaintsModuleNewCategory.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get complaintsModuleNewCategory;

  /// No description provided for @membershipReviewTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আবেদন পর্যালোচনা'**
  String get membershipReviewTitle;

  /// No description provided for @membershipReviewNo.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন নম্বর'**
  String get membershipReviewNo;

  /// No description provided for @membershipReviewDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get membershipReviewDetails;

  /// No description provided for @membershipReviewFather.
  ///
  /// In bn, this message translates to:
  /// **'পিতা'**
  String get membershipReviewFather;

  /// No description provided for @membershipReviewMother.
  ///
  /// In bn, this message translates to:
  /// **'মাতা'**
  String get membershipReviewMother;

  /// No description provided for @membershipReviewEmail.
  ///
  /// In bn, this message translates to:
  /// **'ইমেইল'**
  String get membershipReviewEmail;

  /// No description provided for @membershipReviewOwnership.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানা'**
  String get membershipReviewOwnership;

  /// No description provided for @membershipReviewStartReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনা শুরু'**
  String get membershipReviewStartReview;

  /// No description provided for @membershipReviewApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get membershipReviewApprove;

  /// No description provided for @membershipReviewReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipReviewReject;

  /// No description provided for @membershipReviewConfirmReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল নিশ্চিত করুন'**
  String get membershipReviewConfirmReject;

  /// No description provided for @membershipReviewRejectReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ (আবশ্যক)'**
  String get membershipReviewRejectReason;

  /// No description provided for @membershipReviewPdf.
  ///
  /// In bn, this message translates to:
  /// **'চিঠি (পিডিএফ)'**
  String get membershipReviewPdf;

  /// No description provided for @membershipReviewEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই তালিকায় কোনো আবেদন নেই।'**
  String get membershipReviewEmpty;

  /// No description provided for @membershipReviewFiltersReceived.
  ///
  /// In bn, this message translates to:
  /// **'নতুন'**
  String get membershipReviewFiltersReceived;

  /// No description provided for @membershipReviewFiltersUnderReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get membershipReviewFiltersUnderReview;

  /// No description provided for @membershipReviewFiltersApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত'**
  String get membershipReviewFiltersApproved;

  /// No description provided for @membershipReviewFiltersRejected.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipReviewFiltersRejected;

  /// No description provided for @membershipReviewFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get membershipReviewFiltersAll;

  /// No description provided for @membershipGovernanceTitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য শাসন ব্যবস্থা'**
  String get membershipGovernanceTitle;

  /// No description provided for @membershipGovernanceSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ছাড়, সাসপেনশন, আপিল, তথ্য সংশোধন ও বকেয়া — সদস্য শাসনের সব কার্যক্রম এক জায়গায়।'**
  String get membershipGovernanceSubtitle;

  /// No description provided for @membershipGovernanceMemberId.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি'**
  String get membershipGovernanceMemberId;

  /// No description provided for @membershipGovernanceApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get membershipGovernanceApprove;

  /// No description provided for @membershipGovernanceReject.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যান'**
  String get membershipGovernanceReject;

  /// No description provided for @membershipGovernanceTabsWaivers.
  ///
  /// In bn, this message translates to:
  /// **'ছাড়/কিস্তি'**
  String get membershipGovernanceTabsWaivers;

  /// No description provided for @membershipGovernanceTabsActions.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন/বহিষ্কার'**
  String get membershipGovernanceTabsActions;

  /// No description provided for @membershipGovernanceTabsAppeals.
  ///
  /// In bn, this message translates to:
  /// **'আপিল'**
  String get membershipGovernanceTabsAppeals;

  /// No description provided for @membershipGovernanceTabsCorrections.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য সংশোধন'**
  String get membershipGovernanceTabsCorrections;

  /// No description provided for @membershipGovernanceTabsArrears.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা বকেয়া'**
  String get membershipGovernanceTabsArrears;

  /// No description provided for @membershipGovernanceWaiversTitle.
  ///
  /// In bn, this message translates to:
  /// **'ছাড়/কিস্তির আবেদন'**
  String get membershipGovernanceWaiversTitle;

  /// No description provided for @membershipGovernanceWaiversSub.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের ছাড় ও কিস্তির আবেদন পর্যালোচনা করে সিদ্ধান্ত নিন।'**
  String get membershipGovernanceWaiversSub;

  /// No description provided for @membershipGovernanceWaiversMonthsShort.
  ///
  /// In bn, this message translates to:
  /// **'মাস'**
  String get membershipGovernanceWaiversMonthsShort;

  /// No description provided for @membershipGovernanceActionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন/বহিষ্কার প্রক্রিয়া'**
  String get membershipGovernanceActionsTitle;

  /// No description provided for @membershipGovernanceActionsIssueNotice.
  ///
  /// In bn, this message translates to:
  /// **'লিখিত নোটিশ ইস্যু'**
  String get membershipGovernanceActionsIssueNotice;

  /// No description provided for @membershipGovernanceActionsNoticeSub.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন/বহিষ্কারের প্রথম ধাপ — সদস্যকে লিখিত নোটিশ পাঠান।'**
  String get membershipGovernanceActionsNoticeSub;

  /// No description provided for @membershipGovernanceActionsNoticeSuccess.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ সফলভাবে পাঠানো হয়েছে।'**
  String get membershipGovernanceActionsNoticeSuccess;

  /// No description provided for @membershipGovernanceActionsListSub.
  ///
  /// In bn, this message translates to:
  /// **'লিখিত নোটিশ থেকে চূড়ান্ত সিদ্ধান্ত পর্যন্ত প্রক্রিয়াধীন মামলার তালিকা।'**
  String get membershipGovernanceActionsListSub;

  /// No description provided for @membershipGovernanceActionsSuspendConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই সদস্যের সাসপেনশন নিশ্চিত করতে চান? সিদ্ধান্ত কার্যকর হলে সদস্য আপিল করতে পারবেন।'**
  String get membershipGovernanceActionsSuspendConfirm;

  /// No description provided for @membershipGovernanceActionsReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get membershipGovernanceActionsReason;

  /// No description provided for @membershipGovernanceActionsSendNotice.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ পাঠান'**
  String get membershipGovernanceActionsSendNotice;

  /// No description provided for @membershipGovernanceActionsConfirmSuspend.
  ///
  /// In bn, this message translates to:
  /// **'সাসপেনশন নিশ্চিত'**
  String get membershipGovernanceActionsConfirmSuspend;

  /// No description provided for @membershipGovernanceActionsDrop.
  ///
  /// In bn, this message translates to:
  /// **'পদক্ষেপ বাতিল'**
  String get membershipGovernanceActionsDrop;

  /// No description provided for @membershipGovernanceActionsMarkNoticed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ হিসেবে চিহ্নিত'**
  String get membershipGovernanceActionsMarkNoticed;

  /// No description provided for @membershipGovernanceActionsCancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get membershipGovernanceActionsCancel;

  /// No description provided for @membershipGovernanceAppealsTitle.
  ///
  /// In bn, this message translates to:
  /// **'আপিল ব্যবস্থাপনা'**
  String get membershipGovernanceAppealsTitle;

  /// No description provided for @membershipGovernanceAppealsSub.
  ///
  /// In bn, this message translates to:
  /// **'প্রতিটি আপিলে পর্যালোচক নির্ধারণ করুন ও সিদ্ধান্তের অবস্থা দেখুন।'**
  String get membershipGovernanceAppealsSub;

  /// No description provided for @membershipGovernanceAppealsFiledAt.
  ///
  /// In bn, this message translates to:
  /// **'আপিলের তারিখ'**
  String get membershipGovernanceAppealsFiledAt;

  /// No description provided for @membershipGovernanceAppealsReviewerRule.
  ///
  /// In bn, this message translates to:
  /// **'নিয়ম: মূল সিদ্ধান্তদাতা নিজে আপিল পর্যালোচনা করতে পারবেন না (সার্ভারেও প্রযোজ্য)।'**
  String get membershipGovernanceAppealsReviewerRule;

  /// No description provided for @membershipGovernanceAppealsReviewerId.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচকের আইডি'**
  String get membershipGovernanceAppealsReviewerId;

  /// No description provided for @membershipGovernanceAppealsAssign.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব দিন'**
  String get membershipGovernanceAppealsAssign;

  /// No description provided for @membershipGovernanceCorrectionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য সংশোধনের অনুরোধ'**
  String get membershipGovernanceCorrectionsTitle;

  /// No description provided for @membershipGovernanceCorrectionsSub.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের তথ্য সংশোধনের অনুরোধ যাচাই করে প্রয়োগ বা প্রত্যাখ্যান করুন।'**
  String get membershipGovernanceCorrectionsSub;

  /// No description provided for @membershipGovernanceCorrectionsField.
  ///
  /// In bn, this message translates to:
  /// **'ঘর'**
  String get membershipGovernanceCorrectionsField;

  /// No description provided for @membershipGovernanceCorrectionsApply.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ'**
  String get membershipGovernanceCorrectionsApply;

  /// No description provided for @membershipGovernanceArrearsTitle.
  ///
  /// In bn, this message translates to:
  /// **'চাঁদা বকেয়া'**
  String get membershipGovernanceArrearsTitle;

  /// No description provided for @membershipGovernanceArrearsSub.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের চাঁদা পরিশোধের বর্তমান অবস্থা ও মোট হিসাব।'**
  String get membershipGovernanceArrearsSub;

  /// No description provided for @membershipGovernanceArrearsMonths.
  ///
  /// In bn, this message translates to:
  /// **'মাস'**
  String get membershipGovernanceArrearsMonths;

  /// No description provided for @membershipGovernanceArrearsExpected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাশিত'**
  String get membershipGovernanceArrearsExpected;

  /// No description provided for @membershipGovernanceArrearsPaid.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get membershipGovernanceArrearsPaid;

  /// No description provided for @membershipGovernanceArrearsDue.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া'**
  String get membershipGovernanceArrearsDue;

  /// No description provided for @membershipGovernanceArrearsTotalExpected.
  ///
  /// In bn, this message translates to:
  /// **'মোট প্রত্যাশিত'**
  String get membershipGovernanceArrearsTotalExpected;

  /// No description provided for @membershipGovernanceArrearsTotalPaid.
  ///
  /// In bn, this message translates to:
  /// **'মোট পরিশোধিত'**
  String get membershipGovernanceArrearsTotalPaid;

  /// No description provided for @membershipGovernanceArrearsTotalDue.
  ///
  /// In bn, this message translates to:
  /// **'মোট বকেয়া'**
  String get membershipGovernanceArrearsTotalDue;

  /// No description provided for @membershipGovernanceEmptyWaivers.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আবেদন নেই।'**
  String get membershipGovernanceEmptyWaivers;

  /// No description provided for @membershipGovernanceEmptyActions.
  ///
  /// In bn, this message translates to:
  /// **'কোনো পদক্ষেপ নেই।'**
  String get membershipGovernanceEmptyActions;

  /// No description provided for @membershipGovernanceEmptyAppeals.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আপিল নেই।'**
  String get membershipGovernanceEmptyAppeals;

  /// No description provided for @membershipGovernanceEmptyCorrections.
  ///
  /// In bn, this message translates to:
  /// **'কোনো অনুরোধ নেই।'**
  String get membershipGovernanceEmptyCorrections;

  /// No description provided for @membershipGovernanceEmptyArrears.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য নেই।'**
  String get membershipGovernanceEmptyArrears;

  /// No description provided for @complaintsAdminTitle.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ ব্যবস্থাপনা'**
  String get complaintsAdminTitle;

  /// No description provided for @complaintsAdminSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের অভিযোগ গ্রহণ, দায়িত্ব দেওয়া ও নিষ্পত্তি — এসএলএ সময়সীমা সহ।'**
  String get complaintsAdminSubtitle;

  /// No description provided for @complaintsAdminOverdueNotice.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি অভিযোগে এসএলএ সময়শেষ হয়েছে — দ্রুত ব্যবস্থা নিন।'**
  String complaintsAdminOverdueNotice(Object count);

  /// No description provided for @complaintsAdminAssignee.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বপ্রাপ্ত'**
  String get complaintsAdminAssignee;

  /// No description provided for @complaintsAdminAssigneeId.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বপ্রাপ্তের আইডি (অভিযুক্ত নিজে নয়)'**
  String get complaintsAdminAssigneeId;

  /// No description provided for @complaintsAdminAssign.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্ব দিন'**
  String get complaintsAdminAssign;

  /// No description provided for @complaintsAdminAcknowledge.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতি দিন'**
  String get complaintsAdminAcknowledge;

  /// No description provided for @complaintsAdminWork.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম'**
  String get complaintsAdminWork;

  /// No description provided for @complaintsAdminUpdateNote.
  ///
  /// In bn, this message translates to:
  /// **'আপডেট নোট'**
  String get complaintsAdminUpdateNote;

  /// No description provided for @complaintsAdminSendUpdate.
  ///
  /// In bn, this message translates to:
  /// **'আপডেট পাঠান'**
  String get complaintsAdminSendUpdate;

  /// No description provided for @complaintsAdminResolve.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি'**
  String get complaintsAdminResolve;

  /// No description provided for @complaintsAdminClose.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করুন'**
  String get complaintsAdminClose;

  /// No description provided for @complaintsAdminDownloadEvidence.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণ ডাউনলোড'**
  String get complaintsAdminDownloadEvidence;

  /// No description provided for @complaintsAdminEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই তালিকায় কোনো অভিযোগ নেই।'**
  String get complaintsAdminEmpty;

  /// No description provided for @complaintsAdminDetailsTitle.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগের বিবরণ ও কার্যক্রম'**
  String get complaintsAdminDetailsTitle;

  /// No description provided for @complaintsAdminMetaSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'জমার সময়'**
  String get complaintsAdminMetaSubmitted;

  /// No description provided for @complaintsAdminMetaAcknowledged.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতির সময়'**
  String get complaintsAdminMetaAcknowledged;

  /// No description provided for @complaintsAdminFiltersSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'নতুন'**
  String get complaintsAdminFiltersSubmitted;

  /// No description provided for @complaintsAdminFiltersAcknowledged.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃত'**
  String get complaintsAdminFiltersAcknowledged;

  /// No description provided for @complaintsAdminFiltersInvestigating.
  ///
  /// In bn, this message translates to:
  /// **'তদন্তাধীন'**
  String get complaintsAdminFiltersInvestigating;

  /// No description provided for @complaintsAdminFiltersResolved.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি'**
  String get complaintsAdminFiltersResolved;

  /// No description provided for @complaintsAdminFiltersClosed.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ'**
  String get complaintsAdminFiltersClosed;

  /// No description provided for @complaintsAdminFiltersAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get complaintsAdminFiltersAll;

  /// No description provided for @myDataTitle.
  ///
  /// In bn, this message translates to:
  /// **'আমার তথ্য দেখুন / সংশোধনের অনুরোধ'**
  String get myDataTitle;

  /// No description provided for @myDataDocuments.
  ///
  /// In bn, this message translates to:
  /// **'আমার জমা দেওয়া কাগজ'**
  String get myDataDocuments;

  /// No description provided for @myDataNoDocuments.
  ///
  /// In bn, this message translates to:
  /// **'কোনো কাগজ জমা নেই।'**
  String get myDataNoDocuments;

  /// No description provided for @myDataDocKindsPhoto.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের ছবি'**
  String get myDataDocKindsPhoto;

  /// No description provided for @myDataDocKindsReceipt.
  ///
  /// In bn, this message translates to:
  /// **'পেমেন্ট রসিদ'**
  String get myDataDocKindsReceipt;

  /// No description provided for @myDataDocKindsNid.
  ///
  /// In bn, this message translates to:
  /// **'জাতীয় পরিচয়পত্র'**
  String get myDataDocKindsNid;

  /// No description provided for @myDataDocKindsOwnership.
  ///
  /// In bn, this message translates to:
  /// **'মালিকানার কাগজ'**
  String get myDataDocKindsOwnership;

  /// No description provided for @myDataDownloadError.
  ///
  /// In bn, this message translates to:
  /// **'ডাউনলোড ব্যর্থ হয়েছে।'**
  String get myDataDownloadError;

  /// No description provided for @myDataRequestCorrection.
  ///
  /// In bn, this message translates to:
  /// **'সংশোধনের অনুরোধ করুন'**
  String get myDataRequestCorrection;

  /// No description provided for @myDataField.
  ///
  /// In bn, this message translates to:
  /// **'ঘর (যেমন: mobile)'**
  String get myDataField;

  /// No description provided for @myDataRequestedValue.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক মান'**
  String get myDataRequestedValue;

  /// No description provided for @myDataReason.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get myDataReason;

  /// No description provided for @myDataSubmit.
  ///
  /// In bn, this message translates to:
  /// **'অনুরোধ পাঠান'**
  String get myDataSubmit;

  /// No description provided for @myDataSubmitSuccess.
  ///
  /// In bn, this message translates to:
  /// **'আপনার সংশোধনের অনুরোধ জমা হয়েছে — কমিটি দ্রুত দেখবেন।'**
  String get myDataSubmitSuccess;

  /// No description provided for @myDataMyRequests.
  ///
  /// In bn, this message translates to:
  /// **'আমার অনুরোধসমূহ'**
  String get myDataMyRequests;

  /// No description provided for @myDataNoRequests.
  ///
  /// In bn, this message translates to:
  /// **'কোনো সংশোধনের অনুরোধ নেই।'**
  String get myDataNoRequests;

  /// No description provided for @myDataStatusesPending.
  ///
  /// In bn, this message translates to:
  /// **'অপেক্ষমাণ'**
  String get myDataStatusesPending;

  /// No description provided for @myDataStatusesApplied.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ করা হয়েছে'**
  String get myDataStatusesApplied;

  /// No description provided for @myDataStatusesRejected.
  ///
  /// In bn, this message translates to:
  /// **'প্রত্যাখ্যাত'**
  String get myDataStatusesRejected;

  /// No description provided for @electionsAdminTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন ব্যবস্থাপনা'**
  String get electionsAdminTitle;

  /// No description provided for @electionsAdminSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনের সময়সূচি, মনোনয়ন, ভোটগ্রহণ ও ফলাফল।'**
  String get electionsAdminSubtitle;

  /// No description provided for @electionsAdminCreateSub.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনের শিরোনাম দিন এবং মনোনয়ন ও ভোটগ্রহণের সময়সীমা নির্ধারণ করুন।'**
  String get electionsAdminCreateSub;

  /// No description provided for @electionsAdminCreated.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন সফলভাবে তৈরি হয়েছে।'**
  String get electionsAdminCreated;

  /// No description provided for @electionsAdminProcessLabel.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনের ধাপসমূহ'**
  String get electionsAdminProcessLabel;

  /// No description provided for @electionsAdminLeading.
  ///
  /// In bn, this message translates to:
  /// **'এগিয়ে আছেন'**
  String get electionsAdminLeading;

  /// No description provided for @electionsAdminListSub.
  ///
  /// In bn, this message translates to:
  /// **'মোট {count} টি নির্বাচন'**
  String electionsAdminListSub(Object count);

  /// No description provided for @electionsAdminCreateTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন নির্বাচন'**
  String get electionsAdminCreateTitle;

  /// No description provided for @electionsAdminElectionTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনের শিরোনাম'**
  String get electionsAdminElectionTitle;

  /// No description provided for @electionsAdminWindowOrderHint.
  ///
  /// In bn, this message translates to:
  /// **'ক্রম ঠিক রাখুন: মনোনয়ন শেষ ≤ ভোট শুরু ≤ ভোট শেষ।'**
  String get electionsAdminWindowOrderHint;

  /// No description provided for @electionsAdminCreate.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন তৈরি করুন'**
  String get electionsAdminCreate;

  /// No description provided for @electionsAdminListTitle.
  ///
  /// In bn, this message translates to:
  /// **'সব নির্বাচন'**
  String get electionsAdminListTitle;

  /// No description provided for @electionsAdminEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো নির্বাচন তৈরি করা হয়নি।'**
  String get electionsAdminEmpty;

  /// No description provided for @electionsAdminManage.
  ///
  /// In bn, this message translates to:
  /// **'পরিচালনা'**
  String get electionsAdminManage;

  /// No description provided for @electionsAdminEligibleVoters.
  ///
  /// In bn, this message translates to:
  /// **'হিমায়িত ভোটার তালিকায় যোগ্য সদস্য: {count} জন'**
  String electionsAdminEligibleVoters(Object count);

  /// No description provided for @electionsAdminOpenNominations.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন খুলুন'**
  String get electionsAdminOpenNominations;

  /// No description provided for @electionsAdminCloseNominations.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন বন্ধ করুন'**
  String get electionsAdminCloseNominations;

  /// No description provided for @electionsAdminCloseNominationsHint.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন বন্ধ করলে ভোটার তালিকা হিমায়িত হবে — পরে আর পরিবর্তন হবে না।'**
  String get electionsAdminCloseNominationsHint;

  /// No description provided for @electionsAdminOpenVoting.
  ///
  /// In bn, this message translates to:
  /// **'ভোটগ্রহণ শুরু করুন'**
  String get electionsAdminOpenVoting;

  /// No description provided for @electionsAdminOpenVotingHint.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে একজন অনুমোদিত প্রার্থী থাকতে হবে।'**
  String get electionsAdminOpenVotingHint;

  /// No description provided for @electionsAdminTabulate.
  ///
  /// In bn, this message translates to:
  /// **'ভোট গণনা করুন'**
  String get electionsAdminTabulate;

  /// No description provided for @electionsAdminConfirmResults.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল নিশ্চিত করুন'**
  String get electionsAdminConfirmResults;

  /// No description provided for @electionsAdminConfirmedAt.
  ///
  /// In bn, this message translates to:
  /// **'নিশ্চিত করা হয়েছে: {date}'**
  String electionsAdminConfirmedAt(Object date);

  /// No description provided for @electionsAdminCancelledNote.
  ///
  /// In bn, this message translates to:
  /// **'এই নির্বাচনটি বাতিল করা হয়েছে।'**
  String get electionsAdminCancelledNote;

  /// No description provided for @electionsAdminResultSheet.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল শিট (PDF)'**
  String get electionsAdminResultSheet;

  /// No description provided for @electionsAdminCancel.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get electionsAdminCancel;

  /// No description provided for @electionsAdminNominationsTitle.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন'**
  String get electionsAdminNominationsTitle;

  /// No description provided for @electionsAdminApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get electionsAdminApprove;

  /// No description provided for @electionsAdminReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get electionsAdminReject;

  /// No description provided for @electionsAdminCountsTitle.
  ///
  /// In bn, this message translates to:
  /// **'পদভিত্তিক ভোটের হিসাব'**
  String get electionsAdminCountsTitle;

  /// No description provided for @electionsAdminComplaintsTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনী অভিযোগ'**
  String get electionsAdminComplaintsTitle;

  /// No description provided for @electionsAdminEmptyComplaints.
  ///
  /// In bn, this message translates to:
  /// **'কোনো নির্বাচনী অভিযোগ নেই।'**
  String get electionsAdminEmptyComplaints;

  /// No description provided for @electionsAdminComplaintSubject.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগের বিষয়'**
  String get electionsAdminComplaintSubject;

  /// No description provided for @electionsAdminAgainst.
  ///
  /// In bn, this message translates to:
  /// **'বিরুদ্ধে'**
  String get electionsAdminAgainst;

  /// No description provided for @electionsAdminResolution.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি'**
  String get electionsAdminResolution;

  /// No description provided for @electionsAdminResolve.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্পত্তি করুন'**
  String get electionsAdminResolve;

  /// No description provided for @electionsAdminPost.
  ///
  /// In bn, this message translates to:
  /// **'পদ'**
  String get electionsAdminPost;

  /// No description provided for @electionsAdminFreezeWarning.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন বন্ধ করলে এখনকার যোগ্য সদস্যদের নিয়ে ভোটার তালিকা চিরতরে হিমায়িত হবে। নিশ্চিত?'**
  String get electionsAdminFreezeWarning;

  /// No description provided for @electionsAdminConfirmWarning.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল নিশ্চিত করলে বিজয়ীরা কমিটি রেজিস্ট্রিতে যুক্ত হবেন এবং প্রকাশ্য নোটিশ প্রকাশ হবে। নিশ্চিত?'**
  String get electionsAdminConfirmWarning;

  /// No description provided for @electionsAdminCancelWarning.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন বাতিল করা হলে আর ফিরিয়ে আনা যাবে না। নিশ্চিত?'**
  String get electionsAdminCancelWarning;

  /// No description provided for @electionsAdminPdfError.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল শিট ডাউনলোড করা যায়নি।'**
  String get electionsAdminPdfError;

  /// No description provided for @electionsMemberComplaintTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচনী অভিযোগ'**
  String get electionsMemberComplaintTitle;

  /// No description provided for @electionsMemberAgainstOptional.
  ///
  /// In bn, this message translates to:
  /// **'বিরুদ্ধে (ঐচ্ছিক)'**
  String get electionsMemberAgainstOptional;

  /// No description provided for @electionsMemberComplaintDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get electionsMemberComplaintDetails;

  /// No description provided for @electionsMemberFileComplaint.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ দাখিল করুন'**
  String get electionsMemberFileComplaint;

  /// No description provided for @electionsMemberComplaintFiled.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ দাখিল হয়েছে।'**
  String get electionsMemberComplaintFiled;

  /// No description provided for @electionsWindowsNominationStart.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন শুরু'**
  String get electionsWindowsNominationStart;

  /// No description provided for @electionsWindowsNominationEnd.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন শেষ'**
  String get electionsWindowsNominationEnd;

  /// No description provided for @electionsWindowsVotingStart.
  ///
  /// In bn, this message translates to:
  /// **'ভোট শুরু'**
  String get electionsWindowsVotingStart;

  /// No description provided for @electionsWindowsVotingEnd.
  ///
  /// In bn, this message translates to:
  /// **'ভোট শেষ'**
  String get electionsWindowsVotingEnd;

  /// No description provided for @electionsStatusesDraft.
  ///
  /// In bn, this message translates to:
  /// **'খসড়া'**
  String get electionsStatusesDraft;

  /// No description provided for @electionsStatusesCancelled.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get electionsStatusesCancelled;

  /// No description provided for @electionsPostsPresident.
  ///
  /// In bn, this message translates to:
  /// **'সভাপতি'**
  String get electionsPostsPresident;

  /// No description provided for @electionsPostsVicePresident.
  ///
  /// In bn, this message translates to:
  /// **'সহ-সভাপতি'**
  String get electionsPostsVicePresident;

  /// No description provided for @electionsPostsGeneralSecretary.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ সম্পাদক'**
  String get electionsPostsGeneralSecretary;

  /// No description provided for @electionsPostsJointSecretary.
  ///
  /// In bn, this message translates to:
  /// **'যুগ্ম সম্পাদক'**
  String get electionsPostsJointSecretary;

  /// No description provided for @electionsPostsOrganizingSecretary.
  ///
  /// In bn, this message translates to:
  /// **'সাংগঠনিক সম্পাদক'**
  String get electionsPostsOrganizingSecretary;

  /// No description provided for @electionsPostsTreasurer.
  ///
  /// In bn, this message translates to:
  /// **'কোষাধ্যক্ষ'**
  String get electionsPostsTreasurer;

  /// No description provided for @electionsPostsSportsCultureSecretary.
  ///
  /// In bn, this message translates to:
  /// **'ক্রীড়া ও সাংস্কৃতিক সম্পাদক'**
  String get electionsPostsSportsCultureSecretary;

  /// No description provided for @electionsPostsReligionWelfareSecretary.
  ///
  /// In bn, this message translates to:
  /// **'ধর্মীয় ও সমাজকল্যাণ সম্পাদক'**
  String get electionsPostsReligionWelfareSecretary;

  /// No description provided for @electionsPostsPublicitySecretary.
  ///
  /// In bn, this message translates to:
  /// **'প্রচার সম্পাদক'**
  String get electionsPostsPublicitySecretary;

  /// No description provided for @electionsPostsExecutiveMember.
  ///
  /// In bn, this message translates to:
  /// **'কার্যকরী সদস্য'**
  String get electionsPostsExecutiveMember;

  /// No description provided for @electionsPostsStandingCouncilMember.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী পরিষদ সদস্য'**
  String get electionsPostsStandingCouncilMember;

  /// No description provided for @amendmentsAdminTitle.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র সংশোধনী ট্র্যাকার'**
  String get amendmentsAdminTitle;

  /// No description provided for @amendmentsAdminSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব → যথাযথ নোটিশপ্রাপ্ত সভায় উত্থাপন → ভোট → নতুন সংস্করণ।'**
  String get amendmentsAdminSubtitle;

  /// No description provided for @amendmentsProposedText.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাবিত পাঠ'**
  String get amendmentsProposedText;

  /// No description provided for @amendmentsDissolutionNotice.
  ///
  /// In bn, this message translates to:
  /// **'বিলুপ্তি প্রক্রিয়া আইনগত পরামর্শে ম্যানুয়ালি সম্পন্ন হবে; এই সিস্টেমে স্বয়ংক্রিয় বিলুপ্তি হয় না।'**
  String get amendmentsDissolutionNotice;

  /// No description provided for @amendmentsNoProposals.
  ///
  /// In bn, this message translates to:
  /// **'কোনো প্রস্তাব নেই।'**
  String get amendmentsNoProposals;

  /// No description provided for @amendmentsStatusesAll.
  ///
  /// In bn, this message translates to:
  /// **'সব অবস্থা'**
  String get amendmentsStatusesAll;

  /// No description provided for @amendmentsMajoritySimple.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ সংখ্যাগরিষ্ঠতা'**
  String get amendmentsMajoritySimple;

  /// No description provided for @amendmentsMajorityFourFifths.
  ///
  /// In bn, this message translates to:
  /// **'চার-পঞ্চমাংশ'**
  String get amendmentsMajorityFourFifths;

  /// No description provided for @amendmentsDecisionNote.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তের নোট'**
  String get amendmentsDecisionNote;

  /// No description provided for @amendmentsVersionsTitle.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্রের সংস্করণসমূহ'**
  String get amendmentsVersionsTitle;

  /// No description provided for @amendmentsVersionsAdminHint.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ রেজিস্টার শুধু বাড়ে — সম্পাদনা করা যায় না। নতুন সংস্করণ আসে শুধু গৃহীত সংশোধনী থেকে।'**
  String get amendmentsVersionsAdminHint;

  /// No description provided for @amendmentsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য লোড করা যায়নি।'**
  String get amendmentsLoadError;

  /// No description provided for @amendmentsAdminCreate.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব তৈরি করুন'**
  String get amendmentsAdminCreate;

  /// No description provided for @amendmentsProposedBy.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাবক: {name}'**
  String amendmentsProposedBy(Object name);

  /// No description provided for @amendmentsMeetingRef.
  ///
  /// In bn, this message translates to:
  /// **'সভা: {meeting}'**
  String amendmentsMeetingRef(Object meeting);

  /// No description provided for @amendmentsPickMeeting.
  ///
  /// In bn, this message translates to:
  /// **'সভা নির্বাচন করুন'**
  String get amendmentsPickMeeting;

  /// No description provided for @amendmentsMeetingNotNoticed.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ প্রকাশিত হয়নি'**
  String get amendmentsMeetingNotNoticed;

  /// No description provided for @amendmentsSchedule.
  ///
  /// In bn, this message translates to:
  /// **'সভায় নির্ধারণ করুন'**
  String get amendmentsSchedule;

  /// No description provided for @amendmentsRecordVotes.
  ///
  /// In bn, this message translates to:
  /// **'ভোট রেকর্ড করুন'**
  String get amendmentsRecordVotes;

  /// No description provided for @amendmentsVotesFor.
  ///
  /// In bn, this message translates to:
  /// **'পক্ষে'**
  String get amendmentsVotesFor;

  /// No description provided for @amendmentsVotesAgainst.
  ///
  /// In bn, this message translates to:
  /// **'বিপক্ষে'**
  String get amendmentsVotesAgainst;

  /// No description provided for @amendmentsVotesAbstain.
  ///
  /// In bn, this message translates to:
  /// **'সংযত'**
  String get amendmentsVotesAbstain;

  /// No description provided for @amendmentsVotesLine.
  ///
  /// In bn, this message translates to:
  /// **'ভোট — পক্ষে {votesFor}, বিপক্ষে {against}, সংযত {abstain}'**
  String amendmentsVotesLine(Object votesFor, Object against, Object abstain);

  /// No description provided for @amendmentsDecide.
  ///
  /// In bn, this message translates to:
  /// **'ভোট প্রয়োগ করুন'**
  String get amendmentsDecide;

  /// No description provided for @amendmentsSimpleHint.
  ///
  /// In bn, this message translates to:
  /// **'সাধারণ সংখ্যাগরিষ্ঠতা: পক্ষে > বিপক্ষে এবং পক্ষে অন্তত অর্ধেক + ১।'**
  String get amendmentsSimpleHint;

  /// No description provided for @amendmentsFourFifthsHint.
  ///
  /// In bn, this message translates to:
  /// **'বিলুপ্তি প্রস্তাবে চার-পঞ্চমাংশ লাগবে: পক্ষে অন্যতম (পক্ষে+বিপক্ষে)-এর ৮০%।'**
  String get amendmentsFourFifthsHint;

  /// No description provided for @amendmentsReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get amendmentsReject;

  /// No description provided for @amendmentsRejectReason.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের কারণ'**
  String get amendmentsRejectReason;

  /// No description provided for @amendmentsCertificate.
  ///
  /// In bn, this message translates to:
  /// **'সনদপত্র (PDF)'**
  String get amendmentsCertificate;

  /// No description provided for @amendmentsSeedHint.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্রের প্রথম (v1) পাঠ এখানে যোগ করুন। এরপর নতুন সংস্করণ শুধু গৃহীত সংশোধনী থেকেই তৈরি হবে।'**
  String get amendmentsSeedHint;

  /// No description provided for @amendmentsSeedText.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্রের মূল পাঠ'**
  String get amendmentsSeedText;

  /// No description provided for @amendmentsSeed.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ-১ তৈরি করুন'**
  String get amendmentsSeed;

  /// No description provided for @amendmentsSubmitSuccess.
  ///
  /// In bn, this message translates to:
  /// **'প্রস্তাব সফলভাবে জমা হয়েছে।'**
  String get amendmentsSubmitSuccess;

  /// No description provided for @adminConsoleBulkConfirmYes.
  ///
  /// In bn, this message translates to:
  /// **'হ্যাঁ, অনুমোদন করুন'**
  String get adminConsoleBulkConfirmYes;

  /// No description provided for @adminConsoleBulkConfirmNo.
  ///
  /// In bn, this message translates to:
  /// **'না, ফিরে যান'**
  String get adminConsoleBulkConfirmNo;

  /// No description provided for @adminConsoleBulkSelectAll.
  ///
  /// In bn, this message translates to:
  /// **'সব বেছে নিন'**
  String get adminConsoleBulkSelectAll;

  /// No description provided for @commonPreviousPage.
  ///
  /// In bn, this message translates to:
  /// **'আগের পৃষ্ঠা'**
  String get commonPreviousPage;

  /// No description provided for @commonNextPage.
  ///
  /// In bn, this message translates to:
  /// **'পরের পৃষ্ঠা'**
  String get commonNextPage;

  /// No description provided for @commonLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য আনা যায়নি। আবার চেষ্টা করুন।'**
  String get commonLoadFailed;

  /// No description provided for @commonSaveFailed.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।'**
  String get commonSaveFailed;

  /// No description provided for @profileSecurityTitle.
  ///
  /// In bn, this message translates to:
  /// **'নিরাপত্তা'**
  String get profileSecurityTitle;

  /// No description provided for @profileAccountTitle.
  ///
  /// In bn, this message translates to:
  /// **'আমার সদস্যপদ'**
  String get profileAccountTitle;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In bn, this message translates to:
  /// **'শুভ সকাল'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In bn, this message translates to:
  /// **'শুভ অপরাহ্ন'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In bn, this message translates to:
  /// **'শুভ সন্ধ্যা'**
  String get homeGreetingEvening;

  /// No description provided for @homeMemberIdLabel.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি'**
  String get homeMemberIdLabel;

  /// No description provided for @homeAllPayments.
  ///
  /// In bn, this message translates to:
  /// **'সব পেমেন্ট দেখুন'**
  String get homeAllPayments;

  /// No description provided for @homeDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get homeDetails;

  /// No description provided for @homeTilesTitle.
  ///
  /// In bn, this message translates to:
  /// **'দ্রুত সেবা'**
  String get homeTilesTitle;

  /// No description provided for @homeTilesComplaints.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ / সাহায্য'**
  String get homeTilesComplaints;

  /// No description provided for @homeTilesResolutions.
  ///
  /// In bn, this message translates to:
  /// **'সভার সিদ্ধান্ত'**
  String get homeTilesResolutions;

  /// No description provided for @memberFundTransparencyFiltersTitle.
  ///
  /// In bn, this message translates to:
  /// **'লেনদেন ফিল্টার'**
  String get memberFundTransparencyFiltersTitle;

  /// No description provided for @memberFundTransparencyFiltersShowAdvanced.
  ///
  /// In bn, this message translates to:
  /// **'আরও ফিল্টার'**
  String get memberFundTransparencyFiltersShowAdvanced;

  /// No description provided for @memberFundTransparencyFiltersHideAdvanced.
  ///
  /// In bn, this message translates to:
  /// **'ফিল্টার কমান'**
  String get memberFundTransparencyFiltersHideAdvanced;

  /// No description provided for @memberFundTransparencyReadOnlyNote.
  ///
  /// In bn, this message translates to:
  /// **'শুধু দেখার জন্য — এখানে কিছু পরিবর্তন করা যায় না'**
  String get memberFundTransparencyReadOnlyNote;

  /// No description provided for @memberFundTransparencyVsPrevious.
  ///
  /// In bn, this message translates to:
  /// **'আগের সময়ের তুলনায়'**
  String get memberFundTransparencyVsPrevious;

  /// No description provided for @welfareFundDecisionLetter.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত পত্র (PDF)'**
  String get welfareFundDecisionLetter;

  /// No description provided for @welfareFundLetterError.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত পত্র ডাউনলোড করা যায়নি।'**
  String get welfareFundLetterError;

  /// No description provided for @auditReportsFyLabel.
  ///
  /// In bn, this message translates to:
  /// **'অর্থবছর {fy}'**
  String auditReportsFyLabel(Object fy);

  /// No description provided for @auditReportsPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get auditReportsPublished;

  /// No description provided for @auditReportsNoSummary.
  ///
  /// In bn, this message translates to:
  /// **'সারসংক্ষেপ লেখা হয়নি।'**
  String get auditReportsNoSummary;

  /// No description provided for @auditReportsDownload.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল ডাউনলোড'**
  String get auditReportsDownload;

  /// No description provided for @auditReportsMemberTitle.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক অডিট সারসংক্ষেপ'**
  String get auditReportsMemberTitle;

  /// No description provided for @auditReportsMemberHint.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি প্রকাশিত অডিট রিপোর্টের সারসংক্ষেপ এখানে পাওয়া যায়।'**
  String get auditReportsMemberHint;

  /// No description provided for @auditReportsMemberEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অডিট সারসংক্ষেপ প্রকাশিত হয়নি।'**
  String get auditReportsMemberEmpty;

  /// No description provided for @auditReportsMemberEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি বার্ষিক অডিট প্রকাশ করলে সারসংক্ষেপ ও ফাইল এখানে দেখা যাবে।'**
  String get auditReportsMemberEmptyHint;

  /// No description provided for @auditReportsMemberCount.
  ///
  /// In bn, this message translates to:
  /// **'{count}টি রিপোর্ট'**
  String auditReportsMemberCount(Object count);

  /// No description provided for @auditReportsNoFile.
  ///
  /// In bn, this message translates to:
  /// **'কোনো ফাইল সংযুক্ত নেই'**
  String get auditReportsNoFile;

  /// No description provided for @auditReportsLoadError.
  ///
  /// In bn, this message translates to:
  /// **'অডিট রিপোর্ট লোড করা যায়নি।'**
  String get auditReportsLoadError;

  /// No description provided for @auditReportsDownloadError.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল ডাউনলোড করা যায়নি।'**
  String get auditReportsDownloadError;

  /// No description provided for @welfareActivitiesParticipants.
  ///
  /// In bn, this message translates to:
  /// **'অংশগ্রহণকারী: {count} জন'**
  String welfareActivitiesParticipants(Object count);

  /// No description provided for @welfareActivitiesTypesTraining.
  ///
  /// In bn, this message translates to:
  /// **'প্রশিক্ষণ'**
  String get welfareActivitiesTypesTraining;

  /// No description provided for @welfareActivitiesTypesWelfare.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণমূলক'**
  String get welfareActivitiesTypesWelfare;

  /// No description provided for @welfareActivitiesTypesOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get welfareActivitiesTypesOther;

  /// No description provided for @welfareActivitiesMemberTitle.
  ///
  /// In bn, this message translates to:
  /// **'সাম্প্রতিক কল্যাণমূলক কার্যক্রম'**
  String get welfareActivitiesMemberTitle;

  /// No description provided for @welfareActivitiesMemberHint.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি আয়োজিত সাম্প্রতিক কার্যক্রমসমূহ।'**
  String get welfareActivitiesMemberHint;

  /// No description provided for @memberNeighboursSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা দাগ নম্বর দিয়ে খুঁজুন'**
  String get memberNeighboursSearchPlaceholder;

  /// No description provided for @memberNeighboursNoSearchResults.
  ///
  /// In bn, this message translates to:
  /// **'আপনার খোঁজার সাথে কোনো মালিক মেলেনি।'**
  String get memberNeighboursNoSearchResults;

  /// No description provided for @registrationPropertyTypeOptionsLand.
  ///
  /// In bn, this message translates to:
  /// **'জমি'**
  String get registrationPropertyTypeOptionsLand;

  /// No description provided for @registrationPropertyTypeOptionsHouse.
  ///
  /// In bn, this message translates to:
  /// **'বাড়ি'**
  String get registrationPropertyTypeOptionsHouse;

  /// No description provided for @registrationPropertyTypeOptionsFlat.
  ///
  /// In bn, this message translates to:
  /// **'ফ্ল্যাট'**
  String get registrationPropertyTypeOptionsFlat;

  /// No description provided for @registrationPropertyTypeOptionsPlot.
  ///
  /// In bn, this message translates to:
  /// **'প্লট'**
  String get registrationPropertyTypeOptionsPlot;

  /// No description provided for @registrationPropertyTypeOptionsOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get registrationPropertyTypeOptionsOther;

  /// No description provided for @registrationPropertyOwnershipOptionsSingle.
  ///
  /// In bn, this message translates to:
  /// **'একক'**
  String get registrationPropertyOwnershipOptionsSingle;

  /// No description provided for @registrationPropertyOwnershipOptionsJoint.
  ///
  /// In bn, this message translates to:
  /// **'যৌথ'**
  String get registrationPropertyOwnershipOptionsJoint;

  /// No description provided for @hubMyLandPropertiesTitle.
  ///
  /// In bn, this message translates to:
  /// **'আমার সম্পত্তি'**
  String get hubMyLandPropertiesTitle;

  /// No description provided for @hubMyLandEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো সম্পত্তি যোগ করা হয়নি'**
  String get hubMyLandEmpty;

  /// No description provided for @hubMyLandEmptyHint.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সম্পত্তির আবেদন করে আপনার জমির তথ্য যোগ করুন।'**
  String get hubMyLandEmptyHint;

  /// No description provided for @hubMyLandKhatian.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান নং'**
  String get hubMyLandKhatian;

  /// No description provided for @hubMyLandCoOwners.
  ///
  /// In bn, this message translates to:
  /// **'শরিক'**
  String get hubMyLandCoOwners;

  /// No description provided for @hubMyLandCoOwnersCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} জন'**
  String hubMyLandCoOwnersCount(Object count);

  /// No description provided for @hubMyLandStatusPending.
  ///
  /// In bn, this message translates to:
  /// **'যাচাই চলছে'**
  String get hubMyLandStatusPending;

  /// No description provided for @hubMyLandStatusNeedsDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ নম্বর দরকার'**
  String get hubMyLandStatusNeedsDag;

  /// No description provided for @hubMyLandRequestEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনার অনুরোধ'**
  String get hubMyLandRequestEdit;

  /// No description provided for @hubMyLandDocsTitle.
  ///
  /// In bn, this message translates to:
  /// **'কাগজপত্র'**
  String get hubMyLandDocsTitle;

  /// No description provided for @hubMyLandDocUploaded.
  ///
  /// In bn, this message translates to:
  /// **'জমা আছে'**
  String get hubMyLandDocUploaded;

  /// No description provided for @hubMyLandDocMissing.
  ///
  /// In bn, this message translates to:
  /// **'বাকি'**
  String get hubMyLandDocMissing;

  /// No description provided for @hubMyLandUpload.
  ///
  /// In bn, this message translates to:
  /// **'আপলোড করুন'**
  String get hubMyLandUpload;

  /// No description provided for @hubMyLandDocProperty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি {n}'**
  String hubMyLandDocProperty(Object n);

  /// No description provided for @hubMyLandPropertyLabel.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি {n}'**
  String hubMyLandPropertyLabel(Object n);

  /// No description provided for @hubComplaintsHelp.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ / সাহায্য'**
  String get hubComplaintsHelp;

  /// No description provided for @hubMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও'**
  String get hubMore;

  /// No description provided for @hubElectionActive.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচন চলছে'**
  String get hubElectionActive;

  /// No description provided for @hubElectionNominationsClose.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন জমার শেষ তারিখ: {date}'**
  String hubElectionNominationsClose(Object date);

  /// No description provided for @hubElectionVotingClose.
  ///
  /// In bn, this message translates to:
  /// **'ভোট গ্রহণের শেষ তারিখ: {date}'**
  String hubElectionVotingClose(Object date);

  /// No description provided for @hubElectionViewDetails.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত দেখুন'**
  String get hubElectionViewDetails;

  /// No description provided for @hubTileDescNotices.
  ///
  /// In bn, this message translates to:
  /// **'সমিতির সর্বশেষ ঘোষণা'**
  String get hubTileDescNotices;

  /// No description provided for @hubTileDescEvents.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন সভা ও অনুষ্ঠান'**
  String get hubTileDescEvents;

  /// No description provided for @hubTileDescResolutionBook.
  ///
  /// In bn, this message translates to:
  /// **'সভার সিদ্ধান্ত ও উপস্থিতি'**
  String get hubTileDescResolutionBook;

  /// No description provided for @hubTileDescAccounts.
  ///
  /// In bn, this message translates to:
  /// **'সমিতির আয়-ব্যয়ের প্রকাশিত হিসাব'**
  String get hubTileDescAccounts;

  /// No description provided for @hubTileDescRoadmap.
  ///
  /// In bn, this message translates to:
  /// **'সমিতির উন্নয়ন পরিকল্পনা'**
  String get hubTileDescRoadmap;

  /// No description provided for @hubTileDescCommitteeRegistry.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির সদস্যদের তালিকা'**
  String get hubTileDescCommitteeRegistry;

  /// No description provided for @hubTileDescElections.
  ///
  /// In bn, this message translates to:
  /// **'মনোনয়ন ও ভোট দিন'**
  String get hubTileDescElections;

  /// No description provided for @hubTileDescWelfareFund.
  ///
  /// In bn, this message translates to:
  /// **'সহায়তার জন্য আবেদন করুন'**
  String get hubTileDescWelfareFund;

  /// No description provided for @hubTileDescComplaints.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগ জানান ও অবস্থা দেখুন'**
  String get hubTileDescComplaints;

  /// No description provided for @hubTileDescLandProtection.
  ///
  /// In bn, this message translates to:
  /// **'জমি দখল বা ক্ষতির খবর দিন'**
  String get hubTileDescLandProtection;

  /// No description provided for @hubTileDescServiceStandard.
  ///
  /// In bn, this message translates to:
  /// **'কোন সেবা কত দিনে পাবেন'**
  String get hubTileDescServiceStandard;

  /// No description provided for @hubTileDescEmergencyHelp.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি যোগাযোগের নম্বর'**
  String get hubTileDescEmergencyHelp;

  /// No description provided for @hubTileDescPetitions.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের সম্মিলিত আবেদন'**
  String get hubTileDescPetitions;

  /// No description provided for @hubTileDescAmendments.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র সংশোধনের প্রস্তাব'**
  String get hubTileDescAmendments;

  /// No description provided for @hubTileDescNeighbours.
  ///
  /// In bn, this message translates to:
  /// **'পাশের দাগের মালিকদের তথ্য'**
  String get hubTileDescNeighbours;

  /// No description provided for @hubTileDescPlotMap.
  ///
  /// In bn, this message translates to:
  /// **'ম্যাপে আপনার প্লটের সীমানা দেখুন'**
  String get hubTileDescPlotMap;

  /// No description provided for @plotMapValidationAreaExceeds.
  ///
  /// In bn, this message translates to:
  /// **'আঁকা এলাকা আপনার ঘোষিত জমির পরিমাণের চেয়ে বেশি। এটি বেশি হতে পারবে না - আউটলাইনটি ছোট করুন।'**
  String get plotMapValidationAreaExceeds;

  /// No description provided for @memberOtherFeesTitle.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য ফি'**
  String get memberOtherFeesTitle;

  /// No description provided for @memberOtherFeesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ভর্তি ফি, পিকনিক ফি, উন্নয়ন ফি, অনুদানসহ সব অ-কিস্তি ফি এক জায়গায় পরিশোধ করুন।'**
  String get memberOtherFeesSubtitle;

  /// No description provided for @memberOtherFeesTypeLabel.
  ///
  /// In bn, this message translates to:
  /// **'ফি-র ধরন'**
  String get memberOtherFeesTypeLabel;

  /// No description provided for @memberOtherFeesPaidSuffix.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get memberOtherFeesPaidSuffix;

  /// No description provided for @memberOtherFeesAlreadyPaid.
  ///
  /// In bn, this message translates to:
  /// **'{type} ইতিমধ্যে পরিশোধিত - আর পরিশোধের প্রয়োজন নেই।'**
  String memberOtherFeesAlreadyPaid(Object type);

  /// No description provided for @memberOtherFeesAmountLabel.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণ'**
  String get memberOtherFeesAmountLabel;

  /// No description provided for @memberOtherFeesAmountInvalid.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যের বেশি সঠিক পরিমাণ লিখুন।'**
  String get memberOtherFeesAmountInvalid;

  /// No description provided for @memberOtherFeesNoTypes.
  ///
  /// In bn, this message translates to:
  /// **'এখন পরিশোধ করার মতো কোনো ফি নেই।'**
  String get memberOtherFeesNoTypes;

  /// No description provided for @memberOtherFeesFixedAmountHint.
  ///
  /// In bn, this message translates to:
  /// **'পরিমাণটি কমিটি নির্ধারিত হার অনুযায়ী স্থির - পরিবর্তন করা যাবে না।'**
  String get memberOtherFeesFixedAmountHint;

  /// No description provided for @memberOtherFeesVariableAmountHint.
  ///
  /// In bn, this message translates to:
  /// **'আপনি যে পরিমাণ পরিশোধ করছেন তা লিখুন (শূন্যের বেশি হতে হবে)।'**
  String get memberOtherFeesVariableAmountHint;

  /// No description provided for @memberOtherFeesNoteLabel.
  ///
  /// In bn, this message translates to:
  /// **'নোট / উদ্দেশ্য (ঐচ্ছিক)'**
  String get memberOtherFeesNoteLabel;

  /// No description provided for @memberOtherFeesSaveSuccess.
  ///
  /// In bn, this message translates to:
  /// **'৳ {total} পরিশোধ রেকর্ড হয়েছে। ধন্যবাদ!'**
  String memberOtherFeesSaveSuccess(Object total);

  /// No description provided for @memberOtherFeesHistoryTitle.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধের ইতিহাস'**
  String get memberOtherFeesHistoryTitle;

  /// No description provided for @memberOtherFeesFilterAll.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get memberOtherFeesFilterAll;

  /// No description provided for @memberOtherFeesFilterApply.
  ///
  /// In bn, this message translates to:
  /// **'প্রয়োগ'**
  String get memberOtherFeesFilterApply;

  /// No description provided for @memberOtherFeesFilterReset.
  ///
  /// In bn, this message translates to:
  /// **'রিসেট'**
  String get memberOtherFeesFilterReset;

  /// No description provided for @memberOtherFeesSummaryTotal.
  ///
  /// In bn, this message translates to:
  /// **'মোট পরিশোধ'**
  String get memberOtherFeesSummaryTotal;

  /// No description provided for @memberOtherFeesDetailsHeads.
  ///
  /// In bn, this message translates to:
  /// **'+{n} অতিরিক্ত সদস্য'**
  String memberOtherFeesDetailsHeads(Object n);

  /// No description provided for @memberOtherFeesDetailsAdmission.
  ///
  /// In bn, this message translates to:
  /// **'নিবন্ধনের সময় রেকর্ড হয়েছে'**
  String get memberOtherFeesDetailsAdmission;

  /// No description provided for @memberOtherFeesEmptyState.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো অন্যান্য ফি-র পরিশোধ নেই।'**
  String get memberOtherFeesEmptyState;

  /// No description provided for @memberOtherFeesEmptyStateFiltered.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচিত ফিল্টারের সাথে কোনো পরিশোধ মেলেনি।'**
  String get memberOtherFeesEmptyStateFiltered;

  /// No description provided for @memberOtherFeesPrevPage.
  ///
  /// In bn, this message translates to:
  /// **'পূর্ববর্তী'**
  String get memberOtherFeesPrevPage;

  /// No description provided for @memberOtherFeesNextPage.
  ///
  /// In bn, this message translates to:
  /// **'পরবর্তী'**
  String get memberOtherFeesNextPage;

  /// No description provided for @memberOtherFeesMethodsCash.
  ///
  /// In bn, this message translates to:
  /// **'নগদ'**
  String get memberOtherFeesMethodsCash;

  /// No description provided for @memberOtherFeesMethodsBKash.
  ///
  /// In bn, this message translates to:
  /// **'বিকাশ'**
  String get memberOtherFeesMethodsBKash;

  /// No description provided for @memberOtherFeesMethodsNagad.
  ///
  /// In bn, this message translates to:
  /// **'নগদ (Nagad)'**
  String get memberOtherFeesMethodsNagad;

  /// No description provided for @memberOtherFeesMethodsBankTransfer.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক ট্রান্সফার'**
  String get memberOtherFeesMethodsBankTransfer;

  /// No description provided for @memberOtherFeesMethodsOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get memberOtherFeesMethodsOther;

  /// No description provided for @membershipGovEventsDocumentsUploaded.
  ///
  /// In bn, this message translates to:
  /// **'কাগজ জমা দেওয়া হয়েছে'**
  String get membershipGovEventsDocumentsUploaded;

  /// No description provided for @membershipReviewDocumentProvided.
  ///
  /// In bn, this message translates to:
  /// **'দেওয়া হয়েছে'**
  String get membershipReviewDocumentProvided;

  /// No description provided for @membershipReviewApproveConfirmTitle.
  ///
  /// In bn, this message translates to:
  /// **'আবেদন অনুমোদন করবেন?'**
  String get membershipReviewApproveConfirmTitle;

  /// No description provided for @membershipReviewApproveConfirmMessage.
  ///
  /// In bn, this message translates to:
  /// **'{name} (আবেদন নম্বর {no}) সাধারণ সদস্য হিসেবে অনুমোদিত হবেন।'**
  String membershipReviewApproveConfirmMessage(Object name, Object no);

  /// No description provided for @membershipGovernanceDecideTitle.
  ///
  /// In bn, this message translates to:
  /// **'{action} করবেন?'**
  String membershipGovernanceDecideTitle(Object action);

  /// No description provided for @membershipGovernanceDecideMessage.
  ///
  /// In bn, this message translates to:
  /// **'{member}-এর আবেদনের এই সিদ্ধান্ত পরে আর বদলানো যাবে না।'**
  String membershipGovernanceDecideMessage(Object member);

  /// No description provided for @membershipGovernanceActionsNoticeNoEmail.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ নথিভুক্ত হয়েছে, কিন্তু ইমেইল পাঠানো যায়নি। সদস্যকে অন্যভাবে জানান।'**
  String get membershipGovernanceActionsNoticeNoEmail;

  /// No description provided for @membershipGovernanceActionsTerminateConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই সদস্যের বহিষ্কার নিশ্চিত করতে চান? সিদ্ধান্তটি নথিতে থাকবে, সদস্যকে ইমেইলে জানানো হবে এবং তিনি আপিল করতে পারবেন।'**
  String get membershipGovernanceActionsTerminateConfirm;

  /// No description provided for @membershipGovernanceActionsNoticeConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{member}-কে ইমেইলে লিখিত নোটিশ পাঠানো হবে এবং জবাব দেওয়ার সময় গণনা শুরু হবে।'**
  String membershipGovernanceActionsNoticeConfirm(Object member);

  /// No description provided for @membershipGovernanceActionsConfirmTerminate.
  ///
  /// In bn, this message translates to:
  /// **'বহিষ্কার নিশ্চিত'**
  String get membershipGovernanceActionsConfirmTerminate;

  /// No description provided for @membershipGovernanceActionsDropConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{member}-এর বিরুদ্ধে পদক্ষেপটি বন্ধ হবে এবং সদস্যকে ইমেইলে জানানো হবে।'**
  String membershipGovernanceActionsDropConfirm(Object member);

  /// No description provided for @membershipGovernanceActionsCancelConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{member}-এর বিরুদ্ধে খসড়া পদক্ষেপটি বাতিল হবে। এটি আর ফেরানো যাবে না।'**
  String membershipGovernanceActionsCancelConfirm(Object member);

  /// No description provided for @membershipGovernanceCorrectionsApplyConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{member}-এর অনুরোধটি প্রয়োগ করা হয়েছে বলে চিহ্নিত হবে। সদস্যের তথ্য নিজে থেকে বদলাবে না।'**
  String membershipGovernanceCorrectionsApplyConfirm(Object member);

  /// No description provided for @adminFinanceManagementErrorsSecondApproverSame.
  ///
  /// In bn, this message translates to:
  /// **'প্রথম অনুমোদনকারী দ্বিতীয় অনুমোদন দিতে পারেন না — কমিটির অন্য একজন সদস্যকে অনুমোদন দিতে হবে।'**
  String get adminFinanceManagementErrorsSecondApproverSame;

  /// No description provided for @paymentAccountsFormQrNotKept.
  ///
  /// In bn, this message translates to:
  /// **'অ্যাকাউন্ট সংরক্ষিত হয়েছে, কিন্তু সার্ভার QR ছবিটি যুক্ত করেনি।'**
  String get paymentAccountsFormQrNotKept;

  /// No description provided for @paymentAccountsErrorsAccountNumberLength.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব নম্বর ৬ থেকে ২৪ সংখ্যার হতে হবে।'**
  String get paymentAccountsErrorsAccountNumberLength;

  /// No description provided for @memberFeesTypesInstallmentLabel.
  ///
  /// In bn, this message translates to:
  /// **'কিস্তি ফি'**
  String get memberFeesTypesInstallmentLabel;

  /// No description provided for @memberFeesTypesPicnicLabel.
  ///
  /// In bn, this message translates to:
  /// **'পিকনিক ফি'**
  String get memberFeesTypesPicnicLabel;

  /// No description provided for @memberFeesTypesMaintenanceLabel.
  ///
  /// In bn, this message translates to:
  /// **'রক্ষণাবেক্ষণ ফি'**
  String get memberFeesTypesMaintenanceLabel;

  /// No description provided for @memberFeesTypesDevelopmentLabel.
  ///
  /// In bn, this message translates to:
  /// **'উন্নয়ন ফি'**
  String get memberFeesTypesDevelopmentLabel;

  /// No description provided for @memberFeesTypesDonationLabel.
  ///
  /// In bn, this message translates to:
  /// **'অনুদান'**
  String get memberFeesTypesDonationLabel;

  /// No description provided for @memberFeesTypesExtraLabel.
  ///
  /// In bn, this message translates to:
  /// **'অতিরিক্ত ফি'**
  String get memberFeesTypesExtraLabel;

  /// No description provided for @plotBoundariesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের আঁকা প্লট সীমানা পর্যালোচনা করুন'**
  String get plotBoundariesSubtitle;

  /// No description provided for @plotBoundariesDisputesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'একটির উপর আরেকটি পড়া সীমানার মতবিরোধ'**
  String get plotBoundariesDisputesSubtitle;

  /// No description provided for @plotBoundariesTabQueue.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনার তালিকা'**
  String get plotBoundariesTabQueue;

  /// No description provided for @plotBoundariesTabDisputes.
  ///
  /// In bn, this message translates to:
  /// **'মতবিরোধ'**
  String get plotBoundariesTabDisputes;

  /// No description provided for @plotBoundariesSearch.
  ///
  /// In bn, this message translates to:
  /// **'দাগ বা সদস্যের নাম দিয়ে খুঁজুন'**
  String get plotBoundariesSearch;

  /// No description provided for @plotBoundariesCount.
  ///
  /// In bn, this message translates to:
  /// **'{count} টি পাওয়া গেছে'**
  String plotBoundariesCount(String count);

  /// No description provided for @plotBoundariesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো সীমানা পাওয়া যায়নি।'**
  String get plotBoundariesEmpty;

  /// No description provided for @plotBoundariesLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা লোড করা যায়নি।'**
  String get plotBoundariesLoadFailed;

  /// No description provided for @plotBoundariesVersionNo.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ {version}'**
  String plotBoundariesVersionNo(String version);

  /// No description provided for @plotBoundariesSqm.
  ///
  /// In bn, this message translates to:
  /// **'{area} বর্গমিটার'**
  String plotBoundariesSqm(String area);

  /// No description provided for @plotBoundariesBackToList.
  ///
  /// In bn, this message translates to:
  /// **'তালিকায় ফিরুন'**
  String get plotBoundariesBackToList;

  /// No description provided for @plotBoundariesPreviewTitle.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা'**
  String get plotBoundariesPreviewTitle;

  /// No description provided for @plotBoundariesNoGeometry.
  ///
  /// In bn, this message translates to:
  /// **'এই সীমানার জন্য এখনো কোনো আকৃতি আঁকা হয়নি।'**
  String get plotBoundariesNoGeometry;

  /// No description provided for @plotBoundariesPendingNotice.
  ///
  /// In bn, this message translates to:
  /// **'একটি সদস্যের জমা যাচাইয়ের অপেক্ষায় আছে; সিদ্ধান্তের আগ পর্যন্ত অনুমোদিত সীমানা অন্যদের কাছে প্রদর্শিত থাকবে।'**
  String get plotBoundariesPendingNotice;

  /// No description provided for @plotBoundariesRejectionNote.
  ///
  /// In bn, this message translates to:
  /// **'বাতিলের নোট'**
  String get plotBoundariesRejectionNote;

  /// No description provided for @plotBoundariesDeletedReason.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলার কারণ'**
  String get plotBoundariesDeletedReason;

  /// No description provided for @plotBoundariesMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get plotBoundariesMember;

  /// No description provided for @plotBoundariesKhatian.
  ///
  /// In bn, this message translates to:
  /// **'খতিয়ান'**
  String get plotBoundariesKhatian;

  /// No description provided for @plotBoundariesDag.
  ///
  /// In bn, this message translates to:
  /// **'দাগ'**
  String get plotBoundariesDag;

  /// No description provided for @plotBoundariesProperty.
  ///
  /// In bn, this message translates to:
  /// **'প্রপার্টি'**
  String get plotBoundariesProperty;

  /// No description provided for @plotBoundariesRsMatch.
  ///
  /// In bn, this message translates to:
  /// **'RS দাগ মিল'**
  String get plotBoundariesRsMatch;

  /// No description provided for @plotBoundariesRsMatchValue.
  ///
  /// In bn, this message translates to:
  /// **'RS দাগ নং {dag} · {percent}% মিল'**
  String plotBoundariesRsMatchValue(String dag, String percent);

  /// No description provided for @plotBoundariesRsNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'কোনো RS দাগের সাথে এই আকৃতি মিলছে না'**
  String get plotBoundariesRsNoMatch;

  /// No description provided for @plotBoundariesApprove.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদন'**
  String get plotBoundariesApprove;

  /// No description provided for @plotBoundariesReject.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করুন'**
  String get plotBoundariesReject;

  /// No description provided for @plotBoundariesAdd.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা যোগ করুন'**
  String get plotBoundariesAdd;

  /// No description provided for @plotBoundariesEdit.
  ///
  /// In bn, this message translates to:
  /// **'আকার সম্পাদনা'**
  String get plotBoundariesEdit;

  /// No description provided for @plotBoundariesDelete.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা মুছুন'**
  String get plotBoundariesDelete;

  /// No description provided for @plotBoundariesVersions.
  ///
  /// In bn, this message translates to:
  /// **'সংস্করণ ইতিহাস'**
  String get plotBoundariesVersions;

  /// No description provided for @plotBoundariesVersionsEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এখনো কোনো সংস্করণ নেই।'**
  String get plotBoundariesVersionsEmpty;

  /// No description provided for @plotBoundariesEvidence.
  ///
  /// In bn, this message translates to:
  /// **'প্রমাণ ডাউনলোড'**
  String get plotBoundariesEvidence;

  /// No description provided for @plotBoundariesChangeCreate.
  ///
  /// In bn, this message translates to:
  /// **'নতুন আঁকা'**
  String get plotBoundariesChangeCreate;

  /// No description provided for @plotBoundariesChangeEdit.
  ///
  /// In bn, this message translates to:
  /// **'সম্পাদনা'**
  String get plotBoundariesChangeEdit;

  /// No description provided for @plotBoundariesChangeDelete.
  ///
  /// In bn, this message translates to:
  /// **'মুছে ফেলা'**
  String get plotBoundariesChangeDelete;

  /// No description provided for @plotBoundariesByAdmin.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি #{id}'**
  String plotBoundariesByAdmin(String id);

  /// No description provided for @plotBoundariesByMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য #{id}'**
  String plotBoundariesByMember(String id);

  /// No description provided for @plotBoundariesNoteOptional.
  ///
  /// In bn, this message translates to:
  /// **'নোট (ঐচ্ছিক)'**
  String get plotBoundariesNoteOptional;

  /// No description provided for @plotBoundariesNoteRequired.
  ///
  /// In bn, this message translates to:
  /// **'নোট (আবশ্যক)'**
  String get plotBoundariesNoteRequired;

  /// No description provided for @plotBoundariesNoteNeeded.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করতে নোট দেওয়া আবশ্যক।'**
  String get plotBoundariesNoteNeeded;

  /// No description provided for @plotBoundariesNoteShort.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে ৫ অক্ষরের নোট লিখুন।'**
  String get plotBoundariesNoteShort;

  /// No description provided for @plotBoundariesReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'কারণ (আবশ্যক)'**
  String get plotBoundariesReasonRequired;

  /// No description provided for @plotBoundariesReasonShort.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে ৩ অক্ষরের কারণ লিখুন।'**
  String get plotBoundariesReasonShort;

  /// No description provided for @plotBoundariesDeleteWarning.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য সাথে সাথে এই সীমানা আর দেখতে পাবেন না, তবে প্রমাণ হিসেবে সংস্করণ ইতিহাস থেকে যাবে।'**
  String get plotBoundariesDeleteWarning;

  /// No description provided for @plotBoundariesApproved.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা অনুমোদিত হয়েছে।'**
  String get plotBoundariesApproved;

  /// No description provided for @plotBoundariesRejected.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা বাতিল করা হয়েছে।'**
  String get plotBoundariesRejected;

  /// No description provided for @plotBoundariesDeleted.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা মুছে ফেলা হয়েছে।'**
  String get plotBoundariesDeleted;

  /// No description provided for @plotBoundariesSaved.
  ///
  /// In bn, this message translates to:
  /// **'সীমানা সংরক্ষিত হয়েছে।'**
  String get plotBoundariesSaved;

  /// No description provided for @plotBoundariesDisputeClosed.
  ///
  /// In bn, this message translates to:
  /// **'মতবিরোধের সিদ্ধান্ত সংরক্ষিত হয়েছে।'**
  String get plotBoundariesDisputeClosed;

  /// No description provided for @plotBoundariesActionFailed.
  ///
  /// In bn, this message translates to:
  /// **'কাজটি সম্পন্ন করা যায়নি। আবার চেষ্টা করুন।'**
  String get plotBoundariesActionFailed;

  /// No description provided for @plotBoundariesForbidden.
  ///
  /// In bn, this message translates to:
  /// **'এই কাজের অনুমতি আপনার নেই।'**
  String get plotBoundariesForbidden;

  /// No description provided for @plotBoundariesNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই সীমানা, সদস্য বা প্রপার্টি পাওয়া যায়নি।'**
  String get plotBoundariesNotFound;

  /// No description provided for @plotBoundariesAlreadyDecided.
  ///
  /// In bn, this message translates to:
  /// **'অন্য কেউ এর মধ্যে সিদ্ধান্ত নিয়েছেন। তালিকা নতুন করে আনা হয়েছে।'**
  String get plotBoundariesAlreadyDecided;

  /// No description provided for @plotBoundariesWrongProperty.
  ///
  /// In bn, this message translates to:
  /// **'প্রপার্টিটি এই সদস্যের নয়।'**
  String get plotBoundariesWrongProperty;

  /// No description provided for @plotBoundariesOverlapConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই আকারটি অনুমোদিত সীমানার উপর পড়েছে। সংরক্ষণ করে মতবিরোধ খুলতে নিচে নিশ্চিত করুন।'**
  String get plotBoundariesOverlapConfirm;

  /// No description provided for @plotBoundariesOverlapAccept.
  ///
  /// In bn, this message translates to:
  /// **'তবুও সংরক্ষণ করে মতবিরোধ খুলুন'**
  String get plotBoundariesOverlapAccept;

  /// No description provided for @plotBoundariesOverlapArea.
  ///
  /// In bn, this message translates to:
  /// **'একটির উপর আরেকটি'**
  String get plotBoundariesOverlapArea;

  /// No description provided for @plotBoundariesMemberId.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য আইডি (নম্বর)'**
  String get plotBoundariesMemberId;

  /// No description provided for @plotBoundariesPropertyId.
  ///
  /// In bn, this message translates to:
  /// **'প্রপার্টি আইডি (নম্বর)'**
  String get plotBoundariesPropertyId;

  /// No description provided for @plotBoundariesDrawHint.
  ///
  /// In bn, this message translates to:
  /// **'পয়েন্ট বসাতে ম্যাপে ট্যাপ করুন, সরাতে টানুন, মুছতে চেপে ধরে রাখুন।'**
  String get plotBoundariesDrawHint;

  /// No description provided for @plotBoundariesDrawAgain.
  ///
  /// In bn, this message translates to:
  /// **'আবার আঁকুন'**
  String get plotBoundariesDrawAgain;

  /// No description provided for @plotBoundariesDisputesEmpty.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো মতবিরোধ নেই।'**
  String get plotBoundariesDisputesEmpty;

  /// No description provided for @plotBoundariesDisputeOpen.
  ///
  /// In bn, this message translates to:
  /// **'খোলা'**
  String get plotBoundariesDisputeOpen;

  /// No description provided for @plotBoundariesDisputeResolved.
  ///
  /// In bn, this message translates to:
  /// **'মীমাংসা হয়েছে'**
  String get plotBoundariesDisputeResolved;

  /// No description provided for @plotBoundariesDisputeDismissed.
  ///
  /// In bn, this message translates to:
  /// **'উপেক্ষা করা হয়েছে'**
  String get plotBoundariesDisputeDismissed;

  /// No description provided for @plotBoundariesResolve.
  ///
  /// In bn, this message translates to:
  /// **'মীমাংসা করুন'**
  String get plotBoundariesResolve;

  /// No description provided for @plotBoundariesDismiss.
  ///
  /// In bn, this message translates to:
  /// **'উপেক্ষা করুন'**
  String get plotBoundariesDismiss;

  /// No description provided for @plotBoundariesResolutionNote.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত'**
  String get plotBoundariesResolutionNote;

  /// No description provided for @complaintsAdminAssigneeNotFound.
  ///
  /// In bn, this message translates to:
  /// **'এই আইডির কোনো অ্যাডমিন পাওয়া যায়নি। আইডিটি আবার দেখে নিন।'**
  String get complaintsAdminAssigneeNotFound;

  /// No description provided for @complaintsAdminAssigneeAccused.
  ///
  /// In bn, this message translates to:
  /// **'যাঁর বিরুদ্ধে অভিযোগ, তাঁকে এই দায়িত্ব দেওয়া যাবে না।'**
  String get complaintsAdminAssigneeAccused;

  /// No description provided for @complaintsAdminResolveWarning.
  ///
  /// In bn, this message translates to:
  /// **'অভিযোগকারী এই লেখা দেখতে পাবেন। নিষ্পত্তির পর আর আপডেট পাঠানো যাবে না।'**
  String get complaintsAdminResolveWarning;

  /// No description provided for @complaintsAdminCloseWarning.
  ///
  /// In bn, this message translates to:
  /// **'বন্ধ করলে অভিযোগটি আর চালু করা যাবে না। বন্ধ করবেন?'**
  String get complaintsAdminCloseWarning;

  /// No description provided for @electionsAdminDecisionWarning.
  ///
  /// In bn, this message translates to:
  /// **'এই সিদ্ধান্ত পরে আর বদলানো যাবে না।'**
  String get electionsAdminDecisionWarning;

  /// No description provided for @electionsAdminStepWarning.
  ///
  /// In bn, this message translates to:
  /// **'এই ধাপ শুরু হলে আগের ধাপে আর ফেরা যাবে না। নিশ্চিত?'**
  String get electionsAdminStepWarning;

  /// No description provided for @electionsAdminTabulateWarning.
  ///
  /// In bn, this message translates to:
  /// **'গণনা শুরু করলে ভোটগ্রহণ তখনই শেষ হবে, আর কেউ ভোট দিতে পারবেন না। নিশ্চিত?'**
  String get electionsAdminTabulateWarning;

  /// No description provided for @amendmentsMeetingsUnavailable.
  ///
  /// In bn, this message translates to:
  /// **'সভার তালিকা আনা যায়নি বা কোনো সভা নেই। পাতাটি টেনে নতুন করে দেখুন।'**
  String get amendmentsMeetingsUnavailable;

  /// No description provided for @amendmentsDecideWarning.
  ///
  /// In bn, this message translates to:
  /// **'ভোটে পাস হলে সঙ্গে সঙ্গে গঠনতন্ত্রের নতুন সংস্করণ হবে ও নোটিশ প্রকাশ হবে। পরে আর ফেরানো যাবে না।'**
  String get amendmentsDecideWarning;

  /// No description provided for @amendmentsRejectWarning.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল করা প্রস্তাব আর চালু করা যাবে না।'**
  String get amendmentsRejectWarning;

  /// No description provided for @registersRetry.
  ///
  /// In bn, this message translates to:
  /// **'আবার চেষ্টা করুন'**
  String get registersRetry;

  /// No description provided for @registersLoadFailed.
  ///
  /// In bn, this message translates to:
  /// **'তথ্য আনা যায়নি। আবার চেষ্টা করুন।'**
  String get registersLoadFailed;

  /// No description provided for @registersRequired.
  ///
  /// In bn, this message translates to:
  /// **'এই ঘরটি পূরণ করুন'**
  String get registersRequired;

  /// No description provided for @registersSaved.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষিত হয়েছে'**
  String get registersSaved;

  /// No description provided for @registersReasonLabel.
  ///
  /// In bn, this message translates to:
  /// **'কারণ'**
  String get registersReasonLabel;

  /// No description provided for @registersAssetTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ রেজিস্টার'**
  String get registersAssetTitle;

  /// No description provided for @registersAssetSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সোসাইটির সকল স্থাবর/অস্থাবর সম্পদের হিসাব।'**
  String get registersAssetSubtitle;

  /// No description provided for @registersAssetPdf.
  ///
  /// In bn, this message translates to:
  /// **'রেজিস্টার (PDF)'**
  String get registersAssetPdf;

  /// No description provided for @registersAssetAdd.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সম্পদ'**
  String get registersAssetAdd;

  /// No description provided for @registersAssetAddTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ যোগ করুন'**
  String get registersAssetAddTitle;

  /// No description provided for @registersAssetEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ সম্পাদনা'**
  String get registersAssetEditTitle;

  /// No description provided for @registersAssetSearch.
  ///
  /// In bn, this message translates to:
  /// **'নাম/কোড/খাত দিয়ে খুঁজুন…'**
  String get registersAssetSearch;

  /// No description provided for @registersAssetIncludeInactive.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল সম্পদও দেখান'**
  String get registersAssetIncludeInactive;

  /// No description provided for @registersAssetEmpty.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ রেজিস্টার খালি।'**
  String get registersAssetEmpty;

  /// No description provided for @registersAssetCode.
  ///
  /// In bn, this message translates to:
  /// **'কোড'**
  String get registersAssetCode;

  /// No description provided for @registersAssetName.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদের নাম'**
  String get registersAssetName;

  /// No description provided for @registersAssetCategory.
  ///
  /// In bn, this message translates to:
  /// **'খাত'**
  String get registersAssetCategory;

  /// No description provided for @registersAssetAcquired.
  ///
  /// In bn, this message translates to:
  /// **'অর্জনের তারিখ'**
  String get registersAssetAcquired;

  /// No description provided for @registersAssetValue.
  ///
  /// In bn, this message translates to:
  /// **'মূল্য (টাকা)'**
  String get registersAssetValue;

  /// No description provided for @registersAssetCondition.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get registersAssetCondition;

  /// No description provided for @registersAssetInactive.
  ///
  /// In bn, this message translates to:
  /// **'বাতিল'**
  String get registersAssetInactive;

  /// No description provided for @registersAssetLocation.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থান'**
  String get registersAssetLocation;

  /// No description provided for @registersAssetDescription.
  ///
  /// In bn, this message translates to:
  /// **'বিবরণ'**
  String get registersAssetDescription;

  /// No description provided for @registersAssetDeactivateReason.
  ///
  /// In bn, this message translates to:
  /// **'রেজিস্টার থেকে বাদ দেওয়ার কারণ:'**
  String get registersAssetDeactivateReason;

  /// No description provided for @registersAssetLoadError.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদ লোড করা যায়নি।'**
  String get registersAssetLoadError;

  /// No description provided for @registersAssetFormSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'সম্পদের সঠিক তথ্য পূরণ করুন।'**
  String get registersAssetFormSubtitle;

  /// No description provided for @registersAssetValueInvalid.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক মূল্য লিখুন'**
  String get registersAssetValueInvalid;

  /// No description provided for @registersConditionGood.
  ///
  /// In bn, this message translates to:
  /// **'ভালো'**
  String get registersConditionGood;

  /// No description provided for @registersConditionFair.
  ///
  /// In bn, this message translates to:
  /// **'মোটামুটি'**
  String get registersConditionFair;

  /// No description provided for @registersConditionPoor.
  ///
  /// In bn, this message translates to:
  /// **'নষ্টপ্রায়'**
  String get registersConditionPoor;

  /// No description provided for @registersConditionLost.
  ///
  /// In bn, this message translates to:
  /// **'হারানো'**
  String get registersConditionLost;

  /// No description provided for @registersActTitle.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণমূলক কার্যক্রম'**
  String get registersActTitle;

  /// No description provided for @registersActSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'প্রশিক্ষণ, কল্যাণ ও অন্যান্য কার্যক্রমের রেকর্ড।'**
  String get registersActSubtitle;

  /// No description provided for @registersActPdf.
  ///
  /// In bn, this message translates to:
  /// **'তালিকা (PDF)'**
  String get registersActPdf;

  /// No description provided for @registersActAdd.
  ///
  /// In bn, this message translates to:
  /// **'নতুন কার্যক্রম'**
  String get registersActAdd;

  /// No description provided for @registersActAddTitle.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম যোগ করুন'**
  String get registersActAddTitle;

  /// No description provided for @registersActEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম সম্পাদনা'**
  String get registersActEditTitle;

  /// No description provided for @registersActFormHint.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রমের তথ্য কল্যাণমূলক রেকর্ডে দেখা যাবে।'**
  String get registersActFormHint;

  /// No description provided for @registersActAllTypes.
  ///
  /// In bn, this message translates to:
  /// **'সব ধরন'**
  String get registersActAllTypes;

  /// No description provided for @registersActType.
  ///
  /// In bn, this message translates to:
  /// **'ধরন'**
  String get registersActType;

  /// No description provided for @registersActTitleLabel.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রমের শিরোনাম'**
  String get registersActTitleLabel;

  /// No description provided for @registersActDate.
  ///
  /// In bn, this message translates to:
  /// **'তারিখ'**
  String get registersActDate;

  /// No description provided for @registersActParticipantsLabel.
  ///
  /// In bn, this message translates to:
  /// **'অংশগ্রহণকারীর সংখ্যা'**
  String get registersActParticipantsLabel;

  /// No description provided for @registersActParticipants.
  ///
  /// In bn, this message translates to:
  /// **'অংশগ্রহণকারী: {count} জন'**
  String registersActParticipants(String count);

  /// No description provided for @registersActOrganizer.
  ///
  /// In bn, this message translates to:
  /// **'আয়োজক'**
  String get registersActOrganizer;

  /// No description provided for @registersActOutcome.
  ///
  /// In bn, this message translates to:
  /// **'ফলাফল'**
  String get registersActOutcome;

  /// No description provided for @registersActEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো কার্যক্রম নিবন্ধিত হয়নি।'**
  String get registersActEmpty;

  /// No description provided for @registersActLoadError.
  ///
  /// In bn, this message translates to:
  /// **'কার্যক্রম লোড করা যায়নি।'**
  String get registersActLoadError;

  /// No description provided for @registersActDeleteConfirm.
  ///
  /// In bn, this message translates to:
  /// **'এই কার্যক্রমটি মুছে ফেলবেন?'**
  String get registersActDeleteConfirm;

  /// No description provided for @registersActCountInvalid.
  ///
  /// In bn, this message translates to:
  /// **'০ বা তার বেশি সংখ্যা লিখুন'**
  String get registersActCountInvalid;

  /// No description provided for @registersActivityTypeTraining.
  ///
  /// In bn, this message translates to:
  /// **'প্রশিক্ষণ'**
  String get registersActivityTypeTraining;

  /// No description provided for @registersActivityTypeWelfare.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণমূলক'**
  String get registersActivityTypeWelfare;

  /// No description provided for @registersActivityTypeOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get registersActivityTypeOther;

  /// No description provided for @fundControlsTitle.
  ///
  /// In bn, this message translates to:
  /// **'তহবিল নিয়ন্ত্রণ ও অডিট'**
  String get fundControlsTitle;

  /// No description provided for @fundControlsSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের উৎস, বড় ব্যয়ের দ্বৈত অনুমোদন, ব্যাংক স্বাক্ষরকারী ও বার্ষিক অডিট — সবকিছু এক জায়গায়।'**
  String get fundControlsSubtitle;

  /// No description provided for @fundControlsTabIncomePolicy.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের নীতি'**
  String get fundControlsTabIncomePolicy;

  /// No description provided for @fundControlsTabThreshold.
  ///
  /// In bn, this message translates to:
  /// **'দ্বৈত অনুমোদন সীমা'**
  String get fundControlsTabThreshold;

  /// No description provided for @fundControlsTabSignatories.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক স্বাক্ষরকারী'**
  String get fundControlsTabSignatories;

  /// No description provided for @fundControlsTabAudit.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক অডিট'**
  String get fundControlsTabAudit;

  /// No description provided for @fundControlsTabWelfare.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণ তহবিলের আবেদন'**
  String get fundControlsTabWelfare;

  /// No description provided for @fundControlsReminderTitle.
  ///
  /// In bn, this message translates to:
  /// **'বার্ষিক অডিট রিপোর্ট প্রস্তুত করুন (অর্থবছর {fy})'**
  String fundControlsReminderTitle(String fy);

  /// No description provided for @fundControlsReminderBody.
  ///
  /// In bn, this message translates to:
  /// **'অর্থবছর শেষ হয়েছে কিন্তু এই বছরের অডিট রিপোর্ট এখনো জমা পড়েনি। জুন মাস থেকে এই তাগাদ দেখানো হয়।'**
  String get fundControlsReminderBody;

  /// No description provided for @fundControlsIncomeTitle.
  ///
  /// In bn, this message translates to:
  /// **'আয়ের উৎস নীতি'**
  String get fundControlsIncomeTitle;

  /// No description provided for @fundControlsIncomeHint.
  ///
  /// In bn, this message translates to:
  /// **'গঠনতন্ত্র অনুযায়ী সোসাইটির আয় শুধু নিচের উৎসগুলো থেকে হতে পারে। \'অন্যান্য\' উৎসের জন্য লিখিত যুক্তি দিতে হয়।'**
  String get fundControlsIncomeHint;

  /// No description provided for @fundControlsNeedsJustification.
  ///
  /// In bn, this message translates to:
  /// **'যুক্তি আবশ্যক'**
  String get fundControlsNeedsJustification;

  /// No description provided for @fundControlsForeignTitle.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি অর্থায়ন'**
  String get fundControlsForeignTitle;

  /// No description provided for @fundControlsForeignBody.
  ///
  /// In bn, this message translates to:
  /// **'বিদেশি অর্থায়ন সরকার অনুমোদন ছাড়া গ্রহণযোগ্য নয় — সরকারি অনুমোদনের রেফারেন্স ছাড়া সিস্টেম এই ধরনের লেনদেন গ্রহণ করবে না।'**
  String get fundControlsForeignBody;

  /// No description provided for @fundControlsThresholdTitle.
  ///
  /// In bn, this message translates to:
  /// **'বড় ব্যয়ে দ্বিতীয় অনুমোদনের সীমা'**
  String get fundControlsThresholdTitle;

  /// No description provided for @fundControlsThresholdHint.
  ///
  /// In bn, this message translates to:
  /// **'এই পরিমাণের বেশি ব্যয় অনুমোদনে দুইজনের সই লাগবে — দ্বিতীয় সইদাতা হবেন fund.approve_secondary অনুমতির অন্য এক কর্তাপক্ষ।'**
  String get fundControlsThresholdHint;

  /// No description provided for @fundControlsDefaultTag.
  ///
  /// In bn, this message translates to:
  /// **'নীতি-নির্ধারিত ডিফল্ট'**
  String get fundControlsDefaultTag;

  /// No description provided for @fundControlsNewThreshold.
  ///
  /// In bn, this message translates to:
  /// **'নতুন সীমা (টাকা)'**
  String get fundControlsNewThreshold;

  /// No description provided for @fundControlsThresholdSave.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ করুন'**
  String get fundControlsThresholdSave;

  /// No description provided for @fundControlsAmountInvalid.
  ///
  /// In bn, this message translates to:
  /// **'সঠিক পরিমাণ লিখুন'**
  String get fundControlsAmountInvalid;

  /// No description provided for @fundControlsSgTitle.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক স্বাক্ষরকারী ব্যক্তিবর্গ'**
  String get fundControlsSgTitle;

  /// No description provided for @fundControlsSgBankLetter.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক চিঠি (PDF)'**
  String get fundControlsSgBankLetter;

  /// No description provided for @fundControlsSgAdd.
  ///
  /// In bn, this message translates to:
  /// **'নতুন স্বাক্ষরকারী'**
  String get fundControlsSgAdd;

  /// No description provided for @fundControlsSgEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো স্বাক্ষরকারী নিবন্ধিত নেই।'**
  String get fundControlsSgEmpty;

  /// No description provided for @fundControlsSgMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get fundControlsSgMember;

  /// No description provided for @fundControlsSgBank.
  ///
  /// In bn, this message translates to:
  /// **'ব্যাংক'**
  String get fundControlsSgBank;

  /// No description provided for @fundControlsSgBranch.
  ///
  /// In bn, this message translates to:
  /// **'শাখা'**
  String get fundControlsSgBranch;

  /// No description provided for @fundControlsSgAccountName.
  ///
  /// In bn, this message translates to:
  /// **'হিসাবের নাম'**
  String get fundControlsSgAccountName;

  /// No description provided for @fundControlsSgValidity.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ'**
  String get fundControlsSgValidity;

  /// No description provided for @fundControlsSgInactive.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয়'**
  String get fundControlsSgInactive;

  /// No description provided for @fundControlsSgAddTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষরকারী যোগ করুন'**
  String get fundControlsSgAddTitle;

  /// No description provided for @fundControlsSgEditTitle.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষরকারী সম্পাদনা'**
  String get fundControlsSgEditTitle;

  /// No description provided for @fundControlsSgLast4.
  ///
  /// In bn, this message translates to:
  /// **'হিসাব নম্বরের শেষ ৪ ডিজিট'**
  String get fundControlsSgLast4;

  /// No description provided for @fundControlsSgLast4Hint.
  ///
  /// In bn, this message translates to:
  /// **'পুরো হিসাব নম্বর কখনো সংরক্ষণ করা হয় না — শুধু শেষ ৪ ডিজিট রাখা হয়।'**
  String get fundControlsSgLast4Hint;

  /// No description provided for @fundControlsSgLast4Invalid.
  ///
  /// In bn, this message translates to:
  /// **'ঠিক ৪টি ডিজিট লিখুন'**
  String get fundControlsSgLast4Invalid;

  /// No description provided for @fundControlsSgScope.
  ///
  /// In bn, this message translates to:
  /// **'স্বাক্ষরের ক্ষমতা (যৌথ/একক ইত্যাদি)'**
  String get fundControlsSgScope;

  /// No description provided for @fundControlsSgTermId.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি মেয়াদের আইডি (ঐচ্ছিক)'**
  String get fundControlsSgTermId;

  /// No description provided for @fundControlsSgValidFrom.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ শুরু'**
  String get fundControlsSgValidFrom;

  /// No description provided for @fundControlsSgValidTo.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ শেষ (ঐচ্ছিক)'**
  String get fundControlsSgValidTo;

  /// No description provided for @fundControlsSgMemberRequired.
  ///
  /// In bn, this message translates to:
  /// **'একজন সদস্য নির্বাচন করুন।'**
  String get fundControlsSgMemberRequired;

  /// No description provided for @fundControlsSgDeactivateReason.
  ///
  /// In bn, this message translates to:
  /// **'নিষ্ক্রিয় করার কারণ লিখুন:'**
  String get fundControlsSgDeactivateReason;

  /// No description provided for @fundControlsAuUploadTitle.
  ///
  /// In bn, this message translates to:
  /// **'অডিট রিপোর্ট আপলোড'**
  String get fundControlsAuUploadTitle;

  /// No description provided for @fundControlsAuFiscalYear.
  ///
  /// In bn, this message translates to:
  /// **'অর্থবছর (যেমন 2025-26)'**
  String get fundControlsAuFiscalYear;

  /// No description provided for @fundControlsAuReportDate.
  ///
  /// In bn, this message translates to:
  /// **'রিপোর্টের তারিখ'**
  String get fundControlsAuReportDate;

  /// No description provided for @fundControlsAuFile.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল (PDF/ছবি)'**
  String get fundControlsAuFile;

  /// No description provided for @fundControlsAuPickFile.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল বাছুন'**
  String get fundControlsAuPickFile;

  /// No description provided for @fundControlsAuSummary.
  ///
  /// In bn, this message translates to:
  /// **'সারসংক্ষেপ'**
  String get fundControlsAuSummary;

  /// No description provided for @fundControlsAuUpload.
  ///
  /// In bn, this message translates to:
  /// **'আপলোড করুন'**
  String get fundControlsAuUpload;

  /// No description provided for @fundControlsAuListTitle.
  ///
  /// In bn, this message translates to:
  /// **'অডিট রিপোর্টসমূহ'**
  String get fundControlsAuListTitle;

  /// No description provided for @fundControlsAuEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো অডিট রিপোর্ট জমা পড়েনি।'**
  String get fundControlsAuEmpty;

  /// No description provided for @fundControlsAuFyLabel.
  ///
  /// In bn, this message translates to:
  /// **'অর্থবছর {fy}'**
  String fundControlsAuFyLabel(String fy);

  /// No description provided for @fundControlsAuPublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত'**
  String get fundControlsAuPublished;

  /// No description provided for @fundControlsAuUnpublished.
  ///
  /// In bn, this message translates to:
  /// **'প্রকাশিত হয়নি'**
  String get fundControlsAuUnpublished;

  /// No description provided for @fundControlsAuNoSummary.
  ///
  /// In bn, this message translates to:
  /// **'সারসংক্ষেপ লেখা হয়নি।'**
  String get fundControlsAuNoSummary;

  /// No description provided for @fundControlsAuEditSummary.
  ///
  /// In bn, this message translates to:
  /// **'সারসংক্ষেপ সম্পাদনা'**
  String get fundControlsAuEditSummary;

  /// No description provided for @fundControlsAuDownload.
  ///
  /// In bn, this message translates to:
  /// **'ফাইল ডাউনলোড'**
  String get fundControlsAuDownload;

  /// No description provided for @fundControlsAuPublish.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যদের জন্য প্রকাশ করুন'**
  String get fundControlsAuPublish;

  /// No description provided for @fundControlsWfAdminTitle.
  ///
  /// In bn, this message translates to:
  /// **'কল্যাণ তহবিলের আবেদন পর্যালোচনা'**
  String get fundControlsWfAdminTitle;

  /// No description provided for @fundControlsWfNoAutoApproval.
  ///
  /// In bn, this message translates to:
  /// **'মনে রাখুন: কোনো আবেদন স্বয়ংক্রিয়ভাবে অনুমোদিত হয় না; কমিটির লিখিত সিদ্ধান্তই চূড়ান্ত।'**
  String get fundControlsWfNoAutoApproval;

  /// No description provided for @fundControlsWfStatusLabel.
  ///
  /// In bn, this message translates to:
  /// **'অবস্থা'**
  String get fundControlsWfStatusLabel;

  /// No description provided for @fundControlsWfAllStatuses.
  ///
  /// In bn, this message translates to:
  /// **'সব অবস্থা'**
  String get fundControlsWfAllStatuses;

  /// No description provided for @fundControlsWfEmpty.
  ///
  /// In bn, this message translates to:
  /// **'কোনো আবেদন নেই।'**
  String get fundControlsWfEmpty;

  /// No description provided for @fundControlsWfStartReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনা শুরু'**
  String get fundControlsWfStartReview;

  /// No description provided for @fundControlsWfDecide.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত নিন'**
  String get fundControlsWfDecide;

  /// No description provided for @fundControlsWfDisburse.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত করুন'**
  String get fundControlsWfDisburse;

  /// No description provided for @fundControlsWfDecideTitle.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত: {no}'**
  String fundControlsWfDecideTitle(String no);

  /// No description provided for @fundControlsWfRequested.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনকৃত পরিমাণ: {amount}'**
  String fundControlsWfRequested(String amount);

  /// No description provided for @fundControlsWfApproved.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত: {amount}'**
  String fundControlsWfApproved(String amount);

  /// No description provided for @fundControlsWfApprovedAmount.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত পরিমাণ (টাকা)'**
  String get fundControlsWfApprovedAmount;

  /// No description provided for @fundControlsWfCommitteeReason.
  ///
  /// In bn, this message translates to:
  /// **'কমিটির কারণ (আবশ্যক — অনুমোদন ও প্রত্যাখ্যান দুই ক্ষেত্রেই)'**
  String get fundControlsWfCommitteeReason;

  /// No description provided for @fundControlsWfReasonRequired.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তের কারণ লেখা আবশ্যক।'**
  String get fundControlsWfReasonRequired;

  /// No description provided for @fundControlsWfAmountRequired.
  ///
  /// In bn, this message translates to:
  /// **'অনুমোদিত পরিমাণ লিখুন।'**
  String get fundControlsWfAmountRequired;

  /// No description provided for @fundControlsWfRequestedReason.
  ///
  /// In bn, this message translates to:
  /// **'আবেদনের কারণ'**
  String get fundControlsWfRequestedReason;

  /// No description provided for @fundControlsWfStatusSubmitted.
  ///
  /// In bn, this message translates to:
  /// **'জমা হয়েছে'**
  String get fundControlsWfStatusSubmitted;

  /// No description provided for @fundControlsWfStatusUnderReview.
  ///
  /// In bn, this message translates to:
  /// **'পর্যালোচনাধীন'**
  String get fundControlsWfStatusUnderReview;

  /// No description provided for @fundControlsWfStatusDisbursed.
  ///
  /// In bn, this message translates to:
  /// **'পরিশোধিত'**
  String get fundControlsWfStatusDisbursed;

  /// No description provided for @fundControlsWfTypeMedical.
  ///
  /// In bn, this message translates to:
  /// **'চিকিৎসা'**
  String get fundControlsWfTypeMedical;

  /// No description provided for @fundControlsWfTypeEmergency.
  ///
  /// In bn, this message translates to:
  /// **'জরুরি'**
  String get fundControlsWfTypeEmergency;

  /// No description provided for @fundControlsWfTypeEducation.
  ///
  /// In bn, this message translates to:
  /// **'শিক্ষা'**
  String get fundControlsWfTypeEducation;

  /// No description provided for @fundControlsWfTypeOther.
  ///
  /// In bn, this message translates to:
  /// **'অন্যান্য'**
  String get fundControlsWfTypeOther;

  /// No description provided for @committeeRegistryTitle.
  ///
  /// In bn, this message translates to:
  /// **'নির্বাচিত কমিটি'**
  String get committeeRegistryTitle;

  /// No description provided for @committeeRegistrySubtitle.
  ///
  /// In bn, this message translates to:
  /// **'১১ পদের পরিষদের দায়িত্বে থাকা সদস্য, মেয়াদ ও শূন্যপদের হিসাব।'**
  String get committeeRegistrySubtitle;

  /// No description provided for @committeeRegistryExpiredWarning.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদোত্তীর্ণ পরিষদ শুধু নিয়মিত কাজ করতে পারে'**
  String get committeeRegistryExpiredWarning;

  /// No description provided for @committeeRegistryHolder.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বে'**
  String get committeeRegistryHolder;

  /// No description provided for @committeeRegistryTermStart.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ শুরু'**
  String get committeeRegistryTermStart;

  /// No description provided for @committeeRegistryTermEnd.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ শেষ'**
  String get committeeRegistryTermEnd;

  /// No description provided for @committeeRegistryTermEndHint.
  ///
  /// In bn, this message translates to:
  /// **'খালি রাখলে শুরুর তারিখ থেকে ৩ বছর ধরে হিসাব হবে।'**
  String get committeeRegistryTermEndHint;

  /// No description provided for @committeeRegistryHistory.
  ///
  /// In bn, this message translates to:
  /// **'ইতিহাস'**
  String get committeeRegistryHistory;

  /// No description provided for @committeeRegistryOngoing.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get committeeRegistryOngoing;

  /// No description provided for @committeeRegistryEmptyHistory.
  ///
  /// In bn, this message translates to:
  /// **'এই পদে এখনো কোনো মেয়াদের রেকর্ড নেই।'**
  String get committeeRegistryEmptyHistory;

  /// No description provided for @committeeRegistryEmptyVacancies.
  ///
  /// In bn, this message translates to:
  /// **'কোনো শূন্যপদ বা পদত্যাগের মামলা নেই।'**
  String get committeeRegistryEmptyVacancies;

  /// No description provided for @committeeRegistryEmptyVacanciesHint.
  ///
  /// In bn, this message translates to:
  /// **'উপরের রেজিস্ট্রি থেকে পদত্যাগ বা অপসারণ নথিভুক্ত হলে সেই মামলা ও জবাবের সময়সীমা এখানে দেখা যাবে।'**
  String get committeeRegistryEmptyVacanciesHint;

  /// No description provided for @committeeRegistryFilterNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো মামলা নেই।'**
  String get committeeRegistryFilterNoMatch;

  /// No description provided for @committeeRegistryEditTerm.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ সম্পাদনা'**
  String get committeeRegistryEditTerm;

  /// No description provided for @committeeRegistryCreateTermTitle.
  ///
  /// In bn, this message translates to:
  /// **'নতুন মেয়াদ তৈরি'**
  String get committeeRegistryCreateTermTitle;

  /// No description provided for @committeeRegistrySaveTerm.
  ///
  /// In bn, this message translates to:
  /// **'মেয়াদ সংরক্ষণ'**
  String get committeeRegistrySaveTerm;

  /// No description provided for @committeeRegistryMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য'**
  String get committeeRegistryMember;

  /// No description provided for @committeeRegistryMemberRequired.
  ///
  /// In bn, this message translates to:
  /// **'একজন সদস্য নির্বাচন করুন।'**
  String get committeeRegistryMemberRequired;

  /// No description provided for @committeeRegistryCaretaker.
  ///
  /// In bn, this message translates to:
  /// **'তত্ত্বাবধায়ক মেয়াদ'**
  String get committeeRegistryCaretaker;

  /// No description provided for @committeeRegistryNotes.
  ///
  /// In bn, this message translates to:
  /// **'নোট (ঐচ্ছিক)'**
  String get committeeRegistryNotes;

  /// No description provided for @committeeRegistryVacanciesTitle.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ, পদত্যাগ ও অপসারণ'**
  String get committeeRegistryVacanciesTitle;

  /// No description provided for @committeeRegistryVacanciesSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'পদত্যাগ ও অপসারণের মামলা — জবাবের শেষ তারিখ, সদস্যের জবাব ও চূড়ান্ত সিদ্ধান্তসহ।'**
  String get committeeRegistryVacanciesSubtitle;

  /// No description provided for @committeeRegistryResponseDeadline.
  ///
  /// In bn, this message translates to:
  /// **'জবাবের শেষ তারিখ'**
  String get committeeRegistryResponseDeadline;

  /// No description provided for @committeeRegistryMemberResponse.
  ///
  /// In bn, this message translates to:
  /// **'সদস্যের জবাব'**
  String get committeeRegistryMemberResponse;

  /// No description provided for @committeeRegistryAcknowledge.
  ///
  /// In bn, this message translates to:
  /// **'পদত্যাগ স্বীকার করুন'**
  String get committeeRegistryAcknowledge;

  /// No description provided for @committeeRegistryRemovalNotice.
  ///
  /// In bn, this message translates to:
  /// **'অপসারণ নোটিশ'**
  String get committeeRegistryRemovalNotice;

  /// No description provided for @committeeRegistryInvestigationNote.
  ///
  /// In bn, this message translates to:
  /// **'তদন্তের নোট'**
  String get committeeRegistryInvestigationNote;

  /// No description provided for @committeeRegistryRemovalWindowHint.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ দিলে সদস্য ১৫ কার্যদিবসের মধ্যে লিখিত জবাব দিতে পারবেন।'**
  String get committeeRegistryRemovalWindowHint;

  /// No description provided for @committeeRegistryIssueRemoval.
  ///
  /// In bn, this message translates to:
  /// **'অপসারণ প্রক্রিয়া শুরু করুন'**
  String get committeeRegistryIssueRemoval;

  /// No description provided for @committeeRegistryDecisionNote.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্তের নোট'**
  String get committeeRegistryDecisionNote;

  /// No description provided for @committeeRegistryDecideTitle.
  ///
  /// In bn, this message translates to:
  /// **'চূড়ান্ত সিদ্ধান্ত'**
  String get committeeRegistryDecideTitle;

  /// No description provided for @committeeRegistryDecideRemoved.
  ///
  /// In bn, this message translates to:
  /// **'পদ থেকে অপসারণ'**
  String get committeeRegistryDecideRemoved;

  /// No description provided for @committeeRegistryDecideRetained.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বে বহাল'**
  String get committeeRegistryDecideRetained;

  /// No description provided for @committeeRegistryDecideRemovedConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{m}-কে পদ থেকে অপসারণ করা হবে এবং মেয়াদ শেষ করা হবে। নিশ্চিত?'**
  String committeeRegistryDecideRemovedConfirm(String m);

  /// No description provided for @committeeRegistryDecideRetainedConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{m} দায়িত্বে বহাল থাকবেন। নিশ্চিত?'**
  String committeeRegistryDecideRetainedConfirm(String m);

  /// No description provided for @committeeRegistryRecordResignation.
  ///
  /// In bn, this message translates to:
  /// **'পদত্যাগ রেকর্ড করুন'**
  String get committeeRegistryRecordResignation;

  /// No description provided for @committeeRegistryResignConfirm.
  ///
  /// In bn, this message translates to:
  /// **'{post} পদের দায়িত্বে থাকা সদস্যের পদত্যাগ রেকর্ড করা হবে (স্বীকৃতির অপেক্ষায় যাবে)।'**
  String committeeRegistryResignConfirm(String post);

  /// No description provided for @committeeRegistryOpenVacancy.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ চলছে'**
  String get committeeRegistryOpenVacancy;

  /// No description provided for @committeeRegistryLoadError.
  ///
  /// In bn, this message translates to:
  /// **'কমিটি রেজিস্ট্রি লোড করা যায়নি।'**
  String get committeeRegistryLoadError;

  /// No description provided for @committeeRegistryActionError.
  ///
  /// In bn, this message translates to:
  /// **'কাজটি সম্পন্ন করা যায়নি। আবার চেষ্টা করুন।'**
  String get committeeRegistryActionError;

  /// No description provided for @committeeRegistryVacant.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ'**
  String get committeeRegistryVacant;

  /// No description provided for @committeeRegistryDaysLeft.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিন বাকি'**
  String committeeRegistryDaysLeft(String n);

  /// No description provided for @committeeRegistryDaysOverdue.
  ///
  /// In bn, this message translates to:
  /// **'{n} দিন অতিবাহিত'**
  String committeeRegistryDaysOverdue(String n);

  /// No description provided for @committeeRegistryFilterAll.
  ///
  /// In bn, this message translates to:
  /// **'সব'**
  String get committeeRegistryFilterAll;

  /// No description provided for @committeeRegistryFilterPending.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতির অপেক্ষায়'**
  String get committeeRegistryFilterPending;

  /// No description provided for @committeeRegistryFilterProgress.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get committeeRegistryFilterProgress;

  /// No description provided for @committeeRegistryFilterDecided.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত হয়েছে'**
  String get committeeRegistryFilterDecided;

  /// No description provided for @committeeRegistryTermStatusActive.
  ///
  /// In bn, this message translates to:
  /// **'চলমান'**
  String get committeeRegistryTermStatusActive;

  /// No description provided for @committeeRegistryTermStatusExpired.
  ///
  /// In bn, this message translates to:
  /// **'সময়সীমা উত্তীর্ণ'**
  String get committeeRegistryTermStatusExpired;

  /// No description provided for @committeeRegistryTermStatusCaretaker.
  ///
  /// In bn, this message translates to:
  /// **'তত্ত্বাবধায়ক'**
  String get committeeRegistryTermStatusCaretaker;

  /// No description provided for @committeeRegistryTermStatusVacant.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ'**
  String get committeeRegistryTermStatusVacant;

  /// No description provided for @committeeRegistryVacancyTypeResignation.
  ///
  /// In bn, this message translates to:
  /// **'পদত্যাগ'**
  String get committeeRegistryVacancyTypeResignation;

  /// No description provided for @committeeRegistryVacancyTypeRemoval.
  ///
  /// In bn, this message translates to:
  /// **'অপসারণ প্রক্রিয়া'**
  String get committeeRegistryVacancyTypeRemoval;

  /// No description provided for @committeeRegistryVacancyStatusPendingAcknowledgement.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃতির অপেক্ষায়'**
  String get committeeRegistryVacancyStatusPendingAcknowledgement;

  /// No description provided for @committeeRegistryVacancyStatusInvestigation.
  ///
  /// In bn, this message translates to:
  /// **'তদন্ত চলছে'**
  String get committeeRegistryVacancyStatusInvestigation;

  /// No description provided for @committeeRegistryVacancyStatusAcknowledged.
  ///
  /// In bn, this message translates to:
  /// **'স্বীকৃত'**
  String get committeeRegistryVacancyStatusAcknowledged;

  /// No description provided for @committeeRegistryVacancyStatusDecided.
  ///
  /// In bn, this message translates to:
  /// **'সিদ্ধান্ত হয়েছে'**
  String get committeeRegistryVacancyStatusDecided;

  /// No description provided for @committeeRegistrySlaOnTrack.
  ///
  /// In bn, this message translates to:
  /// **'সময়ে আছে'**
  String get committeeRegistrySlaOnTrack;

  /// No description provided for @committeeRegistrySlaDueSoon.
  ///
  /// In bn, this message translates to:
  /// **'শিগগির শেষ'**
  String get committeeRegistrySlaDueSoon;

  /// No description provided for @committeeRegistrySlaOverdue.
  ///
  /// In bn, this message translates to:
  /// **'সময় পেরিয়েছে'**
  String get committeeRegistrySlaOverdue;

  /// No description provided for @committeeRegistrySlaMet.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get committeeRegistrySlaMet;

  /// No description provided for @profileDisplayTheme.
  ///
  /// In bn, this message translates to:
  /// **'স্ক্রিনের রং'**
  String get profileDisplayTheme;

  /// No description provided for @profileDisplayTextSizeLabel.
  ///
  /// In bn, this message translates to:
  /// **'লেখার আকার'**
  String get profileDisplayTextSizeLabel;

  /// No description provided for @profileDisplayTextSizeSm.
  ///
  /// In bn, this message translates to:
  /// **'ছোট'**
  String get profileDisplayTextSizeSm;

  /// No description provided for @profileDisplayTextSizeMd.
  ///
  /// In bn, this message translates to:
  /// **'মাঝারি'**
  String get profileDisplayTextSizeMd;

  /// No description provided for @profileDisplayTextSizeLg.
  ///
  /// In bn, this message translates to:
  /// **'বড়'**
  String get profileDisplayTextSizeLg;

  /// No description provided for @langBn.
  ///
  /// In bn, this message translates to:
  /// **'বাংলা'**
  String get langBn;

  /// No description provided for @langEn.
  ///
  /// In bn, this message translates to:
  /// **'English'**
  String get langEn;

  /// No description provided for @themeLight.
  ///
  /// In bn, this message translates to:
  /// **'হালকা'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In bn, this message translates to:
  /// **'গাঢ়'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In bn, this message translates to:
  /// **'ফোনের মতো'**
  String get themeSystem;

  /// No description provided for @rbFormSavedFilesLeft.
  ///
  /// In bn, this message translates to:
  /// **'সভাটি সংরক্ষিত হয়েছে। এখন শুধু নিচের ফাইলগুলো পাঠানো বাকি।'**
  String get rbFormSavedFilesLeft;

  /// No description provided for @rbFormOpenMeeting.
  ///
  /// In bn, this message translates to:
  /// **'সভাটি দেখুন'**
  String get rbFormOpenMeeting;

  /// No description provided for @regPayAccountQr.
  ///
  /// In bn, this message translates to:
  /// **'এই হিসাবের QR কোড'**
  String get regPayAccountQr;

  /// No description provided for @plotBoundariesDiscardTitle.
  ///
  /// In bn, this message translates to:
  /// **'আঁকা সীমানা বাদ দেবেন?'**
  String get plotBoundariesDiscardTitle;

  /// No description provided for @plotBoundariesDiscardConfirm.
  ///
  /// In bn, this message translates to:
  /// **'বাদ দিন'**
  String get plotBoundariesDiscardConfirm;

  /// No description provided for @plotBoundariesDiscardMessage.
  ///
  /// In bn, this message translates to:
  /// **'সংরক্ষণ না করা বিন্দুগুলো মুছে যাবে।'**
  String get plotBoundariesDiscardMessage;

  /// No description provided for @noticesSearchLabel.
  ///
  /// In bn, this message translates to:
  /// **'অনুসন্ধান'**
  String get noticesSearchLabel;

  /// No description provided for @noticesSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নোটিশ খুঁজুন…'**
  String get noticesSearchPlaceholder;

  /// No description provided for @noticesNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'আপনার খোঁজার সাথে মেলে এমন কোনো নোটিশ নেই'**
  String get noticesNoMatch;

  /// No description provided for @noticesLoadMore.
  ///
  /// In bn, this message translates to:
  /// **'আরও দেখুন'**
  String get noticesLoadMore;

  /// No description provided for @noticesReadMore.
  ///
  /// In bn, this message translates to:
  /// **'বিস্তারিত'**
  String get noticesReadMore;

  /// No description provided for @noticesCopyLink.
  ///
  /// In bn, this message translates to:
  /// **'লিংক কপি করুন'**
  String get noticesCopyLink;

  /// No description provided for @noticesLinkCopied.
  ///
  /// In bn, this message translates to:
  /// **'লিংক কপি হয়েছে'**
  String get noticesLinkCopied;

  /// No description provided for @noticesCopyFailed.
  ///
  /// In bn, this message translates to:
  /// **'লিংক কপি করা যায়নি'**
  String get noticesCopyFailed;

  /// No description provided for @noticesMoreNotices.
  ///
  /// In bn, this message translates to:
  /// **'আরও নোটিশ'**
  String get noticesMoreNotices;

  /// No description provided for @eventsDone.
  ///
  /// In bn, this message translates to:
  /// **'সম্পন্ন'**
  String get eventsDone;

  /// No description provided for @homeLandingHowTitle.
  ///
  /// In bn, this message translates to:
  /// **'কীভাবে কাজ করে'**
  String get homeLandingHowTitle;

  /// No description provided for @homeLandingLatestNotices.
  ///
  /// In bn, this message translates to:
  /// **'সর্বশেষ নোটিশ'**
  String get homeLandingLatestNotices;

  /// No description provided for @homeLandingAllNotices.
  ///
  /// In bn, this message translates to:
  /// **'সব নোটিশ দেখুন'**
  String get homeLandingAllNotices;

  /// No description provided for @homeLandingUpcomingEvents.
  ///
  /// In bn, this message translates to:
  /// **'আসন্ন অনুষ্ঠান'**
  String get homeLandingUpcomingEvents;

  /// No description provided for @homeLandingAllEvents.
  ///
  /// In bn, this message translates to:
  /// **'সব অনুষ্ঠান দেখুন'**
  String get homeLandingAllEvents;

  /// No description provided for @homeLandingHelpSubtitle.
  ///
  /// In bn, this message translates to:
  /// **'ফোন বা হোয়াটসঅ্যাপে অফিসের সাথে কথা বলুন'**
  String get homeLandingHelpSubtitle;

  /// No description provided for @authPasswordRulesTitle.
  ///
  /// In bn, this message translates to:
  /// **'পাসওয়ার্ডের শর্ত'**
  String get authPasswordRulesTitle;

  /// No description provided for @authPasswordRulesMinLength.
  ///
  /// In bn, this message translates to:
  /// **'কমপক্ষে ৮ অক্ষর'**
  String get authPasswordRulesMinLength;

  /// No description provided for @authPasswordRulesHasDigit.
  ///
  /// In bn, this message translates to:
  /// **'অন্তত একটি সংখ্যা'**
  String get authPasswordRulesHasDigit;

  /// No description provided for @authPasswordRulesMatches.
  ///
  /// In bn, this message translates to:
  /// **'দুটি পাসওয়ার্ড মিলেছে'**
  String get authPasswordRulesMatches;

  /// No description provided for @authPasswordRulesMet.
  ///
  /// In bn, this message translates to:
  /// **'পূরণ হয়েছে'**
  String get authPasswordRulesMet;

  /// No description provided for @authPasswordRulesUnmet.
  ///
  /// In bn, this message translates to:
  /// **'এখনো হয়নি'**
  String get authPasswordRulesUnmet;

  /// No description provided for @regRemovePropertyConfirm.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি #{n}-এ তথ্য দেওয়া আছে। তবুও বাদ দিতে চান?'**
  String regRemovePropertyConfirm(Object n);

  /// No description provided for @regPropertyAdded.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি #{n} যোগ করা হয়েছে'**
  String regPropertyAdded(Object n);

  /// No description provided for @regPropertyRemoved.
  ///
  /// In bn, this message translates to:
  /// **'সম্পত্তি #{n} বাদ দেওয়া হয়েছে'**
  String regPropertyRemoved(Object n);

  /// No description provided for @regPropertyMax.
  ///
  /// In bn, this message translates to:
  /// **'সর্বোচ্চ {max}টি সম্পত্তি যোগ করা যাবে।'**
  String regPropertyMax(Object max);

  /// No description provided for @mpayDuesTitle.
  ///
  /// In bn, this message translates to:
  /// **'বকেয়া'**
  String get mpayDuesTitle;

  /// No description provided for @mpayDueBy.
  ///
  /// In bn, this message translates to:
  /// **'শেষ তারিখ {date}'**
  String mpayDueBy(Object date);

  /// No description provided for @memberRoadmapImageMore.
  ///
  /// In bn, this message translates to:
  /// **'+ {n}টি আরও'**
  String memberRoadmapImageMore(Object n);

  /// No description provided for @committeeBoardTitle.
  ///
  /// In bn, this message translates to:
  /// **'কার্যনির্বাহী পরিষদ'**
  String get committeeBoardTitle;

  /// No description provided for @committeeBoardStandingCouncil.
  ///
  /// In bn, this message translates to:
  /// **'স্থায়ী পরিষদ'**
  String get committeeBoardStandingCouncil;

  /// No description provided for @committeeBoardMemberId.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য নং'**
  String get committeeBoardMemberId;

  /// No description provided for @committeeBoardStatPosts.
  ///
  /// In bn, this message translates to:
  /// **'মোট পদ'**
  String get committeeBoardStatPosts;

  /// No description provided for @committeeBoardStatFilled.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বে'**
  String get committeeBoardStatFilled;

  /// No description provided for @committeeBoardStatVacant.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ'**
  String get committeeBoardStatVacant;

  /// No description provided for @committeeBoardStatAttention.
  ///
  /// In bn, this message translates to:
  /// **'সতর্কতা প্রয়োজন'**
  String get committeeBoardStatAttention;

  /// No description provided for @committeeBoardFilterFilled.
  ///
  /// In bn, this message translates to:
  /// **'দায়িত্বে'**
  String get committeeBoardFilterFilled;

  /// No description provided for @committeeBoardFilterVacant.
  ///
  /// In bn, this message translates to:
  /// **'শূন্যপদ'**
  String get committeeBoardFilterVacant;

  /// No description provided for @committeeBoardSearchPlaceholder.
  ///
  /// In bn, this message translates to:
  /// **'নাম বা পদ খুঁজুন…'**
  String get committeeBoardSearchPlaceholder;

  /// No description provided for @committeeBoardNoMatch.
  ///
  /// In bn, this message translates to:
  /// **'এই ফিল্টারে কোনো পদ নেই।'**
  String get committeeBoardNoMatch;

  /// No description provided for @committeeBoardAssignMember.
  ///
  /// In bn, this message translates to:
  /// **'সদস্য যোগ করুন'**
  String get committeeBoardAssignMember;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
