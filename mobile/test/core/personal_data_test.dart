import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/auth/auth_repository.dart';
import 'package:kaundia_app/core/auth/session.dart';
import 'package:kaundia_app/core/network/api_client.dart';
import 'package:kaundia_app/core/network/api_exception.dart';
import 'package:kaundia_app/core/network/media_token.dart';
import 'package:kaundia_app/core/storage/app_preferences.dart';
import 'package:kaundia_app/core/storage/personal_data.dart';
import 'package:kaundia_app/core/storage/token_storage.dart';
import 'package:kaundia_app/features/registration/data/registration_draft_service.dart';
import 'package:kaundia_app/shared/utils/download_utils.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements ApiClient {}

class _MockTokens extends Mock implements TokenStorage {}

Session _session(String role, String account) {
  final claims = base64Url.encode(utf8.encode(jsonEncode({'role': role, 'sub': account}))).replaceAll('=', '');
  return Session(accessToken: 'h.$claims.s', role: role, permissions: const {});
}

const _pathChannel = MethodChannel('plugins.flutter.io/path_provider');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppPreferences prefs;
  late _MockTokens tokens;

  Future<AppPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return AppPreferences(await SharedPreferences.getInstance());
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('personal');
    Directory('${root.path}/tmp').createSync();
    Directory('${root.path}/docs').createSync();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        _pathChannel, (call) async => call.method == 'getTemporaryDirectory' ? '${root.path}/tmp' : '${root.path}/docs');
    prefs = await prefsWith({});
    tokens = _MockTokens();
    when(tokens.clear).thenAnswer((_) async {});
  });
  tearDown(() => root.deleteSync(recursive: true));

  group('downloads', () {
    test('are kept in temporary storage, outside backups', () async {
      final file = await saveDownload([1], 'card.pdf');
      expect(file.path, startsWith('${root.path}/tmp/'));
    });

    test('are removed, also those saved by earlier versions', () async {
      final file = await saveDownload([1], 'card.pdf');
      final old = File('${root.path}/docs/downloads/old.pdf')..createSync(recursive: true);
      await clearDownloads();
      expect(file.existsSync(), isFalse);
      expect(old.existsSync(), isFalse);
      await clearDownloads();
    });
  });

  test('signing out removes downloads and the unfinished meeting, not the display choices', () async {
    await prefs.setMeetingDraft('{}');
    await prefs.setLanguage('en');
    final file = await saveDownload([1], 'card.pdf');
    final repo = AuthRepository(
        apiClient: _MockApi(), tokenStorage: tokens, onLoggedOut: () => clearPersonalData(prefs));
    await repo.logout();
    verify(tokens.clear).called(1);
    expect(prefs.meetingDraft, isNull);
    expect(file.existsSync(), isFalse);
    expect(prefs.language, 'en');
  });

  test('signing out also drops an unfinished registration', () async {
    await prefs.setRegistrationDraft('{}');
    await clearPersonalData(prefs);
    expect(prefs.registrationDraft, isNull);
  });

  test('a session that ended by itself removes papers but keeps unfinished work', () async {
    await prefs.setMeetingDraft('{}');
    await prefs.setRegistrationDraft('{}');
    final file = await saveDownload([1], 'card.pdf');
    await clearSessionData();
    expect(file.existsSync(), isFalse);
    expect(prefs.meetingDraft, isNotNull);
    expect(prefs.registrationDraft, isNotNull);
  });

  test('an unfinished meeting is only offered to the person who wrote it', () async {
    await rememberAccount(prefs, _session('admin', '7'));
    await prefs.setMeetingDraft('{}');
    await rememberAccount(prefs, _session('admin', '7'));
    expect(prefs.meetingDraft, isNotNull);
    await rememberAccount(prefs, _session('admin', '8'));
    expect(prefs.meetingDraft, isNull);
  });

  test('a refused saved login at app start removes the papers of that person', () async {
    when(tokens.readRefresh).thenAnswer((_) async => 'old');
    final api = _MockApi();
    when(() => api.post(any(), any())).thenThrow(const ApiException(type: ApiExceptionType.unauthorized));
    var removed = 0;
    final repo = AuthRepository(apiClient: api, tokenStorage: tokens, onSessionLost: () async => removed++);
    expect(await repo.restoreSession(), isNull);
    expect(removed, 1);
  });

  test('a start without any saved login removes nothing', () async {
    when(tokens.readRefresh).thenAnswer((_) async => null);
    var removed = 0;
    final repo = AuthRepository(apiClient: _MockApi(), tokenStorage: tokens, onSessionLost: () async => removed++);
    expect(await repo.restoreSession(), isNull);
    expect(removed, 0);
  });

  test('temporary copies of signatures and chosen papers go with the app cache', () async {
    final cache = Directory('${root.path}/tmp');
    File('${cache.path}/signature_1.png').createSync();
    File('${cache.path}/file_picker/nid.jpg').createSync(recursive: true);
    await emptyTemporaryFiles(cache);
    expect(cache.existsSync(), isTrue);
    expect(cache.listSync(), isEmpty);
  });

  test('a file token that arrives after sign-out is not used', () async {
    final answer = Completer<dynamic>();
    final api = _MockApi();
    when(() => api.getUri('/media-token')).thenAnswer((_) => answer.future);
    final started = MediaTokenStore.start(api);
    MediaTokenStore.clear();
    answer.complete({'media_token': 'previous person'});
    await started;
    expect(MediaTokenStore.current, isNull);
  });

  group('a session left in the iOS keychain by a deleted app', () {
    test('is forgotten on the first start of a new installation', () async {
      await forgetLeftoverSession(prefs, tokens, isIos: true);
      verify(tokens.clear).called(1);
      await forgetLeftoverSession(prefs, tokens, isIos: true);
      verifyNever(tokens.clear);
    });

    test('survives an update of an app that was already in use', () async {
      prefs = await prefsWith({'krmf_lang': 'bn'});
      await forgetLeftoverSession(prefs, tokens, isIos: true);
      verifyNever(tokens.clear);
    });

    test('does not exist on Android, so an update never signs anyone out', () async {
      await forgetLeftoverSession(prefs, tokens, isIos: false);
      verifyNever(tokens.clear);
    });

    test('that cannot be read does not stop the app from starting', () async {
      when(tokens.clear).thenThrow(PlatformException(code: 'keychain'));
      await forgetLeftoverSession(prefs, tokens, isIos: true);
    });
  });

  group('registration draft', () {
    String draft(DateTime saved) => jsonEncode({
          'schemaVersion': 1,
          'currentStep': 2,
          'lastSaved': saved.toUtc().toIso8601String(),
          'formValue': {'fullName': 'রহিম'},
        });

    test('is offered again within two weeks', () async {
      await prefs.setRegistrationDraft(draft(DateTime.now().subtract(const Duration(days: 13))));
      expect(RegistrationDraftService(preferences: prefs).peekDraft(), isNotNull);
    });

    test('older than that, or without a date, is dropped with its personal data', () async {
      for (final old in [draft(DateTime.now().subtract(const Duration(days: 15))), draft(DateTime.now()).replaceFirst('lastSaved', 'x')]) {
        await prefs.setRegistrationDraft(old);
        expect(RegistrationDraftService(preferences: prefs).peekDraft(), isNull);
        await pumpEventQueue();
        expect(prefs.registrationDraft, isNull);
      }
    });
  });
}
