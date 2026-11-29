import 'package:flutter_test/flutter_test.dart';
//import '../lib/validators.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null name', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects name shorter than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts valid name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Ali Hassan  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects null or empty email', () {
      expect(validateEmail(null), 'Please enter your email');
      expect(validateEmail(''), 'Please enter your email');
    });

    test('rejects invalid email address', () {
      expect(validateEmail('not-an-email'), 'Enter a valid email address');
      expect(validateEmail('guest@example'), 'Enter a valid email address');
    });

    test('accepts valid email address', () {
      expect(validateEmail('guest@example.com'), isNull);
      expect(validateEmail('  guest@example.com  '), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects null phone', () {
      expect(validatePhone(null), 'Please enter your phone number');
    });

    test('rejects empty phone', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('rejects phone not 10 or 11 digits', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
      expect(
        validatePhone('0123456789012'),
        'Use 10 or 11 digits, numbers only',
      );
      expect(validatePhone('012-3456789'), 'Use 10 or 11 digits, numbers only');
    });

    test('accepts valid 10 or 11 digit phone numbers', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects null date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts valid DateTime', () {
      expect(validateCheckIn(DateTime.now()), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects unaccepted agreement', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts accepted agreement', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
