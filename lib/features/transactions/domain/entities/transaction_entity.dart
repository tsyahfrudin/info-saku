import '../../../../core/database/enums/account_type.dart';

class TransactionEntity {
  const TransactionEntity({
    required this.id,
    required this.accountId,
    required this.type,
    required this.amount,
    required this.transactionDate,
    required this.accountName,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.note,
  });

  final int id;
  final int accountId;
  final int? categoryId;
  final TransactionType type;
  final double amount;
  final DateTime transactionDate;
  final String accountName;
  final String? categoryName;
  final String? categoryIcon;
  final String? note;

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isInitialBalance => type == TransactionType.initialBalance;

  String get typeLabel {
    return switch (type) {
      TransactionType.initialBalance => 'Saldo Awal',
      TransactionType.income => 'Pemasukan',
      TransactionType.expense => 'Pengeluaran',
    };
  }

  String get amountFormatted {
    final sign = isIncome || isInitialBalance ? '+' : '-';
    final digits = amount == amount.roundToDouble() ? 0 : 2;
    return '$sign ${amount.toStringAsFixed(digits)}';
  }
}