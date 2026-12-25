import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' show TileProvider;

import '../../../../core/auth/session.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/feature_flags/feature_flag.dart';
import '../../../../core/feature_flags/feature_flag_builder.dart' show flagEnabled;
import '../../../../core/format/bn_format.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/layout/responsive.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/download_utils.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../management/presentation/widgets/management_record_widgets.dart';
import '../../../management/presentation/widgets/reason_dialog.dart';
import '../../../member/presentation/widgets/member_ui.dart' show Gutter, NoticeBanner, NoticeTone;
import '../../../registration/data/config_list_repository.dart';
import '../../data/boundary_review_repository.dart';
import '../../domain/boundary_review_entities.dart';
import '../bloc/boundary_review_cubit.dart';
import '../widgets/boundary_review_detail.dart';
import '../widgets/boundary_review_texts.dart';
import '../widgets/boundary_versions_sheet.dart';
import 'boundary_shape_page.dart';

const _rejectReasonCategory = 'reject_reason_boundary';

/// Used when the config list is empty or cannot be loaded (Angular
/// FALLBACK_REASONS); these are sent to the member, so they are data.
const _rejectReasonFallback = ['সীমানা দাগের সাথে মিলছে না', 'অন্য সীমানার উপর পড়েছে'];

/// Limits of the server.
const _maxNoteLength = 2000;
const _minDeleteReason = 3;
const _minDisputeNote = 5;

/// Committee review of member-drawn plot boundaries (Angular plot-boundaries).
class BoundaryReviewPage extends StatelessWidget {
  const BoundaryReviewPage({
    super.key,
    this.repository,
    this.canManage,
    this.tileProvider,
    this.reasonSuggestions,
    this.openFile = saveAndOpenFile,
  });

  final BoundaryReviewRepository? repository;

  /// boundary.manage; read from the session when null.
  final bool? canManage;
  final TileProvider? tileProvider;
  final Future<List<String>> Function()? reasonSuggestions;
  final FileOpener openFile;

  static Future<List<String>> _configuredReasons() async => flagEnabled(FeatureFlag.adminConsole)
      ? await ConfigListRepository(apiClient: sl<ApiClient>())
          .getValues(_rejectReasonCategory, _rejectReasonFallback)
      : const [];

  @override
  Widget build(BuildContext context) {
    final source = repository ?? BoundaryReviewRepository(apiClient: sl<ApiClient>());
    return BlocProvider(
      create: (_) => BoundaryReviewCubit(repository: source)..load(),
      child: _View(
        repository: source,
        canManage: canManage ?? sl<SessionManager>().session?.can(AppPermissions.boundaryManage) ?? false,
        tileProvider: tileProvider,
        reasonSuggestions: reasonSuggestions ?? _configuredReasons,
        openFile: openFile,
      ),
    );
  }
}

class _View extends StatefulWidget {
  const _View({
    required this.repository,
    required this.canManage,
    required this.reasonSuggestions,
    required this.openFile,
    this.tileProvider,
  });

  final BoundaryReviewRepository repository;
  final bool canManage;
  final TileProvider? tileProvider;
  final Future<List<String>> Function() reasonSuggestions;
  final FileOpener openFile;

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  bool _exporting = false;

  BoundaryReviewCubit get _cubit => context.read<BoundaryReviewCubit>();
  AppLocalizations get _l => AppLocalizations.of(context);
  String _n(Object value) => bnNumber(value, locale: _l.localeName);

