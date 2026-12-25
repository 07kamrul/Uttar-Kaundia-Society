import '../data/membership_repository.dart';
import '../domain/membership_entities.dart';
import 'list_form_cubit.dart';

/// Null instead of an error, so one failed list does not hide the others.
Future<T?> optionalLoad<T>(Future<T> Function() load) async {
  try {
    return await load();
  } catch (_) {
    return null;
  }
}

enum ApplyOutcome { sent, documentsNotSent, failed }

/// The member's applications, appeals, waivers and notices.
class MembershipCubit extends ListFormCubit<MembershipData> {
  MembershipCubit(this._repo);

  final MembershipRepository _repo;

  /// Papers of an application that was saved although their upload failed.
  ({int applicationId, MembershipDocuments documents})? _unsent;

  bool get hasUnsentDocuments => _unsent != null;

  @override
  Future<MembershipData> fetch() async {
    final applications = _repo.applications();
    final appeals = optionalLoad(_repo.appeals);
    final waivers = optionalLoad(_repo.waivers);
    final actions = optionalLoad(_repo.actions);
    return MembershipData(
      applications: await applications,
      appeals: await appeals,
      waivers: await waivers,
      actions: await actions,
    );
  }

  Future<ApplyOutcome> apply(MembershipApplicationInput input, MembershipDocuments documents) async {
    final sent = await run(() async {
      final id = await _repo.submitApplication(input);
      _unsent = null;
      if (documents.isEmpty) return;
      try {
        await _repo.uploadDocuments(id, documents);
      } catch (_) {
        // The application exists: only its papers may be sent again.
        _unsent = (applicationId: id, documents: documents);
      }
    });
    if (!sent) return ApplyOutcome.failed;
    return hasUnsentDocuments ? ApplyOutcome.documentsNotSent : ApplyOutcome.sent;
  }

  Future<bool> resendDocuments() async {
    final unsent = _unsent;
    if (unsent == null) return true;
    return run(() async {
      await _repo.uploadDocuments(unsent.applicationId, unsent.documents);
      _unsent = null;
    });
  }

  Future<bool> appeal(AppealTarget target, String grounds) => run(() => _repo.fileAppeal(target, grounds));

  Future<bool> applyWaiver({required String type, required String reason, int? months}) =>
      run(() => _repo.applyWaiver(type: type, reason: reason, months: months));

  Future<bool> respond(int actionId, String response) => run(() => _repo.respond(actionId, response));
}
