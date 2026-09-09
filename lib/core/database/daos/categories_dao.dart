import 'package:drift/drift.dart';

import '../app_database.dart';

class CategoriesDao {
  CategoriesDao(this.db);
  final AppDatabase db;

  Stream<List<Category>> watchByType(String type) {
    final query = db.select(db.categories)
      ..where((t) => t.type.equals(type))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch();
  }

  Future<List<Category>> getByType(String type) {
    final query = db.select(db.categories)
      ..where((t) => t.type.equals(type))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.get();
  }

  Stream<List<Category>> watchAll() {
    final query = db.select(db.categories)
      ..orderBy([
        (t) => OrderingTerm.desc(t.type),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.watch();
  }

  Future<List<Category>> getAll() {
    final query = db.select(db.categories)
      ..orderBy([
        (t) => OrderingTerm.desc(t.type),
        (t) => OrderingTerm.asc(t.name),
      ]);
    return query.get();
  }

  Future<Category?> getById(int id) {
    return (db.select(db.categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(CategoriesCompanion entry) =>
      db.into(db.categories).insert(entry);

  Future<int> update(CategoriesCompanion entry) async {
    return (db.update(db.categories)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> delete(int id) =>
      (db.delete(db.categories)..where((t) => t.id.equals(id))).go();
}
