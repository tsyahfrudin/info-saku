import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../database/dao_set.dart';

class BackupData {
  const BackupData({required this.filename, required this.bytes});

  final String filename;
  final Uint8List bytes;

  int get size => bytes.length;
}

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.transfers,
    required this.obligations,
    required this.settings,
  });

  final int accounts;
  final int categories;
  final int transactions;
  final int transfers;
  final int obligations;
  final int settings;

  int get total =>
      accounts + categories + transactions + transfers + obligations + settings;
}

/// Backup: seluruh data (accounts, categories, transactions, transfers,
/// obligations, settings) dikonversi ke JSON. Riwayat backup tidak ikut dibackup.
class BackupService {
  BackupService(this._daos);

  static const String appName = 'InfoSaku';
  static const int backupVersion = 1;

  final DaoSet _daos;

  Future<BackupData> createBackup() async {
    final db = _daos.db;

    final data = <String, dynamic>{
      'app': appName,
      'version': backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': {
        'accounts': (await db.select(db.accounts).get())
            .map(_accountToJson)
            .toList(),
        'categories': (await db.select(db.categories).get())
            .map(_categoryToJson)
            .toList(),
        'transactions': (await db.select(db.transactions).get())
            .map(_transactionToJson)
            .toList(),
        'transfers': (await db.select(db.transfers).get())
            .map(_transferToJson)
            .toList(),
        'obligations': (await db.select(db.obligations).get())
            .map(_obligationToJson)
            .toList(),
        'settings': (await db.select(db.settings).get())
            .map(_settingToJson)
            .toList(),
      },
    };

