import '../../../../core/database/daos/transactions_dao.dart';
import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._dataSource);

  final TransactionLocalDataSource _dataSource;

  @override
  Stream<List<TransactionEntity>> watchTransactions({
    TransactionType? type,
    int? accountId,
    int? year,
    int? month,
    int? limit,
  }) {
    return _dataSource
        .watchDetails(type: type, accountId: accountId, year: year, month: month, limit: limit)
        .map((rows) => rows.map(_mapDetail).toList());
  }

  @override
  Future<TransactionEntity?> getTransactionById(int id) async {
    final detail = await _dataSource.getById(id);
    return detail == null ? null : _mapDetail(detail);
  }

  @override
  Future<int> createTransaction({
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  }) {
    final dto = TransactionDto(
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      transactionDate: transactionDate,
      note: note,
    );
    return _dataSource.insert(dto);
  }

  @override
  Future<void> updateTransaction({
    required int id,
    required int accountId,
    int? categoryId,
    required TransactionType type,
    required double amount,
    required DateTime transactionDate,
    String? note,
  }) {
    final dto = TransactionDto(
      id: id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      transactionDate: transactionDate,
      note: note,
    );
    return _dataSource.update(dto);
  }

  @override
  Future<void> deleteTransaction(int id) => _dataSource.delete(id);

  TransactionEntity _mapDetail(TransactionDetail detail) {
    final transaction = detail.transaction;
    return TransactionEntity(
      id: transaction.id,
      accountId: transaction.accountId,
      categoryId: transaction.categoryId,
      type: TransactionType.fromValue(transaction.type),
      amount: transaction.amount,
      transactionDate: transaction.transactionDate,
      note: transaction.note,
      accountName: detail.accountName,
      categoryName: detail.categoryName,
      categoryIcon: detail.categoryIcon,
    );
  }
}