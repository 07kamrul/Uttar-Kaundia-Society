import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' show TileProvider;
import 'package:latlong2/latlong.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/phone_display.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone;
import '../../domain/boundary_review_entities.dart';
import 'boundary_review_texts.dart';
import 'review_map.dart';

/// What the committee can do with the open boundary.
enum BoundaryAction { approve, reject, edit, delete, versions, evidence }

const double _mapHeight = 260;

/// One boundary with its shape, declared facts and actions.
class BoundaryReviewDetail extends StatelessWidget {
  const BoundaryReviewDetail({
    super.key,
    required this.boundary,
    required this.reference,
    required this.canManage,
    required this.onAction,
    required this.onBack,
    this.exporting = false,
    this.tileProvider,
  });

  final AdminBoundary boundary;
  final List<List<LatLng>> reference;
  final bool canManage;
  final bool exporting;
  final ValueChanged<BoundaryAction> onAction;
  final VoidCallback onBack;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final b = boundary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: Text(l.plotBoundariesBackToList),
          ),
        ),
        AppCard(
          title: '${l.plotBoundariesPreviewTitle} #${bnNumber(b.id, locale: l.localeName)}',
          trailing: StatusBadge(kind: queueStatusKind(b.status), label: queueStatusText(l, b.status)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (b.hasShape)
                SizedBox(
                  height: _mapHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ReviewMap(
                      key: ValueKey((b.id, b.currentVersion)),
                      focus: b.points,
                      layers: reviewShapeLayers(b.points, reference: reference),
                      tileProvider: tileProvider,
                    ),
                  ),
                )
              else
                EmptyState(message: l.plotBoundariesNoGeometry, icon: Icons.map_outlined),
              const SizedBox(height: 12),
              ..._notices(l),
              _Facts(boundary: b),
              const SizedBox(height: 12),
              _actions(l),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _notices(AppLocalizations l) {
    final b = boundary;
    Widget notice(String message, NoticeTone tone) =>
        NoticeBanner(message: message, tone: tone, margin: const EdgeInsets.only(bottom: 8));
    return [
      if (b.pendingVersionId != null) notice(l.plotBoundariesPendingNotice, NoticeTone.warning),
      if (b.isDisputed) notice(l.plotMapStatusDisputed, NoticeTone.error),
      if (b.status == BoundaryQueueStatus.rejected && b.reviewNote != null)
        notice('${l.plotBoundariesRejectionNote}: ${b.reviewNote}', NoticeTone.error),
      if (b.isDeleted && b.deletedReason != null)
        notice('${l.plotBoundariesDeletedReason}: ${b.deletedReason}', NoticeTone.error),
    ];
  }

  Widget _actions(AppLocalizations l) {
    Widget button(BoundaryAction action, String key, String label, IconData icon,
            [AppButtonVariant variant = AppButtonVariant.secondary]) =>
        AppButton(
          key: Key(key),
          label: label,
          icon: icon,
          variant: variant,
          loading: action == BoundaryAction.evidence && exporting,
          onPressed: () => onAction(action),
        );
    final canDecide = boundary.pendingVersionId != null;
    final canChange = canManage && !boundary.isDeleted;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (canDecide) ...[
          button(BoundaryAction.approve, 'boundaryApprove', l.plotBoundariesApprove, Icons.check_circle_outline,
              AppButtonVariant.primary),
          button(BoundaryAction.reject, 'boundaryReject', l.plotBoundariesReject, Icons.close,
              AppButtonVariant.danger),
        ],
        if (canChange) ...[
          button(BoundaryAction.edit, 'boundaryEdit', l.plotBoundariesEdit, Icons.edit_outlined),
          button(BoundaryAction.delete, 'boundaryDelete', l.plotBoundariesDelete, Icons.delete_outline),
        ],
        button(BoundaryAction.versions, 'boundaryVersions', l.plotBoundariesVersions, Icons.history),
        if (canManage)
          button(BoundaryAction.evidence, 'boundaryEvidence', l.plotBoundariesEvidence, Icons.download_outlined),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.boundary});

  final AdminBoundary boundary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final b = boundary;
    String n(Object? value) => value == null ? '—' : bnNumber(value, locale: l.localeName);
    final area = b.areaSqm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DetailRow(label: l.plotBoundariesMember, value: b.memberName, icon: Icons.person_outline),
        if (b.memberMobile != null) PhoneDisplay(b.memberMobile),
        DetailRow(label: l.plotBoundariesKhatian, value: n(b.khatianNo), icon: Icons.description_outlined),
        DetailRow(label: l.plotBoundariesDag, value: n(b.dagSummary), icon: Icons.place_outlined),
        DetailRow(label: l.plotBoundariesProperty, value: '#${n(b.propertyId)}', icon: Icons.home_work_outlined),
        DetailRow(label: l.plotMapDetailsLandQuantity, value: n(b.landQuantity), icon: Icons.layers_outlined),
        DetailRow(
          label: l.plotMapDetailsArea,
          value: area == null ? '—' : l.boundaryAreaValues(n(area), n(b.areaShotangsho)),
          icon: Icons.square_foot,
        ),
        DetailRow(
          label: l.plotBoundariesRsMatch,
          value: b.rsPlotNo == null
              ? l.plotBoundariesRsNoMatch
              : l.plotBoundariesRsMatchValue(n(b.rsPlotNo), n(b.rsMatchPct)),
          icon: Icons.map_outlined,
        ),
      ],
    );
  }
}
