import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/screens/map_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows Firestore hotels and tooltips for map actions', (
    tester,
  ) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test-key');
    const hotel = Hotel(
      id: 'hotel-1',
      name: 'StayEasy Hotel',
      latitude: 1.46829,
      longitude: 110.42905,
    );

    await tester.pumpWidget(
      MaterialApp(home: MapScreen(hotelsStream: Stream.value(const [hotel]))),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 hotel markers loaded.'), findsOneWidget);
    expect(
      find.byTooltip('StayEasy Hotel\nLatitude: 1.46829\nLongitude: 110.42905'),
      findsOneWidget,
    );
    expect(find.byTooltip('Center the map on FCSIT'), findsOneWidget);
    expect(
      find.byTooltip('Show your location and nearest hotel'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-search-input')), findsOneWidget);
    expect(find.byKey(const ValueKey('place-search-button')), findsOneWidget);
    expect(find.text('Go to Summer Mall'), findsNothing);
    expect(find.text('To Vivacity Megamall'), findsNothing);
  });

  testWidgets('requires a place name before searching', (tester) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test-key');

    await tester.pumpWidget(
      MaterialApp(home: MapScreen(hotelsStream: Stream.value(const []))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('place-search-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Enter a place name to search.'), findsOneWidget);
  });

  testWidgets('shows an empty state when Firestore has no hotels', (
    tester,
  ) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test-key');

    await tester.pumpWidget(
      MaterialApp(home: MapScreen(hotelsStream: Stream.value(const []))),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No hotel markers yet. Add hotels to Firestore.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.location_pin), findsNothing);
    expect(find.text('Go to FCSIT'), findsOneWidget);
  });

  testWidgets('shows a readable error when the hotel stream fails', (
    tester,
  ) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test-key');

    await tester.pumpWidget(
      MaterialApp(
        home: MapScreen(
          hotelsStream: Stream<List<Hotel>>.error(
            Exception('Firestore unavailable'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load hotels: Exception: Firestore unavailable'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('place-search-input')), findsOneWidget);
  });

  testWidgets('retries hotel loading after the stream fails', (tester) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=test-key');
    const hotel = Hotel(
      id: 'hotel-2',
      name: 'Recovered Hotel',
      latitude: 1.46829,
      longitude: 110.42905,
    );
    var streamRequests = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MapScreen(
          hotelsStreamFactory: () {
            streamRequests++;
            if (streamRequests == 1) {
              return Stream<List<Hotel>>.error(
                Exception('Firestore unavailable'),
              );
            }
            return Stream.value(const [hotel]);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load hotels: Exception: Firestore unavailable'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(streamRequests, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(streamRequests, 2);
    expect(find.text('1 hotel markers loaded.'), findsOneWidget);
    expect(
      find.byTooltip('Recovered Hotel\nLatitude: 1.46829\nLongitude: 110.42905'),
      findsOneWidget,
    );
  });
}
