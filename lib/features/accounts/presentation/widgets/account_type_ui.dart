import 'package:flutter/material.dart';

import '../../../../core/database/enums/account_type.dart';

class AccountTypeUi {
  AccountTypeUi._();

  static String label(AccountType type) {
    switch (type) {
      case AccountType.bank:
        return 'Bank';
      case AccountType.ewallet:
        return 'E-wallet';
      case AccountType.cash:
        return 'Cash';
      case AccountType.saving:
        return 'Tabungan';
    }
  }

  static IconData icon(AccountType type) {
    switch (type) {
      case AccountType.bank:
        return Icons.account_balance;
      case AccountType.ewallet:
        return Icons.account_balance_wallet;
      case AccountType.cash:
        return Icons.payments;
      case AccountType.saving:
        return Icons.savings;
    }
  }

  static List<AccountType> get all => AccountType.values;
}