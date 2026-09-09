enum AccountType {
  bank('BANK'),
  ewallet('EWALLET'),
  cash('CASH'),
  saving('SAVING');

  const AccountType(this.value);
  final String value;

  static AccountType fromValue(String value) {
    return AccountType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AccountType.cash,
    );
  }
}

enum TransactionType {
  initialBalance('INITIAL_BALANCE'),
  income('INCOME'),
  expense('EXPENSE');

  const TransactionType(this.value);
  final String value;

  static TransactionType fromValue(String value) {
    return TransactionType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => TransactionType.expense,
    );
  }
}

enum CategoryType {
  income('INCOME'),
  expense('EXPENSE');

  const CategoryType(this.value);
  final String value;

  static CategoryType fromValue(String value) {
    return CategoryType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => CategoryType.expense,
    );
  }
}
