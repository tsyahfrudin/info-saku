// InfoSaku Database Migration Strategy
//
// Current schemaVersion: 2
//
// Riwayat:
//   Version 1: skema awal
//   Version 2: obligations.last_rollover_period (rollover kewajiban berulang)
//
// Future versions (dari InfoSaku_Database_Drift_Schema_v1.md):
//   Version 3: budget
//   Version 4: sync_metadata
//
// Saat menambah migration, tambahkan onUpgrade callback di AppDatabase:
//
//   @override
//   MigrationStrategy get migration => MigrationStrategy(
//     onCreate: (m) async => m.createAll(),
//     onUpgrade: (m, from, to) async {
//       if (from < 2) {
//         await m.createTable(TransactionAttachment());
//       }
//       if (from < 3) {
//         await m.createTable(Budgets());
//       }
//     },
//     beforeOpen: (details) async {
//       await customStatement('PRAGMA foreign_keys = ON');
//     },
//   );
