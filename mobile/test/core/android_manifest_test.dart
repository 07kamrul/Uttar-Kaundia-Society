import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Regression guards for the Android release manifest. `flutter test` runs
/// from the `mobile/` directory, so the path is relative to it.
const _mainManifestPath = 'android/app/src/main/AndroidManifest.xml';

/// Removes XML comments so a commented-out setting can never satisfy (or
/// break) an assertion below.
String _withoutXmlComments(String xml) =>
    xml.replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

void main() {
  late String manifest;

  setUpAll(() {
    manifest = _withoutXmlComments(File(_mainManifestPath).readAsStringSync());
  });

  test('a setting that only appears inside an XML comment does not count', () {
    const xml = '<!-- android:allowBackup="false" --><application/>';

    expect(_withoutXmlComments(xml), isNot(contains('allowBackup')));
  });

  test('main manifest declares INTERNET (release builds need the API)', () {
    // The debug/profile manifests add it for development only; without it in
    // main, a release build cannot make any network call.
    expect(
      manifest,
      contains('<uses-permission android:name="android.permission.INTERNET"'),
    );
  });

  test('app data is excluded from cloud and adb backups', () {
    // Session tokens live in the Keystore-backed secure storage; restoring
    // that data on another device would fail to decrypt or leak state.
    expect(manifest, contains('android:allowBackup="false"'));
  });

  test('cleartext HTTP is not re-enabled in the main manifest', () {
    expect(manifest, isNot(contains('usesCleartextTraffic="true"')));
  });

  test('only the launcher activity is exported', () {
    final exported = RegExp('android:exported="true"').allMatches(manifest);
    expect(exported.length, 1);
  });
}
