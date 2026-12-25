import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../registration/data/registration_repository.dart';
import '../../registration/domain/correction_start.dart';
import '../../registration/domain/registration_form.dart';
import '../domain/applicant_application.dart';
import '../domain/applicant_mapper.dart';

/// The rejected applicant's own application: read, correct, resubmit.
/// [submit] replaces the wizard's POST /submissions, so the same record is
/// updated and sent back for review.
class ApplicantRepository extends RegistrationRepository {
  ApplicantRepository({required super.apiClient, super.flagsProvider}) : _api = apiClient;

  final ApiClient _api;
  static const _base = '/applicant/application';

  Future<ApplicantApplication> getApplication() async =>
      applicantApplicationFromApi(await _api.getUri(_base) as Map<dynamic, dynamic>);

  /// The stored application for the wizard; null when it is locked.
  Future<CorrectionStart?> loadCorrection() async => correctionFrom(await getApplication());

  @override
  Future<SubmissionResult> submit(
    RegistrationForm form, {
    required String admissionFee,
    required String subscription,
  }) async {
    final body = await buildSubmissionForm(form, admissionFee: admissionFee, subscription: subscription);
    try {
      final saved = applicantApplicationFromApi(await _api.putMultipart(_base, body) as Map<dynamic, dynamic>);
      await _api.post('$_base/resubmit', <String, dynamic>{});
      return SubmissionResult(id: saved.id);
    } on ApiException catch (e) {
      throw _mapError(e);
    }
  }

  /// Every 409 except "locked" means another application already uses this
  /// NID, mobile or email.
  ApiException _mapError(ApiException e) {
    if (e.statusCode != 409) return normalizeSubmitError(e);
    if (e.errorCode == 'APPLICATION_LOCKED') return e;
    return const ApiException(
      type: ApiExceptionType.server,
      statusCode: 409,
      errorCode: 'DUPLICATE_IDENTIFIER',
    );
  }
}
