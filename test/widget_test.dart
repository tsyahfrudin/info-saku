import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:infosaku/app.dart';
import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/database_providers.dart';

void main() {
  testWidgets('InfoSaku app renders navigation shell',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWith((ref) {
            final db = AppDatabase(NativeDatabase.memory());
            ref.onDispose(db.close);
            return db;
          }),
        ],
        child: const InfoSakuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('InfoSaku'), findsOneWidget);
    expect(find.text('Transaksi'), findsWidgets);
    expect(find.text('Tagihan'), findsWidgets);
    expect(find.text('Akun'), findsWidgets);
    expect(find.text('Pengaturan'), findsWidgets);

    // Unmount provider & flush timer drift agar tak ada pending timer.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}