# Contributing to sheetloom

## Setup

1. Install a recent stable Flutter SDK.
2. Run `flutter pub get`.
3. Run `flutter analyze`.
4. Run `flutter test`.

## Pull requests

1. Keep changes focused.
2. Add or update tests for behavior changes.
3. Update `README.md` when public API usage changes.
4. Update `CHANGELOG.md` for user-visible changes.

## Release discipline

1. Bump the version in `pubspec.yaml`.
2. Update `CHANGELOG.md`.
3. Run `dart pub publish --dry-run`.
