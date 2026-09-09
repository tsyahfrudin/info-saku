import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/database_providers.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/accounts/data/datasources/account_local_data_source.dart';
import 'package:infosaku/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:infosaku/features/transactions/presentation/pages/transaction_form_page.dart';

void main() {
  testWidgets('Form transaksi menyimpan pemasukan dan kembali ke halaman awal',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await db.close();
    });

    final dao = DaoSet(db);
    await AccountRepositoryImpl(AccountLocalDataSource(dao))
        .createAccount('Cash', 'CASH', null, 500000);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Center(child: Text('BERANDA')),
          ),
        ),
        GoRoute(
          path: '/transactions/add',
          builder: (_, _) => const TransactionFormPage(),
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

    router.push('/transactions/add');
    await tester.pumpAndSettle();

    expect(find.text('Tambah Transaksi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '75000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('BERANDA'), findsOneWidget);

    final rows = await db.select(db.transactions).get();
    expect(rows, hasLength(2));
    final saved = rows.firstWhere((r) => r.type == TransactionType.expense.value);
    expect(saved.amount, closeTo(75000, 0.001));
    expect(saved.accountId, 1);

    // Unmount provider & flush timer drift agar tak ada pending timer.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}