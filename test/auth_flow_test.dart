import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/screens/login_screen.dart';
import 'package:hotel_reservation_app/screens/register_screen.dart';
import 'package:hotel_reservation_app/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpAuthScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: screen));
}

void main() {
  testWidgets('welcome screen offers account creation and login', (
    tester,
  ) async {
    await pumpAuthScreen(tester, const WelcomeScreen());

    expect(find.text('Welcome to StayEasy'), findsOneWidget);
    expect(find.text('New User Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byKey(const ValueKey('welcome-map')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('welcome-register')));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Password'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('welcome-login')));
    await tester.pumpAndSettle();
    expect(find.text('Hotel Reservation Login'), findsOneWidget);
  });

  testWidgets('login rejects an invalid email before calling Firebase', (
    tester,
  ) async {
    await pumpAuthScreen(tester, const LoginScreen());
    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'password123',
    );

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);
  });

  testWidgets(
    'registration validates email, password length, and confirmation',
    (tester) async {
      await pumpAuthScreen(tester, const RegisterScreen());
      await tester.enterText(
        find.byKey(const ValueKey('register-email')),
        'not-an-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-password')),
        'short',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-confirm-password')),
        'different',
      );

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters.'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match.'), findsOneWidget);
    },
  );

  testWidgets('registration requires all three fields', (tester) async {
    await pumpAuthScreen(tester, const RegisterScreen());

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );
    expect(find.text('Please confirm your password.'), findsOneWidget);
  });
}
