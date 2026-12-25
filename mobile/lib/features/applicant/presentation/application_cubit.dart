import '../../governance/presentation/list_form_cubit.dart';
import '../data/applicant_repository.dart';
import '../domain/applicant_application.dart';

class ApplicationCubit extends ListFormCubit<ApplicantApplication> {
  ApplicationCubit(this._repository);

  final ApplicantRepository _repository;

  @override
  Future<ApplicantApplication> fetch() => _repository.getApplication();
}
