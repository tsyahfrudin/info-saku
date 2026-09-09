import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/obligations/domain/repositories/obligation_repository.dart';
import '../../features/obligations/domain/services/obligation_reminder_scheduler.dart';
import '../../features/obligations/presentation/providers/obligation_providers.dart';
import 'notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final obligationReminderSchedulerProvider =
    Provider<ObligationReminderScheduler>((ref) {
  return const ObligationReminderScheduler();
});

/// Menyinkronkan notifikasi terjadwal dengan kewajiban yang belum dibayar.
/// Membatalkan semua notifikasi lama, lalu menjadwalkan ulang berdasar aturan.
class ObligationReminderCoordinator {
  ObligationReminderCoordinator({
    required this.repository,
    required this.service,
    required this.scheduler,
    required this.now,
  });

  final ObligationRepository repository;
  final NotificationService service;
  final ObligationReminderScheduler scheduler;
  final DateTime Function() now;

  Future<void> syncAll() async {
    try {
      final obligations = await repository.watchObligations().first;
      final unpaid =
          obligations.where((o) => !o.isPaid).toList();
      final reminders = scheduler.buildReminders(unpaid, now());

      await service.cancelAll();
      for (final reminder in reminders) {
        await service.schedule(reminder);
      }
    } catch (_) {
      // Jangan sampai gagal notifikasi merusak alur utama aplikasi.
    }
  }
}

final reminderCoordinatorProvider =
    Provider<ObligationReminderCoordinator>((ref) {
  return ObligationReminderCoordinator(
    repository: ref.watch(obligationRepositoryProvider),
    service: ref.watch(notificationServiceProvider),
    scheduler: ref.watch(obligationReminderSchedulerProvider),
    now: DateTime.now,
  );
});