# BOARD KINGS

This repository keeps the existing Android Studio application at the repository root and includes the additional Flutter implementation in [`flutter_app/`](flutter_app/).

## Android Studio application

Open this repository in Android Studio and sync Gradle. The existing Java/WebView app and its bundled game assets remain in `app/`. GitHub Actions builds an installable debug APK and uploads it as the `board-kings-native-apk` artifact.

## Flutter application

The separately maintained Flutter source is in `flutter_app/`. Android platform files are generated during CI and are intentionally not committed.

```sh
cd flutter_app
flutter pub get
flutter test test
flutter create --platforms=android --project-name board_kings .
flutter build apk --release
```

GitHub Actions analyzes and tests the Flutter source, generates its Android project, builds a release APK, and uploads it as the `board-kings-flutter-apk` artifact.

The Flutter application's profile and match data are stored locally on the device. They are not synchronized to a server.
