import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/governance/data/membership_repository.dart';
import 'package:kaundia_app/features/governance/domain/membership_entities.dart';
import 'package:kaundia_app/shared/utils/file_utils.dart';
import 'package:mocktail/mocktail.dart';

import 'membership_fixtures.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;
  late MembershipRepository repo;

  setUpAll(() => registerFallbackValue(FormData()));
  setUp(() {
    api = _MockApiClient();
    repo = MembershipRepository(apiClient: api);
    when(() => api.post(any(), any())).thenAnswer((_) async => applicationJson(id: 8));
  });

  Map<dynamic, dynamic> posted(String path) =>
      verify(() => api.post(path, captureAny())).captured.single as Map<dynamic, dynamic>;

  test('lists are read from the member endpoints', () async {
    when(() => api.getUri('/member/membership-applications')).thenAnswer((_) async => [applicationJson()]);
    when(() => api.getUri('/member/appeals')).thenAnswer((_) async => [appealJson()]);
    when(() => api.getUri('/member/fee-waivers')).thenAnswer((_) async => [waiverJson()]);
    when(() => api.getUri('/member/membership-actions')).thenAnswer((_) async => [actionJson()]);

    final app = (await repo.applications()).single;
    expect(app.applicationNo, 'MA-2026-0004');
    expect(app.address, '১২ সাভার');
    expect(app.rejectionReason, 'দলিল অস্পষ্ট');
    expect(app.sla.daysRemaining, 2);
    expect(app.timeline.last.note, 'দলিল দিন');
    expect((await repo.appeals()).single.windowExpiresAt, '2026-11-02');
    expect((await repo.waivers()).single.months, 6);
    expect((await repo.actions()).single.awaitsResponse, isTrue);
  });

  test('an application is sent with the field names the server requires', () async {
    final id = await repo.submitApplication(const MembershipApplicationInput(
      fullName: 'রহিম',
      fatherName: 'করিম',
      motherName: 'আমেনা',
      mobile: '+8801712345678',
      email: 'rahim@example.com',
      ownershipType: 'co_owner',
      addressHouse: '',
      consent: true,
    ));
    expect(id, 8);
    expect(posted('/member/membership-applications'), {
      'full_name': 'রহিম',
      'father_name': 'করিম',
      'mother_name': 'আমেনা',
      'mobile': '+8801712345678',
      'email': 'rahim@example.com',
      'ownership_type': 'co_owner',
      'address_house': null,
      'consent': true,
    });
  });

  test('documents go to the application under their server names', () async {
    when(() => api.postMultipart(any(), any())).thenAnswer((_) async => {'saved': true});
    final file = File('${Directory.systemTemp.createTempSync().path}/nid.pdf')..writeAsStringSync('x');
    addTearDown(() => file.parent.deleteSync(recursive: true));
    await repo.uploadDocuments(
      8,
      MembershipDocuments(nid: AttachedFile(path: file.path, fileName: 'nid.pdf', mimeType: 'application/pdf')),
    );
    final form = verify(() => api.postMultipart('/member/membership-applications/8/documents', captureAny()))
        .captured
        .single as FormData;
    expect(form.files.map((f) => f.key), ['nid_document']);
  });

  test('an appeal names either the application or the action', () async {
    await repo.fileAppeal(const AppealTarget.application(4), 'কারণ');
    expect(posted('/member/appeals'), {'application_id': 4, 'grounds': 'কারণ'});
    await repo.fileAppeal(const AppealTarget.action(5), 'কারণ');
    expect(posted('/member/appeals'), {'membership_action_id': 5, 'grounds': 'কারণ'});
  });

  test('waiver, response and correction bodies', () async {
    await repo.applyWaiver(type: 'installment', reason: 'অসুস্থ', months: 6);
    expect(posted('/member/fee-waivers'), {'type': 'installment', 'reason': 'অসুস্থ', 'months': 6});
    await repo.respond(5, 'আমার জবাব');
    expect(posted('/member/membership-actions/5/response'), {'response': 'আমার জবাব'});
    await repo.requestCorrection(field: 'mobile', value: '017', reason: 'ভুল');
    expect(posted('/member/data-correction-requests'), {'field': 'mobile', 'requested_value': '017', 'reason': 'ভুল'});
  });

  test('own documents are listed and downloaded with the session, never from a public address', () async {
    when(() => api.getUri('/member/my-documents')).thenAnswer((_) async => {
          'documents': [
            {'kind': 'photo', 'label': 'member_photo', 'url': '/api/member/my-documents/photo/download'},
            {'kind': 'x', 'label': 'bad', 'url': 'https://example.com/steal'},
          ],
        });
    when(() => api.downloadBytes(any())).thenAnswer((_) async => [0x25, 0x50, 0x44, 0x46]);
    final docs = await repo.documents();
    expect(docs.map((d) => d.kind), ['photo']);
    await repo.downloadDocument(docs.single);
    verify(() => api.downloadBytes('/member/my-documents/photo/download')).called(1);
  });

  test('corrections are listed', () async {
    when(() => api.getUri('/member/data-correction-requests')).thenAnswer((_) async => [correctionJson()]);
    expect((await repo.corrections()).single.requestedValue, '01712345678');
  });
}
