import '../../../governance/presentation/list_form_cubit.dart';
import '../../../registers/domain/fund_controls_entities.dart';
import '../../data/finance_repository.dart';

/// Published audit reports shown under the fund figures.
class AuditReportsCubit extends ListFormCubit<List<AuditReport>> {
  AuditReportsCubit(this._repository);

  final FinanceRepository _repository;

  @override
  Future<List<AuditReport>> fetch() => _repository.getAuditReports();

  Future<List<int>> download(int id) => _repository.auditReportFile(id);
}
