import '../entities/obligation_entity.dart';
import '../entities/obligation_enums.dart';

class ObligationRecurrenceUpdate {
  const ObligationRecurrenceUpdate({
    required this.id,
    required this.dueDate,
    required this.status,
    required this.lastRolloverPeriod,
  });

  final int id;
  final DateTime dueDate;
  final ObligationStatus status;
  final String lastRolloverPeriod;
}

/// Aturan rollover kewajiban berulang:
/// - Bulanan: saat periode bulan berganti, status kembali belum dibayar dan
///   jatuh tempo dimajukan 1 bulan (diulang bila terlewat beberapa bulan).
/// - Tahunan: saat periode bulan berganti dan sudah dibayar, status kembali
///   belum dibayar dan jatuh tempo dimajukan 1 tahun.
class ObligationRecurrenceService {
  const ObligationRecurrenceService();

  static String periodKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  List<ObligationRecurrenceUpdate> buildUpdates(
    List<ObligationEntity> obligations,
    DateTime now,
  ) {
    final currentPeriod = periodKey(now);
    final updates = <ObligationRecurrenceUpdate>[];

    for (final obligation in obligations) {
      if (obligation.repeatType == ObligationRepeat.none) continue;
      final due = obligation.dueDate;
      if (due == null) continue;
      if (obligation.lastRolloverPeriod == currentPeriod) continue;

      switch (obligation.repeatType) {
        case ObligationRepeat.none:
          break;
        case ObligationRepeat.monthly:
          var nextDue = due;
          var rolled = false;
          while (_isBeforeMonth(nextDue, now)) {
            nextDue = _addMonths(nextDue, 1);
            rolled = true;
          }
          updates.add(
            ObligationRecurrenceUpdate(
              id: obligation.id,
              dueDate: nextDue,
              status: rolled ? ObligationStatus.upcoming : obligation.status,
              lastRolloverPeriod: currentPeriod,
            ),
          );
        case ObligationRepeat.yearly:
          var nextDue = due;
          var rolled = false;
          if (obligation.isPaid && !due.isAfter(now)) {
            while (!nextDue.isAfter(now)) {
              nextDue = _addYears(nextDue, 1);
              rolled = true;
            }
          }
          updates.add(
            ObligationRecurrenceUpdate(
              id: obligation.id,
              dueDate: nextDue,
              status: rolled ? ObligationStatus.upcoming : obligation.status,
              lastRolloverPeriod: currentPeriod,
            ),
          );
      }
    }

    return updates;
  }

  bool _isBeforeMonth(DateTime date, DateTime now) {
    if (date.year != now.year) return date.year < now.year;
    return date.month < now.month;
  }

  DateTime _addMonths(DateTime date, int months) {
    final totalMonths = date.month - 1 + months;
    final year = date.year + (totalMonths ~/ 12);
    final month = totalMonths % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day <= lastDay ? date.day : lastDay;
    return DateTime(
      year,
      month,
      day,
      date.hour,
      date.minute,
      date.second,
    );
  }

  DateTime _addYears(DateTime date, int years) {
    final year = date.year + years;
    final lastDay = DateTime(year, date.month + 1, 0).day;
    final day = date.day <= lastDay ? date.day : lastDay;
    return DateTime(
      year,
      date.month,
      day,
      date.hour,
      date.minute,
      date.second,
    );
  }
}
