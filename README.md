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

## Firebase Realtime Database and Cloud Firestore

Enable both Realtime Database and Cloud Firestore for the Firebase project.
Create the Firestore database in the Firebase Console and choose its location.
The Services screen's database menu switches between the two backends:

- Realtime Database stores services at `services/{uid}/{serviceId}`.
- Cloud Firestore stores services at `users/{uid}/services/{serviceId}`.

Both backends use UID-scoped security rules. Deploy the rules from the project
root with the Firebase CLI:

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

## Continuous integration

The GitHub Actions workflow runs on pushes and pull requests targeting `main`. It installs dependencies, runs `flutter analyze` and `flutter test --coverage`, and fails if line coverage is below 60%. The coverage report is uploaded as the `coverage-report` artifact.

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
