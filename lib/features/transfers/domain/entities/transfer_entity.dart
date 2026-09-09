class TransferEntity {
  const TransferEntity({
    required this.id,
    required this.fromAccountId,
    required this.toAccountId,
    required this.amount,
    required this.transferDate,
    required this.fromAccountName,
    required this.toAccountName,
    this.note,
  });

  final int id;
  final int fromAccountId;
  final int toAccountId;
  final double amount;
  final DateTime transferDate;
  final String fromAccountName;
  final String toAccountName;
  final String? note;

  String get amountFormatted {
    final digits = amount == amount.roundToDouble() ? 0 : 2;
    return amount.toStringAsFixed(digits);
  }
}