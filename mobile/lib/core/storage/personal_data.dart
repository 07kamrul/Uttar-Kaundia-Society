import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../shared/utils/download_utils.dart';
import '../auth/auth_repository.dart' show jwtClaim;
import '../auth/session.dart';
import 'app_preferences.dart';
import 'token_storage.dart';

/// What must not stay on a shared phone after signing out: downloaded papers,
/// temporary copies of signatures and chosen files, and unfinished forms.
/// Theme, language and text size stay.
Future<void> clearPersonalData(AppPreferences preferences) async {
  await preferences.clearMeetingDraft();
  await preferences.clearRegistrationDraft();
  await clearDownloads();
  // Only there is the temporary folder the app's own.
  if (Platform.isAndroid || Platform.isIOS) await emptyTemporaryFiles(Directory.systemTemp);
}

/// The login ended by itself (expired, or refused by the server): the papers
/// go, but unfinished work waits for the same person ([rememberAccount]).
Future<void> clearSessionData() async {
  try {
    await clearDownloads();
  } on FileSystemException catch (e) {
    debugPrint('Downloads could not be removed: ${e.osError?.message}');
  }
}

/// Drops the unfinished meeting of somebody else who used this phone before.
Future<void> rememberAccount(AppPreferences preferences, Session session) async {
  final account = '${session.role}:${jwtClaim(session.accessToken, 'sub') ?? ''}';
  final previous = preferences.lastAccount;
  if (previous != null && previous != account) await preferences.clearMeetingDraft();
  await preferences.setLastAccount(account);
}

/// Removes everything inside [folder]; a file still in use is skipped.
Future<void> emptyTemporaryFiles(Directory folder) async {
  if (!folder.existsSync()) return;
  for (final entry in folder.listSync(followLinks: false)) {
    try {
      await entry.delete(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('A temporary file could not be removed: ${e.osError?.message}');
    }
  }
}

/// The iOS keychain outlives a deleted app, so a new installation would sign
/// the previous person in again. Forgets that session on the very first start;
/// an update of an app already in use is recognised by its saved preferences.
/// Android removes the login with the app.
Future<void> forgetLeftoverSession(AppPreferences preferences, TokenStorage tokens, {bool? isIos}) async {
  if (preferences.isInstallationKnown) return;
  if ((isIos ?? Platform.isIOS) && preferences.isEmpty) {
    try {
      await tokens.clear();
    } on Exception catch (e) {
      debugPrint('The previous login could not be removed: ${e.runtimeType}');
    }
  }
  await preferences.markInstallationKnown();
}
