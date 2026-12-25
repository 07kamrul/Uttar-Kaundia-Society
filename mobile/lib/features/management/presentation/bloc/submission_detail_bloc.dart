import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/enums.dart';
import '../../../applicant/domain/application_review.dart';
import '../../data/admin_repository.dart';
import '../../domain/admin_entities.dart';

part 'submission_detail_event.dart';
part 'submission_detail_state.dart';

/// Action error: the server did everything but could not mail the applicant.
const rejectEmailFailed = 'rejectEmailFailed';

class SubmissionDetailBloc
    extends Bloc<SubmissionDetailEvent, SubmissionDetailState> {
  SubmissionDetailBloc({required AdminRepository repository, required this.id})
      : _repository = repository,
        super(const SubmissionDetailData()) {
    on<SubmissionDetailLoadRequested>((event, emit) => _load(emit));
    on<SubmissionDetailApproveRequested>(
        (event, emit) => _approve(event.completer, emit));
    on<SubmissionDetailRejectRequested>(
        (event, emit) => _reject(event, emit));
    on<SubmissionDetailResendNotificationRequested>(
        (event, emit) => _resendNotification(emit));
    on<SubmissionDetailAttachmentReplaceRequested>(
        (event, emit) => _replaceAttachment(event.kind, event.filePath, emit));
    on<SubmissionDetailDocumentReplaceRequested>(
        (event, emit) => _replaceDocument(event.docId, event.filePath, emit));
    on<SubmissionDetailDagFillRequested>((event, emit) => _refreshAfter(
        emit,
        () => _repository.fillDag(id, event.propertyId,
            dagNoCs: event.dagNoCs, dagNoRs: event.dagNoRs)));
    on<SubmissionDetailPhotoUploadRequested>((event, emit) =>
        _refreshAfter(emit, () => _repository.uploadMemberPhoto(id, event.filePath)));
  }

  final String id;
  final AdminRepository _repository;

  /// Current state; copyWith returns the base state type, so never
  /// downcast here (that would silently reset to defaults).
  SubmissionDetailState get _d => state;

  Future<void> _load(Emitter<SubmissionDetailState> emit) async {
    emit(const SubmissionDetailData(loading: true));
    try {
      final submission = await _repository.getSubmission(id);
      emit(SubmissionDetailData(loading: false, submission: submission));
    } catch (e) {
      emit(SubmissionDetailData(loading: false, error: e));
    }
  }

  Future<void> _approve(
      Completer<bool>? completer, Emitter<SubmissionDetailState> emit) async {
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      await _repository.approveSubmission(id);
      emit(_d.copyWith(busy: false, approveCompleted: true));
      completer?.complete(true);
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
      completer?.complete(false);
    }
  }

  Future<void> _reject(
      SubmissionDetailRejectRequested event, Emitter<SubmissionDetailState> emit) async {
    final completer = event.completer;
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      final emailSent = await _repository.rejectSubmission(id, event.reason, event.fields);
      if (emailSent) {
        emit(_d.copyWith(busy: false, rejectEmailSent: true));
        completer?.complete(true);
        return;
      }
      emit(_d.copyWith(
        busy: false,
        submission: state.submission?.copyWith(
          status: SubmissionStatus.rejected,
          rejectionReason: event.reason,
          notificationStatus: 'failed',
        ),
      ));
      completer?.complete(false);
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
      completer?.complete(false);
    }
  }

  Future<void> _resendNotification(Emitter<SubmissionDetailState> emit) async {
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      final sent = await _repository.resendRejectionNotification(id);
      if (!sent) {
        emit(_d.copyWith(busy: false, actionError: () => rejectEmailFailed));
        return;
      }
      emit(_d.copyWith(
        busy: false,
        submission: state.submission?.copyWith(notificationStatus: 'sent'),
      ));
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
    }
  }

  Future<void> _replaceAttachment(
      String kind, String filePath, Emitter<SubmissionDetailState> emit) async {
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      final submission =
          await _repository.replaceAttachment(id, kind, filePath);
      emit(_d.copyWith(busy: false, submission: submission));
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
    }
  }

  Future<void> _replaceDocument(String docId, String filePath,
      Emitter<SubmissionDetailState> emit) async {
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      final submission = await _repository.replaceDocument(id, docId, filePath);
      emit(_d.copyWith(busy: false, submission: submission));
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
    }
  }

  /// Runs a mutation that returns the refreshed submission.
  Future<void> _refreshAfter(Emitter<SubmissionDetailState> emit,
      Future<SubmissionDetail> Function() action) async {
    emit(_d.copyWith(busy: true, actionError: () => null));
    try {
      final submission = await action();
      emit(_d.copyWith(busy: false, submission: submission));
    } catch (e) {
      emit(_d.copyWith(busy: false, actionError: () => e));
    }
  }
}
