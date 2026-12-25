import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../applicant/domain/application_review.dart';
import '../../domain/admin_entities.dart';
import '../bloc/bloc_actions.dart';
import '../bloc/submission_detail_bloc.dart';
import 'correction_fields_picker.dart';
import 'management_widgets.dart';

/// Sticky "approve" / "return for correction" bar of a waiting application.
class SubmissionReviewBar extends StatefulWidget {
  const SubmissionReviewBar({
    super.key,
    required this.bloc,
    required this.busy,
    required this.submission,
    required this.reasonSuggestions,
  });

  final SubmissionDetailBloc bloc;
  final bool busy;
  final SubmissionDetail submission;
  final Future<List<String>> Function() reasonSuggestions;

  @override
  State<SubmissionReviewBar> createState() => _SubmissionReviewBarState();
}

class _SubmissionReviewBarState extends State<SubmissionReviewBar> {
  bool _isApproving = false;

  /// Who, how many properties, how much, and what approving does.
  String _approveSummary(AppLocalizations loc) {
    final s = widget.submission;
    final total = s.feeTotal;
    return [
      s.fullName,
      '${loc.adminSubmissionDetailProperties}: ${bnNumber(s.properties.length, locale: loc.localeName)}',
      if (total != null) '${loc.adminSubmissionDetailFeeTotal}: ${taka(total, locale: loc.localeName)}',
      loc.adminSubmissionDetailApproveSummaryOutcome,
    ].join('\n');
  }

  Future<void> _approve(AppLocalizations loc) async {
    final isConfirmed = await confirmDialog(
      context,
      title: loc.adminSubmissionDetailApproveModalTitle,
      message: _approveSummary(loc),
      confirmLabel: loc.adminSubmissionDetailApproveSummaryConfirm,
    );
    if (!isConfirmed || !mounted) return;
    setState(() => _isApproving = true);
    final isApproved = await dispatchForBool(widget.bloc, (c) => SubmissionDetailApproveRequested(completer: c));
    if (!mounted) return;
    setState(() => _isApproving = false);
    if (isApproved) context.go('/submissions');
  }

  Future<void> _return(AppLocalizations loc) async {
    var fields = const <CorrectionField>[];
    var isMailed = false;
    await showReasonDialog(
      context,
      title: loc.adminSubmissionDetailReturnModalTitle,
      summary: loc.adminSubmissionDetailReturnModalMessage(widget.submission.fullName),
      hint: loc.adminSubmissionDetailRejectModalPlaceholder,
      confirmLabel: loc.adminSubmissionDetailReturnModalConfirm,
      suggestions: widget.reasonSuggestions(),
      options: CorrectionFieldsPicker(onChanged: (picked) => fields = picked),
      validator: (text) => text.isEmpty ? loc.adminSubmissionDetailReturnModalReasonRequired : null,
      onSubmit: (reason) async {
        isMailed = await dispatchForBool(
            widget.bloc, (c) => SubmissionDetailRejectRequested(reason, fields: fields, completer: c));
        final error = widget.bloc.state.actionError;
        return error == null || !mounted ? null : describeApiError(context, error);
      },
    );
    // Not mailed: stay here, so the warning on the page is seen.
    if (isMailed && mounted) context.go('/submissions');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return ManagementActionBar(
      children: [
        AppButton(
          label: loc.adminSubmissionDetailReturnButton,
          variant: AppButtonVariant.danger,
          icon: Icons.undo,
          expanded: true,
          onPressed: widget.busy ? null : () => _return(loc),
        ),
        AppButton(
          label: loc.adminSubmissionDetailApproveButton,
          icon: Icons.check,
          expanded: true,
          loading: widget.busy && _isApproving,
          onPressed: widget.busy ? null : () => _approve(loc),
        ),
      ],
    );
  }
}
