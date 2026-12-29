# Finora — Personal Finance Tracker

Finora is a Flutter portfolio application for recording income and expenses, monitoring a monthly budget, and exploring spending by category. It uses a Material 3 interface, Malaysian ringgit (MYR), and on-device persistence.

## Features

- Dashboard with total balance, income, expenses, and recent activity
- Income and expense entry with validation and category selection
- Adjustable monthly budget and remaining-budget indicator
- Transaction history with deletion (long-press a transaction)
- Spending insights by category
- Light and dark themes
- Local transaction and budget persistence using SharedPreferences

## Technology

| Layer | Technology |
|---|---|
| Application | Flutter / Dart |
| UI | Material 3, Flutter widgets |
| State | StatefulWidget, setState |
| Persistence | shared_preferences |
| Platforms | Android, iOS and web project scaffolding |

The Android debug build was launched on an Android emulator during development. iOS, web, release signing and automated testing have not been independently verified.

## Run locally

Install a current stable Flutter SDK (the project was prepared on Flutter 3.50.4 / Dart 3.14.4), Git, and Android Studio with Android SDK tools for Android development.

```bash
flutter doctor
flutter pub get
flutter analyze
flutter devices
flutter run
```

For a browser demo with Chrome installed:

```bash
flutter run -d chrome
```

For iOS builds, use macOS and Xcode. If Flutter requests an Android SDK or NDK version, install the specific version reported by the build tools.

## Project structure

```text
lib/main.dart           App UI, navigation, state and persistence
android/                Android project configuration
ios/                    iOS project configuration
web/                    Web project files
pubspec.yaml            Package dependencies
FIREBASE.md             Optional future integration notes
DART_BASICS.md          Learning notes
ROADMAP.md              Further development roadmap
```

## Limitations and future improvements

This is an educational, AI-assisted portfolio application, not a banking product or financial advisor. Financial records are stored locally using SharedPreferences, which is not encrypted financial storage. Do not store sensitive financial details. There is no bank connection, account authentication or cloud synchronization. Firebase integration is a future enhancement; it is not currently implemented.

Potential next steps: encrypted persistence, transaction editing, date filters, automated tests, accessible UI improvements, and optional authenticated Firebase storage. A production release would also require a unique application ID, release signing and platform-specific testing.
