import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/presentation/bloc/property_request_form_bloc.dart';

PropertyRequestFormState _form({
  String ownership = 'যৌথ',
  int? count,
  String land = '5',
  bool attempted = true,
}) =>
    PropertyRequestFormState(
      submitAttempted: attempted,
      propertyType: const ['জমি'],
      khatianNo: 'K',
      dagNoCs: 'C',
      dagNoRs: 'R',
      landQuantity: land,
      myShareQuantity: '1',
      ownership: ownership,
      jointOwnerCount: count,
    );

void main() {
  group('joint owner count', () {
    test('joint ownership needs a count of at least one', () {
      for (final count in [null, 0, -1]) {
        final state = _form(count: count);
        expect(state.jointOwnerCountMissing, isTrue, reason: '$count');
        expect(state.formValid, isFalse, reason: '$count');
      }
      expect(_form(count: 2).jointOwnerCountMissing, isFalse);
      expect(_form(count: 2).formValid, isTrue);
    });

    test('single ownership never asks for it', () {
      expect(_form(ownership: 'একক').jointOwnerCountMissing, isFalse);
      expect(_form(ownership: 'একক').formValid, isTrue);
    });

    test('nothing is flagged before the first submit attempt', () {
      expect(_form(attempted: false).jointOwnerCountMissing, isFalse);
    });
  });

  test('a quantity typed with Bangla digits is accepted', () {
    expect(_form(count: 1, land: '৫.২৫').formValid, isTrue);
    expect(_form(count: 1, land: 'পাঁচ').formValid, isFalse);
  });
}
