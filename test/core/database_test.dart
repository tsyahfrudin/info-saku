import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';

AppDatabase _inMemoryDb() {
  final executor = NativeDatabase.memory();
  return AppDatabase(executor);
}

void main() {
  late AppDatabase db;
  late DaoSet dao;

  setUp(() {
    db = _inMemoryDb();
    dao = DaoSet(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Schema & Seed', () {
    test('semua tabel dibuat dan seed kategori tersedia', () async {
      final income = await dao.categories.getByType('INCOME');
      final expense = await dao.categories.getByType('EXPENSE');

      expect(income.length, 4);
      expect(expense.length, 7);

      final firstLaunch = await dao.settings.isFirstLaunch();
      expect(firstLaunch, isTrue);
    });
  });

  group('Saldo calculation', () {
    test('saldo = initial + income - expense', () async {
      final accountId = await dao.accounts.insert(
        AccountsCompanion.insert(
          name: 'BCA',
          type: 'BANK',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      await dao.transactions.insert(
        TransactionsCompanion.insert(
          accountId: accountId,
          type: 'INITIAL_BALANCE',
          amount: 5000000,
          transactionDate: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await dao.transactions.insert(
        TransactionsCompanion.insert(
          accountId: accountId,
          type: 'INCOME',
          amount: 3000000,
          transactionDate: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await dao.transactions.insert(
        TransactionsCompanion.insert(
          accountId: accountId,
          type: 'EXPENSE',
          amount: 50000,
          transactionDate: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      final balance = await dao.transactions.getAccountBalance(accountId);
      expect(balance, closeTo(7950000, 0.001));
    });

    test('transfer menambah saldo akun penerima dan mengurangi pengirim',
        () async {
      final fromId = await dao.accounts.insert(
        AccountsCompanion.insert(
          name: 'BCA',
          type: 'BANK',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      final toId = await dao.accounts.insert(
        AccountsCompanion.insert(
          name: 'Dana',
          type: 'EWALLET',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      await dao.transfers.insert(
        TransfersCompanion.insert(
          fromAccountId: fromId,
          toAccountId: toId,
          amount: 500000,
          transferDate: DateTime.now(),
          createdAt: DateTime.now(),
        ),
      );

      expect(await dao.transactions.getAccountBalance(fromId), closeTo(-500000, 0.001));
      expect(await dao.transactions.getAccountBalance(toId), closeTo(500000, 0.001));
    });
  });

  group('Foreign Key', () {
    test('transaksi dengan account_id tidak valid ditolak', () async {
      await expectLater(
        dao.transactions.insert(
          TransactionsCompanion.insert(
            accountId: 999,
            type: 'INCOME',
            amount: 1000,
            transactionDate: DateTime.now(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });
}
