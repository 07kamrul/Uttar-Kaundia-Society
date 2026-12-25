import '../../../governance/presentation/list_form_cubit.dart';
import '../../data/console_repository.dart';
import '../../domain/login_readiness.dart';

/// Read-only report; loading it again is the only action.
class LoginReadinessCubit extends ListFormCubit<LoginReadiness> {
  LoginReadinessCubit({required LoginReadinessRepository repository}) : _repository = repository;

  final LoginReadinessRepository _repository;

  @override
  Future<LoginReadiness> fetch() => _repository.report();
}
