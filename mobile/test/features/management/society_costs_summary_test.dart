import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/presentation/widgets/society_costs_widgets.dart';

import '../../support/json_api.dart';
import '../../support/pump_app.dart';

void main() {
  testWidgets('billed to members and still owed by members have different names', (tester) async {
    await pumpBn(
      tester,
      const SocietySummaryTiles(
        summary: SocietyCostSummary(
          totalAmount: 1500,
          societyFundTotal: 0,
          memberBilledTotal: 1500,
          outstandingTotal: 300,
          collectedTotal: 1200,
          byCategory: [],
        ),
      ),
    );
    expect(find.text(bnTexts.adminSocietyCostsSummaryOutstanding), findsOneWidget);
    expect(find.text(bnTexts.adminSocietyCostsSummaryMemberBilled), findsOneWidget);
  });
}
