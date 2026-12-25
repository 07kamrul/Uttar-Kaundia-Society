import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/data/payment_repository.dart';
import 'package:kaundia_app/features/member/domain/payment_entities.dart';
import 'package:kaundia_app/features/member/pages/cost_shares_page.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRepo extends Mock implements MemberPaymentRepository {}

void main() {
  final bn = AppLocalizationsBn();

  testWidgets('no shares: says nothing is owed and what will appear here', (tester) async {
    final repo = _MockRepo();
    when(repo.myCostShares).thenAnswer((_) async => const <CostSplitShare>[]);
    await pumpBn(tester, CostSharesPage(repository: repo));
    expect(find.text(bn.memberCostSharesEmptyState), findsOneWidget);
    expect(find.text(bn.memberCostSharesEmptyHint), findsOneWidget);
  });
}
