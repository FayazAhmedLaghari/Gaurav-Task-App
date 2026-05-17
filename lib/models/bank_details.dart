class BankDetails {
  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.errorMessage,
  });

  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;
  final String? errorMessage;

  bool get hasData =>
      accountHolderName != null ||
      accountNumber != null ||
      ifscCode != null;
}
