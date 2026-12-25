import '../../core/network/api_exception.dart';
import '../governance/presentation/list_form_cubit.dart';
import '../member/data/member_repository.dart';
import '../member/domain/member_entities.dart';
import 'domain/my_land.dart';

/// Loads the "আমার জমি" property cards.
class MyLandCubit extends ListFormCubit<MyLandData> {
  MyLandCubit(this._repository);

  final MemberRepository _repository;

  @override
  Future<MyLandData> fetch() async {
    final requests = _requests();
    final profile = await _repository.getProfile();
    return MyLandData(properties: profile.properties, requests: await requests);
  }

  /// Pending requests only refine the status chip, so a failed lookup never
  /// hides the cards.
  Future<List<MemberPropertyRequest>> _requests() async {
    try {
      return await _repository.getPropertyRequests();
    } on ApiException {
      return const [];
    }
  }
}
