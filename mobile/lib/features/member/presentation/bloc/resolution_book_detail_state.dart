part of 'resolution_book_detail_bloc.dart';

/// The one-off jobs on a meeting; one runs at a time.
enum MeetingAction { notice, complete, upload }

class ResolutionBookDetailState extends Equatable {
  const ResolutionBookDetailState({
    this.status = ResolutionBookStatus.loading,
    this.meeting,
    this.error = false,
    this.pdfDownloading = false,
    this.exportError = false,
    this.pdfSavedPath,
    this.statusSavingId,
    this.statusSaveFailed = false,
    this.councilQuorum,
    this.busyAction,
    this.failedAction,
    this.actionError,
    this.resolutionErrors = const {},
  });

  final ResolutionBookStatus status;
  final MeetingDetail? meeting;
  final bool error;
  final bool pdfDownloading;
  final bool exportError;
  final String? pdfSavedPath;

  /// Resolution whose status is being updated (manage permission only).
  final String? statusSavingId;
  final bool statusSaveFailed;

  /// How many must be present at a council sitting; null when unknown.
  final int? councilQuorum;

  final MeetingAction? busyAction;

  /// The last job that failed, and why.
  final MeetingAction? failedAction;
  final Object? actionError;

  /// Refused vote changes, by resolution id.
  final Map<String, Object> resolutionErrors;

  Object? errorOf(MeetingAction action) => failedAction == action ? actionError : null;

  bool isConflict(MeetingAction action) {
    final error = errorOf(action);
    return error is ApiException && error.statusCode == HttpStatus.conflict;
  }

  /// Present members needed for this sitting; null when only the server knows.
  int? get quorumRequired {
    final m = meeting;
    if (m == null) return null;
    return m.quorumRequired ?? (m.councilType == CouncilType.agm ? null : councilQuorum);
  }

  bool get isBelowQuorum {
    final required = quorumRequired;
    return required != null && meeting!.attendancePresent < required;
  }

  ResolutionBookDetailState copyWith({
    ResolutionBookStatus? status,
    MeetingDetail? meeting,
    bool clearError = false,
    bool? error,
    bool? pdfDownloading,
    bool clearExportError = false,
    bool? exportError,
    String? pdfSavedPath,
    bool clearPdfSavedPath = false,
    String? statusSavingId,
    bool clearStatusSaving = false,
    bool clearStatusSaveFailed = false,
    bool? statusSaveFailed,
    int? councilQuorum,
    MeetingAction? busyAction,
    MeetingAction? failedAction,
    Object? actionError,
    bool clearAction = false,
    Map<String, Object>? resolutionErrors,
  }) {
    return ResolutionBookDetailState(
      status: status ?? this.status,
      meeting: meeting ?? this.meeting,
      error: clearError ? false : (error ?? this.error),
      pdfDownloading: pdfDownloading ?? this.pdfDownloading,
      exportError: clearExportError ? false : (exportError ?? this.exportError),
      pdfSavedPath:
          clearPdfSavedPath ? null : (pdfSavedPath ?? this.pdfSavedPath),
      statusSavingId:
          clearStatusSaving ? null : (statusSavingId ?? this.statusSavingId),
      statusSaveFailed: clearStatusSaveFailed
          ? false
          : (statusSaveFailed ?? this.statusSaveFailed),
      councilQuorum: councilQuorum ?? this.councilQuorum,
      busyAction: clearAction ? busyAction : (busyAction ?? this.busyAction),
      failedAction:
          clearAction ? failedAction : (failedAction ?? this.failedAction),
      actionError:
          clearAction ? actionError : (actionError ?? this.actionError),
      resolutionErrors: resolutionErrors ?? this.resolutionErrors,
    );
  }

  @override
  List<Object?> get props => [
        status,
        meeting,
        error,
        pdfDownloading,
        exportError,
        pdfSavedPath,
        statusSavingId,
        statusSaveFailed,
        councilQuorum,
        busyAction,
        failedAction,
        actionError,
        resolutionErrors,
      ];
}
