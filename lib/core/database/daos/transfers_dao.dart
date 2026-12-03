import 'package:drift/drift.dart';

import '../app_database.dart';

class TransfersDao {
  TransfersDao(this.db);
  final AppDatabase db;

  Stream<List<Transfer>> watchAll() {
    final query = db.select(db.transfers)
      ..orderBy([(t) => OrderingTerm.desc(t.transferDate)]);
    return query.watch();
  }

  Stream<List<TransferDetail>> watchWithDetails({
    int? accountId,
    DateTime? start,
    DateTime? end,
  }) {
    final fromAlias = db.accounts.createAlias('from_account');
    final toAlias = db.accounts.createAlias('to_account');

    final query = db.select(db.transfers).join([
      innerJoin(
        fromAlias,
        fromAlias.id.equalsExp(db.transfers.fromAccountId),
      ),
      innerJoin(toAlias, toAlias.id.equalsExp(db.transfers.toAccountId)),
    ])
      ..orderBy([OrderingTerm.desc(db.transfers.transferDate)]);

    if (accountId != null) {
      query.where(
        db.transfers.fromAccountId.equals(accountId) |
            db.transfers.toAccountId.equals(accountId),
      );
    }
    if (start != null) {
      query.where(db.transfers.transferDate.isBiggerOrEqualValue(start));
    }
    if (end != null) {
      query.where(db.transfers.transferDate.isSmallerThanValue(end));
    }

    return query.watch().map((rows) {
      return rows.map((row) {
        final transfer = row.readTable(db.transfers);
        final from = row.readTable(fromAlias);
        final to = row.readTable(toAlias);
        return TransferDetail(
          transfer: transfer,
          fromAccountName: from.name,
          toAccountName: to.name,
        );
      }).toList();
    });
  }

  Future<TransferDetail?> getByIdWithDetails(int id) async {
    final fromAlias = db.accounts.createAlias('from_account');
    final toAlias = db.accounts.createAlias('to_account');

    final query = db.select(db.transfers).join([
      innerJoin(
        fromAlias,
        fromAlias.id.equalsExp(db.transfers.fromAccountId),
      ),
      innerJoin(toAlias, toAlias.id.equalsExp(db.transfers.toAccountId)),
    ])
      ..where(db.transfers.id.equals(id));

    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return TransferDetail(
      transfer: row.readTable(db.transfers),
      fromAccountName: row.readTable(fromAlias).name,
      toAccountName: row.readTable(toAlias).name,
    );
  }

  Future<List<Transfer>> getByAccount(int accountId) {
    final query = db.select(db.transfers)
      ..where(
        (t) =>
            t.fromAccountId.equals(accountId) |
            t.toAccountId.equals(accountId),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.transferDate)]);
    return query.get();
  }

  Future<Transfer?> getById(int id) {
    return (db.select(db.transfers)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insert(TransfersCompanion entry) =>
      db.into(db.transfers).insert(entry);

  Future<int> update(TransfersCompanion entry) async {
    return (db.update(db.transfers)..where((t) => t.id.equals(entry.id.value)))
        .write(entry);
  }

  Future<int> delete(int id) =>
      (db.delete(db.transfers)..where((t) => t.id.equals(id))).go();
}

class TransferDetail {
  const TransferDetail({
    required this.transfer,
    required this.fromAccountName,
    required this.toAccountName,
  });

  final Transfer transfer;
  final String fromAccountName;
  final String toAccountName;
}
