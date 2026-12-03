import '../entities/transfer_entity.dart';

abstract class TransferRepository {
  Stream<List<TransferEntity>> watchTransfers({
    int? accountId,
    int? year,
    int? month,
  });

  Future<TransferEntity?> getTransferById(int id);

  Future<int> createTransfer({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  });

  Future<void> updateTransfer({
    required int id,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  });

  Future<void> deleteTransfer(int id);
}