import '../models/bank_details.dart';
import 'text_normalizer.dart';

/// Parses noisy OCR text from bank passbooks into structured [BankDetails].
BankDetails parsePassbook(String rawText) {
  if (rawText.trim().isEmpty) {
    return const BankDetails(
      errorMessage: 'No text detected. Try a clearer image.',
    );
  }
  
  final lines = rawText
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();

  final ifsc = _extractIfsc(rawText);
  final accountNumber = _extractAccountNumber(rawText, ifsc);
  final holderName = _extractAccountHolderName(lines, accountNumber, ifsc);

  if (holderName == null && accountNumber == null && ifsc == null) {
    return const BankDetails(
      errorMessage:
          'Could not extract bank details. Ensure the document is readable.',
    );
  }

  return BankDetails(
    accountHolderName: holderName,
    accountNumber: accountNumber,
    ifscCode: ifsc,
  );
}

String? _extractIfsc(String text) {
  final upper = text.toUpperCase();

  final pattern = RegExp(r'\b[A-Z]{4}[O0][A-Z0-9O]{6}\b');
  for (final match in pattern.allMatches(upper)) {
    final raw = match.group(0)!;
    final branch = TextNormalizer.fixDigitConfusions(raw.substring(5));
    final code = '${raw.substring(0, 4)}0$branch';
    if (_looksLikeIfsc(code)) return code;
  }

  final spaced = RegExp(r'\b([A-Z]{4})\s*[O0]\s*([A-Z0-9O]{6})\b');
  final spacedMatch = spaced.firstMatch(upper);
  if (spacedMatch != null) {
    final branch = TextNormalizer.fixDigitConfusions(spacedMatch.group(2)!);
    final code = '${spacedMatch.group(1)}0$branch';
    if (_looksLikeIfsc(code)) return code;
  }

  return null;
}

bool _looksLikeIfsc(String code) {
  return code.length == 11 && code[4] == '0';
}

String? _extractAccountNumber(String text, String? ifsc) {
  final upper = text.toUpperCase();
  final candidates = <_AccountCandidate>[];

  final numberPattern = RegExp(r'\b\d[\d\s\-]{7,20}\b');
  for (final match in numberPattern.allMatches(text)) {
    final raw = match.group(0)!;
    final digits = TextNormalizer.digitsOnly(
      TextNormalizer.fixDigitConfusions(raw),
    );
    if (digits.length < 9 || digits.length > 18) continue;
    if (ifsc != null && ifsc.contains(digits)) continue;

    var score = digits.length;
    final contextStart = (match.start - 40).clamp(0, text.length);
    final context = upper.substring(contextStart, match.start);
    if (RegExp(r'ACCOUNT|A\/C|A\.C|AC\s*NO|ACCT').hasMatch(context)) {
      score += 50;
    }
    if (RegExp(r'PHONE|MOBILE|MICR|PIN|CIF|CUSTOMER\s*ID').hasMatch(context)) {
      score -= 40;
    }
    if (digits.length == 10 && RegExp(r'^[6-9]').hasMatch(digits)) {
      score -= 30;
    }
    if (ifsc != null && digits == TextNormalizer.digitsOnly(ifsc)) {
      score -= 100;
    }

    candidates.add(_AccountCandidate(digits, score));
  }

  if (candidates.isEmpty) return null;

  candidates.sort((a, b) => b.score.compareTo(a.score));
  return candidates.first.digits;
}

String? _extractAccountHolderName(
  List<String> lines,
  String? accountNumber,
  String? ifsc,
) {
  final nameLabel = RegExp(
    r'name\s*(?:of\s*account\s*holder|of\s*holder|of\s*customer)?\s*[:\-]?\s*(.+)$',
    caseSensitive: false,
  );

  for (final line in lines) {
    final match = nameLabel.firstMatch(line);
    if (match != null) {
      final name = _cleanName(match.group(1)!);
      if (name != null) return name;
    }
  }

  String? best;
  var bestScore = 0;

  for (final line in lines) {
    if (RegExp(r'ifsc|branch|account\s*no|a\/c|micr|balance|date',
            caseSensitive: false)
        .hasMatch(line)) {
      continue;
    }
    if (ifsc != null && line.toUpperCase().contains(ifsc)) continue;
    if (accountNumber != null && line.contains(accountNumber)) continue;
    if (RegExp(r'\d{6,}').hasMatch(line)) continue;

    final name = _cleanName(line);
    if (name == null) continue;

    var score = name.split(' ').length * 10;
    if (name == name.toUpperCase()) score += 10;
    if (line.toUpperCase().contains('MR ') ||
        line.toUpperCase().contains('MRS ') ||
        line.toUpperCase().contains('SHRI')) {
      score += 5;
    }

    if (score > bestScore) {
      bestScore = score;
      best = name;
    }
  }

  return best;
}

String? _cleanName(String input) {
  final cleaned =
      input.replaceAll(RegExp(r'[^A-Za-z\s\.\-]'), ' ').trim();
  final words =
      cleaned.split(RegExp(r'\s+')).where((w) => w.length >= 2).toList();
  if (words.length < 2) return null;

  final letters = cleaned.replaceAll(RegExp(r'\s'), '');
  if (letters.isEmpty) return null;
  final ratio = words.join().length / letters.length;
  if (ratio < 0.5) return null;

  return words.join(' ').toUpperCase();
}

class _AccountCandidate {
  _AccountCandidate(this.digits, this.score);
  final String digits;
  final int score;
}
