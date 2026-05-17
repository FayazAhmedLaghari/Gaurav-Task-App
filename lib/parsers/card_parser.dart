import '../models/card_details.dart';
import 'luhn.dart';
import 'text_normalizer.dart';
/// Parses noisy OCR text from payment cards into structured [CardDetails].
CardDetails parseCard(String rawText) {
  if (rawText.trim().isEmpty) {
    return CardDetails.empty(error: 'No text detected. Try a clearer image.');
  }

  final lines = rawText
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  final cardNumber = _extractCardNumber(rawText);
  final expiry = _extractExpiry(rawText);
  final holderName = _extractCardHolderName(lines, cardNumber);

  if (cardNumber == null && expiry == null && holderName == null) {
    return CardDetails.empty(
      error: 'Could not extract card details. Ensure the card is in focus.',
    );
  }

  final valid = cardNumber != null && isValidCard(cardNumber);
  String? error;
  if (cardNumber != null && !valid) {
    error = 'Card number failed Luhn validation. Check scan quality.';
  }

  return CardDetails(
    cardNumber: cardNumber,
    expiryDate: expiry,
    cardHolderName: holderName,
    isValid: valid,
    errorMessage: error,
  );
}

String? _extractCardNumber(String text) {
  final candidates = <String>[];

  final spacedPattern = RegExp(
    r'(?:\d[\d\s\-]*){13,23}',
    multiLine: true,
  );
  for (final match in spacedPattern.allMatches(text)) {
    final raw = match.group(0)!;
    final normalized = TextNormalizer.fixDigitConfusions(raw);
    final digits = TextNormalizer.digitsOnly(normalized);
    if (digits.length >= 13 && digits.length <= 19) {
      candidates.add(digits);
    }
  }

  final compactPattern = RegExp(r'\d{13,19}');
  for (final match in compactPattern.allMatches(text)) {
    candidates.add(match.group(0)!);
  }

  final fixedText = TextNormalizer.fixDigitConfusions(text);
  for (final match in compactPattern.allMatches(fixedText)) {
    candidates.add(match.group(0)!);
  }

  final unique = candidates.toSet().toList();
  unique.sort((a, b) => b.length.compareTo(a.length));

  for (final candidate in unique) {
    if (isValidCard(candidate)) {
      return candidate;
    }
  }

  return unique.isNotEmpty ? unique.first : null;
}

String? _extractExpiry(String text) {
  final upper = text.toUpperCase();

  final labeled = RegExp(
    r'(?:VALID\s*(?:THRU|THROUGH|FROM)?|GOOD\s*THRU|EXP(?:IRY|\.|)?|EXPIRES?)\s*[:\s]*'
    r'(0[1-9]|1[0-2])[/\-\.\s]?(?:20)?([0-9]{2})',
    caseSensitive: false,
  );
  final labeledMatch = labeled.firstMatch(upper);
  if (labeledMatch != null) {
    return _formatExpiry(labeledMatch.group(1)!, labeledMatch.group(2)!);
  }

  final standard = RegExp(
    r'\b(0[1-9]|1[0-2])[/\-\.](?:20)?([0-9]{2})\b',
  );
  for (final match in standard.allMatches(text)) {
    return _formatExpiry(match.group(1)!, match.group(2)!);
  }

  final compact = RegExp(r'\b(0[1-9]|1[0-2])([0-9]{2})\b');
  for (final match in compact.allMatches(text)) {
    final month = int.parse(match.group(1)!);
    if (month >= 1 && month <= 12) {
      return _formatExpiry(match.group(1)!, match.group(2)!);
    }
  }

  return null;
}

String _formatExpiry(String month, String year) {
  final mm = month.padLeft(2, '0');
  final yy = year.length == 4 ? year.substring(2) : year.padLeft(2, '0');
  return '$mm/$yy';
}

String? _extractCardHolderName(List<String> lines, String? cardNumber) {
  final skipPatterns = RegExp(
    r'valid|thru|expir|master|visa|debit|credit|platinum|gold|card|bank',
    caseSensitive: false,
  );

  String? best;
  var bestScore = 0;

  for (final line in lines) {
    if (skipPatterns.hasMatch(line)) continue;
    if (RegExp(r'\d{4,}').hasMatch(line)) continue;

    final cleaned = line.replaceAll(RegExp(r'[^A-Za-z\s\.\-]'), ' ').trim();
    if (cleaned.length < 3) continue;

    final words =
        cleaned.split(RegExp(r'\s+')).where((w) => w.length >= 2).toList();
    if (words.length < 2) continue;

    final letterRatio =
        cleaned.replaceAll(RegExp(r'\s'), '').runes.where((r) {
          final c = String.fromCharCode(r);
          return RegExp(r'[A-Za-z]').hasMatch(c);
        }).length /
            cleaned.replaceAll(RegExp(r'\s'), '').length;

    if (letterRatio < 0.7) continue;

    var score = words.length * 10;
    if (cleaned == cleaned.toUpperCase()) score += 15;
    if (cardNumber != null && line.contains(cardNumber)) score -= 50;

    if (score > bestScore) {
      bestScore = score;
      best = cleaned.toUpperCase();
    }
  }

  return best;
}
