import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/management/domain/finance_rules.dart';

import 'finance_fixtures.dart';

void main() {
  test('an expense over the limit waits for a second person after the first approval', () {
    expect(txn(1, awaitingSecond).awaitsSecondApproval, isTrue);
    expect(txn(1, awaitingSecond).canBeApproved, isFalse);
    expect(txn(1, {...awaitingSecond, 'status': 'approved'}).awaitsSecondApproval, isFalse);
    expect(txn(1).awaitsSecondApproval, isFalse);
  });

  test('drafts and pending rows can be approved or rejected, finished ones not', () {
    for (final (status, open) in [('draft', true), ('pending', true), ('approved', false), ('rejected', false)]) {
      expect(txn(1, {'status': status}).canBeApproved, open, reason: status);
      expect(txn(1, {'status': status}).canBeRejected, open, reason: status);
    }
  });

  test('only an expense needs a receipt', () {
    expect(txn(1, {'attachment_url': null}).lacksReceipt, isTrue);
    expect(txn(1).lacksReceipt, isFalse);
    expect(txn(1, {'type': 'income', 'attachment_url': null}).lacksReceipt, isFalse);
  });

  test('an approved row can be edited for seven days', () {
    final now = DateTime.utc(2026, 10, 10, 12);
    bool editable(String? approvedAt) =>
        txn(1, {'status': 'approved', 'approved_at': approvedAt}).isEditable(now);
    expect(editable('2026-10-03T12:00:01Z'), isTrue);
    expect(editable('2026-10-03T12:00:00Z'), isFalse);
    expect(editable(null), isTrue);
    expect(txn(1, {'approved_at': '2020-01-01T00:00:00Z'}).isEditable(now), isTrue, reason: 'not approved');
  });

  test('amounts are read as typed: Bangla digits, commas, at most two decimals', () {
    expect(parseFinanceAmount('১,২৫০.৫০'), 1250.5);
    expect(parseFinanceAmount(' 9999999999.99 '), 9999999999.99);
    for (final bad in ['', '0', '0.00', '-5', '1.234', '1.2.3', '12345678901', 'abc', '.5']) {
      expect(parseFinanceAmount(bad), isNull, reason: bad);
    }
  });

  test('an amount goes back into the box exactly', () {
    expect(financeAmountText(1500.75), '1500.75');
    expect(financeAmountText(1500), '1500');
    expect(financeAmountText(0.1), '0.1');
  });
}
