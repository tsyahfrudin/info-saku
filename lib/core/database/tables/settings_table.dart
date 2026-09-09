import 'package:drift/drift.dart';

class Settings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text().withLength(min: 1, max: 100)();
  TextColumn get value => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [{key}];
}
