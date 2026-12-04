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
dart format --set-exit-if-changed .
flutter analyze        # must be clean (flutter_lints + strict-casts)
flutter test           # must be green
flutter gen-l10n       # after any ARB change
```

## Useful One-liners

```bash
# Format all Dart files
dart format .

# Analyze and report issues
dart analyze

# Run all tests with coverage
flutter test --coverage

# Regenerate code-gen files (only if @JsonSerializable is introduced)
dart run build_runner build --delete-conflicting-outputs

# Check for outdated packages
flutter pub outdated

# Upgrade packages within constraints
flutter pub upgrade
```
