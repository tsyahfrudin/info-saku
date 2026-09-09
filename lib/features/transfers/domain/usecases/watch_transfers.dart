import '../entities/transfer_entity.dart';
import '../repositories/transfer_repository.dart';

class WatchTransfers {
  const WatchTransfers(this._repository);

  final TransferRepository _repository;

  Stream<List<TransferEntity>> call() => _repository.watchTransfers();
}