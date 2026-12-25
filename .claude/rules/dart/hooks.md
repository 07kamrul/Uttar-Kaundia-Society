---
paths:
  - "mobile/**/*.dart"
  - "mobile/pubspec.yaml"
  - "mobile/analysis_options.yaml"
  - "mobile/**/AndroidManifest.xml"
  - "mobile/**/Info.plist"
---
# Dart/Flutter Hooks

> This file extends [common/hooks.md](../common/hooks.md) with Dart and Flutter-specific content.

## Hooks

Formatter/analyzer hooks are configured in `~/.claude/settings.json` (user scope), not in
this repo. The repo's `.claude/settings.json` only holds guardrails — don't add hooks there.

## Pre-commit Checks

Run before committing Dart/Flutter changes:

```bash
flutter analyze        # must be clean (flutter_lints + strict-casts)
flutter test           # must be green
flutter gen-l10n       # after any ARB change
```

No `dart format` step: the app does not follow its defaults (see
[coding-style.md](coding-style.md)).

## Useful One-liners

```bash
# Check layers and source text only (fast)
flutter test test/conventions

# Analyze and report issues
dart analyze

# Run all tests with coverage
flutter test --coverage

# Regenerate code-gen files (only if @JsonSerializable is introduced)
dart run build_runner build --delete-conflicting-outputs

# Check for outdated packages
flutter pub outdated
```
