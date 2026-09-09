import 'package:drift/drift.dart';

import '../app_database.dart';

class AccountsDao {
  AccountsDao(this.db);
  final AppDatabase db;

  Stream<List<Account>> watchAll({bool onlyActive = false}) {
    final query = db.select(db.accounts)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.watch();
  }

  Future<List<Account>> getAll({bool onlyActive = false}) async {
    final query = db.select(db.accounts)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<Account?> getById(int id) {
    return (db.select(db.accounts)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(AccountsCompanion entry) => db.into(db.accounts).insert(entry);

  Future<int> update(AccountsCompanion entry) async {
    return (db.update(db.accounts)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> softDelete(int id) {
    return (db.update(db.accounts)..where((t) => t.id.equals(id))).write(
      AccountsCompanion(
        isActive: const Value(false),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> hardDelete(int id) =>
      (db.delete(db.accounts)..where((t) => t.id.equals(id))).go();
}
