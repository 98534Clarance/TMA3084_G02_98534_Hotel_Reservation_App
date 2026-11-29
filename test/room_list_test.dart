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

List<ExpansionPanel> getPanels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

void main() {
  testWidgets('room options display their nightly prices', (tester) async {
    await pumpRooms(tester);

    expect(find.text('RM 120 / night'), findsOneWidget);
    expect(find.text('RM 180 / night'), findsOneWidget);
    expect(find.text('RM 260 / night'), findsOneWidget);
  });

  testWidgets('preferred room starts expanded on screen load', (tester) async {
    await pumpRooms(tester);

    expect(getPanels(tester).map((panel) => panel.isExpanded), [
      false,
      false,
      true,
    ]);
  });

  testWidgets('tapping a collapsed header opens that panel', (tester) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(getPanels(tester).map((panel) => panel.isExpanded), [
      true,
      false,
      true,
    ]);
  });

  testWidgets('room summary fades into view', (tester) async {
    await pumpRooms(tester);

    final opacityFinder = find.byType(AnimatedOpacity);
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 0);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final fade = tester.widget<FadeTransition>(
      find.descendant(of: opacityFinder, matching: find.byType(FadeTransition)),
    );
    expect(fade.opacity.value, greaterThan(0));
    expect(fade.opacity.value, lessThan(1));

    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1);
  });
}
