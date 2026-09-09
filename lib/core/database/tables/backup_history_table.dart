import 'package:drift/drift.dart';

class BackupHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get filename => text()();
  IntColumn get size => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}