    final filename = 'infosaku_backup_'
        '${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json';
    final bytes = Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(data)));
    return BackupData(filename: filename, bytes: bytes);
  }

  Future<BackupRestoreResult> restoreFromJson(Map<String, dynamic> json) async {
    _validate(json);

    final data = json['data'] as Map<String, dynamic>;

    final accountRows = _list(data, 'accounts').map(_accountFromJson).toList();
    final categoryRows = _list(data, 'categories').map(_categoryFromJson).toList();
    final transactionRows =
        _list(data, 'transactions').map(_transactionFromJson).toList();
    final transferRows = _list(data, 'transfers').map(_transferFromJson).toList();
    final obligationRows =
        _list(data, 'obligations').map(_obligationFromJson).toList();
    final settingsRows = _list(data, 'settings').map(_settingFromJson).toList();

    final db = _daos.db;
    await db.batch((batch) {
      // Urutan penting karena foreign key: child dihapus lebih dulu.
      batch.deleteWhere(db.obligations, (t) => const Constant(true));
      batch.deleteWhere(db.transfers, (t) => const Constant(true));
      batch.deleteWhere(db.transactions, (t) => const Constant(true));
      batch.deleteWhere(db.categories, (t) => const Constant(true));
      batch.deleteWhere(db.accounts, (t) => const Constant(true));
      batch.deleteWhere(db.settings, (t) => const Constant(true));

      batch.insertAll(db.accounts, accountRows);
      batch.insertAll(db.categories, categoryRows);
      batch.insertAll(db.transactions, transactionRows);
      batch.insertAll(db.transfers, transferRows);
      batch.insertAll(db.obligations, obligationRows);
      batch.insertAll(db.settings, settingsRows);
    });

    return BackupRestoreResult(
      accounts: accountRows.length,
      categories: categoryRows.length,
      transactions: transactionRows.length,
      transfers: transferRows.length,
      obligations: obligationRows.length,
      settings: settingsRows.length,
    );
  }

  void _validate(Map<String, dynamic> json) {
    if (json['app'] != appName || json['version'] != backupVersion) {
      throw const FormatException('File bukan backup InfoSaku yang valid');
    }
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Struktur backup tidak lengkap');
    }
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> data, String key) {
    final list = data[key];
    if (list == null) return const [];
    if (list is! List) {
      throw FormatException('Data "$key" pada backup tidak valid');
    }
    return list
        .map((e) {
          if (e is! Map<String, dynamic>) {
            throw FormatException('Data "$key" pada backup tidak valid');
          }
          return e;
        })
        .toList();
  }

  // ---- JSON → Companion (restore) ----

  AccountsCompanion _accountFromJson(Map<String, dynamic> j) {
    return AccountsCompanion(
      id: Value(j['id'] as int),
      name: Value(j['name'] as String),
      type: Value(j['type'] as String),
      icon: Value(j['icon'] as String?),
      initialBalance: Value((j['initialBalance'] as num).toDouble()),
      isActive: Value(j['isActive'] as bool),
      createdAt: Value(DateTime.parse(j['createdAt'] as String)),
      updatedAt: Value(DateTime.parse(j['updatedAt'] as String)),
    );
  }

  CategoriesCompanion _categoryFromJson(Map<String, dynamic> j) {
    return CategoriesCompanion(
      id: Value(j['id'] as int),
      name: Value(j['name'] as String),
      type: Value(j['type'] as String),
      icon: Value(j['icon'] as String?),
      isDefault: Value(j['isDefault'] as bool),
    );
  }

  TransactionsCompanion _transactionFromJson(Map<String, dynamic> j) {
    return TransactionsCompanion(
      id: Value(j['id'] as int),
      accountId: Value(j['accountId'] as int),
      categoryId: Value(j['categoryId'] as int?),
      type: Value(j['type'] as String),
      amount: Value((j['amount'] as num).toDouble()),
      transactionDate: Value(DateTime.parse(j['transactionDate'] as String)),
      note: Value(j['note'] as String?),
      createdAt: Value(DateTime.parse(j['createdAt'] as String)),
      updatedAt: Value(DateTime.parse(j['updatedAt'] as String)),
    );
  }

  TransfersCompanion _transferFromJson(Map<String, dynamic> j) {
    return TransfersCompanion(
      id: Value(j['id'] as int),
      fromAccountId: Value(j['fromAccountId'] as int),
      toAccountId: Value(j['toAccountId'] as int),
      amount: Value((j['amount'] as num).toDouble()),
      transferDate: Value(DateTime.parse(j['transferDate'] as String)),
      note: Value(j['note'] as String?),
      createdAt: Value(DateTime.parse(j['createdAt'] as String)),
    );
  }

  ObligationsCompanion _obligationFromJson(Map<String, dynamic> j) {
    return ObligationsCompanion(
      id: Value(j['id'] as int),
      type: Value(j['type'] as String),
      name: Value(j['name'] as String),
      amount: Value((j['amount'] as num).toDouble()),
      dueDate: Value(_parseNullableDate(j['dueDate'])),
      reminderDays: Value(j['reminderDays'] as int),
      repeatType: Value(j['repeatType'] as String?),
      status: Value(j['status'] as String),
      lastRolloverPeriod: Value(j['lastRolloverPeriod'] as String?),
      note: Value(j['note'] as String?),
      createdAt: Value(DateTime.parse(j['createdAt'] as String)),
    );
  }

  SettingsCompanion _settingFromJson(Map<String, dynamic> j) {
    return SettingsCompanion(
      id: Value(j['id'] as int),
      key: Value(j['key'] as String),
      value: Value(j['value'] as String?),
    );
  }

  // ---- Row → JSON (export) ----

  Map<String, dynamic> _accountToJson(Account r) => {
        'id': r.id,
        'name': r.name,
        'type': r.type,
        'icon': r.icon,
        'initialBalance': r.initialBalance,
        'isActive': r.isActive,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      };

  Map<String, dynamic> _categoryToJson(Category r) => {
        'id': r.id,
        'name': r.name,
        'type': r.type,
        'icon': r.icon,
        'isDefault': r.isDefault,
      };

  Map<String, dynamic> _transactionToJson(Transaction r) => {
        'id': r.id,
        'accountId': r.accountId,
        'categoryId': r.categoryId,
        'type': r.type,
        'amount': r.amount,
        'transactionDate': r.transactionDate.toIso8601String(),
        'note': r.note,
        'createdAt': r.createdAt.toIso8601String(),
        'updatedAt': r.updatedAt.toIso8601String(),
      };

  Map<String, dynamic> _transferToJson(Transfer r) => {
        'id': r.id,
        'fromAccountId': r.fromAccountId,
        'toAccountId': r.toAccountId,
        'amount': r.amount,
        'transferDate': r.transferDate.toIso8601String(),
        'note': r.note,
        'createdAt': r.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _obligationToJson(Obligation r) => {
        'id': r.id,
        'type': r.type,
        'name': r.name,
        'amount': r.amount,
        'dueDate': r.dueDate?.toIso8601String(),
        'reminderDays': r.reminderDays,
        'repeatType': r.repeatType,
        'status': r.status,
        'lastRolloverPeriod': r.lastRolloverPeriod,
        'note': r.note,
        'createdAt': r.createdAt.toIso8601String(),
      };

  Map<String, dynamic> _settingToJson(Setting r) => {
        'id': r.id,
        'key': r.key,
        'value': r.value,
      };

  DateTime? _parseNullableDate(Object? value) {
    final s = value as String?;
    return s == null ? null : DateTime.parse(s);
  }
}