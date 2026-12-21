# Patente Italiano Android scaffold

This app is part of the root Dart workspace. COD-001 provides only the Android
scaffold and a startup smoke screen. The learning engine lives in
`packages/learning`; feature screens and platform services follow in later PRs.

Use Flutter 3.50.3 (Dart 3.14.3), Java 17, and Android SDK platform 36 with
build-tools 36.1.0. The Android application ID is `com.patenteitaliano.app`
and the minimum supported Android SDK is 26.

From the repository root:

```sh
flutter pub get
(cd tools/content && dart pub get)
flutter analyze
(cd app && flutter test)
(cd packages/learning && dart test)
(cd tools/content && dart test)
(cd app && flutter build apk --debug)
```
