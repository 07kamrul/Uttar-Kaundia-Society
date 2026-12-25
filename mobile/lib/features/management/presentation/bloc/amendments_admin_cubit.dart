import '../../../governance/domain/governance_entities.dart';
import '../../data/amendments_admin_repository.dart';
import 'row_decision_cubit.dart';

class AmendmentsAdminData {
  const AmendmentsAdminData({required this.proposals, required this.versions, required this.meetings});

  final List<AmendmentProposal> proposals;

  /// Null when they could not be read; empty means there is no version yet.
  final List<ConstitutionVersion>? versions;

  /// Empty also when they could not be read.
  final List<AmendmentMeeting> meetings;
}

/// All proposals, the version register, and what the committee decides.
class AmendmentsAdminCubit extends RowDecisionCubit<AmendmentsAdminData> {
  AmendmentsAdminCubit(this.repository);

  static const Object createRow = 'create';
  static const Object seedRow = 'seed';

  final AmendmentsAdminRepository repository;

  @override
  Future<AmendmentsAdminData> fetch() async {
    final versions = _orNull(repository.versions);
    final meetings = _orNull(repository.meetings);
    return AmendmentsAdminData(
      proposals: await repository.proposals(),
      versions: await versions,
      meetings: await meetings ?? const [],
    );
  }

  /// Proposals can be worked on without the other two lists.
  static Future<T?> _orNull<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on Exception {
      return null;
    }
  }

  Future<bool> create({
    required String title,
    required String rationale,
    required String proposedText,
    required bool isDissolution,
  }) =>
      decide(
          createRow,
          () => repository.create(
              title: title, rationale: rationale, proposedText: proposedText, isDissolution: isDissolution));

  Future<bool> attachMeeting(int id, int meetingId) => decide(id, () => repository.attachMeeting(id, meetingId));

  Future<bool> seed(String fullText) => decide(seedRow, () => repository.seed(fullText));

  Future<Object?> decideVotes(int id, VoteTally votes) => decideInDialog(id, () => repository.decide(id, votes));

  Future<Object?> reject(int id, String reason) => decideInDialog(id, () => repository.reject(id, reason));
}
