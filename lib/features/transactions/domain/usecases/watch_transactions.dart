import '../../../../core/database/enums/account_type.dart';
import '../entities/transaction_entity.dart';
import '../repositories/transaction_repository.dart';

class WatchTransactions {
  const WatchTransactions(this._repository);

  final TransactionRepository _repository;

  Stream<List<TransactionEntity>> call({
    TransactionType? type,
    int? limit,
  }) {
    return _repository.watchTransactions(type: type, limit: limit);
  }
}