import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/management/data/console_repository.dart';
import 'package:kaundia_app/features/management/domain/console_entities.dart';
import 'package:mocktail/mocktail.dart';

import '../membership/membership_fixtures.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  group('MembershipApplication.fromJson (backend ApplicationOut)', () {
    test('keeps the applicant details, address parts, papers and history', () {
      final app = MembershipApplication.fromJson({
        ...applicationJson(id: 4, status: 'under_review'),
        'address_road': '৩ নং সড়ক',
        'address_post_office': 'কাউন্দিয়া',
        'address_district': 'ঢাকা',
        'address_division': 'ঢাকা বিভাগ',
        'has_nid_document': true,
        'has_ownership_document': false,
      });

      expect(app.fatherName, 'করিম');
      expect(app.motherName, 'আমেনা');
      expect(app.email, 'rahim@example.com');
      expect(app.ownershipType, 'owner');
      expect(app.address, '১২, ৩ নং সড়ক, কাউন্দিয়া, সাভার, ঢাকা, ঢাকা বিভাগ');
      expect(app.hasNidDocument, isTrue);
      expect(app.hasOwnershipDocument, isFalse);
      expect(app.timeline, hasLength(2));
      expect(app.timeline.last.event, 'reviewed_rejected');
      expect(app.timeline.last.at, '2026-10-03T10:00:00');
      expect(app.timeline.last.actor, 'এডমিন');
      expect(app.slaDaysRemaining, 2);
    });

    test('missing optional fields stay empty instead of failing', () {
      final app = MembershipApplication.fromJson(const {'id': 7});

      expect(app.address, isEmpty);
      expect(app.timeline, isEmpty);
      expect(app.hasNidDocument, isFalse);
    });

    test('a late application is overdue only while it still waits for a decision', () {
      MembershipApplication late(String status) => MembershipApplication.fromJson({
            ...applicationJson(status: status),
            'sla': {'state': 'overdue', 'days_remaining': -3},
          });

      expect(late('received').isOverdue, isTrue);
      expect(late('under_review').isOverdue, isTrue);
      expect(late('approved').isOverdue, isFalse);
      expect(late('rejected').isOverdue, isFalse);
    });
  });

  test('the decision letter comes through the authenticated client', () async {
    final api = _MockApi();
    when(() => api.downloadBytes(any())).thenAnswer((_) async => [37, 80, 68, 70]);

    final bytes = await MembershipApplicationRepository(apiClient: api).letter(5);

    expect(bytes, [37, 80, 68, 70]);
    verify(() => api.downloadBytes('/admin/membership-applications/5/letter.pdf')).called(1);
  });
}
