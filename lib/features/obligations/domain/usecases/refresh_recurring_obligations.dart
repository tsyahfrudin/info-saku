import '../repositories/obligation_repository.dart';
import '../services/obligation_recurrence_service.dart';

class RefreshRecurringObligations {
  const RefreshRecurringObligations(
    this._repository, {
    required this.now,
    this.service = const ObligationRecurrenceService(),
  });

  final ObligationRepository _repository;
  final ObligationRecurrenceService service;
  final DateTime Function() now;

  Future<void> call() async {
    final obligations = await _repository.watchObligations().first;
    final updates = service.buildUpdates(obligations, now());
    for (final update in updates) {
      await _repository.updateRecurrence(
        id: update.id,
        dueDate: update.dueDate,
        status: update.status,
        lastRolloverPeriod: update.lastRolloverPeriod,
      );
    }
  }
}
