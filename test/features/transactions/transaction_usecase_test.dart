import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/accounts/domain/repositories/account_repository.dart';
import 'package:infosaku/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:infosaku/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:infosaku/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:infosaku/features/transactions/domain/usecases/create_transaction.dart';
import 'package:infosaku/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:infosaku/features/transactions/domain/usecases/get_transaction_by_id.dart';
import 'package:infosaku/features/transactions/domain/usecases/update_transaction.dart';
import 'package:infosaku/features/transactions/domain/usecases/watch_transactions.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repository;
  late AccountRepository accountRepository;
  late int accountId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    accountRepository = AccountRepositoryImpl(AccountLocalDataSource(dao));
    accountId = await accountRepository.createAccount('Cash', 'CASH', null, 0);
    repository = TransactionRepositoryImpl(TransactionLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('Transaction usecase', () {
    test('CreateTransaction menyimpan transaksi dan terlihat di stream',
        () async {
      final create = CreateTransaction(repository);
      final id = await create(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 45000,
        transactionDate: DateTime(2026, 9, 8),
        note: 'Kopi',
      );

      final list = await WatchTransactions(repository).call().first;
      expect(list, hasLength(1));
      expect(list.first.id, id);
      expect(list.first.amount, closeTo(45000, 0.001));
      expect(list.first.note, 'Kopi');
    });

    test('GetTransactionById mengembalikan detail dengan nama akun', () async {
      final id = await CreateTransaction(repository)(
        accountId: accountId,
        type: TransactionType.income,
        amount: 250000,
        transactionDate: DateTime(2026, 9, 8),
        note: 'Gaji',
      );

      final detail = await GetTransactionById(repository).call(id);
      expect(detail, isNotNull);
      expect(detail!.accountName, 'Cash');
      expect(detail.amountFormatted, '+ 250000');
    });

    test('UpdateTransaction mengubah nominal, tanggal, dan catatan', () async {
      final id = await CreateTransaction(repository)(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2026, 9, 8),
        note: 'Makan',
      );

      await UpdateTransaction(repository).call(
        id: id,
        accountId: accountId,
        type: TransactionType.income,
        amount: 100000,
        transactionDate: DateTime(2026, 9, 9),
        note: 'Bonus',
      );

      final detail = await GetTransactionById(repository).call(id);
      expect(detail!.amount, closeTo(100000, 0.001));
      expect(detail.type, TransactionType.income);
      expect(detail.transactionDate, DateTime(2026, 9, 9));
      expect(detail.note, 'Bonus');
    });

    test('DeleteTransaction menghapus transaksi dari stream', () async {
      final id = await CreateTransaction(repository)(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 20000,
        transactionDate: DateTime(2026, 9, 8),
      );

      await DeleteTransaction(repository).call(id);

      final list = await WatchTransactions(repository).call().first;
      expect(list, isEmpty);
      expect(await GetTransactionById(repository).call(id), isNull);
    });

    test(
        'saldo akun = INITIAL_BALANCE + income - expense '
        '(usecase create sampai akun)', () async {
      final create = CreateTransaction(repository);

      await create(
        accountId: accountId,
        type: TransactionType.initialBalance,
        amount: 1000000,
        transactionDate: DateTime(2026, 9, 1),
      );
      await create(
        accountId: accountId,
        type: TransactionType.income,
        amount: 500000,
        transactionDate: DateTime(2026, 9, 5),
      );
      await create(
        accountId: accountId,
        type: TransactionType.expense,
        amount: 200000,
        transactionDate: DateTime(2026, 9, 6),
      );

      final balance =
          await AccountRepositoryImpl(AccountLocalDataSource(DaoSet(db)))
              .getAccountBalance(accountId);
      expect(balance, closeTo(1300000, 0.001));
    });
  });
}