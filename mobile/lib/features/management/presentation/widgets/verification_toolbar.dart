import 'package:flutter/material.dart';

import '../../../../core/enums/enums.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../governance/pages/governance_widgets.dart';
import '../../../member/presentation/widgets/member_ui.dart';
import '../../domain/verification_row.dart';
import '../bloc/verification_queue_cubit.dart';
import '../payment_method_text.dart';
import '../verification_texts.dart';
import 'management_widgets.dart';

/// Queue tabs with their pending counts, search, status and method filters.
class VerificationToolbar extends StatefulWidget {
  const VerificationToolbar({super.key, required this.cubit, required this.state, required this.kinds});

  final VerificationQueueCubit cubit;
  final VerificationQueueState state;
  final List<VerificationKind> kinds;

  @override
  State<VerificationToolbar> createState() => _VerificationToolbarState();
}

class _VerificationToolbarState extends State<VerificationToolbar> {
  final _search = TextEditingController();

  @override
  void didUpdateWidget(VerificationToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Clear filters" sits outside the box.
    if (widget.state.search.isEmpty && oldWidget.state.search.isNotEmpty) _search.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Gutter(
          vertical: 4,
          child: Wrap(spacing: 8, children: [for (final kind in widget.kinds) _tab(context, l10n, kind)]),
        ),
        Gutter(
          vertical: 4,
          child: TextField(
            key: const Key('verificationSearch'),
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: widget.cubit.setSearch,
            decoration: InputDecoration(
              hintText: l10n.adminPaymentVerificationsSearchPlaceholder,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        ManagementFilterChips<SubmissionStatus>(
          label: l10n.adminPaymentVerificationsStatusLabel,
          selected: widget.state.status,
          options: [
            for (final s in const [SubmissionStatus.pending, SubmissionStatus.approved, SubmissionStatus.rejected])
              (s, verificationStatusText(l10n, s)),
          ],
          onSelected: widget.cubit.setStatus,
        ),
        ManagementFilterChips<VerificationMethod?>(
          label: l10n.adminPaymentVerificationsMethod,
          selected: widget.state.method,
          options: [
            (null, l10n.adminPaymentVerificationsMethodAll),
            for (final m in VerificationMethod.values) (m, paymentMethodText(l10n, m.name)),
          ],
          onSelected: widget.cubit.setMethod,
        ),
      ],
    );
  }

  Widget _tab(BuildContext context, AppLocalizations l10n, VerificationKind kind) {
    final count = widget.state.counts?.of(kind) ?? 0;
    final label = verificationKindText(l10n, kind);
    return ChoiceChip(
      key: Key('pvTab_${kind.apiValue}'),
      label: Text(count == 0 ? label : '$label (${govNumber(context, count)})'),
      selected: widget.state.kind == kind,
      onSelected: (_) => widget.cubit.setKind(kind),
    );
  }
}
