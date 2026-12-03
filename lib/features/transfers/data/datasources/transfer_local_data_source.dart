import 'package:drift/drift.dart' hide isNull;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/dao_set.dart';
import '../../../../core/database/daos/transfers_dao.dart';

class TransferLocalDataSource {
  TransferLocalDataSource(this._daos);

  final DaoSet _daos;

  Stream<List<TransferDetail>> watchDetails({
    int? accountId,
    int? year,
    int? month,
  }) {
    return _daos.transfers.watchWithDetails(
      accountId: accountId,
      start: _startOfPeriod(year, month),
      end: _endOfPeriod(year, month),
    );
  }

  DateTime? _startOfPeriod(int? year, int? month) {
    if (year == null) return null;
    return DateTime(year, month ?? 1, 1);
  }

  DateTime? _endOfPeriod(int? year, int? month) {
    if (year == null) return null;
    return DateTime(year, (month ?? 1) + 1, 1);
  }

  Future<TransferDetail?> getById(int id) {
    return _daos.transfers.getByIdWithDetails(id);
  }

  Future<int> insert(TransferDto dto) => _daos.transfers.insert(dto.toCompanion());

  Future<void> update(TransferDto dto) async {
    await _daos.transfers.update(dto.toCompanion());
  }

  Future<void> delete(int id) => _daos.transfers.delete(id);
}

class TransferDto {
  const TransferDto({
    this.id,
    this.fromAccountId,
    this.toAccountId,
    required this.amount,
    required this.transferDate,
    this.note,
  });

  final int? id;
  final int? fromAccountId;
  final int? toAccountId;
  final double amount;
  final DateTime transferDate;
  final String? note;

  TransfersCompanion toCompanion() {
    return TransfersCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      fromAccountId: Value(fromAccountId!),
      toAccountId: Value(toAccountId!),
      amount: Value(amount),
      transferDate: Value(transferDate),
      note: Value(note),
      createdAt: id == null ? Value(DateTime.now()) : const Value.absent(),
    );
  }
}