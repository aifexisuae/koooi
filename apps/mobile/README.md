# Koooi mobile (Flutter)

Android first. Flutter 3.50.2 stable (same as CI).

## Run on a phone
```sh
cd apps/mobile
flutter pub get
flutter run                      # debug
flutter run --release            # release build on a test phone
```

## Sign-in
Supabase settings come from an untracked `env.json` (copy `env.example.json`):
```sh
flutter run --dart-define-from-file=env.json
```
Without it the app runs as a guest and the account screen says sign-in is not available yet. On the Android emulator the local stack is at `http://10.0.2.2:54321`; on a phone use your computer's LAN IP. See [docs/local-sign-in.md](../../docs/local-sign-in.md).

`test/local/` checks the real Supabase repository against the local stack only and is skipped in CI.

## Android build settings
- Android application ID is `com.aifexis.koooi` (owner decision D-13, 9 Dec 2026). It cannot change after the first Play upload. The iOS bundle ID is still the placeholder `com.koooi.koooi` until iOS distribution is set up.
- minSdk 24, compileSdk 36, targetSdk 36. Re-check the Play target API requirement before each upload.
- The `INTERNET` permission is declared in the main manifest so release builds can reach the backend.

## Release signing
1. Create an upload keystore outside the repository, for example `~/.koooi/upload-keystore.jks`, and back it up somewhere safe.
2. Copy `android/key.properties.example` to `android/key.properties` (untracked) and fill it in.
3. `flutter build appbundle --release`

Without `key.properties` the release build is signed with the debug key and Gradle prints a warning. Those builds are only for testing on your own phone and must never be uploaded to Play.
