import '../../applicant/domain/application_review.dart';
import 'registration_form.dart';

/// A stored application opened in the wizard for correction.
class CorrectionStart {
  const CorrectionStart({required this.form, required this.context});

  final RegistrationForm form;
  final CorrectionContext context;
}
