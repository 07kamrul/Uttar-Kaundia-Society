import 'package:flutter/material.dart';

import '../../../core/format/bn_format.dart';
import '../../../core/network/api_error_messages.dart';
import '../../../core/network/api_exception.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/domain/membership_entities.dart';
import '../../governance/pages/governance_labels.dart' show GovTone;
import '../../governance/pages/governance_widgets.dart' show govDate;
import '../../governance/pages/membership_labels.dart';
import '../../member/presentation/widgets/member_ui.dart' show NoticeBanner;
import '../presentation/bloc/membership_governance_cubits.dart';
import '../presentation/widgets/assignee_form.dart';
import '../presentation/widgets/management_page_kit.dart' show CardGrid;
import '../presentation/widgets/membership_governance_widgets.dart';

/// Appeals against rejections and suspensions: name who reviews each one.
class AppealsTab extends StatelessWidget {
  const AppealsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      NoticeBanner(message: l.membershipGovernanceAppealsReviewerRule),
      GovernanceTabFrame<AppealReviewersCubit, MembershipAppeal>(
        title: l.membershipGovernanceAppealsTitle,
        subtitle: l.membershipGovernanceAppealsSub,
        emptyText: l.membershipGovernanceEmptyAppeals,
        rows: (context, cubit, appeals) => [
          CardGrid(children: [for (final a in appeals) _card(context, cubit, a)]),
        ],
      ),
    ]);
  }

  Widget _card(BuildContext context, AppealReviewersCubit cubit, MembershipAppeal a) {
    final l = AppLocalizations.of(context);
    return GovernanceRowCard(
      key: Key('appeal_${a.id}'),
      heading: '#${bnNumber(a.id, locale: l.localeName)}',
      tone: a.status == 'submitted' ? GovTone.warn : membershipTone(a.status),
      status: appealStatusText(l, a.status),
      facts: [
        DetailRow(label: l.membershipGovAppealsGrounds, value: a.grounds),
        DetailRow(label: l.membershipGovernanceAppealsFiledAt, value: govDate(context, a.filedAt)),
        DetailRow(label: l.membershipGovAppealsReviewer, value: a.reviewerName ?? ''),
        if (a.isOpen)
          AssigneeForm(
            key: ValueKey('reviewerForm_${a.id}'),
            fieldKey: Key('appealReviewer_${a.id}'),
            buttonKey: Key('appealAssign_${a.id}'),
            label: l.membershipGovernanceAppealsReviewerId,
            buttonLabel: l.membershipGovernanceAppealsAssign,
            isSaving: cubit.isSaving(a.id),
            isLocked: cubit.isLocked,
            errorText: _errorText(l, cubit.errorOf(a.id)),
            onAssign: (adminId) => cubit.assign(a, adminId),
          ),
      ],
    );
  }

  /// The server refuses with 409 when the reviewer took the original decision.
  String? _errorText(AppLocalizations l, Object? error) => switch (error) {
        null => null,
        ApiException(statusCode: 409) => l.membershipGovernanceAppealsReviewerRule,
        _ => apiErrorMessage(l, error),
      };
}
