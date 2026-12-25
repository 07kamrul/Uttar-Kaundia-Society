import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/phone/phone.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/document_picker.dart';
import '../../../shared/utils/file_utils.dart';
import '../../../shared/widgets/phone_field.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../domain/membership_entities.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import '../presentation/membership_cubit.dart';
import 'governance_labels.dart';
import 'governance_widgets.dart';
import 'membership_labels.dart';

const _ownershipTypes = ['owner', 'co_owner', 'inheritance', 'purchased', 'other'];
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

class MembershipApplyForm extends StatefulWidget {
  const MembershipApplyForm({super.key, required this.state, required this.pickFile});

  final ListFormState<MembershipData> state;
  final DocumentPicker pickFile;

  @override
  State<MembershipApplyForm> createState() => _MembershipApplyFormState();
}

class _MembershipApplyFormState extends State<MembershipApplyForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _father = TextEditingController();
  final _mother = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  String _mobile = '';
  bool _mobileMissing = false;
  String _ownership = _ownershipTypes.first;
  bool _consent = false;
  AttachedFile? _nid;
  AttachedFile? _deed;
  bool _fileTooLarge = false;
  bool _showResult = false;

  List<TextEditingController> get _controllers => [_name, _father, _mother, _email, _address];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ValueChanged<AttachedFile> assign) async {
    try {
      final file = await widget.pickFile();
      if (!mounted) return;
      setState(() {
        _fileTooLarge = false;
        if (file != null) assign(file);
      });
    } on FileTooLargeError {
      if (mounted) setState(() => _fileTooLarge = true);
    }
  }

  Future<void> _submit() async {
    final valid = _form.currentState?.validate() ?? false;
    final mobileOk = phoneErrorKind(_mobile) == null;
    setState(() => _mobileMissing = !mobileOk);
    if (!valid || !mobileOk) return;
    setState(() => _showResult = true);
    final cubit = context.read<MembershipCubit>();
    final outcome = await cubit.apply(
      MembershipApplicationInput(
        fullName: _name.text.trim(),
        fatherName: _father.text.trim(),
        motherName: _mother.text.trim(),
        mobile: _mobile,
        email: _email.text.trim(),
        ownershipType: _ownership,
        addressHouse: _address.text.trim(),
        consent: _consent,
      ),
      MembershipDocuments(nid: _nid, ownership: _deed),
    );
    if (outcome == ApplyOutcome.failed || !mounted) return;
    _reset();
    if (outcome == ApplyOutcome.sent) {
      showAppToast(context, AppLocalizations.of(context).membershipGovApplySuccess);
    }
  }

  void _reset() {
    for (final c in _controllers) {
      c.clear();
    }
    setState(() {
      _mobile = '';
      _ownership = _ownershipTypes.first;
      _consent = false;
      _nid = null;
      _deed = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GovCard(
      title: l10n.membershipGovApplyTitle,
      icon: Icons.description_outlined,
      children: [
        Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ..._fields(l10n),
            ..._files(l10n),
            AppCheckbox(
              key: const Key('applyConsent'),
              label: l10n.membershipGovApplyConsent,
              value: _consent,
              onChanged: (v) => setState(() => _consent = v),
            ),
            const SizedBox(height: 8),
            if (_showResult) GovActionError(error: widget.state.actionError, action: GovAction.other),
            if (context.read<MembershipCubit>().hasUnsentDocuments) const _UnsentDocuments(),
            AppButton(
              key: const Key('applySubmit'),
              label: l10n.membershipGovApplySubmit,
              icon: Icons.send_outlined,
              expanded: true,
              loading: widget.state.busy,
              onPressed: _consent ? _submit : null,
            ),
          ]),
        ),
      ],
    );
  }

  List<Widget> _fields(AppLocalizations l10n) => [
        GovField(key: const Key('applyFullName'), controller: _name, label: l10n.membershipGovApplyFullName),
        GovField(key: const Key('applyFatherName'), controller: _father, label: l10n.membershipGovApplyFatherName),
        GovField(key: const Key('applyMotherName'), controller: _mother, label: l10n.membershipGovApplyMotherName),
        PhoneField(
          value: _mobile,
          label: l10n.membershipGovApplyMobile,
          errorText: _mobileMissing && _mobile.isEmpty ? l10n.govFieldRequired : null,
          onChanged: (v) => setState(() => _mobile = v),
        ),
        const SizedBox(height: 12),
        GovField(
          key: const Key('applyEmail'),
          controller: _email,
          label: l10n.membershipGovApplyEmail,
          keyboardType: TextInputType.emailAddress,
          validator: (v) =>
              requiredText(context, v) ??
              (_emailPattern.hasMatch(v!.trim()) ? null : l10n.registrationValidationEmailInvalid),
        ),
        DropdownButtonFormField<String>(
          key: ValueKey('applyOwnership_$_ownership'),
          initialValue: _ownership,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.membershipGovApplyOwnershipType),
          items: [
            for (final o in _ownershipTypes) DropdownMenuItem(value: o, child: Text(ownershipText(l10n, o))),
          ],
          onChanged: (v) => setState(() => _ownership = v ?? _ownership),
        ),
        const SizedBox(height: 12),
        GovField(
          key: const Key('applyAddress'),
          controller: _address,
          label: l10n.membershipGovApplyAddress,
          required: false,
        ),
      ];

  List<Widget> _files(AppLocalizations l10n) => [
        _FileRow(
          key: const Key('applyPickNid'),
          label: l10n.membershipGovApplyNidDoc,
          file: _nid,
          onPick: () => _pick((f) => _nid = f),
        ),
        _FileRow(
          key: const Key('applyPickOwnership'),
          label: l10n.membershipGovApplyOwnershipDoc,
          file: _deed,
          onPick: () => _pick((f) => _deed = f),
        ),
        if (_fileTooLarge) NoticeBanner(tone: NoticeTone.error, message: l10n.apiErrorFileTooLarge),
      ];
}

