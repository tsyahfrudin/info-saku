import 'package:drift/drift.dart';

import 'tables/accounts_table.dart';
import 'tables/backup_history_table.dart';
import 'tables/categories_table.dart';
import 'tables/obligations_table.dart';
import 'tables/settings_table.dart';
import 'tables/transactions_table.dart';
import 'tables/transfers_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Transactions,
    Transfers,
    Obligations,
    Settings,
    BackupHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(obligations, obligations.lastRolloverPeriod);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.wasCreated) {
            await SeedData.seed(this);
          }
        },
      );
}

class SeedData {
  SeedData._();

  static Future<void> seed(AppDatabase db) async {
    await db.batch((batch) {
      batch.insertAll(
        db.categories,
        [
          CategoriesCompanion.insert(
            name: 'Gaji',
            type: 'INCOME',
            icon: const Value('work'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Bonus',
            type: 'INCOME',
            icon: const Value('celebration'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Hadiah',
            type: 'INCOME',
            icon: const Value('redeem'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Lainnya',
            type: 'INCOME',
            icon: const Value('more'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Makanan',
            type: 'EXPENSE',
            icon: const Value('restaurant'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Transportasi',
            type: 'EXPENSE',
            icon: const Value('directions_car'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Belanja',
            type: 'EXPENSE',
            icon: const Value('shopping_cart'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Tagihan',
            type: 'EXPENSE',
            icon: const Value('receipt'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Hiburan',
            type: 'EXPENSE',
            icon: const Value('movie'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Kesehatan',
            type: 'EXPENSE',
            icon: const Value('favorite'),
            isDefault: const Value(true),
          ),
          CategoriesCompanion.insert(
            name: 'Lainnya',
            type: 'EXPENSE',
            icon: const Value('more'),
            isDefault: const Value(true),
          ),
        ],
      );

      batch.insert(
        db.settings,
        SettingsCompanion.insert(key: 'first_launch', value: const Value('true')),
      );
    });
  }
}
