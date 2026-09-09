import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_providers.dart';
import 'backup_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(daoProvider));
});

final backupHistoryProvider =
    StreamProvider<List<BackupHistoryData>>((ref) {
  final daos = ref.watch(daoProvider);
  return daos.backupHistory.watchAll();
});