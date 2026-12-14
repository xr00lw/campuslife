# CampusLife implementation changes

This patch intentionally keeps the existing feature architecture, Drift schema,
UI theme, and navigation. Optional metadata is stored in two small SQLite
extension tables created with `CREATE TABLE IF NOT EXISTS` in `beforeOpen`, so
no destructive migration or generated Drift file replacement is needed.

## Changes

- Added scheduled local Android reminders for assignments, exams, project
  phases, and events. Existing reminders are rebuilt from the local database
  at startup and after backup restoration. Assignment completion/deletion,
  deadline extension, project phase completion/deletion, and event deletion
  update/cancel their scheduled reminders.
- Added configurable event reminder lead times (10 minutes, 30 minutes, 1 hour,
  1 day, or 1 week).
- Added event poster selection from the device gallery. The selected image is
  copied into the app's private documents directory and shown on the event card.
- Added optional phase descriptions, stored in a small local metadata table and
  included in JSON backups.
- Exposed the existing `repeatWeekly` field in the timetable session form.
- Kept the existing font configuration unchanged as requested. No font binaries
  were added or substituted.
- Removed debug signing from the release build configuration. A local release
  keystore is now required for a signed release APK.

## Setup on Windows

Run from the project directory:

```powershell
flutter pub get
flutter analyze
flutter test
```

The added dependencies are `image_picker`, `flutter_local_notifications`, and
`timezone`. `pubspec.lock` is intentionally left for Flutter to resolve on the
machine where the project is built; commit the updated lockfile after `flutter
pub get` succeeds.

## Release signing

Create a private upload keystore (keep it outside source control):

```powershell
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Place the keystore under `android/app/` and create `android/key.properties`:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```

`android/key.properties`, `*.jks`, and keystore files are ignored by Git.
Then build:

```powershell
flutter build apk --release
```

Without `android/key.properties`, the release variant is not signed. Do not
share the keystore or passwords.

## Important limitations to verify on-device

- Android exact-alarm and notification permissions are requested by the plugin.
  The user must allow them in Android settings where the OS presents that flow.
- Event poster backups currently preserve the app-local poster path, not the
  image bytes. A JSON backup restored on another device will not carry the
  poster image itself; the image must be selected again on that device.
- Local notifications are scheduled from the app's local database. Android
  battery-management settings can still affect delivery on some devices.
- The source archive was modified in an environment without Flutter/Dart, so
  `flutter pub get`, `flutter analyze`, tests, and an APK build have not been
  executed here. Run the commands above before using this as a submission.
