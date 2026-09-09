import '../entities/account_entity.dart';

abstract class AccountRepository {
  Stream<List<AccountEntity>> watchAccounts({bool onlyActive = false});

  Future<List<AccountEntity>> getAccounts({bool onlyActive = false});

  Future<AccountEntity?> getAccountById(int id);

  Future<double> getAccountBalance(int accountId);

  Future<int> createAccount(
    String name,
    String type,
    String? icon,
    double initialBalance,
  );

  Future<void> updateAccount({
    required int id,
    required String name,
    required String type,
    required String? icon,
    required bool isActive,
  });

  Future<void> deleteAccount(int id);

  Future<void> softDeleteAccount(int id);
}
