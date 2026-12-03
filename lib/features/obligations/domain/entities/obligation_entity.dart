import 'obligation_enums.dart';

class ObligationEntity {
  const ObligationEntity({
    required this.id,
    required this.type,
    required this.name,
    required this.amount,
    required this.status,
    this.dueDate,
    this.reminderDays = 0,
    this.repeatType = ObligationRepeat.none,
    this.lastRolloverPeriod,
    this.note,
  });

  final int id;
  final ObligationType type;
  final String name;
  final double amount;
  final DateTime? dueDate;
  final int reminderDays;
  final ObligationRepeat repeatType;
  final ObligationStatus status;

  /// Periode terakhir (format `YYYY-MM`) saat rollover berulang diproses.
  final String? lastRolloverPeriod;
  final String? note;

  bool get isPaid => status == ObligationStatus.paid;
  bool get isReceivable => type == ObligationType.receivable;
  bool get isDebt => type == ObligationType.debt;

  /// Status efektif: OVERDUE bila jatuh tempo sudah lewat dan belum dibayar.
  ObligationStatus get effectiveStatus {
    if (isPaid) return ObligationStatus.paid;
    final due = dueDate;
    if (due == null) return status;
    final today = DateTime.now();
    final endOfToday = DateTime(today.year, today.month, today.day, 23, 59, 59);
    if (due.isBefore(endOfToday)) return ObligationStatus.overdue;
    return status;
  }

  String get amountFormatted {
    final sign = isReceivable ? '+' : '-';
    final digits = amount == amount.roundToDouble() ? 0 : 2;
    return '$sign ${amount.toStringAsFixed(digits)}';
  }
}