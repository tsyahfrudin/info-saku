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

void main() {
  testWidgets(
      'Halaman transaksi menampilkan data bulan berjalan dan bukan loading terus',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
    });
    final dao = DaoSet(db);

    final accountRepository =
        AccountRepositoryImpl(AccountLocalDataSource(dao));
    final accountId = await accountRepository.createAccount(
      'Cash',
      'CASH',
      null,
      1000000,
    );

    final txRepository =
        TransactionRepositoryImpl(TransactionLocalDataSource(dao));
    final now = DateTime.now();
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

    expect(find.byType(LinearProgressIndicator), findsNothing,
        reason: 'List transaksi tidak boleh stuck di loading');
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Belanja'), findsOneWidget);

    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();

    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Belanja'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}