import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/database_providers.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:infosaku/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:infosaku/features/transactions/presentation/pages/transactions_page.dart';
import 'package:infosaku/features/transfers/data/datasources/transfer_local_data_source.dart';
import 'package:infosaku/features/transfers/data/repositories/transfer_repository_impl.dart';

void main() {
  testWidgets('Halaman transaksi menggabungkan transfer dan filter Transfer',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
    });
    final dao = DaoSet(db);

    final accountRepository =
        AccountRepositoryImpl(AccountLocalDataSource(dao));
    final cashId = await accountRepository.createAccount(
      'Cash',
      'CASH',
      null,
      1000000,
    );
    final bankId = await accountRepository.createAccount(
      'Bank',
      'BANK',
      null,
      0,
    );

    final now = DateTime.now();
    final txRepository =
        TransactionRepositoryImpl(TransactionLocalDataSource(dao));
    await txRepository.createTransaction(
      accountId: cashId,
      type: TransactionType.income,
      amount: 500000,
      transactionDate: now,
      note: 'Gaji',
    );

    final transferRepository =
        TransferRepositoryImpl(TransferLocalDataSource(dao));
    await transferRepository.createTransfer(
      fromAccountId: cashId,
      toAccountId: bankId,
      amount: 200000,
      transferDate: now,
      note: 'Pindah dana',
    );

    final router = GoRouter(
      initialLocation: '/transactions',
      routes: [
        GoRoute(
          path: '/transactions',
          builder: (context, state) => const TransactionsPage(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWith((ref) {
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: ThemeData(useMaterial3: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Cash → Bank'), findsOneWidget);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();

    expect(find.text('Gaji'), findsNothing);
    expect(find.text('Cash → Bank'), findsOneWidget);

    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();

    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Cash → Bank'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
