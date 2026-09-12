import 'package:drift/drift.dart' hide isNull;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/dao_set.dart';
import '../../../../core/database/daos/transactions_dao.dart';
import '../../../../core/database/enums/account_type.dart';

class TransactionLocalDataSource {
  TransactionLocalDataSource(this._daos);

  final DaoSet _daos;

  Stream<List<TransactionDetail>> watchDetails({
    TransactionType? type,
    int? accountId,
    int? year,
    int? month,
    int? limit,
  }) {
    return _daos.transactions.watchWithDetails(
      types: _typesFor(type),
      accountId: accountId,
      start: _startOfPeriod(year, month),
      end: _endOfPeriod(year, month),
      limit: limit,
    );
  }

  Future<TransactionDetail?> getById(int id) async {
    final transaction = await _daos.transactions.getById(id);
    if (transaction == null) return null;

    final account =
        await (_daos.db.select(_daos.db.accounts)
              ..where((a) => a.id.equals(transaction.accountId)))
            .getSingleOrNull();
    final category = transaction.categoryId == null
        ? null
        : await (_daos.db.select(_daos.db.categories)
              ..where((c) => c.id.equals(transaction.categoryId!)))
            .getSingleOrNull();

    return TransactionDetail(
      transaction: transaction,
      accountName: account?.name ?? 'Akun',
      categoryName: category?.name,
      categoryIcon: category?.icon,
    );
  }

  Future<int> insert(TransactionDto dto) =>
      _daos.transactions.insert(dto.toCompanion());

  Future<void> update(TransactionDto dto) async {
    await _daos.transactions.update(dto.toCompanion());
  }

  Future<void> delete(int id) => _daos.transactions.delete(id);

  List<String>? _typesFor(TransactionType? type) {
    if (type == null) return null;
    switch (type) {
      case TransactionType.income:
        return [TransactionType.income.value, TransactionType.initialBalance.value];
      case TransactionType.expense:
        return [TransactionType.expense.value];
      case TransactionType.initialBalance:
        return [TransactionType.initialBalance.value];
    }
  }

  DateTime? _startOfPeriod(int? year, int? month) {
    if (year == null) return null;
    final firstMonth = month ?? 1;
    return DateTime(year, firstMonth, 1);
  }

  DateTime? _endOfPeriod(int? year, int? month) {
    if (year == null) return null;
    final firstMonth = month ?? 1;
    return DateTime(year, firstMonth + 1, 1);
  }
}

class TransactionDto {
  const TransactionDto({
    this.id,
    this.accountId,
    this.categoryId,
    required this.type,
    required this.amount,
    required this.transactionDate,
    this.note,
  });

  final int? id;
  final int? accountId;
  final int? categoryId;
  final TransactionType type;
  final double amount;
  final DateTime transactionDate;
  final String? note;

  TransactionsCompanion toCompanion() {
    final now = DateTime.now();
    return TransactionsCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      accountId: Value(accountId!),
      categoryId: categoryId == null ? const Value(null) : Value(categoryId),
      type: Value(type.value),
      amount: Value(amount),
      transactionDate: Value(transactionDate),
      note: Value(note),
      createdAt: id == null ? Value(now) : const Value.absent(),
      updatedAt: Value(now),
    );
  }
}