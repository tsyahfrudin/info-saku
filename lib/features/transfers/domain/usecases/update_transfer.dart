import '../repositories/transfer_repository.dart';

class UpdateTransfer {
  const UpdateTransfer(this._repository);

  final TransferRepository _repository;

  Future<void> call({
    required int id,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) {
    return _repository.updateTransfer(
      id: id,
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      transferDate: transferDate,
      note: note,
    );
  }
}