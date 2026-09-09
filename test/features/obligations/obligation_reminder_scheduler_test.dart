import 'package:flutter_test/flutter_test.dart';

import 'package:infosaku/features/obligations/domain/entities/obligation_entity.dart';
import 'package:infosaku/features/obligations/domain/entities/obligation_enums.dart';
import 'package:infosaku/features/obligations/domain/services/obligation_reminder_scheduler.dart';

void main() {
  const scheduler = ObligationReminderScheduler();

  group('ObligationReminderScheduler', () {
    test('kewajiban ber-tanggal menghasilkan H-7, H-3, H-1', () {
      final now = DateTime(2026, 9, 1, 0, 0);
      final obligation = _obligation(
        id: 1,
        dueDate: DateTime(2026, 9, 16),
      );

      final reminders = scheduler.buildReminders([obligation], now);

      expect(reminders, hasLength(3));
      expect(reminders[0].scheduledAt, DateTime(2026, 9, 9, 9));
      expect(reminders[0].id, 1 * 10 + 1);
      expect(reminders[1].scheduledAt, DateTime(2026, 9, 13, 9));
      expect(reminders[1].id, 1 * 10 + 2);
      expect(reminders[2].scheduledAt, DateTime(2026, 9, 15, 9));
      expect(reminders[2].id, 1 * 10 + 3);
    });

    test('reminder yang sudah lewat dibuang', () {
      final now = DateTime(2026, 9, 9, 12, 0);
      final obligation = _obligation(
        id: 2,
        dueDate: DateTime(2026, 9, 16),
      );

      final reminders = scheduler.buildReminders([obligation], now);

      // H-7 (9/9 pukul 09:00) sudah lewat → hanya tersisa H-3 dan H-1.
      expect(reminders, hasLength(2));
      expect(reminders.map((r) => r.id), [2 * 10 + 2, 2 * 10 + 3]);
    });

    test('kewajiban yang sudah dibayar tidak diingatkan', () {
      final now = DateTime(2026, 9, 1);
      final paid = _obligation(
        id: 3,
        dueDate: DateTime(2026, 9, 20),
        isPaid: true,
      );

      final reminders = scheduler.buildReminders([paid], now);

      expect(reminders, isEmpty);
    });

    test('tanpa tanggal jatuh tempo → akhir bulan', () {
      final now = DateTime(2026, 9, 9, 12, 0);
      final obligation = _obligation(
        id: 4,
        dueDate: null,
      );

      final reminders = scheduler.buildReminders([obligation], now);

      expect(reminders, hasLength(1));
      expect(reminders.single.id, 4 * 10 + 4);
      expect(reminders.single.scheduledAt, DateTime(2026, 9, 30, 9));
    });

    test('akhir bulan yang lewat → akhir bulan berikutnya', () {
      final now = DateTime(2026, 9, 30, 12, 0);
      final obligation = _obligation(id: 5, dueDate: null);

      final reminders = scheduler.buildReminders([obligation], now);

      expect(reminders.single.scheduledAt, DateTime(2026, 10, 31, 9));
    });

    test('tidak ada tabrakan id antar kewajiban', () {
      final now = DateTime(2026, 9, 1);
      final obligations = [
        _obligation(id: 10, dueDate: DateTime(2026, 9, 16)),
        _obligation(id: 20, dueDate: DateTime(2026, 9, 16)),
        _obligation(id: 30, dueDate: null),
      ];

      final reminders = scheduler.buildReminders(obligations, now);

      expect(reminders, hasLength(7));
      final ids = reminders.map((r) => r.id).toSet();
      expect(ids, hasLength(7));
    });
  });
}

ObligationEntity _obligation({
  required int id,
  required DateTime? dueDate,
  bool isPaid = false,
}) {
  return ObligationEntity(
    id: id,
    type: ObligationType.bill,
    name: 'Listrik',
    amount: 250000,
    dueDate: dueDate,
    status: isPaid ? ObligationStatus.paid : ObligationStatus.upcoming,
  );
}