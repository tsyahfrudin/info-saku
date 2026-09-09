import '../repositories/transfer_repository.dart';

class DeleteTransfer {
  const DeleteTransfer(this._repository);

  final TransferRepository _repository;

  Future<void> call(int id) => _repository.deleteTransfer(id);
}