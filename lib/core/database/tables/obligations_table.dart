import 'package:drift/drift.dart';

@TableIndex(name: 'idx_obligations_due_date', columns: {#dueDate})
@TableIndex(name: 'idx_obligations_status', columns: {#status})
class Obligations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  RealColumn get amount => real()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  IntColumn get reminderDays => integer().withDefault(const Constant(0))();
  TextColumn get repeatType => text().nullable()();
  TextColumn get status => text()();
  TextColumn get lastRolloverPeriod => text().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
