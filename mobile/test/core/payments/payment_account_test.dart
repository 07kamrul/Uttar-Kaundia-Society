import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/payments/payment_account.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:kaundia_app/shared/widgets/payment_method_widgets.dart';

import '../../support/pump_app.dart';
import '../../support/society_accounts.dart';

final _bn = AppLocalizationsBn();

void main() {
  test('the number to copy comes from the field of its own type', () {
    expect(bkashAccount.number, '01711111111');
    expect(bankAccount.number, '1071193760001');
    expect(bkashAccount.id, 11);
  });

  test('rows without a usable id are dropped: they could never be paid into', () {
    expect(PaymentAccount.listFromApi([bkashAccountJson, {'method': 'bkash', 'details': 'x'}, 'junk']), [bkashAccount]);
    expect(PaymentAccount.listFromApi(null), isEmpty);
  });

  test('only methods with an active account are offered, cash always', () {
    expect(availablePaymentMethods([bankAccount, bkashAccount]),
        [PaymentMethod.cash, PaymentMethod.bank, PaymentMethod.bkash]);
    expect(availablePaymentMethods(const []), [PaymentMethod.cash]);
  });

  test('choosing a method chooses its first account; cash has none', () {
    expect(firstAccountId(PaymentMethod.bkash, [bankAccount, bkashAccount, secondBkashAccount]), 11);
    expect(firstAccountId(PaymentMethod.cash, [bankAccount]), isNull);
  });

  group('PaymentMethodPicker', () {
    Future<List<Object>> pump(WidgetTester tester,
        {PaymentMethod? method, int? selectedId, List<PaymentAccount>? accounts, bool failed = false}) async {
      final events = <Object>[];
      await pumpBn(
        tester,
        PaymentMethodPicker(
          method: method,
          accounts: accounts ?? [bankAccount, bkashAccount, secondBkashAccount],
          selectedAccountId: selectedId,
          loadFailed: failed,
          onMethodSelected: events.add,
          onAccountSelected: events.add,
          onRetry: () => events.add('retry'),
        ),
      );
      return events;
    }

    testWidgets('shows both accounts of a method and reports the one tapped', (tester) async {
      final events = await pump(tester, method: PaymentMethod.bkash, selectedId: 11);
      expect(find.text('01711111111'), findsOneWidget);
      expect(find.text('সেন্ড মানি করুন'), findsWidgets);
      expect(find.byKey(const Key('payMethod_nagad')), findsNothing);
      await tester.tap(find.byKey(const Key('payAccount_12')));
      expect(events, [12]);
    });

    testWidgets('the bank account shows bank, branch, number and routing number', (tester) async {
      await pump(tester, method: PaymentMethod.bank, selectedId: 21);
      for (final text in ['1071193760001', '060276537']) {
        expect(find.textContaining(text), findsOneWidget);
      }
      expect(find.textContaining('Test Bank'), findsOneWidget);
    });

    testWidgets('without accounts it offers cash and says why', (tester) async {
      await pump(tester, accounts: const []);
      expect(find.byKey(const Key('payMethod_cash')), findsOneWidget);
      expect(find.byKey(const Key('payMethod_bank')), findsNothing);
      expect(find.text(_bn.registrationSimplifiedPaymentNoAccountsNote), findsOneWidget);
    });

    testWidgets('a failed load offers retry and no methods', (tester) async {
      final events = await pump(tester, accounts: const [], failed: true);
      expect(find.byKey(const Key('payMethod_cash')), findsNothing);
      await tester.tap(find.text(_bn.commonRetry));
      expect(events, ['retry']);
    });
  });
}
