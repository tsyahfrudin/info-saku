enum ObligationType {
  bill('BILL'),
  debt('DEBT'),
  receivable('RECEIVABLE');

  const ObligationType(this.value);
  final String value;

  static ObligationType fromValue(String value) {
    return ObligationType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ObligationType.bill,
    );
  }
}

enum ObligationStatus {
  upcoming('UPCOMING'),
  pending('PENDING'),
  paid('PAID'),
  overdue('OVERDUE');

  const ObligationStatus(this.value);
  final String value;

  static ObligationStatus fromValue(String value) {
    return ObligationStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => ObligationStatus.upcoming,
    );
  }
}

enum ObligationRepeat {
  none(null),
  monthly('MONTHLY'),
  yearly('YEARLY');

  const ObligationRepeat(this.value);
  final String? value;

  static ObligationRepeat fromValue(String? value) {
    return ObligationRepeat.values.firstWhere(
      (repeat) => repeat.value == value,
      orElse: () => ObligationRepeat.none,
    );
  }
}