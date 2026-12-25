---
paths:
  - "mobile/**/*.dart"
  - "mobile/pubspec.yaml"
  - "mobile/analysis_options.yaml"
  - "mobile/**/AndroidManifest.xml"
  - "mobile/**/Info.plist"
---
# Dart/Flutter Security (mobile/)

> Extends [common/security.md](../common/security.md) with what this app does. Its data is
> personal: NID numbers, phone numbers, photos, land papers and payment receipts.

## Secrets and build settings

- No keys, tokens or passwords in Dart source. Anything in the app can be read by its users.
- Build settings go through `--dart-define` and are read only in `lib/core/config/app_config.dart`
  (`API_BASE_URL`, `WEB_BASE_URL`, `APP_FLAVOR`, `MAP_TILE_URL`, …). They are not secret.
- Don't add `flutter_dotenv` or bundle settings files as assets.

## Network

- All backend calls go through `ApiClient`. Don't create another `Dio`: the client adds the token,
  timeouts, session renewal and typed errors.
- Release builds must use HTTPS. `AppConfig.assertReleaseSafe()` stops a release build that points
  to `http://` or a local address; never weaken it.
- Build attachment links with `AppConfig.fileUrl()`. It adds the short-lived media token, so never
  store, log or share the finished link.

## Stored data

| Data | Where |
|---|---|
| Access and refresh token, session details | `TokenStorage` (`flutter_secure_storage`) only |
| Theme, language, text size, data saver | `AppPreferences` |
| Unfinished registration or meeting form | `AppPreferences`, removed at sign-out |
| Downloads and temporary copies | `lib/shared/utils/download_utils.dart`, removed at sign-out |

- `AppPreferences` is not encrypted. Unfinished forms are the only sensitive data allowed there;
  don't add more.
- Phones are shared. Anything new that stores personal data must be cleared by
  `clearPersonalData()` in `lib/core/storage/personal_data.dart`, with a test in
  `test/core/personal_data_test.dart`. If it must also go when the session expires, add it to
  `clearSessionData()`.

## Login and permissions

- Route access is decided in `lib/core/router/guards.dart`; actions are shown with
  `Session.can(permissionKey)`. Both only shape the display: the server makes the decision.
- The token is read without checking its signature (`jwtClaim`). Never treat it as proof.
- Treat a `returnUrl` as untrusted: go through `destinationAfterLogin()`, never to it directly.

## Input, files and links

- Validate input with the existing helpers (`lib/core/validation/bd_input.dart`,
  `lib/core/phone/phone.dart`) and still handle the server's field errors.
- Uploads: `prepareImage()` / `prepareAnyFile()` + `isAllowedDocType()`; JPG, PNG or PDF, ≤ 5MB.
- Open outside links through `lib/shared/utils/external_link_launcher.dart`.

## Logging

- Don't use `print` (the `avoid_print` lint flags it). `debugPrint` also writes in release builds,
  so log only what failed (`e.runtimeType`, an OS message). Never log tokens, request bodies,
  server replies, names, phone or NID numbers, or file links.

## Android and iOS

- Ask only for permissions a feature needs. `AndroidManifest.xml` deliberately removes the media
  permissions and sets `allowBackup="false"`; see `test/core/android_manifest_test.dart`.
- Export only `MainActivity`.
- A new iOS permission needs a clear reason text in `Info.plist`.
- The iOS keychain survives uninstalling; `forgetLeftoverSession()` handles that. Keep it at startup.

## Release builds

- Build with `--obfuscate --split-debug-info=<folder>` and keep that folder out of git.
- WebView, biometric login and certificate pinning are not used. Ask before adding any of them.
