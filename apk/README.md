# Docura Release Artifacts

Release `.apk` and `.aab` binaries are ignored by Git to keep the repository lightweight.

To build locally:

```bash
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

Generated outputs:
- `Source-Code/build/app/outputs/flutter-apk/app-release.apk`
- `Source-Code/build/app/outputs/bundle/release/app-release.aab`
