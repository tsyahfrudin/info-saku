import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:infosaku/core/backup/backup_service.dart';
import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';

void main() {
  late AppDatabase db;
  late DaoSet daos;
  late BackupService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    daos = DaoSet(db);
    service = BackupService(daos);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> seedData() async {
    final accountId = await daos.accounts.insert(
      AccountsCompanion(
        name: Value('BCA'),
        type: Value('CASH'),
        initialBalance: Value(100000),
        createdAt: Value(DateTime(2026, 1, 1)),
        updatedAt: Value(DateTime(2026, 1, 1)),
      ),
    );
    final categoryId = await daos.categories.insert(
      CategoriesCompanion(
        name: Value('Makanan'),
        type: Value('EXPENSE'),
      ),
    );
    await daos.accounts.insert(
      AccountsCompanion(
        name: Value('Dana'),
        type: Value('E_WALLET'),
        createdAt: Value(DateTime(2026, 1, 2)),
        updatedAt: Value(DateTime(2026, 1, 2)),
      ),
    );
    await daos.transactions.insert(
      TransactionsCompanion(
        accountId: Value(accountId),
        categoryId: Value(categoryId),
        type: Value('EXPENSE'),
        amount: Value(20000),
        transactionDate: Value(DateTime(2026, 9, 1)),
        createdAt: Value(DateTime(2026, 9, 1)),
        updatedAt: Value(DateTime(2026, 9, 1)),
      ),
    );
    await daos.transfers.insert(
      TransfersCompanion(
        fromAccountId: Value(accountId),
        toAccountId: Value(accountId),
        amount: Value(0),
        transferDate: Value(DateTime(2026, 9, 1)),
        createdAt: Value(DateTime(2026, 9, 1)),
      ),
    );
    await daos.obligations.insert(
      ObligationsCompanion(
        type: Value('BILL'),
        name: Value('Listrik'),
        amount: Value(100000),
        status: Value('UPCOMING'),
        createdAt: Value(DateTime(2026, 1, 1)),
      ),
    );
  }

  test('createBackup menghasilkan JSON dengan seluruh tabel', () async {
    await seedData();

    final backup = await service.createBackup();
    expect(backup.filename, endsWith('.json'));
    expect(backup.size, greaterThan(0));

    final json = jsonDecode(utf8.decode(backup.bytes)) as Map<String, dynamic>;
    expect(json['app'], 'InfoSaku');
    expect(json['version'], 1);

    final data = json['data'] as Map<String, dynamic>;
    expect(data['accounts'], hasLength(2));
    expect(data['categories'], isNotEmpty);
    expect(data['transactions'], hasLength(1));
    expect(data['transfers'], hasLength(1));
    expect(data['obligations'], hasLength(1));
  });

  test('backup → ubah data → restore mengembalikan data awal', () async {
    await seedData();
    final backup = await service.createBackup();

    // Mutasi: tambah akun dan transaksi, lalu hapus kewajiban.
    final extraId = await daos.accounts.insert(
      AccountsCompanion(
        name: Value('Tabungan'),
        type: Value('SAVINGS'),
        createdAt: Value(DateTime(2026, 1, 3)),
        updatedAt: Value(DateTime(2026, 1, 3)),
      ),
    );
    await daos.transactions.insert(
      TransactionsCompanion(
        accountId: Value(extraId),
        type: Value('INCOME'),
        amount: Value(50000),
        transactionDate: Value(DateTime(2026, 9, 2)),
        createdAt: Value(DateTime(2026, 9, 2)),
        updatedAt: Value(DateTime(2026, 9, 2)),
      ),
    );
    await daos.obligations.delete(1);

    expect(await daos.accounts.getAll(), hasLength(3));

    final json = jsonDecode(utf8.decode(backup.bytes)) as Map<String, dynamic>;
    final result = await service.restoreFromJson(json);

    expect(result.total, greaterThan(0));
    expect(await daos.accounts.getAll(), hasLength(2));
    expect((await daos.accounts.getAll()).first.name, 'BCA');
    expect(await daos.obligations.watchAll().first, hasLength(1));
  });

  test('restore menolak JSON yang bukan backup InfoSaku', () async {
    expect(
      () => service.restoreFromJson({
        'app': 'Lain',
        'version': 1,
        'data': {},
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('restore menolak struktur data yang tidak lengkap', () async {
    expect(
      () => service.restoreFromJson({
        'app': 'InfoSaku',
        'version': 1,
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('roundtrip backup dua kali menghasilkan isi sama', () async {
    await seedData();
    final first = await service.createBackup();
    final json = jsonDecode(utf8.decode(first.bytes)) as Map<String, dynamic>;
    await service.restoreFromJson(json);
    final second = await service.createBackup();

    final data1 = (jsonDecode(utf8.decode(first.bytes))
        as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final data2 = (jsonDecode(utf8.decode(second.bytes))
        as Map<String, dynamic>)['data'] as Map<String, dynamic>;

    expect(jsonEncode(data1), jsonEncode(data2));
  });
}