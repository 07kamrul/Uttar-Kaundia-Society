import '../../../governance/domain/election_admin_entities.dart';
import '../../../governance/domain/governance_entities.dart';
import '../../data/elections_admin_repository.dart';
import 'row_decision_cubit.dart';

/// Every election, and making a new one.
class ElectionsListCubit extends RowDecisionCubit<List<Election>> {
  ElectionsListCubit(this.repository);

  final ElectionsAdminRepository repository;

  @override
  Future<List<Election>> fetch() => repository.elections();

  /// The new election, or null when it was not saved.
  Future<Election?> create(ElectionDraft draft) async {
    Election? created;
    final ok = await decide('create', () async => created = await repository.create(draft));
    return ok ? created : null;
  }
}

/// One election: its steps, and the decisions on nominations and complaints.
class ElectionDetailCubit extends RowDecisionCubit<ElectionAdminDetail> {
  ElectionDetailCubit(this.repository, this.electionId);

  final ElectionsAdminRepository repository;
  final int electionId;

  /// Rows: nominations and complaints have their own numbering.
  static const Object stageRow = 'stage';
  static Object nominationRow(int id) => ('nomination', id);
  static Object complaintRow(int id) => ('complaint', id);

  @override
  Future<ElectionAdminDetail> fetch() => repository.detail(electionId);

  Future<bool> take(ElectionStep step) => decide(stageRow, () => repository.take(electionId, step));

  Future<bool> decideNomination(int id, {required bool approve}) =>
      decide(nominationRow(id), () => repository.decideNomination(id, approve: approve));

  Future<Object?> decideComplaint(int id, {required bool uphold, required String resolution}) => decideInDialog(
      complaintRow(id), () => repository.decideComplaint(id, uphold: uphold, resolution: resolution));
}
