import 'package:flutter_test/flutter_test.dart';
import 'package:gaurav_task_app/parsers/card_parser.dart';

void main() {
  group('parseCard', () {
    test('returns error on empty OCR text', () {
      final result = parseCard('   ');
      expect(result.hasData, isFalse);
      expect(result.errorMessage, isNotNull);
    });

    test('extracts number, expiry, and holder from typical layout', () {
      const raw = '''
JOHN SMITH
4532 0151 1283 0366
VALID THRU 12/25
VISA
''';

      final result = parseCard(raw);

      expect(result.cardNumber, '4532015112830366');
      expect(result.expiryDate, '12/25');
      expect(result.cardHolderName, 'JOHN SMITH');
      expect(result.isValid, isTrue);
    });

    test('flags invalid Luhn checksum', () {
      const raw = '''
JANE DOE
4111 1111 1111 1112
EXP 01/28
''';

      final result = parseCard(raw);

      expect(result.cardNumber, isNotNull);
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains('Luhn'));
    });

    test('parses expiry from MM-YY format', () {
      const raw = '''
ALEX BROWN
4111111111111111
01-28
''';

      final result = parseCard(raw);

      expect(result.expiryDate, '01/28');
      expect(result.isValid, isTrue);
    });
  });
}
