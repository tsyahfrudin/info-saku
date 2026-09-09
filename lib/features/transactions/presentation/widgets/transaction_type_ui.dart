import 'package:flutter/material.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../../../core/theme/app_theme.dart';

class TransactionTypeUi {
  TransactionTypeUi._();

  static String label(TransactionType type) {
    return switch (type) {
      TransactionType.initialBalance => 'Saldo Awal',
      TransactionType.income => 'Pemasukan',
      TransactionType.expense => 'Pengeluaran',
    };
  }

  static IconData icon(TransactionType type) {
    return switch (type) {
      TransactionType.initialBalance => Icons.account_balance_wallet_outlined,
      TransactionType.income => Icons.south_west,
      TransactionType.expense => Icons.north_east,
    };
  }

  static Color color(TransactionType type) {
    return switch (type) {
      TransactionType.initialBalance => AppColors.secondary,
      TransactionType.income => AppColors.income,
      TransactionType.expense => AppColors.expense,
    };
  }
}