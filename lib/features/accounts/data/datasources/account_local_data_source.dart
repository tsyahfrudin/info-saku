import 'package:drift/drift.dart';
import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';

/// Datasource untuk operasi account langsung ke database (via DAO).
class AccountLocalDataSource {
  AccountLocalDataSource(this._daoSet);
  final DaoSet _daoSet;

  Stream<List<Account>> watchAccounts({bool onlyActive = false}) {
    return _daoSet.accounts.watchAll(onlyActive: onlyActive);
  }

  Future<List<Account>> getAccounts({bool onlyActive = false}) {
    return _daoSet.accounts.getAll(onlyActive: onlyActive);
  }

  Future<Account?> getAccountById(int id) {
    return _daoSet.accounts.getById(id);
  }

  Future<double> getAccountBalance(int accountId) {
    return _daoSet.transactions.getAccountBalance(accountId);
  }

  Future<int> insert(
    String name,
    String type,
    String? icon,
    double initialBalance,
  ) {
    final now = DateTime.now();
    return _daoSet.db.transaction(() async {
      final accountId = await _daoSet.accounts.insert(
        AccountsCompanion(
          name: Value(name),
          type: Value(type),
          icon: Value(icon),
          initialBalance: Value(initialBalance),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      if (initialBalance > 0) {
        await _daoSet.transactions.insert(
          TransactionsCompanion.insert(
            accountId: accountId,
            type: 'INITIAL_BALANCE',
            amount: initialBalance,
            transactionDate: now,
            createdAt: now,
            updatedAt: now,
          ),
        );
      }
      return accountId;
    });
  }

  Future<void> updateAccount({
    required int id,
    required String name,
    required String type,
    required String? icon,
    required bool isActive,
  }) {
    return _daoSet.accounts.update(
      AccountsCompanion(
        id: Value(id),
        name: Value(name),
        type: Value(type),
        icon: Value(icon),
        isActive: Value(isActive),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> softDelete(int id) => _daoSet.accounts.softDelete(id);

  Future<void> hardDelete(int id) => _daoSet.accounts.hardDelete(id);
}