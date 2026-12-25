import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../../core/format/bn_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../management/presentation/widgets/management_widgets.dart' show confirmDialog;
import '../../../member/presentation/widgets/member_ui.dart' show NoticeBanner, NoticeTone, SyncedTextField;
import '../../data/boundary_review_repository.dart';
import '../../domain/boundary_review_entities.dart';
import '../bloc/boundary_shape_cubit.dart';
import '../widgets/boundary_editor_messages.dart';
import '../widgets/boundary_review_texts.dart';
import '../widgets/review_map.dart';
import '../widgets/vertex_marker.dart';

/// Largest share of the screen the messages under the map may take.
const double _maxPanelShare = 0.45;

/// The committee draws a boundary for a member or corrects one. Pops with the
/// saved boundary.
class BoundaryShapePage extends StatelessWidget {
  const BoundaryShapePage({super.key, required this.repository, this.editing, this.tileProvider});

  final BoundaryReviewRepository repository;

  /// Null draws a new boundary.
  final AdminBoundary? editing;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => BoundaryShapeCubit(repository: repository, editing: editing),
        child: _ShapeView(tileProvider: tileProvider),
      );
}

class _ShapeView extends StatefulWidget {
  const _ShapeView({this.tileProvider});

  final TileProvider? tileProvider;

  @override
  State<_ShapeView> createState() => _ShapeViewState();
}

class _ShapeViewState extends State<_ShapeView> {
  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<void> _askToLeave() async {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final isDiscarded = await confirmDialog(
      context,
      title: l.plotBoundariesDiscardTitle,
      message: l.plotBoundariesDiscardMessage,
      confirmLabel: l.plotBoundariesDiscardConfirm,
      cancelLabel: l.commonCancel,
      destructive: true,
    );
    if (isDiscarded && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = context.read<BoundaryShapeCubit>();
    final isNew = cubit.editing == null;
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? l.plotBoundariesAdd : l.plotBoundariesEdit)),
      body: BlocConsumer<BoundaryShapeCubit, BoundaryShapeState>(
        listenWhen: (a, b) => a.saved != b.saved,
        listener: (context, state) => Navigator.of(context).pop(state.saved),
        builder: (context, state) => PopScope(
          canPop: !state.saving && state.history.isEmpty,
          onPopInvokedWithResult: (didPop, _) => didPop || state.saving ? null : _askToLeave(),
          child: Column(
            children: [
              if (isNew) _OwnerFields(state: state),
              Expanded(
                child: ReviewMap(
                  controller: _map,
                  focus: cubit.editing?.points ?? const [],
                  tileProvider: widget.tileProvider,
                  onTap: state.saving ? (_) {} : cubit.add,
                  layers: [
                    ...reviewShapeLayers(state.points),
                    if (state.points.length == 2)
                      PolylineLayer(polylines: [
                        Polyline(points: state.points, color: reviewShapeColor, strokeWidth: 2),
                      ]),
                    MarkerLayer(markers: [
                      for (final (i, point) in state.points.indexed)
                        vertexMarker(
                          context,
                          controller: _map,
                          index: i,
                          point: point,
                          onMoveStart: cubit.startMove,
                          onMoved: (to) => cubit.move(i, to),
                          onRemove: () => cubit.removeAt(i),
                        ),
                    ]),
                  ],
                ),
              ),
              _Panel(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

class _OwnerFields extends StatelessWidget {
  const _OwnerFields({required this.state});

  final BoundaryShapeState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = context.read<BoundaryShapeCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: SyncedTextField(
              key: const Key('shapeMemberId'),
              label: l.plotBoundariesMemberId,
              value: state.memberId,
              keyboardType: TextInputType.number,
              onChanged: cubit.setMember,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SyncedTextField(
              key: const Key('shapePropertyId'),
              label: l.plotBoundariesPropertyId,
              value: state.propertyId,
              keyboardType: TextInputType.number,
              onChanged: cubit.setProperty,
            ),
          ),
        ],
      ),
    );
  }
}

/// Size of the shape, what is wrong with it, and the buttons.
class _Panel extends StatelessWidget {
  const _Panel({required this.state});

  final BoundaryShapeState state;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cubit = context.read<BoundaryShapeCubit>();
    String n(Object value) => bnNumber(value, locale: l.localeName);
    final check = state.validation;
    final canEdit = !state.saving;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * _maxPanelShare),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.plotBoundariesDrawHint, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text('${l.boundaryEditorVertices(n(state.points.length))} · '
                  '${l.boundaryAreaValues(n(check.areaSqm.toStringAsFixed(1)), n(check.areaShotangsho.toStringAsFixed(2)))} '
                  '(${l.boundaryAreaEstimateTag})'),
              if (check.error != null && state.points.isNotEmpty)
                _banner(boundaryErrorLabel(check.error!, l), NoticeTone.warning),
              if (state.error != null) _banner(reviewErrorText(l, state.error!), NoticeTone.error),
              if (state.overlaps.isNotEmpty) ...[
                for (final o in state.overlaps)
                  Text(['#${n(o.boundaryId)}', if (o.areaSqm != null) l.plotBoundariesSqm(n(o.areaSqm!))].join(' — ')),
                CheckboxListTile(
                  key: const Key('shapeAcceptOverlap'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: state.acceptOverlap,
                  onChanged: canEdit ? (v) => cubit.setAcceptOverlap(v ?? false) : null,
                  title: Text(l.plotBoundariesOverlapAccept),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    tooltip: l.boundaryEditorUndo,
                    onPressed: canEdit && state.history.isNotEmpty ? cubit.undo : null,
                    icon: const Icon(Icons.undo),
                  ),
                  IconButton(
                    tooltip: l.plotBoundariesDrawAgain,
                    onPressed: canEdit && state.points.isNotEmpty ? cubit.clear : null,
                    icon: const Icon(Icons.layers_clear_outlined),
                  ),
                  const Spacer(),
                  AppButton(
                    key: const Key('shapeSave'),
                    label: l.commonSave,
                    loading: state.saving,
                    onPressed: cubit.canSave ? cubit.save : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _banner(String message, NoticeTone tone) => Semantics(
        liveRegion: true,
        child: NoticeBanner(message: message, tone: tone, margin: const EdgeInsets.symmetric(vertical: 8)),
      );
}
