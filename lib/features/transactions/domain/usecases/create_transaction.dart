import '../../../../core/database/enums/account_type.dart';
import '../repositories/transaction_repository.dart';

class CreateTransaction {
  const CreateTransaction(this._repository);

  final TransactionRepository _repository;

  Future<int> call({
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  }) {
    return _repository.createTransaction(
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      transactionDate: transactionDate,
      note: note,
    );
  }
}