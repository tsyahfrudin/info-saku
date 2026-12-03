import '../../../../core/database/daos/transfers_dao.dart';
import '../../domain/entities/transfer_entity.dart';
import '../../domain/repositories/transfer_repository.dart';
import '../datasources/transfer_local_data_source.dart';

class TransferRepositoryImpl implements TransferRepository {
  TransferRepositoryImpl(this._dataSource);

  final TransferLocalDataSource _dataSource;

  @override
  Stream<List<TransferEntity>> watchTransfers({
    int? accountId,
    int? year,
    int? month,
  }) {
    return _dataSource
        .watchDetails(accountId: accountId, year: year, month: month)
        .map((rows) => rows.map(_mapDetail).toList());
  }

  @override
  Future<TransferEntity?> getTransferById(int id) async {
    final detail = await _dataSource.getById(id);
    return detail == null ? null : _mapDetail(detail);
  }

  @override
  Future<int> createTransfer({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) {
    return _dataSource.insert(
      TransferDto(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        transferDate: transferDate,
        note: note,
      ),
    );
  }

  @override
  Future<void> updateTransfer({
    required int id,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) {
    return _dataSource.update(
      TransferDto(
        id: id,
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
        amount: amount,
        transferDate: transferDate,
        note: note,
      ),
    );
  }

  @override
  Future<void> deleteTransfer(int id) => _dataSource.delete(id);

  TransferEntity _mapDetail(TransferDetail detail) {
    final transfer = detail.transfer;
    return TransferEntity(
      id: transfer.id,
      fromAccountId: transfer.fromAccountId,
      toAccountId: transfer.toAccountId,
      amount: transfer.amount,
      transferDate: transfer.transferDate,
      note: transfer.note,
      fromAccountName: detail.fromAccountName,
      toAccountName: detail.toAccountName,
    );
  }
}