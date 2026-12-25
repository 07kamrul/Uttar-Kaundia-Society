import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_error_messages.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/pages/governance_labels.dart' show GovTone;
import '../../../governance/pages/governance_widgets.dart' show GovBadge;
import '../../../governance/presentation/list_form_cubit.dart';
import '../bloc/row_decision_cubit.dart';
import 'management_page_kit.dart' show ReloadingBar;
import 'reason_dialog.dart';

/// Page of a [RowDecisionCubit]: [header], then a skeleton, an error with a
/// retry, or [builder] with the data.
class RowDecisionView<C extends RowDecisionCubit<D>, D> extends StatelessWidget {
  const RowDecisionView({super.key, required this.header, required this.builder});

  final List<Widget> header;
  final List<Widget> Function(BuildContext context, C cubit, D data) builder;

  @override
  Widget build(BuildContext context) => BlocBuilder<C, ListFormState<D>>(
        builder: (context, state) {
          final cubit = context.read<C>();
          return PageBody(
            onRefresh: cubit.load,
            children: [
              ...header,
              ReloadingBar(visible: state.loading && state.data != null),
              ..._body(context, cubit, state),
            ],
          );
        },
      );

  List<Widget> _body(BuildContext context, C cubit, ListFormState<D> state) {
    final data = state.data;
    if (state.loadError != null) {
      return [
        InlineError(message: apiErrorMessage(AppLocalizations.of(context), state.loadError!), onRetry: cubit.load),
      ];
    }
    if (data == null) return const [SkeletonLoader(lines: 3, height: 110)];
    return builder(context, cubit, data);
  }
}

/// Longest text the committee may write about a decision.
const int decisionTextLimit = 5000;

/// Asks for the text of a decision and saves it with [send], which returns the
/// error. The dialog stays open, with the text, until that worked.
Future<void> askDecisionText(
  BuildContext context, {
  required String action,
  required String label,
  required Future<Object?> Function(String text) send,
  String? warning,
}) async {
  final l = AppLocalizations.of(context);
  await showReasonDialog(
    context,
    title: action,
    confirmLabel: action,
    label: label,
    summary: warning,
    maxLength: decisionTextLimit,
    validator: (text) => text.isEmpty ? l.govFieldRequired : null,
    onSubmit: (text) async {
      final error = await send(text);
      return error == null ? null : apiErrorMessage(l, error);
    },
  );
}

/// A label with a coloured badge under it.
class BadgeRow extends StatelessWidget {
  const BadgeRow({super.key, required this.label, required this.tone, required this.value});

  final String label;
  final GovTone tone;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: MergeSemantics(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [Text(label, style: Theme.of(context).textTheme.bodySmall), GovBadge(tone, value)],
          ),
        ),
      );
}
