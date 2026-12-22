# Patente Italiano Android app

This Android app is part of the root Dart workspace. It includes a bundled,
currently draft Lesson 1 and stores learner progress on the device. It works
without an account or network connection.

## Build and test

Use Flutter 3.50.3 (Dart 3.14.3), Java 17, Android SDK platform 36 and
build-tools 36.1.0. The application ID is `com.patenteitaliano.app`; minSdk is
26 (Android 8.0).

From the repository root:

```sh
flutter pub get
(cd tools/content && dart pub get)
dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test
flutter analyze
(cd app && flutter test --timeout 60s)
(cd packages/learning && flutter test --timeout 60s)
(cd tools/content && flutter test --timeout 60s)
(cd app && flutter build apk --debug)
(cd app && flutter build apk --release --split-per-abi)
```

The split release APKs are in `app/build/app/outputs/flutter-apk/`. For a
modern Android phone, use `app-arm64-v8a-release.apk`. Check the device ABI
with `adb shell getprop ro.product.cpu.abi` if unsure. The release build uses
R8 code shrinking and resource shrinking.

## Install on a phone

1. Enable developer options and USB debugging on the phone, connect it by USB,
   then accept the phone's USB debugging prompt.
2. Run `adb devices` and confirm the phone is listed as `device`.
3. From the repository root, run:

   ```sh
   adb install -r app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```

The app icon appears as **Patente Italiano**. Keep the same signing key for
updates that should preserve installed app data. If Android reports
`INSTALL_FAILED_UPDATE_INCOMPATIBLE`, the installed app was signed with a
different key; do not uninstall it before safeguarding progress.

You can also copy the APK to the phone and open it there. Android may ask you
to permit installs from the app used to open the file.

## Release signing for test builds

The build reads `app/android/key.properties` when present. It is gitignored;
never commit that file or the keystore. Paths in `storeFile` are relative to
`app/android/` unless absolute:

```properties
storeFile=/absolute/path/to/your-release.keystore
storePassword=YOUR_LOCAL_PASSWORD
keyAlias=YOUR_KEY_ALIAS
keyPassword=YOUR_LOCAL_PASSWORD
```

A present but incomplete properties file or missing keystore fails the build.
When `key.properties` is absent, release APKs use the local Android debug key
so they can be installed for testing. CI uses that fallback. Those APKs are
**not store-signed releases**, and APKs signed by different machines cannot
update each other in place.
