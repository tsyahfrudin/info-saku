import 'package:flutter_test/flutter_test.dart';

import 'package:infosaku/features/obligations/domain/entities/obligation_entity.dart';
import 'package:infosaku/features/obligations/domain/entities/obligation_enums.dart';
import 'package:infosaku/features/obligations/domain/services/obligation_recurrence_service.dart';

ObligationEntity _obligation({
  required int id,
  required ObligationRepeat repeat,
  required DateTime dueDate,
  ObligationStatus status = ObligationStatus.upcoming,
  String? lastRolloverPeriod,
}) {
  return ObligationEntity(
    id: id,
    type: ObligationType.bill,
    name: 'Tagihan',
    amount: 100000,
    status: status,
    dueDate: dueDate,
    repeatType: repeat,
    lastRolloverPeriod: lastRolloverPeriod,
  );
}

void main() {
  const service = ObligationRecurrenceService();

  group('ObligationRecurrenceService', () {
    test('bulanan memajukan jatuh tempo 1 bulan dan reset ke belum dibayar',
        () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.monthly,
            dueDate: DateTime(2026, 1, 15),
            status: ObligationStatus.paid,
            lastRolloverPeriod: '2026-01',
          ),
        ],
        DateTime(2026, 2, 10),
      );

      expect(updates, hasLength(1));
      expect(updates.first.dueDate, DateTime(2026, 2, 15));
      expect(updates.first.status, ObligationStatus.upcoming);
      expect(updates.first.lastRolloverPeriod, '2026-02');
    });

    test('bulanan melewati beberapa bulan sekaligus dan clamp akhir bulan',
        () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.monthly,
            dueDate: DateTime(2025, 11, 30),
            status: ObligationStatus.paid,
            lastRolloverPeriod: '2025-11',
          ),
        ],
        DateTime(2026, 2, 10),
      );

      expect(updates.first.dueDate, DateTime(2026, 2, 28));
      expect(updates.first.status, ObligationStatus.upcoming);
    });

    test('bulanan tidak reset bila periode sudah diproses', () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.monthly,
            dueDate: DateTime(2026, 2, 15),
            status: ObligationStatus.paid,
            lastRolloverPeriod: '2026-02',
          ),
        ],
        DateTime(2026, 2, 20),
      );

      expect(updates, isEmpty);
    });

    test('tahunan reset dan maju 1 tahun hanya bila sudah dibayar', () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.yearly,
            dueDate: DateTime(2025, 12, 1),
            status: ObligationStatus.paid,
            lastRolloverPeriod: '2026-01',
          ),
        ],
        DateTime(2026, 2, 10),
      );

      expect(updates.first.dueDate, DateTime(2026, 12, 1));
      expect(updates.first.status, ObligationStatus.upcoming);
    });

    test('tahunan belum dibayar tidak mengubah status atau jatuh tempo', () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.yearly,
            dueDate: DateTime(2025, 12, 1),
            status: ObligationStatus.upcoming,
            lastRolloverPeriod: '2026-01',
          ),
        ],
        DateTime(2026, 2, 10),
      );

      expect(updates.first.dueDate, DateTime(2025, 12, 1));
      expect(updates.first.status, ObligationStatus.upcoming);
      expect(updates.first.lastRolloverPeriod, '2026-02');
    });

    test('kewajiban tidak berulang diabaikan', () {
      final updates = service.buildUpdates(
        [
          _obligation(
            id: 1,
            repeat: ObligationRepeat.none,
            dueDate: DateTime(2026, 1, 1),
          ),
        ],
        DateTime(2026, 2, 10),
      );

      expect(updates, isEmpty);
    });
  });
}
