# Hotel Reservation App

[![CI](https://github.com/98534Clarance/TMA3084_G02_98534_Hotel_Reservation_App/actions/workflows/ci.yaml/badge.svg?branch=main)](https://github.com/98534Clarance/TMA3084_G02_98534_Hotel_Reservation_App/actions/workflows/ci.yaml)

A Flutter hotel reservation app for TMA3084 Software Engineering Laboratory, with Firebase authentication and Realtime Database services.

## Features

- Email/password registration and login with validation and Firebase error feedback.
- Firebase profile details, linked sign-in providers, and display-name updates.
- Logout and confirmed email/password account deletion with password reauthentication. Deleting the Authentication account does not automatically delete the user's Realtime Database records.
- User-scoped service CRUD using either Realtime Database or Cloud Firestore.
- Firebase AI Logic question-and-answer screen with loading, success, error, and retry states.
- Booking form with guest name, phone number, check-in date, guest count, room preference, breakfast option, and policy acceptance.
- Validation for required name, phone, check-in date, and policy acceptance. The shared validator module also includes email validation.
- Date selection from today through the next 365 days.
- A highlighted booking introduction and grouped guest, stay-preference, and policy sections.
- Room list showing the selected preference expanded, with room prices displayed per night.
- A styled stay summary showing the selected check-in date and guest count.
- MapTiler hotel map with place search, a marker, map controls, and GPS location.
- Animated success banner, room-panel expansion, and booking-summary fade-in.
- Separate widget examples for input controls, dialogs, bottom sheets, expansion panels, and snack bars.

## Requirements

- Flutter 3.38 or newer
- Dart 3.10 or newer

## Run the app

From the project directory:

```shell
flutter pub get
flutter run
```

The app opens on a welcome screen with account creation and login options.

### MapTiler key

Before running the app, copy `.env.example` to `.env` in the project root and
replace `YOUR_API_KEY` with your MapTiler key:

```shell
Copy-Item .env.example .env
```

The map is available from the welcome screen. The `.env` file is listed in
`.gitignore`; keep your real key there and never commit it. The key is included
in the built app, so restrict its usage and quota in MapTiler for production.

### Hotel map data

The map reads documents from the Firestore `hotels` collection. Add one
document per hotel with a name and numeric coordinates, for example:

```text
name: "Example Hotel"
latitude: 1.46829
longitude: 110.42905
```

The Firestore rules allow public reads of hotel locations and deny client
writes. Add or edit hotel documents in Firebase Console, then deploy the rules
with the Firebase CLI command below.

## Firebase Realtime Database and Cloud Firestore

Enable both Realtime Database and Cloud Firestore for the Firebase project.
Create the Firestore database in the Firebase Console and choose its location.
The Services screen's database menu switches between the two backends:

- Realtime Database stores services at `services/{uid}/{serviceId}`.
- Cloud Firestore stores services at `users/{uid}/services/{serviceId}`.
- Confirmed bookings are stored at `users/{uid}/bookings/{bookingId}` when the
  user submits the completed booking form. Records include guest details,
  check-in, guest count, room preference, price per night, breakfast choice,
  creation time, and status (`confirmed`).

Service and booking records use UID-scoped security rules; hotel locations are
public and read-only in the app. Deploy the rules from the project root with
the Firebase CLI:

```shell
firebase deploy --only database,firestore:rules
```

If the Firebase CLI has no default project configured, include
`--project tma3084-hotel-reservation` in the deploy command.

The Cloud Firestore repository tests use an in-memory Firestore fake and do not
require access to a live Firebase project.

## Firebase AI Logic setup

The Ask AI action uses Firebase AI Logic with the Gemini Developer API and the `gemini-3.8-flash` model. Before using it, enable Firebase AI Logic and configure the provider in the Firebase Console for the same project used by the app. Make sure App Check is configured for the Android app; debug builds use the registered debug provider, while release builds use Play Integrity. Do not put a provider API key in Flutter source.

The model request has a 20-second timeout. Quota/rate-limit responses are retried up to three times with exponential delays (1, 2, and 4 seconds). The live Firebase model request has not been verified in this repository; it depends on project-side AI Logic and App Check configuration.

## Analyze and test

Run the analyzer and the full test suite:

```shell
flutter analyze
flutter test
```

To run tests and generate the LCOV coverage report:

```shell
flutter test --coverage
```

The report is written to `coverage/lcov.info`. If coverage collection reports that the VM service disappeared, try running tests serially:

```shell
flutter test --coverage --concurrency=1
```

The map navigation integration test runs on a connected Android emulator or
device:

```shell
flutter test integration_test/map_flow_test.dart -d emulator-5554
```

Replace `emulator-5554` with the device ID shown by `flutter devices`.

## Continuous integration

The GitHub Actions workflow runs analysis and tests on pushes and pull
requests targeting `main`, and fails if line coverage is below 60%. It also
builds and attaches a signed APK and app bundle to a GitHub Release when a
matching `v*` tag is pushed. The tag version must match the version in
`pubspec.yaml`.

For release builds, create an upload keystore and keep it out of Git. Put
`key.properties` in `android/` and the keystore file in `android/app/`. The
properties file should contain `storePassword`, `keyPassword`, `keyAlias`, and
`storeFile=upload-keystore.jks`. For GitHub Actions, add repository secrets
named `KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`, and
`MAPTILER_KEY`. The workflow restores these files only on the runner. Never
commit the keystore, `key.properties`, or `.env`.

Create the keystore once with:

```shell
keytool -genkey -v -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

In PowerShell, convert the keystore to the value for the `KEYSTORE_BASE64`
repository secret with:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\upload-keystore.jks"))
```

Treat that output like a password; add it directly as a GitHub Actions secret
and do not paste it into source files, screenshots, or chat.

With `pubspec.yaml` set to `1.0.0+1`, push the `v1.0.0` tag to start the
release job. The generated APK and AAB are attached to the GitHub Release and
also uploaded as the `release-files` workflow artifact.

## Project structure

```text
lib/
  main.dart
  booking_form_page.dart
  ai_service.dart
  firebase_ai_service.dart
  with_backoff.dart
  screens/
  services/
  models/
  room_list_page.dart
  room_type.dart
  validators.dart
  part1_input_widgets/
  part2_dialogs_feedback/
test/
  validators_test.dart
  booking_form_test.dart
  room_list_test.dart
  service_item_test.dart
  service_page_test.dart
  fake_service_repository.dart
  auth_flow_test.dart
  ai_screen_test.dart
  firebase_ai_service_test.dart
  firestore_service_test.dart
.github/
  workflows/
    ci.yaml
```
