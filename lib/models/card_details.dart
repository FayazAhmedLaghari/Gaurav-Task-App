class CardDetails {
  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
    this.isValid = false,
    this.errorMessage,
  });

  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;
  final bool isValid;
  final String? errorMessage;

  bool get hasData =>
      cardNumber != null || expiryDate != null || cardHolderName != null;

  String? get maskedCardNumber {
    if (cardNumber == null || cardNumber!.length < 4) return null;
    final digits = cardNumber!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return null;
    final lastFour = digits.substring(digits.length - 4);
    return 'XXXX XXXX XXXX $lastFour';
  }

  factory CardDetails.empty({String? error}) => CardDetails(errorMessage: error);
}
