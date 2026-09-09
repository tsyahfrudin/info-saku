import 'package:drift/drift.dart';

import '../app_database.dart';

class ObligationsDao {
  ObligationsDao(this.db);
  final AppDatabase db;

  Stream<List<Obligation>> watchAll() {
    final query = db.select(db.obligations)
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  Stream<List<Obligation>> watchByType(String type) {
    final query = db.select(db.obligations)
      ..where((t) => t.type.equals(type))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  Stream<List<Obligation>> watchByStatus(String status) {
    final query = db.select(db.obligations)
      ..where((t) => t.status.equals(status))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  Future<List<Obligation>> getUpcoming(DateTime upTo) {
    final query = db.select(db.obligations)
      ..where((t) => t.dueDate.isSmallerOrEqualValue(upTo))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.get();
  }

  Future<Obligation?> getById(int id) {
    return (db.select(db.obligations)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(ObligationsCompanion entry) =>
      db.into(db.obligations).insert(entry);

  Future<int> update(ObligationsCompanion entry) async {
    return (db.update(db.obligations)
          ..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> delete(int id) =>
      (db.delete(db.obligations)..where((t) => t.id.equals(id))).go();
}
