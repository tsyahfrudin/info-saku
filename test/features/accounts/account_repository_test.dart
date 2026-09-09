import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/accounts/domain/repositories/account_repository.dart';

void main() {
  late AppDatabase db;
  late AccountRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    repository = AccountRepositoryImpl(AccountLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('AccountRepository', () {
    test('createAccount menyimpan akun baru dengan saldo awal', () async {
      final id = await repository.createAccount('BCA', 'BANK', null, 5000000);

      final accounts = await repository.getAccounts();
      expect(accounts, hasLength(1));
      expect(accounts.first.id, id);
      expect(accounts.first.name, 'BCA');
      expect(accounts.first.balance, closeTo(5000000, 0.001));
    });

    test('getAccountBalance menghitung dari initial balance', () async {
      final id = await repository.createAccount('Cash', 'CASH', null, 100000);

      final balance = await repository.getAccountBalance(id);
      expect(balance, closeTo(100000, 0.001));
    });

    test('create tanpa saldo awal menghasilkan balance 0', () async {
      await repository.createAccount('Dana', 'EWALLET', null, 0);

      final accounts = await repository.getAccounts();
      expect(accounts.first.balance, closeTo(0, 0.001));
    });

    test('updateAccount mengubah nama dan tipe akun', () async {
      final id = await repository.createAccount('BCA', 'BANK', null, 0);

      await repository.updateAccount(
        id: id,
        name: 'BCA Baru',
        type: 'EWALLET',
        icon: null,
        isActive: true,
      );

      final account = (await repository.getAccounts()).first;
      expect(account.name, 'BCA Baru');
      expect(account.type.value, 'EWALLET');
    });

    test('softDelete menonaktifkan akun, tidak tampil di onlyActive',
        () async {
      final id = await repository.createAccount('Dana', 'EWALLET', null, 0);

      await repository.softDeleteAccount(id);

      final all = await repository.getAccounts(onlyActive: true);
      expect(all, isEmpty);
    });
  });
}