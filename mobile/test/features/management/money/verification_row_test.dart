import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/enums/enums.dart';
import 'package:kaundia_app/features/management/domain/bulk_entities.dart';
import 'package:kaundia_app/features/management/domain/cost_share_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/other_fee_verification_entities.dart';
import 'package:kaundia_app/features/management/domain/verification_row.dart';

import 'verification_fixtures.dart';

void main() {
  group('mapping', () {
    test('an installment payment says which society account was paid into and when it was sent', () {
      final row = installmentRow(1);
      expect(row.kind, VerificationKind.installment);
      expect(row.key, 'installment:1');
      expect(row.accountSnapshot, 'Sonali Bank ••••9012');
      expect(row.submittedAt, '2026-10-02T06:30:00Z');
      expect(row.paidOn, '2026-10-01');
      expect(row.status, SubmissionStatus.pending);
      expect(row.remaining, isNull);
      expect(row.items, const [
        VerificationItem(year: 2026, month: 9, amount: 250.25),
        VerificationItem(year: 2026, month: 10, amount: 249.75),
      ]);
    });

    test('a cost share carries its title and what is left to pay', () {
      final row = costShareRow(4);
      expect(row.key, 'cost_share:4');
      expect(row.items, const [VerificationItem(label: 'রাস্তা মেরামত', amount: 300.5)]);
      expect(row.remaining, 800);
      expect(row.accountSnapshot, isNull);
      expect(row.senderAccount, isNull);
    });

    test('an other fee is keyed by its table, and shows the account once the server sends it', () {
      final row = otherFeeRow(4, 'picnic');
      expect(row.key, 'other_fee:picnic:4');
      expect(row.feeKind, OtherFeeKind.picnic);
      expect(row.transactionRef, 'OF4');
      expect(row.submittedAt, '2026-10-05T00:00:00Z');
      expect(row.accountSnapshot, isNull, reason: 'the list endpoint does not send it today');

      final later = VerificationRow.fromOtherFee(AdminOtherFeePayment.fromJson(
          {...otherFeeJson(4, 'picnic'), 'payment_account_snapshot': 'bKash ••••1111'}));
      expect(later.accountSnapshot, 'bKash ••••1111');
    });

    test('blank optional texts count as missing', () {
      final row = VerificationRow.fromCostShare(AdminCostSharePayment.fromJson(
          {...costShareJson(4), 'note': ' ', 'sender_account': '', 'cost_title': '', 'member_name': ''}));
      expect([row.note, row.senderAccount, row.memberName, row.items.single.label], [null, null, null, null]);
    });
  });

  group('filters', () {
    final row = installmentRow(12);

    test('search matches name, member id and TrxID in any case', () {
      for (final term in ['রহিম', 'm-3', 'trx12', ' TRX ', '']) {
        expect(row.matches(term), isTrue, reason: term);
      }
      expect(row.matches('করিম'), isFalse);
    });

    test('older free text methods fall under the same chip as the new codes', () {
      expect(otherFeeRow(4, 'fee').isPaidBy(VerificationMethod.bank), isTrue, reason: '"Bank Transfer"');
      expect(installmentRow(1, method: 'bank').isPaidBy(VerificationMethod.bank), isTrue);
      expect(installmentRow(1, method: ' BKash ').isPaidBy(VerificationMethod.bkash), isTrue);
      expect(installmentRow(1, method: 'cash').isPaidBy(VerificationMethod.nagad), isFalse);
    });
  });

  group('bulk', () {
    test('the total is exact to the paisa', () {
      expect(exactTotal([0.1, 0.2]), '0.30');
      expect(exactTotal([500, 300.5, 100.1]), '900.60');
      expect(exactTotal(const []), '0.00');
      expect(exactTotal([1234567.89, 0.11]), '1234568.00');
    });

    test('every kind has the item the server expects', () {
      expect(installmentRow(1).bulkItem, {'kind': 'installment', 'id': 1});
      expect(costShareRow(4).bulkItem, {'kind': 'cost_share', 'id': 4});
      expect(otherFeeRow(4, 'picnic').bulkItem, {'kind': 'other_fee', 'id': 4, 'id_ref': 'picnic:4'});
    });

    test('results map back to the rows they belong to', () {
      expect(const BulkApprovedItem(kind: 'installment', id: 1).rowKey, 'installment:1');
      expect(const BulkApprovedItem(kind: 'other_fee', id: 4, idRef: 'picnic:4').rowKey, 'other_fee:picnic:4');
      expect(const BulkFailedItem(kind: 'other_fee', id: 4, code: 'NOT_FOUND').rowKey, 'other_fee:fee:4');
      expect(const BulkFailedItem(kind: 'cost_share', id: 4, code: 'NOT_FOUND').rowKey, 'cost_share:4');
    });
  });
}
