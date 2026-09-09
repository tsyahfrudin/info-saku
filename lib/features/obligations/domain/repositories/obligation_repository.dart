import '../entities/obligation_entity.dart';
import '../entities/obligation_enums.dart';

abstract class ObligationRepository {
  Stream<List<ObligationEntity>> watchObligations({ObligationType? type});

  Future<ObligationEntity?> getObligationById(int id);

  Future<int> createObligation({
    required ObligationType type,
    required String name,
    required double amount,
    DateTime? dueDate,
    int reminderDays = 0,
    ObligationRepeat repeatType = ObligationRepeat.none,
    ObligationStatus status = ObligationStatus.upcoming,
    String? note,
  });

  Future<void> updateObligation({
    required int id,
    required ObligationType type,
    required String name,
    required double amount,
    DateTime? dueDate,
    int reminderDays = 0,
    ObligationRepeat repeatType = ObligationRepeat.none,
    ObligationStatus status = ObligationStatus.upcoming,
    String? note,
  });

  Future<void> markPaid(int id);

  Future<void> deleteObligation(int id);
}