import '../../../governance/domain/governance_entities.dart';
import '../../data/complaints_admin_repository.dart';
import 'row_decision_cubit.dart';

class ComplaintsAdminData {
  const ComplaintsAdminData({required this.complaints, required this.categories});

  final List<Complaint> complaints;
  final List<ComplaintCategory> categories;

  int get overdueCount => complaints.where((c) => c.isOverdue).length;

  /// Null when the names could not be read or the category is new.
  String? categoryName(String key) => categories.where((c) => c.key == key).map((c) => c.label).firstOrNull;
}

/// Every complaint, and what the committee does about each.
class ComplaintsAdminCubit extends RowDecisionCubit<ComplaintsAdminData> {
  ComplaintsAdminCubit(this.repository);

  final ComplaintsAdminRepository repository;

  @override
  Future<ComplaintsAdminData> fetch() async {
    final complaints = await repository.complaints();
    return ComplaintsAdminData(complaints: complaints, categories: await _categories());
  }

  /// Only names: the list is usable without them.
  Future<List<ComplaintCategory>> _categories() async {
    try {
      return state.data?.categories.isNotEmpty ?? false ? state.data!.categories : await repository.categories();
    } on Exception {
      return const [];
    }
  }

  Future<bool> acknowledge(int id) => decide(id, () => repository.acknowledge(id));
  Future<bool> assign(int id, int adminId) => decide(id, () => repository.assign(id, adminId));
  Future<bool> closeComplaint(int id) => decide(id, () => repository.close(id));

  Future<Object?> sendUpdate(int id, String note) => decideInDialog(id, () => repository.sendUpdate(id, note));
  Future<Object?> resolve(int id, String note) => decideInDialog(id, () => repository.resolve(id, note));
}
