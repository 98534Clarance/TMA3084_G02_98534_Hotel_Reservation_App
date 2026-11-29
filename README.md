# Hotel Reservation App

[![CI](https://github.com/98534Clarance/TMA3084_G02_98534_Hotel_Reservation_App/actions/workflows/ci.yaml/badge.svg?branch=main)](https://github.com/98534Clarance/TMA3084_G02_98534_Hotel_Reservation_App/actions/workflows/ci.yaml)

A Flutter app for TMA3084 Software Engineering Laboratory, Lab 06, Lesson 08. It demonstrates interactive Flutter widgets and a hotel room reservation flow.

## Features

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

The app opens on the booking form.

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
  room_list_page.dart
  room_type.dart
  validators.dart
  part1_input_widgets/
  part2_dialogs_feedback/
test/
  validators_test.dart
  booking_form_test.dart
  room_list_test.dart
.github/
  workflows/
    ci.yaml
```
