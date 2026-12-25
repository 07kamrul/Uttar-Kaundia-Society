import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../member/presentation/widgets/member_ui.dart';
import '../data/membership_repository.dart';
import '../domain/membership_entities.dart';
import '../presentation/governance_errors.dart';
import '../presentation/list_form_cubit.dart';
import '../presentation/my_data_cubit.dart';
import 'governance_widgets.dart';
import 'membership_labels.dart';

/// "আমার তথ্য দেখুন / সংশোধনের অনুরোধ" on the profile page (Angular
/// MyDataPanelComponent): own papers, a correction request and earlier ones.
class MyDataCard extends StatelessWidget {
  const MyDataCard({super.key, this.repository, this.openFile = saveAndOpenFile});

  final MembershipRepository? repository;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => MyDataCubit(
        repository ?? MembershipRepository(apiClient: sl<ApiClient>()),
        openFile: openFile,
      )..load(),
      child: BlocBuilder<MyDataCubit, ListFormState<MyData>>(
        builder: (context, state) {
          final data = state.data;
          return GovCard(
            title: l10n.myDataTitle,
            icon: Icons.visibility_outlined,
            children: [
              if (data == null)
                const SkeletonLoader(lines: 3)
              else ...[
                _BlockTitle(l10n.myDataDocuments, icon: Icons.description_outlined),
                _Documents(documents: data.documents),
                const Divider(height: 32),
                _BlockTitle(l10n.myDataRequestCorrection, icon: Icons.edit_outlined),
                _CorrectionForm(state: state),
                const Divider(height: 32),
                _BlockTitle(l10n.myDataMyRequests, icon: Icons.inbox_outlined),
                _Requests(requests: data.corrections),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BlockTitle extends StatelessWidget {
  const _BlockTitle(this.text, {required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.titleSmall)),
      ]),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => InlineError(
        message: AppLocalizations.of(context).commonLoadFailed,
        onRetry: context.read<MyDataCubit>().load,
      );
}

class _Documents extends StatefulWidget {
  const _Documents({required this.documents});

  final List<MyDocument>? documents;

  @override
  State<_Documents> createState() => _DocumentsState();
}

class _DocumentsState extends State<_Documents> {
  MyDocument? _opening;
  bool _failed = false;

  Future<void> _open(MyDocument document) async {
    setState(() {
      _opening = document;
      _failed = false;
    });
    final ok = await context.read<MyDataCubit>().open(document);
    if (!mounted) return;
    setState(() {
      _opening = null;
      _failed = !ok;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final documents = widget.documents;
    if (documents == null) return const _LoadError();
    if (documents.isEmpty) return Text(l10n.myDataNoDocuments);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final d in documents)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.description_outlined),
          title: Text(documentLabel(l10n, d)),
          trailing: _opening == d
              ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download_outlined),
          onTap: _opening == null ? () => _open(d) : null,
        ),
      if (_failed) NoticeBanner(tone: NoticeTone.error, margin: EdgeInsets.zero, message: l10n.myDataDownloadError),
    ]);
  }
}

class _CorrectionForm extends StatefulWidget {
  const _CorrectionForm({required this.state});

  final ListFormState<MyData> state;

  @override
  State<_CorrectionForm> createState() => _CorrectionFormState();
}

class _CorrectionFormState extends State<_CorrectionForm> {
  final _form = GlobalKey<FormState>();
  final _field = TextEditingController();
  final _value = TextEditingController();
  final _reason = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _field.dispose();
    _value.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _sent = false);
    final ok = await context.read<MyDataCubit>().requestCorrection(
          field: _field.text.trim(),
          value: _value.text.trim(),
          reason: _reason.text.trim(),
        );
    if (!ok || !mounted) return;
    for (final c in [_field, _value, _reason]) {
      c.clear();
    }
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GovField(key: const Key('correctionField'), controller: _field, label: l10n.myDataField),
        GovField(key: const Key('correctionValue'), controller: _value, label: l10n.myDataRequestedValue),
        GovField(key: const Key('correctionReason'), controller: _reason, label: l10n.myDataReason, lines: 3),
        if (_sent)
          Semantics(
            liveRegion: true,
            child: NoticeBanner(tone: NoticeTone.success, margin: _bannerMargin, message: l10n.myDataSubmitSuccess),
          ),
        GovActionError(error: widget.state.actionError, action: GovAction.other),
        AppButton(
          key: const Key('correctionSubmit'),
          label: l10n.myDataSubmit,
          icon: Icons.send_outlined,
          expanded: true,
          loading: widget.state.busy,
          onPressed: _submit,
        ),
      ]),
    );
  }
}

const _bannerMargin = EdgeInsets.only(bottom: 12);

class _Requests extends StatelessWidget {
  const _Requests({required this.requests});

  final List<DataCorrection>? requests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = requests;
    if (rows == null) return const _LoadError();
    if (rows.isEmpty) return Text(l10n.myDataNoRequests);
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.field, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            Text(r.requestedValue),
            const SizedBox(height: 4),
            GovBadge(membershipTone(r.status), correctionStatusText(l10n, r.status)),
          ]),
        ),
    ]);
  }
}
