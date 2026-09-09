import '../entities/transfer_entity.dart';
import '../repositories/transfer_repository.dart';

class GetTransferById {
  const GetTransferById(this._repository);

  final TransferRepository _repository;

  Future<TransferEntity?> call(int id) =>
      _repository.getTransferById(id);
}