class _FileRow extends StatelessWidget {
  const _FileRow({super.key, required this.label, required this.file, required this.onPick});

  final String label;
  final AttachedFile? file;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(file == null ? Icons.attach_file : Icons.check_circle_outline),
        title: Text(label),
        subtitle: Text(file?.fileName ?? AppLocalizations.of(context).govLandPickFile),
        onTap: onPick,
      );
}

class _UnsentDocuments extends StatelessWidget {
  const _UnsentDocuments();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NoticeBanner(
      tone: NoticeTone.warning,
      message: l10n.membershipGovApplyDocumentsNotSent,
      action: TextButton(
        key: const Key('applyResendDocuments'),
        onPressed: context.read<MembershipCubit>().resendDocuments,
        child: Text(l10n.membershipGovApplyResendDocuments),
      ),
    );
  }
}

class MembershipApplicationList extends StatelessWidget {
  const MembershipApplicationList({super.key, required this.applications, required this.onAppeal});

  final List<MembershipApplication> applications;
  final ValueChanged<AppealTarget> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(l10n.membershipGovMyApplications),
      if (applications.isEmpty)
        EmptyState(message: l10n.membershipGovEmptyApplications, icon: Icons.description_outlined),
      for (final a in applications) _ApplicationCard(application: a, onAppeal: onAppeal),
    ]);
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application, required this.onAppeal});

  final MembershipApplication application;
  final ValueChanged<AppealTarget> onAppeal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = application;
    final days = govNumber(context, a.sla.daysRemaining);
    return AppCard(
      title: a.applicationNo,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          GovBadge(membershipTone(a.status), applicationStatusText(l10n, a.status)),
          GovBadge(slaTone(a.sla.state), '${slaLabel(l10n, a.sla.state)} ($days)'),
        ]),
        DetailRow(label: l10n.membershipGovSubmittedAt, value: govDate(context, a.submittedAt)),
        for (final e in a.timeline)
          Text([
            applicationEventText(l10n, e.event),
            govDate(context, e.at),
            if ((e.note ?? '').isNotEmpty) e.note!,
          ].join(' — ')),
        if (a.status == 'rejected') ...[
          DetailRow(label: l10n.membershipGovRejectionReason, value: a.rejectionReason ?? ''),
          TextButton.icon(
            key: Key('appealApplication_${a.id}'),
            onPressed: () => onAppeal(AppealTarget.application(a.id)),
            icon: const Icon(Icons.gavel_outlined),
            label: Text(l10n.membershipGovAppealThis),
          ),
        ],
      ]),
    );
  }
}
