import 'package:flutter_test/flutter_test.dart';
import 'package:gaurav_task_app/parsers/passbook_parser.dart';

void main() {
  group('parsePassbook', () {
    test('returns error on empty OCR text', () {
      final result = parsePassbook('\n');
      expect(result.hasData, isFalse);
      expect(result.errorMessage, isNotNull);
    });

    test('extracts holder, account number, and IFSC from labeled passbook text', () {
      const raw = '''
STATE BANK OF INDIA
Name of Account Holder: RAJESH KUMAR
Account No: 123456789012
IFSC: SBIN0001234
Branch: Main Road
''';

      final result = parsePassbook(raw);

      expect(result.accountHolderName, 'RAJESH KUMAR');
      expect(result.accountNumber, '123456789012');
      expect(result.ifscCode, 'SBIN0001234');
    });

    test('corrects O vs 0 confusion in IFSC', () {
      const raw = '''
Name: PRIYA SHARMA
IFSC SBIN0O01234
A/C No 987654321098
''';

      final result = parsePassbook(raw);

      expect(result.ifscCode, 'SBIN0001234');
    });

    test('deprioritizes 10-digit mobile-like numbers without account label', () {
      const raw = '''
Name: AMIT VERMA
Phone: 9876543210
Account No: 123456789012
HDFC0000456
''';

      final result = parsePassbook(raw);

      expect(result.accountNumber, '123456789012');
      expect(result.ifscCode, 'HDFC0000456');
    });
  });
}
