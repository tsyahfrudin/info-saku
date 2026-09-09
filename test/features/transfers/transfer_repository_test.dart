import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/accounts/domain/repositories/account_repository.dart';
import 'package:infosaku/features/transfers/data/datasources/transfer_local_data_source.dart';
import 'package:infosaku/features/transfers/data/repositories/transfer_repository_impl.dart';
import 'package:infosaku/features/transfers/domain/repositories/transfer_repository.dart';

void main() {
  late AppDatabase db;
  late TransferRepository repository;
  late AccountRepository accounts;
  late int accountA;
  late int accountB;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    accounts = AccountRepositoryImpl(AccountLocalDataSource(dao));
    accountA = await accounts.createAccount('BCA', 'BANK', null, 500000);
    accountB = await accounts.createAccount('Dana', 'EWALLET', null, 100000);
    repository = TransferRepositoryImpl(TransferLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('TransferRepository', () {
    test('createTransfer menggeser saldo antar akun', () async {
      await repository.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 200000,
        transferDate: DateTime(2026, 9, 10),
      );

      expect(await accounts.getAccountBalance(accountA), closeTo(300000, 0.001));
      expect(await accounts.getAccountBalance(accountB), closeTo(300000, 0.001));
    });

    test('watchTransfers menampilkan nama akun asal dan tujuan', () async {
      await repository.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 50000,
        transferDate: DateTime(2026, 9, 11),
        note: 'Isi saldo',
      );

      final list = await repository.watchTransfers().first;
      expect(list, hasLength(1));
      expect(list.first.fromAccountName, 'BCA');
      expect(list.first.toAccountName, 'Dana');
      expect(list.first.amount, closeTo(50000, 0.001));
      expect(list.first.note, 'Isi saldo');
    });

    test('getTransferById mengembalikan detail', () async {
      final id = await repository.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 100000,
        transferDate: DateTime(2026, 9, 12),
      );

      final detail = await repository.getTransferById(id);
      expect(detail, isNotNull);
      expect(detail!.fromAccountName, 'BCA');
      expect(detail.toAccountName, 'Dana');
      expect(detail.amountFormatted, '100000');
    });

    test('updateTransfer mengubah nominal dan akun tujuan', () async {
      final id = await repository.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 100000,
        transferDate: DateTime(2026, 9, 13),
      );

      await repository.updateTransfer(
        id: id,
        fromAccountId: accountB,
        toAccountId: accountA,
        amount: 150000,
        transferDate: DateTime(2026, 9, 14),
      );

      final detail = await repository.getTransferById(id);
      expect(detail!.fromAccountName, 'Dana');
      expect(detail.toAccountName, 'BCA');
      expect(detail.amount, closeTo(150000, 0.001));
      expect(detail.transferDate, DateTime(2026, 9, 14));
    });

    test('deleteTransfer menghapus dan mengembalikan saldo', () async {
      final id = await repository.createTransfer(
        fromAccountId: accountA,
        toAccountId: accountB,
        amount: 100000,
        transferDate: DateTime(2026, 9, 15),
      );

      await repository.deleteTransfer(id);

      expect(await repository.watchTransfers().first, isEmpty);
      expect(await accounts.getAccountBalance(accountA), closeTo(500000, 0.001));
      expect(await accounts.getAccountBalance(accountB), closeTo(100000, 0.001));
    });
  });
}