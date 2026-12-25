import 'package:flutter/material.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_error_messages.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/download_button.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../governance/domain/governance_entities.dart';
import '../../../governance/pages/governance_labels.dart';
import '../../../governance/pages/governance_widgets.dart' show GovBadge, govDate, govDateTime;
import '../bloc/complaints_admin_cubit.dart';
import 'assignee_form.dart';
import 'management_widgets.dart' show confirmDialog;
import 'membership_governance_widgets.dart' show GovernanceError;
import 'row_decision_view.dart';

/// One complaint: the summary, and on demand the details and the work on it.
class ComplaintAdminCard extends StatefulWidget {
  const ComplaintAdminCard({
    super.key,
    required this.complaint,
    required this.categoryName,
    required this.cubit,
    required this.canManage,
    required this.canInvestigate,
    required this.openFile,
  });

  final Complaint complaint;
  final String? categoryName;
  final ComplaintsAdminCubit cubit;

  /// `complaint.manage`: everything but sending updates.
  final bool canManage;

  /// `complaint.investigate`: sending updates.
  final bool canInvestigate;
  final FileOpener openFile;

  @override
  State<ComplaintAdminCard> createState() => _ComplaintAdminCardState();
}

class _ComplaintAdminCardState extends State<ComplaintAdminCard> {
  bool _isOpen = false;

  /// The last failure came from the assignee form, which shows it itself.
  bool _isAssigning = false;

