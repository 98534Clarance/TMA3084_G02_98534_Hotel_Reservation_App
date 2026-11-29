import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
//import '../lib/room_list_page.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
//import '../lib/room_type.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRooms(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const MaterialApp(
      home: RoomListPage(
        preferred: RoomPreference.family,
        guests: 4,
        checkIn: '20/11/2026',
      ),
    ),
  );
}

void main() {
  testWidgets('preferred room starts expanded on screen load', (tester) async {
    await pumpRooms(tester);

    expect(
      find.text('Four guests, two beds, living area. RM 260 per night.'),
      findsOneWidget,
    );
    expect(find.text('One guest, single bed. RM 120 per night.'), findsNothing);
  });

  testWidgets('tapping a collapsed header opens that panel immediately', (
    tester,
  ) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Single Room'));
    await tester.pump();

    expect(
      find.text('One guest, single bed. RM 120 per night.'),
      findsOneWidget,
    );
    expect(
      find.text('Four guests, two beds, living area. RM 260 per night.'),
      findsOneWidget,
    );
  });
}
