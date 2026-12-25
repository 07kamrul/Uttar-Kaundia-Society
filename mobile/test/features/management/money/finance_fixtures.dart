import 'package:kaundia_app/features/management/data/admin_repository.dart';
import 'package:kaundia_app/features/management/domain/finance_entities.dart';
import 'package:kaundia_app/features/management/domain/finance_mappers.dart';
import 'package:mocktail/mocktail.dart';

class MockAdminRepo extends Mock implements AdminRepository {}

class MockFinanceRepo extends Mock implements FinanceRepository {}

/// A row as the backend's FinanceTransactionAdminOut sends it.
Map<String, dynamic> txnJson(int id, [Map<String, dynamic> changes = const {}]) => {
      'id': id,
      'txn_date': '2026-10-01',
      'type': 'expense',
      'category_id': 5,
      'category_label': 'মেরামত',
      'amount': '1500.75',
      'description': 'রাস্তা মেরামত $id',
      'reference_no': 'FT-$id',
      'attachment_url': 'uploads/finance_receipts/a.pdf',
      'status': 'pending',
      'approved_by_name': null,
      'approved_at': null,
      'reversal_of_id': null,
      'created_at': '2026-10-01T00:00:00Z',
      'income_source': null,
      'income_justification': null,
      'is_foreign_funding': false,
      'government_approval_ref': null,
      'internal_notes': null,
      'rejection_reason': null,
      'linked_payment_type': null,
      'linked_payment_id': null,
      'created_by': 3,
      'created_by_name': 'কোষাধ্যক্ষ',
      'is_active': true,
      'second_approved_by': null,
      'second_approved_by_name': null,
      'second_approved_at': null,
      'requires_secondary': false,
      ...changes,
    };

FinanceTransaction txn(int id, [Map<String, dynamic> changes = const {}]) =>
    txnJson(id, changes).toTransactionEntity();

const awaitingSecond = {
  'requires_secondary': true,
  'approved_by_name': 'সভাপতি',
  'approved_at': '2026-10-02T00:00:00Z',
};

const linkedIncome = {
  'type': 'income',
  'status': 'draft',
  'category_id': 1,
  'category_label': 'চাঁদা',
  'linked_payment_type': 'installment',
  'linked_payment_id': 12,
  'income_source': 'other_income',
  'income_justification': 'মেলার আয়',
  'is_foreign_funding': true,
  'government_approval_ref': 'GOV-1',
};

const financeCategories = [
  FinanceCategory(id: 1, type: FinanceType.income, label: 'চাঁদা', isActive: true),
  FinanceCategory(id: 5, type: FinanceType.expense, label: 'মেরামত', isActive: true),
  FinanceCategory(id: 6, type: FinanceType.expense, label: 'পুরোনো খাত', isActive: false),
];

const overviewFixture = FinanceOverview(
  pendingCount: 2,
  monthIncome: 1000.5,
  monthExpense: 1500.75,
  monthNet: -500.25,
  balance: 99999.99,
  recent: [],
);
