import 'package:infosaku/core/database/app_database.dart';

import '../../../../core/database/enums/account_type.dart';
import '../datasources/account_local_data_source.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this._datasource);
  final AccountLocalDataSource _datasource;

  @override
  Stream<List<AccountEntity>> watchAccounts({bool onlyActive = false}) {
    return _datasource
        .watchAccounts(onlyActive: onlyActive)
        .asyncMap((rows) => _toEntities(rows));
  }

  Future<List<AccountEntity>> _toEntities(List<Account> rows) async {
    final entities = <AccountEntity>[];
    for (final row in rows) {
      entities.add(await _toEntity(row));
    }
    return entities;
  }

  Future<AccountEntity> _toEntity(Account row) async {
    final balance = await _datasource.getAccountBalance(row.id);
    return AccountEntity(
      id: row.id,
      name: row.name,
      type: AccountType.fromValue(row.type),
      initialBalance: row.initialBalance,
      isActive: row.isActive,
      icon: row.icon,
      balance: balance,
    );
  }

  @override
  Future<List<AccountEntity>> getAccounts({bool onlyActive = false}) async {
    final rows = await _datasource.getAccounts(onlyActive: onlyActive);
    return _toEntities(rows);
  }

  @override
  Future<AccountEntity?> getAccountById(int id) async {
    final row = await _datasource.getAccountById(id);
    if (row == null) return null;
    return _toEntity(row);
  }

  @override
  Future<double> getAccountBalance(int accountId) {
    return _datasource.getAccountBalance(accountId);
  }

  @override
  Future<int> createAccount(
    String name,
    String type,
    String? icon,
    double initialBalance,
  ) {
    return _datasource.insert(name, type, icon, initialBalance);
  }

  @override
  Future<void> updateAccount({
    required int id,
    required String name,
    required String type,
    required String? icon,
    required bool isActive,
  }) {
    return _datasource.updateAccount(
      id: id,
      name: name,
      type: type,
      icon: icon,
      isActive: isActive,
    );
  }

  @override
  Future<void> deleteAccount(int id) => _datasource.hardDelete(id);

  @override
  Future<void> softDeleteAccount(int id) => _datasource.softDelete(id);
}