import '../../../../core/database/enums/account_type.dart';
import '../repositories/transaction_repository.dart';

class UpdateTransaction {
  const UpdateTransaction(this._repository);

  final TransactionRepository _repository;

  Future<void> call({
    required int id,
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  }) {
    return _repository.updateTransaction(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      transactionDate: transactionDate,
      note: note,
    );
  }
}