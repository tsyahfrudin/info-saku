import 'package:drift/drift.dart';

import '../app_database.dart';

class TransactionsDao {
  TransactionsDao(this.db);
  final AppDatabase db;

  Stream<List<Transaction>> watchByAccount(int accountId) {
    final query = db.select(db.transactions)
      ..where((t) => t.accountId.equals(accountId))
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);
    return query.watch();
  }

  Stream<List<TransactionDetail>> watchWithDetails({
    List<String>? types,
    int? accountId,
    DateTime? start,
    DateTime? end,
    int? limit,
  }) {
    final query = db.select(db.transactions).join([
      innerJoin(
        db.accounts,
        db.accounts.id.equalsExp(db.transactions.accountId),
      ),
      leftOuterJoin(
        db.categories,
        db.categories.id.equalsExp(db.transactions.categoryId),
      ),
    ])
      ..orderBy([OrderingTerm.desc(db.transactions.transactionDate)]);

    if (types != null && types.isNotEmpty) {
      query.where(db.transactions.type.isIn(types));
    }
    if (accountId != null) {
      query.where(db.transactions.accountId.equals(accountId));
    }
    if (start != null) {
      query.where(db.transactions.transactionDate.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where(db.transactions.transactionDate.isSmallerThanValue(end));
    }
    if (limit != null) {
      query.limit(limit);
    }

    return query.watch().map((rows) {
      return rows.map((row) {
        final transaction = row.readTable(db.transactions);
        final account = row.readTable(db.accounts);
        final category = row.readTableOrNull(db.categories);
        return TransactionDetail(
          transaction: transaction,
          accountName: account.name,
          categoryName: category?.name,
          categoryIcon: category?.icon,
        );
      }).toList();
    });
  }

  Stream<List<Transaction>> watchRecent({int limit = 20}) {
    final query = db.select(db.transactions)
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)])
      ..limit(limit);
    return query.watch();
  }

  Future<List<Transaction>> getByAccount(int accountId) {
    final query = db.select(db.transactions)
      ..where((t) => t.accountId.equals(accountId))
      ..orderBy([(t) => OrderingTerm.desc(t.transactionDate)]);
    return query.get();
  }

  Future<Transaction?> getById(int id) {
    return (db.select(db.transactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(TransactionsCompanion entry) =>
      db.into(db.transactions).insert(entry);

  Future<int> update(TransactionsCompanion entry) async {
    return (db.update(db.transactions)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> delete(int id) =>
      (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();

  /// Menghitung saldo akun dari histori transaksi + transfer.
  /// Formule: INITIAL_BALANCE + INCOME - EXPENSE + TRANSFER_IN - TRANSFER_OUT.
  Future<double> getAccountBalance(int accountId) async {
    final transactions = await _accountTransactionSum(accountId);
    final transfers = await _accountTransferSum(accountId);

    return transactions + transfers;
  }

  Future<double> _accountTransactionSum(int accountId) async {
    final rows = await (db.select(db.transactions)
          ..where((t) => t.accountId.equals(accountId)))
        .get();

    var total = 0.0;
    for (final row in rows) {
      switch (row.type) {
        case 'INITIAL_BALANCE':
        case 'INCOME':
          total += row.amount;
        case 'EXPENSE':
          total -= row.amount;
        default:
          break;
      }
    }
    return total;
  }

  Future<double> _accountTransferSum(int accountId) async {
    final rows = await (db.select(db.transfers)
          ..where(
            (t) =>
                t.fromAccountId.equals(accountId) |
                t.toAccountId.equals(accountId),
          ))
        .get();

    var total = 0.0;
    for (final row in rows) {
      if (row.toAccountId == accountId) {
        total += row.amount;
      }
      if (row.fromAccountId == accountId) {
        total -= row.amount;
      }
    }
    return total;
  }

  /// Ringkasan bulan berjalan untuk semua akun (dashboard).
  Future<MonthlySummary> getMonthlySummary(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);

    var income = 0.0;
    var expense = 0.0;

    final query = db.select(db.transactions)
      ..where(
        (t) =>
            t.transactionDate.isBiggerOrEqualValue(start) &
            t.transactionDate.isSmallerThanValue(end),
      );

    for (final row in await query.get()) {
      switch (row.type) {
        case 'INCOME':
          income += row.amount;
        case 'EXPENSE':
          expense += row.amount;
        default:
          break;
      }
    }

    return MonthlySummary(income: income, expense: expense);
  }

  Future<double> getTotalBalance() async {
    final accounts = await (db.select(db.accounts)
          ..where((t) => t.isActive.equals(true)))
        .get();
    var total = 0.0;
    for (final account in accounts) {
      total += await getAccountBalance(account.id);
    }
    return total;
  }
}

class MonthlySummary {
  const MonthlySummary({required this.income, required this.expense});

  final double income;
  final double expense;

  double get balance => income - expense;
}

class TransactionDetail {
  const TransactionDetail({
    required this.transaction,
    required this.accountName,
    this.categoryName,
    this.categoryIcon,
  });

  final Transaction transaction;
  final String accountName;
  final String? categoryName;
  final String? categoryIcon;
}
