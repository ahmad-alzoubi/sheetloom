# Releasing sheetloom

## Release checklist

1. Update the version in `pubspec.yaml`.
2. Document the release in `CHANGELOG.md`.
3. Run:

```bash
flutter analyze
flutter test
dart pub publish --dry-run
```

4. Commit the release changes.
5. Create a Git tag matching the package version, for example `v0.1.0`.
6. Push the branch and tag to GitHub.
7. Publish with:

```bash
dart pub publish
```
