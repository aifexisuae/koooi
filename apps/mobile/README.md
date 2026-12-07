# Koooi mobile (Flutter)

Android first. Flutter 3.50.2 stable (same as CI).

## Run on a phone
```sh
cd apps/mobile
flutter pub get
flutter run                      # debug
flutter run --release            # release build on a test phone
```

## Android build settings
- Application ID `com.koooi.koooi` is a placeholder until the owner decides the final ID (D-13). It cannot change after the first Play upload.
- minSdk 24, compileSdk 36, targetSdk 36. Re-check the Play target API requirement before each upload.
- The `INTERNET` permission is declared in the main manifest so release builds can reach the backend.

## Release signing
1. Create an upload keystore outside the repository, for example `~/.koooi/upload-keystore.jks`, and back it up somewhere safe.
2. Copy `android/key.properties.example` to `android/key.properties` (untracked) and fill it in.
3. `flutter build appbundle --release`

Without `key.properties` the release build is signed with the debug key and Gradle prints a warning. Those builds are only for testing on your own phone and must never be uploaded to Play.
