import '../repositories/transfer_repository.dart';

class CreateTransfer {
  const CreateTransfer(this._repository);

  final TransferRepository _repository;

  Future<int> call({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime transferDate,
    String? note,
  }) {
    return _repository.createTransfer(
      fromAccountId: fromAccountId,
      toAccountId: toAccountId,
      amount: amount,
      transferDate: transferDate,
      note: note,
    );
  }
}