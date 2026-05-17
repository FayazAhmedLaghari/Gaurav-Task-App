/// Shared OCR noise correction helpers (no third-party parsing libs).
class TextNormalizer {
  static String fixDigitConfusions(String input) {
    return input
        .replaceAll('O', '0')
        .replaceAll('o', '0')
        .replaceAll('I', '1')
        .replaceAll('l', '1')
        .replaceAll('S', '5')
        .replaceAll('s', '5')
        .replaceAll('B', '8')
        .replaceAll('Z', '2')
        .replaceAll('z', '2');
  }
  static String fixAlphaConfusions(String input) {
    return input
        .replaceAll('0', 'O')
        .replaceAll('1', 'I')
        .replaceAll('5', 'S')
        .replaceAll('8', 'B');
  }

  static String digitsOnly(String input) =>
      input.replaceAll(RegExp(r'\D'), '');
}
