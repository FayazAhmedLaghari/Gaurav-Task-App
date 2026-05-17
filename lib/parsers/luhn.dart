import 'text_normalizer.dart';

/// Validates a card number using the Luhn algorithm (manual implementation).
bool isValidCard(String cardNumber) {
  final digits = TextNormalizer.digitsOnly(cardNumber);
  if (digits.length < 13 || digits.length > 19) {
    return false;
  }

  var sum = 0;
  var alternate = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var digit = int.parse(digits[i]);
    if (alternate) {
      digit *= 2;
      if (digit > 9) {
        digit -= 9;
      }
    }
    sum += digit;
    alternate = !alternate;
  }
  return sum % 10 == 0;
}
