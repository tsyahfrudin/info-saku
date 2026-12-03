import '../../../../core/database/app_database.dart';
import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import '../../domain/repositories/obligation_repository.dart';
import '../../domain/services/obligation_recurrence_service.dart';
import '../datasources/obligation_local_data_source.dart';

class ObligationRepositoryImpl implements ObligationRepository {
  ObligationRepositoryImpl(this._dataSource);

  final ObligationLocalDataSource _dataSource;

  @override
  Stream<List<ObligationEntity>> watchObligations({ObligationType? type}) {
    return _dataSource
        .watch(type: type)
        .map((rows) => rows.map(_map).toList());
  }

  @override
  Future<ObligationEntity?> getObligationById(int id) async {
    final row = await _dataSource.getById(id);
    return row == null ? null : _map(row);
  }

  @override
  Future<int> createObligation({
    required ObligationType type,
    required String name,
    required double amount,
    DateTime? dueDate,
    int reminderDays = 0,
    ObligationRepeat repeatType = ObligationRepeat.none,
    ObligationStatus status = ObligationStatus.upcoming,
    String? lastRolloverPeriod,
    String? note,
  }) {
    return _dataSource.insert(
      ObligationDto(
        type: type,
        name: name,
        amount: amount,
        dueDate: dueDate,
        reminderDays: reminderDays,
        repeatType: repeatType,
        status: status,
        lastRolloverPeriod: lastRolloverPeriod,
        note: note,
      ),
    );
  }

  @override
  Future<void> updateObligation({
    required int id,
    required ObligationType type,
    required String name,
    required double amount,
    DateTime? dueDate,
    int reminderDays = 0,
    ObligationRepeat repeatType = ObligationRepeat.none,
    ObligationStatus status = ObligationStatus.upcoming,
    String? lastRolloverPeriod,
    String? note,
  }) {
    return _dataSource.update(
      ObligationDto(
        id: id,
        type: type,
        name: name,
        amount: amount,
        dueDate: dueDate,
        reminderDays: reminderDays,
        repeatType: repeatType,
        status: status,
        lastRolloverPeriod: lastRolloverPeriod,
        note: note,
      ),
    );
  }

  @override
  Future<void> updateRecurrence({
    required int id,
    required DateTime dueDate,
    required ObligationStatus status,
    required String lastRolloverPeriod,
  }) {
    return _dataSource.updateRecurrence(
      id: id,
      dueDate: dueDate,
      status: status,
      lastRolloverPeriod: lastRolloverPeriod,
    );
  }

  @override
  Future<void> markPaid(int id) {
    return _dataSource.updateStatus(
      id,
      ObligationStatus.paid,
      lastRolloverPeriod:
          ObligationRecurrenceService.periodKey(DateTime.now()),
    );
  }

  @override
  Future<void> deleteObligation(int id) => _dataSource.delete(id);

  ObligationEntity _map(Obligation row) {
    return ObligationEntity(
      id: row.id,
      type: ObligationType.fromValue(row.type),
      name: row.name,
      amount: row.amount,
      dueDate: row.dueDate,
      reminderDays: row.reminderDays,
      repeatType: ObligationRepeat.fromValue(row.repeatType),
      status: ObligationStatus.fromValue(row.status),
      lastRolloverPeriod: row.lastRolloverPeriod,
      note: row.note,
    );
  }
}