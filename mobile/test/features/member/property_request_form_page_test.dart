import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/features/member/data/member_repository.dart';
import 'package:kaundia_app/features/member/pages/property_request_form_page.dart';
import 'package:kaundia_app/features/registration/data/config_list_repository.dart';
import 'package:kaundia_app/features/registration/domain/registration_form.dart';
import 'package:kaundia_app/l10n/app_localizations_bn.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockRepo extends Mock implements MemberRepository {}

class _MockLists extends Mock implements ConfigListRepository {}

void main() {
  final bn = AppLocalizationsBn();
  late _MockLists lists;

  setUp(() {
    lists = _MockLists();
    when(() => lists.getValues('property_type', any()))
        .thenAnswer((_) async => defaultPropertyTypes);
  });

  Future<void> pump(WidgetTester tester) => pumpBn(
        tester,
        PropertyRequestFormPage(repository: _MockRepo(), configLists: lists),
      );

  test('a property read from the server keeps its joint owner count', () {
    expect(memberPropertyFromApi({'id': 1, 'joint_owner_count': 4}).jointOwnerCount, 4);
    expect(memberPropertyFromApi({'id': 1}).jointOwnerCount, isNull);
  });

  testWidgets('offers the society property types, not internal codes', (tester) async {
    await pump(tester);
    for (final type in defaultPropertyTypes) {
      expect(find.widgetWithText(FilterChip, type), findsOneWidget, reason: type);
    }
    expect(find.text('Land'), findsNothing);
  });

  testWidgets('asks which other type only when "other" is chosen', (tester) async {
    await pump(tester);
    expect(find.text(bn.registrationPropertyTypeOtherPlaceholder), findsNothing);
    await tester.tap(find.widgetWithText(FilterChip, 'অন্যান্য'));
    await tester.pumpAndSettle();
    expect(find.text(bn.registrationPropertyTypeOtherPlaceholder), findsOneWidget);
  });

  testWidgets('joint ownership asks for the number of owners and requires it', (tester) async {
    await pump(tester);
    const field = Key('jointOwnerCount');
    expect(find.byKey(field), findsNothing);

    await tester.tap(find.byKey(const Key('ownershipField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(bn.registrationPropertyOwnershipOptionsJoint).last);
    await tester.pumpAndSettle();
    expect(find.byKey(field), findsOneWidget);

    await tester.tap(find.text(bn.memberPropertyRequestsSubmitButton));
    await tester.pumpAndSettle();
    expect(find.text(bn.registrationPropertyJointOwnerCountRequired), findsOneWidget);

    await tester.enterText(find.descendant(of: find.byKey(field), matching: find.byType(EditableText)), '৩');
    await tester.pumpAndSettle();
    expect(find.text(bn.registrationPropertyJointOwnerCountRequired), findsNothing);
  });

  testWidgets('new documents use the society document list', (tester) async {
    await pump(tester);
    await tester.tap(find.text(bn.memberPropertyRequestsAddDocButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newDocType_0')));
    await tester.pumpAndSettle();
    for (final doc in defaultDocumentOptions) {
      expect(find.text(doc), findsWidgets, reason: doc);
    }
  });
}
