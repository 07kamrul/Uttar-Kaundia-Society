import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_labels.dart' show GovTone;
import '../../../governance/pages/governance_widgets.dart' show GovBadge;
import '../../../governance/presentation/list_form_cubit.dart';
import '../../../member/presentation/widgets/member_ui.dart' show Gutter, NoticeBanner, NoticeTone;
import '../bloc/membership_governance_cubits.dart';
import 'management_page_kit.dart';
import 'management_widgets.dart' show confirmDialog;

/// `রহিম (#৪১)`, or only the number when no list knows the name.
String memberReference(AppLocalizations l, String? name, int memberId) {
  final number = '#${bnNumber(memberId, locale: l.localeName)}';
  return (name ?? '').isEmpty ? number : '$name ($number)';
}

/// Asks before a decision is saved. [label] is the button that was pressed.
/// [dismissLabel] is for decisions that are themselves called "cancel".
Future<bool> confirmDecision(
  BuildContext context, {
  required String label,
  required String message,
  String? title,
  String? dismissLabel,
  bool destructive = false,
}) =>
    confirmDialog(
      context,
      title: AppLocalizations.of(context).membershipGovernanceDecideTitle(title ?? label),
      message: message,
      confirmLabel: label,
      cancelLabel: dismissLabel,
      destructive: destructive,
    );

/// One tab: its heading and the rows once they are known. A list that could
/// not be read offers a retry: it must not look empty, nor show rows that were
/// just decided as still open.
class GovernanceTabFrame<C extends GovernanceListCubit<T>, T> extends StatelessWidget {
  const GovernanceTabFrame({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emptyText,
    required this.rows,
  });

  final String title;
  final String subtitle;
  final String emptyText;
  final List<Widget> Function(BuildContext context, C cubit, List<T> data) rows;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, ListFormState<List<T>>>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title),
          Gutter(child: Text(subtitle, style: Theme.of(context).textTheme.bodySmall)),
          const SizedBox(height: 8),
          ReloadingBar(visible: state.loading && state.data != null),
          ..._body(context, state),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, ListFormState<List<T>> state) {
    final cubit = context.read<C>();
    final data = state.data;
    if (state.loadError != null) {
      return [InlineError(message: AppLocalizations.of(context).commonLoadFailed, onRetry: cubit.load)];
    }
    if (data == null) return const [SkeletonLoader(lines: 3, height: 110)];
    if (data.isEmpty) return [EmptyState(message: emptyText)];
    return rows(context, cubit, data);
  }
}

/// One row: who it is about, its state, the facts, the error of the last
/// decision about it, and what can be decided now.
class GovernanceRowCard extends StatelessWidget {
  const GovernanceRowCard({
    super.key,
    required this.heading,
    this.number,
    this.tone,
    this.status,
    this.facts = const [],
    this.error,
    this.actions = const [],
  });

  /// Member name; a dash when the server does not know it.
  final String heading;

  /// `#৪১`.
  final String? number;
  final GovTone? tone;
  final String? status;
  final List<Widget> facts;
  final Object? error;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading.isEmpty ? '—' : heading, style: theme.textTheme.titleMedium),
          if (number != null) Text(number!, style: theme.textTheme.bodySmall),
          if (status != null) ...[
            const SizedBox(height: 6),
            Align(alignment: AlignmentDirectional.centerStart, child: GovBadge(tone ?? GovTone.neutral, status!)),
          ],
          const SizedBox(height: 4),
          ...facts,
          if (error != null) ...[
            const SizedBox(height: 8),
            GovernanceError(apiErrorMessage(AppLocalizations.of(context), error!)),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

/// Error next to what failed, read out by screen readers when it appears.
class GovernanceError extends StatelessWidget {
  const GovernanceError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: NoticeBanner(tone: NoticeTone.error, margin: EdgeInsets.zero, message: message),
      );
}
