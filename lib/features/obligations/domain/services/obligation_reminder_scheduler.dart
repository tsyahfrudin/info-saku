import 'package:intl/intl.dart';

import '../entities/obligation_entity.dart';
import '../entities/obligation_enums.dart';

class ObligationReminder {
  const ObligationReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
}

/// Aturan reminder kewajiban:
/// - Punya tanggal jatuh tempo: kirim H-7, H-3, H-1 (jam 09:00).
/// - Tanpa tanggal jatuh tempo: kirim akhir bulan (jam 09:00).
class ObligationReminderScheduler {
  const ObligationReminderScheduler();

  static const List<int> _leadDays = [7, 3, 1];
  static const int _hour = 9;

  List<ObligationReminder> buildReminders(
    List<ObligationEntity> obligations,
    DateTime now,
  ) {
    final reminders = <ObligationReminder>[];

    for (final obligation in obligations) {
      if (obligation.isPaid) continue;

      final due = obligation.dueDate;
      if (due == null) {
        final endOfMonth = _nextEndOfMonth(now);
        reminders.add(
          ObligationReminder(
            id: obligation.id * 10 + 4,
            title: _title(obligation, 'Akhir bulan'),
            body: _body(obligation),
            scheduledAt: endOfMonth,
          ),
        );
        continue;
      }

      final startOfDueDay = DateTime(due.year, due.month, due.day);
      for (var i = 0; i < _leadDays.length; i++) {
        final lead = _leadDays[i];
        final when = DateTime(
          startOfDueDay.year,
          startOfDueDay.month,
          startOfDueDay.day - lead,
          _hour,
        );
        if (!when.isAfter(now)) continue;
        reminders.add(
          ObligationReminder(
            id: obligation.id * 10 + (i + 1),
            title: _title(obligation, 'H-$lead'),
            body: _body(obligation),
            scheduledAt: when,
          ),
        );
      }
    }

    return reminders;
  }

  DateTime _nextEndOfMonth(DateTime now) {
    final thisMonthEnd = DateTime(now.year, now.month + 1, 0, _hour);
    if (thisMonthEnd.isAfter(now)) return thisMonthEnd;
    return DateTime(now.year, now.month + 2, 0, _hour);
  }

  String _title(ObligationEntity obligation, String label) {
    final typeLabel = switch (obligation.type) {
      ObligationType.bill => 'Tagihan',
      ObligationType.debt => 'Hutang',
      ObligationType.receivable => 'Piutang',
    };
    return '$typeLabel: ${obligation.name} ($label)';
  }

  String _body(ObligationEntity obligation) {
    final due = obligation.dueDate;
    final dueText = due == null
        ? 'akhir bulan ini'
        : DateFormat('d MMM yyyy').format(due);
    final amount = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(obligation.amount);
    return '$amount · jatuh tempo $dueText';
  }
}