  @override
  Widget build(BuildContext context) => BlocBuilder<BoundaryReviewCubit, BoundaryReviewState>(
        builder: (context, state) {
          final selected = state.selected;
          return PopScope(
            canPop: selected == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _cubit.clearSelection();
            },
            child: PageBody(
              onRefresh: _cubit.load,
              children: [
                _header(state),
                if (state.done case final done?)
                  Semantics(
                    liveRegion: true,
                    child: NoticeBanner(message: reviewDoneText(_l, done), tone: NoticeTone.success),
                  ),
                if (selected != null)
                  BoundaryReviewDetail(
                    boundary: selected,
                    reference: state.reference,
                    canManage: widget.canManage,
                    exporting: _exporting,
                    tileProvider: widget.tileProvider,
                    onBack: _cubit.clearSelection,
                    onAction: (action) => _run(action, selected),
                  )
                else ...[
                  if (widget.canManage) _tabs(state),
                  if (state.tab == BoundaryReviewTab.queue) ..._queue(state) else ..._disputes(state),
                ],
              ],
            ),
          );
        },
      );

  Widget _header(BoundaryReviewState state) => PageHeader(
        icon: Icons.map_outlined,
        title: _l.navPlotBoundaries,
        subtitle: state.tab == BoundaryReviewTab.queue
            ? _l.plotBoundariesSubtitle
            : _l.plotBoundariesDisputesSubtitle,
        actions: [
          if (state.pendingCount > 0)
            Semantics(
              label: _l.plotMapStatusPending,
              child: StatusBadge(kind: StatusKind.pending, label: _n(state.pendingCount)),
            ),
        ],
      );

  Widget _tabs(BoundaryReviewState state) => ManagementFilterChips<BoundaryReviewTab>(
        options: [
          (BoundaryReviewTab.queue, _l.plotBoundariesTabQueue),
          (BoundaryReviewTab.disputes, _l.plotBoundariesTabDisputes),
        ],
        selected: state.tab,
        onSelected: _cubit.showTab,
      );

  /// Loading or failure; null when the rows can be shown.
  Widget? _pending(BoundaryReviewState state) {
    if (state.loading) return const SkeletonLoader(lines: 3, height: 80);
    if (state.loadError != null) return InlineError(message: _l.plotBoundariesLoadFailed, onRetry: _cubit.load);
    return null;
  }

  List<Widget> _queue(BoundaryReviewState state) {
    final rows = state.visible;
    return [
      ManagementFilterChips<BoundaryQueueStatus>(
        options: [for (final s in BoundaryQueueStatus.values) (s, queueStatusText(_l, s))],
        selected: state.status,
        onSelected: _cubit.showStatus,
      ),
      Gutter(
        child: TextFormField(
          key: const Key('boundarySearch'),
          initialValue: state.search,
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), labelText: _l.plotBoundariesSearch),
          textInputAction: TextInputAction.search,
          onChanged: _cubit.searchFor,
        ),
      ),
      if (widget.canManage)
        Gutter(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              key: const Key('boundaryAdd'),
              label: _l.plotBoundariesAdd,
              icon: Icons.add,
              onPressed: () => _draw(null),
            ),
          ),
        ),
      if (_pending(state) case final pending?)
        pending
      else if (rows.isEmpty)
        EmptyState(message: _l.plotBoundariesEmpty, icon: Icons.map_outlined)
      else ...[
        Gutter(child: Text(_l.plotBoundariesCount(_n(rows.length)))),
        for (final b in rows) _BoundaryRow(boundary: b, onOpen: () => _cubit.select(b)),
      ],
    ];
  }

  List<Widget> _disputes(BoundaryReviewState state) => [
        ManagementFilterChips<DisputeStatus>(
          options: [for (final s in DisputeStatus.values) (s, disputeStatusText(_l, s))],
          selected: state.disputeStatus,
          onSelected: _cubit.showDisputes,
        ),
        if (_pending(state) case final pending?)
          pending
        else if (state.disputes.isEmpty)
          EmptyState(message: _l.plotBoundariesDisputesEmpty, icon: Icons.shield_outlined)
        else
          for (final d in state.disputes)
            _DisputeCard(dispute: d, onClose: (dismiss) => _closeDispute(d, dismiss: dismiss)),
      ];

  Future<void> _run(BoundaryAction action, AdminBoundary boundary) => switch (action) {
        BoundaryAction.approve => _approve(boundary),
        BoundaryAction.reject => _reject(boundary),
        BoundaryAction.edit => _draw(boundary),
        BoundaryAction.delete => _delete(boundary),
        BoundaryAction.versions =>
          showBoundaryVersions(context, load: () => widget.repository.versions(boundary.id)),
        BoundaryAction.evidence => _export(boundary),
      };

  String? _failure(AppLocalizations l, Object? error) => error == null ? null : reviewErrorText(l, error);

  Future<void> _approve(AdminBoundary boundary) async {
    final (l, cubit) = (_l, _cubit);
    await showReasonDialog(
      context,
      title: l.plotBoundariesApprove,
      summary: _summary(boundary),
      label: l.plotBoundariesNoteOptional,
      confirmLabel: l.plotBoundariesApprove,
      isDestructive: false,
      maxLength: _maxNoteLength,
      onSubmit: (note) async => _failure(l, await cubit.approve(boundary, note)),
    );
  }

  Future<void> _reject(AdminBoundary boundary) async {
    final (l, cubit) = (_l, _cubit);
    await showReasonDialog(
      context,
      title: l.plotBoundariesReject,
      summary: _summary(boundary),
      suggestions: widget.reasonSuggestions(),
      label: l.plotBoundariesNoteRequired,
      confirmLabel: l.plotBoundariesReject,
      maxLength: _maxNoteLength,
      validator: (text) => text.isEmpty ? l.plotBoundariesNoteNeeded : null,
      onSubmit: (note) async => _failure(l, await cubit.reject(boundary, note)),
    );
  }

  Future<void> _delete(AdminBoundary boundary) async {
    final (l, cubit) = (_l, _cubit);
    await showReasonDialog(
      context,
      title: l.plotBoundariesDelete,
      summary: '${_summary(boundary)}\n${l.plotBoundariesDeleteWarning}',
      label: l.plotBoundariesReasonRequired,
      confirmLabel: l.commonDelete,
      maxLength: _maxNoteLength,
      validator: (text) => text.length < _minDeleteReason ? l.plotBoundariesReasonShort : null,
      onSubmit: (reason) async => _failure(l, await cubit.delete(boundary, reason)),
    );
  }

  Future<void> _closeDispute(BoundaryDispute dispute, {required bool dismiss}) async {
    final (l, cubit) = (_l, _cubit);
    await showReasonDialog(
      context,
      title: '${dismiss ? l.plotBoundariesDismiss : l.plotBoundariesResolve} #${_n(dispute.boundaryId)}',
      label: l.plotBoundariesNoteRequired,
      confirmLabel: l.commonConfirmModalConfirmButton,
      isDestructive: dismiss,
      maxLength: _maxNoteLength,
      validator: (text) => text.length < _minDisputeNote ? l.plotBoundariesNoteShort : null,
      onSubmit: (note) async => _failure(l, await cubit.resolveDispute(dispute, note, dismiss: dismiss)),
    );
  }

  Future<void> _draw(AdminBoundary? boundary) async {
    final cubit = _cubit;
    final saved = await Navigator.of(context).push<AdminBoundary>(MaterialPageRoute(
      builder: (_) => BoundaryShapePage(
        repository: widget.repository,
        editing: boundary,
        tileProvider: widget.tileProvider,
      ),
    ));
    if (saved != null) await cubit.shapeSaved(saved);
  }

  Future<void> _export(AdminBoundary boundary) async {
    final l = _l;
    setState(() => _exporting = true);
    try {
      final bundle = await widget.repository.evidence(boundary.id);
      final text = const JsonEncoder.withIndent('  ').convert(bundle);
      await widget.openFile(utf8.encode(text), 'boundary-${boundary.id}-evidence.geojson');
    } catch (e) {
      if (mounted) showAppToast(context, reviewErrorText(l, e), error: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _summary(AdminBoundary b) =>
      ['#${_n(b.id)}', if (b.dagSummary case final dag?) _n(dag), b.memberName].join(' · ');
}

class _BoundaryRow extends StatelessWidget {
  const _BoundaryRow({required this.boundary, required this.onOpen});

  final AdminBoundary boundary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final b = boundary;
    String n(Object value) => bnNumber(value, locale: l.localeName);
    return Card(
      key: Key('boundaryRow${b.id}'),
      margin: EdgeInsets.symmetric(horizontal: context.pageGutter, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        title: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(b.dagSummary == null ? '#${n(b.id)}' : n(b.dagSummary!)),
            StatusBadge(kind: queueStatusKind(b.status), label: queueStatusText(l, b.status)),
          ],
        ),
        subtitle: Text([
          b.memberName,
          l.plotBoundariesVersionNo(n(b.currentVersion)),
          if (b.areaSqm != null) l.plotBoundariesSqm(n(b.areaSqm!)),
        ].join(' · ')),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _DisputeCard extends StatelessWidget {
  const _DisputeCard({required this.dispute, required this.onClose});

  final BoundaryDispute dispute;
  final ValueChanged<bool> onClose;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final d = dispute;
    String n(Object value) => bnNumber(value, locale: l.localeName);
    return AppCard(
      title: ['#${n(d.boundaryId)}', if (d.otherBoundaryId != null) '#${n(d.otherBoundaryId!)}'].join(' ↔ '),
      trailing: StatusBadge(kind: disputeStatusKind(d.status), label: disputeStatusText(l, d.status)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (d.overlapSqm != null)
            Text('${l.plotBoundariesOverlapArea}: ${l.plotBoundariesSqm(n(d.overlapSqm!))}'),
          if (d.note != null) Text(d.note!),
          if (d.resolutionNote != null) Text('${l.plotBoundariesResolutionNote}: ${d.resolutionNote}'),
          if (d.status == DisputeStatus.open) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                AppButton(label: l.plotBoundariesResolve, onPressed: () => onClose(false)),
                AppButton(
                  label: l.plotBoundariesDismiss,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => onClose(true),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
