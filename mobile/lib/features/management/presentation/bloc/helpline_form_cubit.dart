import '../../../../core/helpline/helpline_repository.dart';
import '../../../governance/presentation/list_form_cubit.dart';

/// The society helpline as an admin edits it.
class HelplineFormCubit extends ListFormCubit<Helpline> {
  HelplineFormCubit({required HelplineRepository repository}) : _repository = repository;

  final HelplineRepository _repository;

  @override
  Future<Helpline> fetch() => _repository.loadForAdmin();

  /// Returns the stored numbers, or null when the save failed
  /// ([ListFormState.actionError] says why).
  Future<Helpline?> save({required String phone, required String whatsapp, required String hoursText}) async {
    Helpline? stored;
    await run(
      () async => stored = await _repository.save(phone: phone, whatsapp: whatsapp, hoursText: hoursText),
      reload: false,
    );
    return stored;
  }
}
