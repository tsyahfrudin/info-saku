import 'package:drift/drift.dart' hide isNull;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/dao_set.dart';
import '../../domain/entities/obligation_enums.dart';

class ObligationLocalDataSource {
  ObligationLocalDataSource(this._daos);

  final DaoSet _daos;

  Stream<List<Obligation>> watch({ObligationType? type}) {
    if (type != null) return _daos.obligations.watchByType(type.value);
    return _daos.obligations.watchAll();
  }

  Future<Obligation?> getById(int id) => _daos.obligations.getById(id);

  Future<int> insert(ObligationDto dto) => _daos.obligations.insert(dto.toCompanion());

  Future<void> update(ObligationDto dto) async {
    await _daos.obligations.update(dto.toCompanion());
  }

  Future<void> updateStatus(
    int id,
    ObligationStatus status, {
    String? lastRolloverPeriod,
  }) {
    return _daos.obligations.update(
      ObligationsCompanion(
        id: Value(id),
        status: Value(status.value),
        lastRolloverPeriod: lastRolloverPeriod == null
            ? const Value.absent()
            : Value(lastRolloverPeriod),
      ),
    );
  }

  Future<void> updateRecurrence({
    required int id,
    required DateTime dueDate,
    required ObligationStatus status,
    required String lastRolloverPeriod,
  }) {
    return _daos.obligations.update(
      ObligationsCompanion(
        id: Value(id),
        dueDate: Value(dueDate),
        status: Value(status.value),
        lastRolloverPeriod: Value(lastRolloverPeriod),
      ),
    );
  }

  Future<void> delete(int id) => _daos.obligations.delete(id);
}

class ObligationDto {
  const ObligationDto({
    this.id,
    this.type,
    this.name,
    this.amount,
    this.dueDate,
    this.reminderDays,
    this.repeatType,
    this.status,
    this.lastRolloverPeriod,
    this.note,
  });

  final int? id;
  final ObligationType? type;
  final String? name;
  final double? amount;
  final DateTime? dueDate;
  final int? reminderDays;
  final ObligationRepeat? repeatType;
  final ObligationStatus? status;
  final String? lastRolloverPeriod;
  final String? note;

  ObligationsCompanion toCompanion() {
    final isNew = id == null;
    return ObligationsCompanion(
      id: isNew ? const Value.absent() : Value(id!),
      type: Value(type?.value ?? ObligationType.bill.value),
      name: Value(name ?? ''),
      amount: Value(amount ?? 0),
      dueDate: Value(dueDate),
      reminderDays: Value(reminderDays ?? 0),
      repeatType: Value(repeatType?.value),
      status: Value(status?.value ?? ObligationStatus.upcoming.value),
      lastRolloverPeriod: Value(lastRolloverPeriod),
      note: Value(note),
      createdAt: isNew ? Value(DateTime.now()) : const Value.absent(),
    );
  }
}