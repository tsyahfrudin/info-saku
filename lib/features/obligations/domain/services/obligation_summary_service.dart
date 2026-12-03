import '../entities/obligation_entity.dart';
import '../entities/obligation_enums.dart';
import '../entities/obligation_summary.dart';

class ObligationSummaryService {
  const ObligationSummaryService();

  /// Ringkasan tagihan & hutang pada periode bulan berjalan.
  /// Piutang tidak dihitung karena bukan kewajiban yang harus dibayar.
  ObligationSummary build(List<ObligationEntity> obligations, DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    var total = 0.0;
    var paid = 0.0;
    var unpaid = 0.0;

    for (final obligation in obligations) {
      if (obligation.type == ObligationType.receivable) continue;
      final due = obligation.dueDate;
      if (due == null) continue;
      if (due.isBefore(start) || !due.isBefore(end)) continue;

      total += obligation.amount;
      if (obligation.status == ObligationStatus.paid) {
        paid += obligation.amount;
      } else {
        unpaid += obligation.amount;
      }
    }

    return ObligationSummary(
      period: start,
      total: total,
      paid: paid,
      unpaid: unpaid,
    );
  }
}
