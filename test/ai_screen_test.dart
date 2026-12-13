import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/screens/ai_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_ai_service.dart';

Future<void> pumpAiScreen(WidgetTester tester, AiService service) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: AiScreen(service: service)));
}

void main() {
  testWidgets('shows the empty state before a question is asked', (
    tester,
  ) async {
    await pumpAiScreen(tester, FakeAiService((_) async => 'unused'));

    expect(find.text('Ask a question to begin.'), findsOneWidget);
    expect(find.text('Ask'), findsOneWidget);
  });

  testWidgets('shows loading and then the successful answer', (tester) async {
    final response = Completer<String>();
    await pumpAiScreen(tester, FakeAiService((_) => response.future));

    await tester.enterText(
      find.byKey(const ValueKey('ai-prompt')),
      'Explain Firebase.',
    );
    await tester.tap(find.byKey(const ValueKey('ai-ask-button')));
    await tester.pump();

    expect(find.text('Thinking...'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('ai-ask-button')))
          .onPressed,
      isNull,
    );

    response.complete('Firebase provides app backend services.');
    await tester.pumpAndSettle();

    expect(
      find.text('Firebase provides app backend services.'),
      findsOneWidget,
    );
  });

  testWidgets('shows errors and allows the user to retry', (tester) async {
    var attempts = 0;
    final service = FakeAiService((_) async {
      attempts++;
      if (attempts == 1) throw const AiException('AI is unavailable.');
      return 'The service recovered.';
    });
    await pumpAiScreen(tester, service);
    await tester.enterText(
      find.byKey(const ValueKey('ai-prompt')),
      'Explain Firebase.',
    );

    await tester.tap(find.byKey(const ValueKey('ai-ask-button')));
    await tester.pumpAndSettle();
    expect(find.text('AI is unavailable.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ai-ask-button')));
    await tester.pumpAndSettle();
    expect(find.text('The service recovered.'), findsOneWidget);
  });

  testWidgets('rejects an empty question without calling the service', (
    tester,
  ) async {
    var called = false;
    await pumpAiScreen(
      tester,
      FakeAiService((_) async {
        called = true;
        return 'unused';
      }),
    );

    await tester.tap(find.byKey(const ValueKey('ai-ask-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a question before asking the AI.'), findsOneWidget);
    expect(called, isFalse);
  });
}
