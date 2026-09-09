import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:infosaku/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:infosaku/features/transactions/domain/repositories/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repository;
  late int accountId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    final accountRepository =
        AccountRepositoryImpl(AccountLocalDataSource(dao));
    accountId = await accountRepository.createAccount('Cash', 'CASH', null, 0);
    repository = TransactionRepositoryImpl(TransactionLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('TransactionRepository', () {
    test('createTransaction menyimpan transaksi dan terlihat di stream',
        () async {
      final id = await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2026, 9, 9),
        note: 'Makan siang',
      );

      final list = await repository.watchTransactions().first;
      expect(list, hasLength(1));
      expect(list.first.id, id);
      expect(list.first.amount, closeTo(50000, 0.001));
      expect(list.first.type, TransactionType.expense);
      expect(list.first.note, 'Makan siang');
      expect(list.first.accountName, 'Cash');
    });

    test('filter Pemasukan mencakup INCOME dan INITIAL_BALANCE', () async {
      await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.initialBalance,
        amount: 500000,
        transactionDate: DateTime(2026, 9, 1),
      );
      await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.income,
        amount: 200000,
        transactionDate: DateTime(2026, 9, 2),
      );
      await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 10000,
        transactionDate: DateTime(2026, 9, 3),
      );

      final income =
          await repository.watchTransactions(type: TransactionType.income).first;
      final expense =
          await repository.watchTransactions(type: TransactionType.expense).first;
      final all = await repository.watchTransactions().first;

      expect(income, hasLength(2));
      expect(
        income.map((t) => t.type).toSet(),
        {TransactionType.initialBalance, TransactionType.income},
      );
      expect(expense, hasLength(1));
      expect(expense.first.type, TransactionType.expense);
      expect(all, hasLength(3));
    });

    test('getTransactionById mengembalikan detail dengan nama akun', () async {
      final id = await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.income,
        amount: 300000,
        transactionDate: DateTime(2026, 9, 3),
      );

      final detail = await repository.getTransactionById(id);
      expect(detail, isNotNull);
      expect(detail!.id, id);
      expect(detail.accountName, 'Cash');
      expect(detail.amountFormatted, '+ 300000');
    });

    test('updateTransaction mengubah nominal dan catatan', () async {
      final id = await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2026, 9, 4),
      );

      await repository.updateTransaction(
        id: id,
        accountId: accountId,
        type: TransactionType.expense,
        amount: 75000,
        transactionDate: DateTime(2026, 9, 5),
        note: 'Diperbarui',
      );

      final detail = await repository.getTransactionById(id);
      expect(detail!.amount, closeTo(75000, 0.001));
      expect(detail.transactionDate, DateTime(2026, 9, 5));
      expect(detail.note, 'Diperbarui');
    });

    test('deleteTransaction menghapus transaksi', () async {
      final id = await repository.createTransaction(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2026, 9, 6),
      );

      await repository.deleteTransaction(id);

      final list = await repository.watchTransactions().first;
      expect(list, isEmpty);
      expect(await repository.getTransactionById(id), isNull);
    });
  });
}