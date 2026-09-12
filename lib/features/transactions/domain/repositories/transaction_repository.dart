import '../../../../core/database/enums/account_type.dart';
import '../entities/transaction_entity.dart';

abstract class TransactionRepository {
  Stream<List<TransactionEntity>> watchTransactions({
    TransactionType? type,
    int? accountId,
    int? year,
    int? month,
    int? limit,
  });

  Future<TransactionEntity?> getTransactionById(int id);

  Future<int> createTransaction({
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  });

  Future<void> updateTransaction({
    required int id,
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  });

  Future<void> deleteTransaction(int id);
}