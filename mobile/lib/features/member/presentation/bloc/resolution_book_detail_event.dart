part of 'resolution_book_detail_bloc.dart';

sealed class ResolutionBookDetailEvent extends Equatable {
  const ResolutionBookDetailEvent();

  @override
  List<Object?> get props => const [];
}

final class ResolutionBookDetailLoadRequested
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailLoadRequested(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class ResolutionBookDetailPdfDownloadRequested
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailPdfDownloadRequested();
}

final class ResolutionBookDetailPdfSavedPathCleared
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailPdfSavedPathCleared();
}

final class ResolutionBookDetailResolutionStatusChanged
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailResolutionStatusChanged(
      this.resolutionId, this.status);

  final String resolutionId;
  final ResolutionStatus status;

  @override
  List<Object?> get props => [resolutionId, status];
}

final class ResolutionBookDetailNoticePublished
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailNoticePublished({this.force = false});

  /// Publish although the notice period is too short (audited).
  final bool force;

  @override
  List<Object?> get props => [force];
}

final class ResolutionBookDetailCompleted extends ResolutionBookDetailEvent {
  const ResolutionBookDetailCompleted({this.acknowledgeNoQuorum = false});

  final bool acknowledgeNoQuorum;

  @override
  List<Object?> get props => [acknowledgeNoQuorum];
}

/// Null goes back to the plain counted tally.
final class ResolutionBookDetailVoteModeChanged
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailVoteModeChanged(this.resolutionId, this.mode);

  final String resolutionId;
  final VoteMode? mode;

  @override
  List<Object?> get props => [resolutionId, mode];
}

final class ResolutionBookDetailCastingVoteChanged
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailCastingVoteChanged(this.resolutionId, this.vote);

  final String resolutionId;
  final VoteChoice? vote;

  @override
  List<Object?> get props => [resolutionId, vote];
}

final class ResolutionBookDetailRecordingAdded
    extends ResolutionBookDetailEvent {
  const ResolutionBookDetailRecordingAdded(this.file);

  final MeetingFile file;

  @override
  List<Object?> get props => [file];
}
