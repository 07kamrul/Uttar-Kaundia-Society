import '../../../governance/presentation/list_form_cubit.dart';
import '../../data/fee_types_repository.dart';
import '../../domain/fee_type_draft.dart';
import '../../domain/fee_type_entities.dart';

/// All fees plus the search text; both names and the key are searched.
class FeeCatalog {
  const FeeCatalog({required this.fees, this.query = ''});

  final List<AdminFeeType> fees;
  final String query;

  List<AdminFeeType> get active => [for (final fee in fees) if (fee.isActive) fee];

  int get inactiveCount => fees.length - active.length;

  int get missingRateCount => fees.where((fee) => fee.isMissingRate).length;

  List<AdminFeeType> visible(FeeGroup group) {
    final term = query.trim().toLowerCase();
    return [
      for (final fee in fees)
        if (fee.group == group && '${fee.key}\n${fee.labelBn}\n${fee.labelEn}'.toLowerCase().contains(term)) fee,
    ];
  }
}

class FeeCatalogCubit extends ListFormCubit<FeeCatalog> {
  FeeCatalogCubit(this._repository);

  final FeeTypesRepository _repository;

  @override
  Future<FeeCatalog> fetch() async {
    final fees = await _repository.list();
    return FeeCatalog(fees: fees, query: state.data?.query ?? '');
  }

  void search(String query) {
    final data = state.data;
    if (data != null) emit(state.copyWith(data: FeeCatalog(fees: data.fees, query: query)));
  }

  void clearActionError() => emit(state.copyWith(clearActionError: true));

  Future<bool> addVersion(AdminFeeType fee, FeeRateInput rate) async =>
      rate.isCompleteFor(fee.calculation) && await run(() => _repository.addVersion(fee.key, rate));

  Future<bool> save(FeeTypeDraft draft, {AdminFeeType? editing}) =>
      run(() => editing == null ? _repository.create(draft) : _repository.update(editing, draft));

  Future<bool> toggle(AdminFeeType fee) => run(() => _repository.setActive(fee.key, active: !fee.isActive));
}
