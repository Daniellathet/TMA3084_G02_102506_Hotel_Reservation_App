import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test(
      'rejects null',
      () => expect(validateName(null), 'Please enter your name'),
    );
    test(
      'rejects blank',
      () => expect(validateName('   '), 'Please enter your name'),
    );
    test(
      'rejects short',
      () => expect(validateName('Al'), 'Name must have at least 3 characters'),
    );
    test('accepts valid', () => expect(validateName('Ali'), isNull));
  });

  group('validateEmail', () {
    test(
      'rejects empty',
      () => expect(validateEmail(''), 'Please enter your email'),
    );
    test(
      'rejects invalid',
      () => expect(validateEmail('bad-email'), 'Enter a valid email address'),
    );
    test(
      'accepts valid',
      () => expect(validateEmail('ali@example.com'), isNull),
    );
  });

  group('validatePhone', () {
    test(
      'rejects empty',
      () => expect(validatePhone(''), 'Please enter your phone number'),
    );
    test(
      'rejects short',
      () => expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only'),
    );
    test(
      'rejects letters',
      () => expect(
        validatePhone('01234abcde'),
        'Use 10 or 11 digits, numbers only',
      ),
    );
    test(
      'accepts 10 digits',
      () => expect(validatePhone('0123456789'), isNull),
    );
  });

  group('others', () {
    test(
      'check-in null',
      () => expect(validateCheckIn(null), 'Choose a check-in date'),
    );
    test('check-in set', () => expect(validateCheckIn(DateTime.now()), isNull));
    test(
      'agreement no',
      () => expect(validateAgreement(false), 'Please accept the hotel policy'),
    );
    test('agreement yes', () => expect(validateAgreement(true), isNull));
  });
}
