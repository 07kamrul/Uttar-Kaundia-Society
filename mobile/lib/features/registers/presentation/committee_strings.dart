import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/committee_registry_entities.dart';
import 'registers_strings.dart';

/// Committee registry text, copied from the Angular `committeeRegistry.*` keys.
class CommitteeStrings extends RegistersStrings {
  const CommitteeStrings(super.l);

  factory CommitteeStrings.of(BuildContext context) =>
      CommitteeStrings(AppLocalizations.of(context));

  String get title => l.committeeRegistryTitle;
  String get subtitle => l.committeeRegistrySubtitle;
  String get expiredWarning => l.committeeRegistryExpiredWarning;
  String get holder => l.committeeRegistryHolder;
  String get termStart => l.committeeRegistryTermStart;
  String get termEnd => l.committeeRegistryTermEnd;
  String get termEndHint => l.committeeRegistryTermEndHint;
  String get history => l.committeeRegistryHistory;
  String get ongoing => l.committeeRegistryOngoing;
  String get emptyHistory => l.committeeRegistryEmptyHistory;
  String get emptyVacancies => l.committeeRegistryEmptyVacancies;
  String get emptyVacanciesHint => l.committeeRegistryEmptyVacanciesHint;
  String get filterNoMatch => l.committeeRegistryFilterNoMatch;
  String get editTerm => l.committeeRegistryEditTerm;
  String get createTermTitle => l.committeeRegistryCreateTermTitle;
  String get saveTerm => l.committeeRegistrySaveTerm;
  String get member => l.committeeRegistryMember;
  String get memberRequired => l.committeeRegistryMemberRequired;
  String get caretaker => l.committeeRegistryCaretaker;
  String get notes => l.committeeRegistryNotes;
  String get vacanciesTitle => l.committeeRegistryVacanciesTitle;
  String get vacanciesSubtitle => l.committeeRegistryVacanciesSubtitle;
  String get responseDeadline => l.committeeRegistryResponseDeadline;
  String get memberResponse => l.committeeRegistryMemberResponse;
  String get acknowledge => l.committeeRegistryAcknowledge;
  String get removalNotice => l.committeeRegistryRemovalNotice;
  String get investigationNote => l.committeeRegistryInvestigationNote;
  String get removalWindowHint => l.committeeRegistryRemovalWindowHint;
  String get issueRemoval => l.committeeRegistryIssueRemoval;
  String get decisionNote => l.committeeRegistryDecisionNote;
  String get decideTitle => l.committeeRegistryDecideTitle;
  String get decideRemoved => l.committeeRegistryDecideRemoved;
  String get decideRetained => l.committeeRegistryDecideRetained;
  String decideRemovedConfirm(String m) => l.committeeRegistryDecideRemovedConfirm(m);
  String decideRetainedConfirm(String m) => l.committeeRegistryDecideRetainedConfirm(m);
  String get recordResignation => l.committeeRegistryRecordResignation;
  String resignConfirm(String post) => l.committeeRegistryResignConfirm(post);
  String get openVacancy => l.committeeRegistryOpenVacancy;
  String get loadError => l.committeeRegistryLoadError;
  String get actionError => l.committeeRegistryActionError;
  String get vacant => l.committeeRegistryVacant;
  String daysLeft(String n) => l.committeeRegistryDaysLeft(n);
  String daysOverdue(String n) => l.committeeRegistryDaysOverdue(n);

  String filter(CaseFilter f) => switch (f) {
        CaseFilter.all => l.committeeRegistryFilterAll,
        CaseFilter.pending => l.committeeRegistryFilterPending,
        CaseFilter.progress => l.committeeRegistryFilterProgress,
        CaseFilter.decided => l.committeeRegistryFilterDecided,
      };

  String termStatus(String s) => switch (s) {
        'active' => l.committeeRegistryTermStatusActive,
        'expired' => l.committeeRegistryTermStatusExpired,
        'caretaker' => l.committeeRegistryTermStatusCaretaker,
        'vacant' => l.committeeRegistryTermStatusVacant,
        _ => '—',
      };

  String vacancyType(String s) => switch (s) {
        'resignation' => l.committeeRegistryVacancyTypeResignation,
        'removal' => l.committeeRegistryVacancyTypeRemoval,
        _ => '—',
      };

  String vacancyStatus(String s) => switch (s) {
        'pending_acknowledgement' => l.committeeRegistryVacancyStatusPendingAcknowledgement,
        'investigation' => l.committeeRegistryVacancyStatusInvestigation,
        'acknowledged' => l.committeeRegistryVacancyStatusAcknowledged,
        'decided' => l.committeeRegistryVacancyStatusDecided,
        _ => '—',
      };

  String sla(String s) => switch (s) {
        'on_track' => l.committeeRegistrySlaOnTrack,
        'due_soon' => l.committeeRegistrySlaDueSoon,
        'overdue' => l.committeeRegistrySlaOverdue,
        'met' => l.committeeRegistrySlaMet,
        _ => '—',
      };

  String decision(String s) => switch (s) {
        'removed' => decideRemoved,
        'retained' => decideRetained,
        _ => '—',
      };
}
