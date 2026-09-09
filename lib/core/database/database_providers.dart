import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'dao_set.dart';
import 'database_provider.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = DatabaseProvider.create();
  ref.onDispose(db.close);
  return db;
});

final daoProvider = Provider<DaoSet>((ref) {
  final db = ref.watch(databaseProvider);
  return DaoSet(db);
});
