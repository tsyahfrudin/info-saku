import 'app_database.dart';
import 'daos/accounts_dao.dart';
import 'daos/backup_history_dao.dart';
import 'daos/categories_dao.dart';
import 'daos/obligations_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/transactions_dao.dart';
import 'daos/transfers_dao.dart';

class DaoSet {
  DaoSet(this.db)
      : accounts = AccountsDao(db),
        categories = CategoriesDao(db),
        transactions = TransactionsDao(db),
        transfers = TransfersDao(db),
        obligations = ObligationsDao(db),
        settings = SettingsDao(db),
        backupHistory = BackupHistoryDao(db);

  final AppDatabase db;
  final AccountsDao accounts;
  final CategoriesDao categories;
  final TransactionsDao transactions;
  final TransfersDao transfers;
  final ObligationsDao obligations;
  final SettingsDao settings;
  final BackupHistoryDao backupHistory;
}
