import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:infosaku/app.dart';
import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/database_providers.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:infosaku/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:infosaku/features/obligations/data/datasources/obligation_local_data_source.dart';
import 'package:infosaku/features/obligations/data/repositories/obligation_repository_impl.dart';
import 'package:infosaku/features/obligations/domain/entities/obligation_enums.dart';

void main() {
  testWidgets('Dashboard menampilkan saldo, ringkasan, akun, obligasi, transaksi',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
    });
    final dao = DaoSet(db);

    final accountRepository = AccountRepositoryImpl(AccountLocalDataSource(dao));
    final accountId = await accountRepository.createAccount(
      'Cash',
      'CASH',
      null,
      0,
    );

    final txRepository =
        TransactionRepositoryImpl(TransactionLocalDataSource(dao));
    final now = DateTime.now();
    await txRepository.createTransaction(
      accountId: accountId,
      type: TransactionType.initialBalance,
      amount: 1000000,
      transactionDate: now,
    );
    await txRepository.createTransaction(
      accountId: accountId,
      type: TransactionType.income,
      amount: 500000,
      transactionDate: now,
      note: 'Gaji',
    );
    await txRepository.createTransaction(
      accountId: accountId,
      type: TransactionType.expense,
      amount: 200000,
      transactionDate: now,
      note: 'Belanja',
    );

    final obligationRepo =
        ObligationRepositoryImpl(ObligationLocalDataSource(dao));
    await obligationRepo.createObligation(
      type: ObligationType.bill,
      name: 'Listrik',
      amount: 150000,
      dueDate: now.add(const Duration(days: 3)),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const InfoSakuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.textContaining('1.300.000'), findsWidgets);

    expect(find.textContaining('Ringkasan'), findsOneWidget);
    expect(find.text('Pemasukan'), findsWidgets);
    expect(find.text('Pengeluaran'), findsWidgets);
    expect(find.textContaining('500.000'), findsWidgets);
    expect(find.textContaining('200.000'), findsWidgets);

    expect(find.text('Akun Saya'), findsOneWidget);
    expect(find.text('Cash'), findsWidgets);

    expect(find.text('Tagihan Terdekat'), findsOneWidget);

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(find.text('Listrik'), findsOneWidget);

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transaksi Terakhir'), findsOneWidget);
    expect(find.text('-Rp 200.000'), findsOneWidget);
    expect(find.text('+Rp 500.000'), findsOneWidget);

    // Unmount provider & flush timer drift agar tak ada pending timer.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}