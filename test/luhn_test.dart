import 'package:flutter_test/flutter_test.dart';
import 'package:gaurav_task_app/parsers/luhn.dart';

void main() {
  group('isValidCard', () {
    test('accepts known valid Visa test number', () {
      expect(isValidCard('4111111111111111'), isTrue);
    });

    test('accepts valid number with spaces and dashes', () {
      expect(isValidCard('4532-0151-1283-0366'), isTrue);
    });

    test('rejects invalid checksum', () {
      expect(isValidCard('4111111111111112'), isFalse);
    });

    test('rejects too short numbers', () {
      expect(isValidCard('123456789012'), isFalse);
    });

    test('rejects too long numbers', () {
      expect(isValidCard('1' * 20), isFalse);
    });
  });
}
