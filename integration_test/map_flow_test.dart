import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/hotel.dart';
import 'package:hotel_reservation_app/screens/welcome_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens the hotel map and shows a hotel marker', (tester) async {
    dotenv.loadFromString(envString: 'MAPTILER_KEY=YOUR_API_KEY');

    const hotel = Hotel(
      id: 'hotel-1',
      name: 'StayEasy Hotel',
      latitude: 1.46829,
      longitude: 110.42905,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WelcomeScreen(hotelsStream: Stream.value(const [hotel])),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('welcome-map')));
    await tester.pumpAndSettle();

    expect(find.text('Lab 8 Map'), findsOneWidget);
    expect(find.text('1 hotel markers loaded.'), findsOneWidget);
    expect(
      find.byTooltip('StayEasy Hotel\nLatitude: 1.46829\nLongitude: 110.42905'),
      findsOneWidget,
    );
  });
}
