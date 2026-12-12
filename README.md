# CampusLife

Offline-first student academic manager (Sharif Mobile Programming, HW2).
Flutter · Material 3 · Riverpod · Drift/SQLite · go_router. No backend.

## Setup (Android Studio)

1. Install Flutter (stable) and open this folder in Android Studio.
2. Generate the platform folders (does not touch `lib/`):
   `flutter create --org ir.sharif.mp --project-name campuslife --platforms android .`
3. Apply the required Android identity: `python tool/configure_android.py`
4. `flutter pub get`
5. Generate Drift code: `dart run build_runner build --delete-conflicting-outputs`
6. `flutter run`

Fonts (B Nazanin, Inter) are licensed: copy them into `assets/fonts/` and
uncomment the `fonts:` block in `pubspec.yaml`.

## Structure

```
lib/
  app/        app widget, router, bottom-nav shell, settings providers
  core/       constants, theme tokens, l10n strings, utils
  data/       Drift tables/database, repositories
  domain/     enums and business rules (e.g. assignment status)
  features/   one folder per screen group (presentation / application)
  shared/     reusable widgets
```

## Release

Pushing a tag like `v1.0.0` runs `.github/workflows/build-apk.yml`, which
builds the release APK and attaches it to a GitHub Release.
