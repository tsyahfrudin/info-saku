import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/accounts/domain/repositories/account_repository.dart';
import 'package:infosaku/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:infosaku/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:infosaku/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:infosaku/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:infosaku/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:infosaku/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:infosaku/features/transfers/data/datasources/transfer_local_data_source.dart';
import 'package:infosaku/features/transfers/data/repositories/transfer_repository_impl.dart';
import 'package:infosaku/features/transfers/domain/repositories/transfer_repository.dart';

Future<void> _delay([int ms = 100]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late AppDatabase db;
  late DashboardRepository repository;
  late AccountRepository accounts;
  late TransactionRepository transactions;
  late TransferRepository transfers;
  late int accountA;
  late int accountB;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    accounts = AccountRepositoryImpl(AccountLocalDataSource(dao));
    accountA = await accounts.createAccount('BCA', 'BANK', null, 500000);
    accountB = await accounts.createAccount('Dana', 'EWALLET', null, 100000);
    repository = DashboardRepositoryImpl(DashboardLocalDataSource(dao));
    transactions = TransactionRepositoryImpl(TransactionLocalDataSource(dao));
    transfers = TransferRepositoryImpl(TransferLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('DashboardRepository', () {
    test('watchTotalBalance menghitung total saldo semua akun', () async {
      final balances = <double>[];
      final sub = repository.watchTotalBalance().listen(balances.add);
      await _delay();

      expect(balances.last, closeTo(600000, 0.001));

      await transactions.createTransaction(
        accountId: accountA,
        type: TransactionType.income,
        amount: 200000,
        transactionDate: DateTime.now(),
      );
      await _delay(200);

      expect(balances.last, closeTo(800000, 0.001));

      await transfers.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 100000,
        transferDate: DateTime.now(),
      );
      await _delay(200);

      expect(balances.last, closeTo(800000, 0.001));
      await sub.cancel();
    });

    test('watchMonthlySummary menghitung income dan expense bulan berjalan',
        () async {
      final summaries = <double>[]; // simpan balance bulanan
      final sub = repository.watchMonthlySummary(DateTime.now()).listen(
            (s) => summaries.add(s.income - s.expense),
          );
      await _delay();

      expect(summaries.last, closeTo(0, 0.001));

      await transactions.createTransaction(
        accountId: accountA,
        type: TransactionType.income,
        amount: 300000,
        transactionDate: DateTime.now(),
      );
      await _delay(200);

      expect(summaries.last, closeTo(300000, 0.001));

      await transactions.createTransaction(
        accountId: accountA,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime.now(),
      );
      await _delay(200);

      expect(summaries.last, closeTo(250000, 0.001));
      await sub.cancel();
    });

    test('watchMonthlySummary mengabaikan INITIAL_BALANCE', () async {
      final summaries = <double>[];
      final sub = repository.watchMonthlySummary(DateTime.now()).listen(
            (s) => summaries.add(s.income - s.expense),
          );
      await _delay();

      // Akun sudah dibuat dengan saldo awal (INITIAL_BALANCE) di setUp.
      expect(summaries.last, closeTo(0, 0.001));
      await sub.cancel();
    });
  });
}