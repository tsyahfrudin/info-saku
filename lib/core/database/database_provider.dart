import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.dart';

class DatabaseProvider {
  DatabaseProvider._();

  static AppDatabase create() {
    return AppDatabase(_openConnection());
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'infosaku');
  }
}
