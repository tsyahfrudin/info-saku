import 'package:drift/drift.dart';

import '../app_database.dart';

class SettingsDao {
  SettingsDao(this.db);
  final AppDatabase db;

  Future<String?> getValue(String key) async {
    final row = await (db.select(db.settings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchValue(String key) {
    final query = db.select(db.settings)
      ..where((t) => t.key.equals(key));
    final stream = query.watchSingleOrNull().map((row) => row?.value);
    return stream;
  }

  Future<void> setValue(String key, String? value) async {
    final existing =
        await (db.select(db.settings)..where((t) => t.key.equals(key)))
            .getSingleOrNull();
    if (existing == null) {
      await db.into(db.settings).insert(
            SettingsCompanion.insert(key: key, value: Value(value)),
          );
    } else {
      await (db.update(db.settings)..where((t) => t.key.equals(key))).write(
        SettingsCompanion(value: Value(value)),
      );
    }
  }

  Future<bool> isFirstLaunch() async {
    final value = await getValue('first_launch');
    return value == 'true';
  }

  Future<void> setFirstLaunch(bool isFirst) =>
      setValue('first_launch', isFirst ? 'true' : 'false');
}
