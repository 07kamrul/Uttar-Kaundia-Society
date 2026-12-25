import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/validation/bd_input.dart' as input;
import '../../data/boundary_review_mappers.dart';
import '../../data/boundary_review_repository.dart';
import '../../domain/boundary_review_entities.dart';
import '../../domain/boundary_validation.dart';
import '../../domain/geo.dart';

class BoundaryShapeState extends Equatable {
  const BoundaryShapeState({
    this.points = const [],
    this.history = const [],
    this.memberId = '',
    this.propertyId = '',
    this.saving = false,
    this.error,
    this.overlaps = const [],
    this.acceptOverlap = false,
    this.saved,
  });

  /// Open ring: the closing point is added when it is sent.
  final List<LatLng> points;
  final List<List<LatLng>> history;
  final String memberId;
  final String propertyId;
  final bool saving;
  final Object? error;

  /// Approved boundaries the last attempt would have overlapped.
  final List<BoundaryOverlap> overlaps;
  final bool acceptOverlap;
  final AdminBoundary? saved;

  BoundaryValidation get validation =>
      validate(points, bbox: SocietyBbox.tryParse(AppConfig.societyBboxRaw));

  BoundaryShapeState copyWith({
    List<LatLng>? points,
    List<List<LatLng>>? history,
    String? memberId,
    String? propertyId,
    bool? saving,
    Object? error,
    bool clearError = false,
    List<BoundaryOverlap>? overlaps,
    bool? acceptOverlap,
    AdminBoundary? saved,
  }) =>
      BoundaryShapeState(
        points: points ?? this.points,
        history: history ?? this.history,
        memberId: memberId ?? this.memberId,
        propertyId: propertyId ?? this.propertyId,
        saving: saving ?? this.saving,
        error: clearError ? null : error ?? this.error,
        overlaps: overlaps ?? this.overlaps,
        acceptOverlap: acceptOverlap ?? this.acceptOverlap,
        saved: saved ?? this.saved,
      );

  @override
  List<Object?> get props =>
      [points, history, memberId, propertyId, saving, error, overlaps, acceptOverlap, saved];
}

/// Draws a boundary for a member, or corrects [editing]. Both go live at once,
/// so overlapping an approved boundary has to be accepted first.
class BoundaryShapeCubit extends Cubit<BoundaryShapeState> {
  BoundaryShapeCubit({required BoundaryReviewRepository repository, this.editing})
      : _repository = repository,
        super(BoundaryShapeState(points: _open(editing?.points ?? const [])));

  final BoundaryReviewRepository _repository;
  final AdminBoundary? editing;

  static List<LatLng> _open(List<LatLng> ring) =>
      ring.length > 1 && ring.first == ring.last ? ring.sublist(0, ring.length - 1) : ring;

  static int? _number(String text) {
    final value = int.tryParse(input.toAsciiDigits(text).trim());
    return value != null && value > 0 ? value : null;
  }

  bool get canSave =>
      !state.saving &&
      state.validation.canSave &&
      (state.overlaps.isEmpty || state.acceptOverlap) &&
      (editing != null || (_number(state.memberId) != null && _number(state.propertyId) != null));

  void add(LatLng point) => _draw([...state.points, point]);

  /// Called once when a drag starts, so the whole drag is one undo step.
  void startMove() => emit(state.copyWith(history: [...state.history, state.points]));

  void move(int index, LatLng point) => _show([
        for (final (i, p) in state.points.indexed) i == index ? point : p,
      ]);

  void removeAt(int index) => _draw([
        for (final (i, p) in state.points.indexed)
          if (i != index) p,
      ]);

  void clear() => _draw(const []);

  void undo() {
    if (state.history.isEmpty) return;
    final previous = state.history.last;
    emit(state.copyWith(history: state.history.sublist(0, state.history.length - 1)));
    _show(previous);
  }

  void _draw(List<LatLng> points) {
    startMove();
    _show(points);
  }

  /// A changed shape has to be checked for overlaps again.
  void _show(List<LatLng> points) =>
      emit(state.copyWith(points: points, overlaps: const [], acceptOverlap: false, clearError: true));

  void setMember(String text) => emit(state.copyWith(memberId: text));

  void setProperty(String text) => emit(state.copyWith(propertyId: text));

  void setAcceptOverlap(bool value) => emit(state.copyWith(acceptOverlap: value));

  Future<void> save() async {
    if (!canSave) return;
    emit(state.copyWith(saving: true, clearError: true));
    try {
      final boundary = await _send();
      if (!isClosed) emit(state.copyWith(saving: false, saved: boundary));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(
        saving: false,
        error: e,
        overlaps: e is ApiException ? overlapsFromBody(e.responseBody) : const [],
        acceptOverlap: false,
      ));
    }
  }

  Future<AdminBoundary> _send() {
    final current = editing;
    return current == null
        ? _repository.create(
            memberId: _number(state.memberId)!,
            propertyId: _number(state.propertyId)!,
            points: state.points,
            confirmOverlap: state.acceptOverlap,
          )
        : _repository.edit(
            id: current.id,
            propertyId: current.propertyId,
            points: state.points,
            confirmOverlap: state.acceptOverlap,
          );
  }
}
