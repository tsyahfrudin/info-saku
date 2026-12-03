import 'package:flutter_test/flutter_test.dart';

import 'package:infosaku/features/obligations/domain/entities/obligation_entity.dart';
import 'package:infosaku/features/obligations/domain/entities/obligation_enums.dart';
import 'package:infosaku/features/obligations/domain/services/obligation_summary_service.dart';

ObligationEntity _obligation({
  required int id,
  required ObligationType type,
  required double amount,
  required DateTime dueDate,
  ObligationStatus status = ObligationStatus.upcoming,
}) {
  return ObligationEntity(
    id: id,
    type: type,
    name: 'Item $id',
    amount: amount,
    status: status,
    dueDate: dueDate,
  );
}

void main() {
  const service = ObligationSummaryService();

  test('ringkasan hanya menghitung tagihan & hutang pada bulan berjalan', () {
    final summary = service.build(
      [
        _obligation(
          id: 1,
          type: ObligationType.bill,
          amount: 100000,
          dueDate: DateTime(2026, 2, 5),
          status: ObligationStatus.paid,
        ),
        _obligation(
          id: 2,
          type: ObligationType.debt,
          amount: 50000,
          dueDate: DateTime(2026, 2, 20),
        ),
        _obligation(
          id: 3,
          type: ObligationType.receivable,
          amount: 300000,
          dueDate: DateTime(2026, 2, 10),
        ),
        _obligation(
          id: 4,
          type: ObligationType.bill,
          amount: 200000,
          dueDate: DateTime(2026, 1, 31),
        ),
      ],
      DateTime(2026, 2, 15),
    );

    expect(summary.period, DateTime(2026, 2, 1));
    expect(summary.total, 150000);
    expect(summary.paid, 100000);
    expect(summary.unpaid, 50000);
  });

  test('kewajiban tanpa jatuh tempo tidak dihitung', () {
    final obligation = ObligationEntity(
      id: 1,
      type: ObligationType.bill,
      name: 'Tanpa tanggal',
      amount: 100000,
      status: ObligationStatus.upcoming,
    );

    final summary = service.build([obligation], DateTime(2026, 2, 15));
    expect(summary.total, 0);
  });
}
