import 'package:drift/drift.dart';

class Transfers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fromAccountId => integer().customConstraint(
        'NOT NULL REFERENCES accounts(id)',
      )();
  IntColumn get toAccountId => integer().customConstraint(
        'NOT NULL REFERENCES accounts(id)',
      )();
  RealColumn get amount => real()();
  DateTimeColumn get transferDate => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
