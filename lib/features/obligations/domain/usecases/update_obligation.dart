import '../entities/obligation_enums.dart';
import '../repositories/obligation_repository.dart';

class UpdateObligation {
  const UpdateObligation(this._repository);

  final ObligationRepository _repository;

  Future<void> call({
    required int id,
    required ObligationType type,
    required String name,
    required double amount,
    DateTime? dueDate,
    int reminderDays = 0,
    ObligationRepeat repeatType = ObligationRepeat.none,
    ObligationStatus status = ObligationStatus.upcoming,
    String? note,
  }) {
    return _repository.updateObligation(
      id: id,
      type: type,
      name: name,
      amount: amount,
      dueDate: dueDate,
      reminderDays: reminderDays,
      repeatType: repeatType,
      status: status,
      note: note,
    );
  }
}