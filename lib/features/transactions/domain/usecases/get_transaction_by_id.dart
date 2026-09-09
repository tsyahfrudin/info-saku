import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class GetTransactionById {
  const GetTransactionById(this._repository);

  final TransactionRepository _repository;

  Future<TransactionEntity?> call(int id) =>
      _repository.getTransactionById(id);
}