  Complaint get _c => widget.complaint;
  ComplaintsAdminCubit get _cubit => widget.cubit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _isAssigning ? null : _cubit.errorOf(_c.id);
    return AppCard(
      key: Key('complaint_${_c.id}'),
      margin: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(_c.subject, style: theme.textTheme.titleMedium),
        Text(_c.complainantName ?? '—', style: theme.textTheme.bodyMedium),
        Text(_c.complaintNo, style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GovBadge(complaintTone(_c.status), complaintStatusLabel(l, _c.status)),
        ),
        _deadline(l, l.complaintsModuleSlaAck, _c.slaAck),
        _deadline(l, l.complaintsModuleSlaUpdate, _c.slaUpdate),
        if (error != null) ...[const SizedBox(height: 8), GovernanceError(apiErrorMessage(l, error))],
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (widget.canManage && _c.canAcknowledge)
            _button('Acknowledge', l.complaintsAdminAcknowledge, _acknowledge,
                icon: Icons.check, variant: AppButtonVariant.primary, isMain: true),
          TextButton.icon(
            key: Key('complaintWork_${_c.id}'),
            onPressed: () => setState(() => _isOpen = !_isOpen),
            icon: Icon(_isOpen ? Icons.expand_less : Icons.expand_more),
            label: Text(l.complaintsAdminWork),
          ),
        ]),
        if (_isOpen) ...[const Divider(), ..._details(l), ..._work(l), ..._history(l)],
      ]),
    );
  }

  Widget _deadline(AppLocalizations l, String label, SlaInfo sla) => BadgeRow(
        label: label,
        tone: slaTone(sla.state),
        value: l.govSlaDays(slaLabel(l, sla.state), bnNumber(sla.daysRemaining, locale: l.localeName)),
      );

  List<Widget> _details(AppLocalizations l) => [
        Text(l.complaintsAdminDetailsTitle, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Text(_c.details),
        DetailRow(label: l.complaintsModuleNewCategory, value: widget.categoryName ?? ''),
        DetailRow(label: l.complaintsAdminMetaSubmitted, value: govDateTime(context, _c.submittedAt)),
        DetailRow(label: l.complaintsAdminMetaAcknowledged, value: govDateTime(context, _c.acknowledgedAt)),
        DetailRow(label: l.complaintsAdminAssignee, value: _c.assignedAdminName ?? ''),
        if ((_c.resolutionNote ?? '').isNotEmpty)
          DetailRow(label: l.complaintsModuleResolution, value: _c.resolutionNote!),
        if (widget.canManage) ...[const SizedBox(height: 8), _files(l)],
      ];

  Widget _files(AppLocalizations l) => Wrap(spacing: 8, runSpacing: 8, children: [
        DownloadButton(
          key: Key('complaintLetter_${_c.id}'),
          label: l.membershipReviewPdf,
          fetch: () => _cubit.repository.letter(_c.id),
          fileName: '${_c.complaintNo}.pdf',
          failedMessage: l.memberProfileDownloadFailed,
          openFile: widget.openFile,
        ),
        if (_c.hasEvidence)
          DownloadButton(
            key: Key('complaintEvidence_${_c.id}'),
            label: l.complaintsAdminDownloadEvidence,
            fetch: () => _cubit.repository.evidence(_c.id),
            fileName: '${_c.complaintNo}-evidence',
            failedMessage: l.memberProfileDownloadFailed,
            // The server does not tell the file type in the complaint.
            openFile: (bytes, name) => widget.openFile(bytes, '$name${fileExtensionOf(bytes)}'),
          ),
      ]);

  List<Widget> _work(AppLocalizations l) => [
        if (widget.canManage)
          AssigneeForm(
            fieldKey: Key('complaintAssignee_${_c.id}'),
            buttonKey: Key('complaintAssign_${_c.id}'),
            label: l.complaintsAdminAssigneeId,
            buttonLabel: l.complaintsAdminAssign,
            isSaving: _isAssigning && _cubit.isSaving(_c.id),
            isLocked: _cubit.isLocked,
            errorText: _isAssigning ? _assignError(l, _cubit.errorOf(_c.id)) : null,
            onAssign: (adminId) {
              setState(() => _isAssigning = true);
              return _cubit.assign(_c.id, adminId);
            },
          ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (widget.canInvestigate && _c.canUpdate)
            _button('Update', l.complaintsAdminSendUpdate, _sendUpdate, icon: Icons.send_outlined),
          if (widget.canManage && _c.canResolve)
            _button('Resolve', l.complaintsAdminResolve, _resolve,
                icon: Icons.task_alt, variant: AppButtonVariant.primary),
          if (widget.canManage && _c.canClose)
            _button('Close', l.complaintsAdminClose, _close, icon: Icons.lock_outline, isMain: true),
        ]),
      ];

  /// 404: no such admin; 409: the ID belongs to the accused.
  String? _assignError(AppLocalizations l, Object? error) => switch (error) {
        null => null,
        ApiException(statusCode: 404) => l.complaintsAdminAssigneeNotFound,
        ApiException(statusCode: 409) => l.complaintsAdminAssigneeAccused,
        _ => apiErrorMessage(l, error),
      };

  List<Widget> _history(AppLocalizations l) => [
        const SizedBox(height: 12),
        for (final e in _c.timeline)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text([
              '• ${complaintEventLabel(l, e.event)} — ${govDate(context, e.at)}',
              if ((e.actor ?? '').isNotEmpty) '· ${e.actor}',
              if (_readableNote(e.note) case final note?) '\n   $note',
            ].join(' ')),
          ),
      ];

  /// Audit rows carry machine data (JSON) as their note; that is not text.
  static String? _readableNote(String? note) =>
      note == null || note.trim().isEmpty || note.trimLeft().startsWith('{') ? null : note;

  Widget _button(String key, String label, VoidCallback onPressed,
          {required IconData icon, AppButtonVariant variant = AppButtonVariant.secondary, bool isMain = false}) =>
      AppButton(
        key: Key('complaint${key}_${_c.id}'),
        label: label,
        icon: icon,
        variant: variant,
        loading: isMain && !_isAssigning && _cubit.isSaving(_c.id),
        onPressed: _cubit.isLocked ? null : onPressed,
      );

  void _acknowledge() {
    setState(() => _isAssigning = false);
    _cubit.acknowledge(_c.id);
  }

  Future<void> _sendUpdate() {
    final l = AppLocalizations.of(context);
    return askDecisionText(
      context,
      action: l.complaintsAdminSendUpdate,
      label: l.complaintsAdminUpdateNote,
      send: (text) => _cubit.sendUpdate(_c.id, text),
    );
  }

  Future<void> _resolve() {
    final l = AppLocalizations.of(context);
    return askDecisionText(
      context,
      action: l.complaintsAdminResolve,
      label: l.complaintsModuleResolution,
      warning: l.complaintsAdminResolveWarning,
      send: (text) => _cubit.resolve(_c.id, text),
    );
  }

  Future<void> _close() async {
    final l = AppLocalizations.of(context);
    final yes = await confirmDialog(
      context,
      title: l.complaintsAdminClose,
      message: l.complaintsAdminCloseWarning,
      confirmLabel: l.complaintsAdminClose,
      destructive: true,
    );
    if (!yes || !mounted) return;
    setState(() => _isAssigning = false);
    await _cubit.closeComplaint(_c.id);
  }
}
