import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
//import '../lib/booking_form_page.dart';
import 'package:hotel_reservation_app/booking_form_page.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

Future<FakeFirebaseFirestore> pumpForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final firestore = FakeFirebaseFirestore();
  await tester.pumpWidget(
    MaterialApp(
      home: BookingFormPage(
        firestoreService: FirestoreService(firestore: firestore),
        userId: 'user-123',
      ),
    ),
  );
  return firestore;
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

void main() {
  testWidgets('booking form displays its introduction and grouped sections', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.text('Plan your stay'), findsOneWidget);
    expect(find.text('Guest details'), findsOneWidget);
    expect(find.text('Stay preferences'), findsOneWidget);
    expect(find.text('Hotel policy'), findsOneWidget);
  });

  testWidgets('AC1: empty form shows an error for every required field', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('AC2: phone number with fewer than 10 digits is rejected', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(field('Phone number'), '12345');
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
  });

  testWidgets('AC3: name shorter than 3 characters is rejected', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(field('Guest name'), 'Al');
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    expect(find.text('Name must have at least 3 characters'), findsOneWidget);
  });

  testWidgets('AC4: valid booking is confirmed and saved before receipt', (
    tester,
  ) async {
    final firestore = await pumpForm(tester);
    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.enterText(field('Phone number'), '0123456789');
    await tester.tap(find.text('Choose check-in date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Reserve'));
    await tester.pump();

    await tester.pumpAndSettle();

    final bookings = await firestore
        .collection('users')
        .doc('user-123')
        .collection('bookings')
        .get();
    expect(bookings.docs, hasLength(1));
    final booking = bookings.docs.single.data();
    expect(booking['guestName'], 'Ali Hassan');
    expect(booking['phoneNumber'], '0123456789');
    expect(booking['guests'], 2);
    expect(booking['roomPreference'], 'double');
    expect(booking['pricePerNight'], 180);
    expect(booking['breakfastIncluded'], isFalse);
    expect(booking['checkIn'], isNotNull);
    expect(booking['status'], 'confirmed');
    expect(booking['createdAt'], isNotNull);
    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('Your booking is confirmed'), findsOneWidget);
    expect(find.text('Double room'), findsOneWidget);
    expect(find.text('RM 180 / night'), findsOneWidget);
  });

  testWidgets('booking receipt uses the rate for each selected room type', (
    tester,
  ) async {
    const roomRates = {'Single': 120, 'Double': 180, 'Family': 260};

    for (final entry in roomRates.entries) {
      final firestore = await pumpForm(tester);
      await tester.enterText(field('Guest name'), 'Ali Hassan');
      await tester.enterText(field('Phone number'), '0123456789');
      await tester.tap(find.text(entry.key));
      await tester.tap(find.text('Choose check-in date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      final bookings = await firestore
          .collection('users')
          .doc('user-123')
          .collection('bookings')
          .get();
      expect(bookings.docs.single.data()['pricePerNight'], entry.value);
      expect(find.text('RM ${entry.value} / night'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('AC5: typing a valid name removes the name error', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text('Reserve'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);

    await tester.enterText(field('Guest name'), 'Ali Hassan');
    await tester.pump();

    expect(find.text('Please enter your name'), findsNothing);
  });
}
