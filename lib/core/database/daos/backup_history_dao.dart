import 'package:drift/drift.dart';

import '../app_database.dart';

class BackupHistoryDao {
  BackupHistoryDao(this.db);
  final AppDatabase db;

  Stream<List<BackupHistoryData>> watchAll() {
    final query = db.select(db.backupHistory)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch();
  }

  Future<List<BackupHistoryData>> getAll() {
    final query = db.select(db.backupHistory)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.get();
  }

  Future<int> insert(BackupHistoryCompanion entry) =>
      db.into(db.backupHistory).insert(entry);

  Future<int> delete(int id) =>
      (db.delete(db.backupHistory)..where((t) => t.id.equals(id))).go();
}
