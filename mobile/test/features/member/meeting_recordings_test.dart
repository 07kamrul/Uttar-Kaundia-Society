import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/features/member/data/resolution_book_repository.dart';
import 'package:kaundia_app/features/member/domain/resolution_book_entities.dart';
import 'package:kaundia_app/features/member/presentation/widgets/meeting_recordings_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _MockApi extends Mock implements ApiClient {}

const _recording = Recording(
  id: '9',
  meetingId: '3',
  originalName: 'sabha.mp4',
  fileType: RecordingType.video,
  fileSize: 1572864,
  uploadedBy: 'রহিম',
  uploadedAt: '2026-03-05T04:30:00Z',
);

void main() {
  late _MockApi api;
  final opened = <String>[];

  setUp(() {
    api = _MockApi();
    opened.clear();
  });

  Future<void> pump(WidgetTester tester, {List<Recording> recordings = const [_recording]}) => pumpBn(
        tester,
        MeetingRecordingsCard(
          recordings: recordings,
          fetch: (id) => ResolutionBookRepository(apiClient: api).downloadRecording('$id'),
          openFile: (_, name) async => opened.add(name),
        ),
      );

  testWidgets('shows type, size, uploader and date', (tester) async {
    await pump(tester);
    expect(find.text('sabha.mp4'), findsOneWidget);
    expect(find.text('ভিডিও · ১.৫ MB · রহিম · ৫ মার্চ ২০২৬'), findsOneWidget);
  });

  testWidgets('download opens the file under its own name', (tester) async {
    when(() => api.downloadBytes('/resolution-book/recordings/9/download')).thenAnswer((_) async => [1]);
    await pump(tester);
    await tester.tap(find.text('ডাউনলোড'));
    await tester.pumpAndSettle();
    expect(opened, ['sabha.mp4']);
  });

  testWidgets('a failed download is reported', (tester) async {
    when(() => api.downloadBytes(any())).thenThrow(const ApiException(type: ApiExceptionType.network));
    await pump(tester);
    await tester.tap(find.text('ডাউনলোড'));
    await tester.pumpAndSettle();
    expect(find.text('ডাউনলোড ব্যর্থ হয়েছে।'), findsOneWidget);
  });

  testWidgets('says so when there is nothing', (tester) async {
    await pump(tester, recordings: const []);
    expect(find.text('এখনো কোনো রেকর্ডিং বা সংযুক্তি নেই।'), findsOneWidget);
  });
}
