import '../../../applicant/domain/application_review.dart';
import '../../../governance/presentation/list_form_cubit.dart';
import '../../data/admin_repository.dart';

/// The server gave the applicant a new password but could not mail it.
class LoginNotMailed implements Exception {
  const LoginNotMailed();
}

/// Review rounds of one application, and "send the login again".
class ReviewHistoryCubit extends ListFormCubit<List<ApplicationReview>> {
  ReviewHistoryCubit(this._repository, this.submissionId);

  final AdminRepository _repository;
  final String submissionId;

  @override
  Future<List<ApplicationReview>> fetch() => _repository.reviewHistory(submissionId);

  Future<bool> resendLogin() => run(() async {
        if (!await _repository.resendApplicantLogin(submissionId)) throw const LoginNotMailed();
      }, reload: false);
}
