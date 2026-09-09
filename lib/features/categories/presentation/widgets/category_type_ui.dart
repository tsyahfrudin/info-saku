import 'package:flutter/material.dart';

import '../../../../core/database/enums/account_type.dart';

class CategoryTypeUi {
  CategoryTypeUi._();

  static String label(CategoryType type) {
    return switch (type) {
      CategoryType.income => 'Pemasukan',
      CategoryType.expense => 'Pengeluaran',
    };
  }

  static IconData icon(CategoryType type) {
    return switch (type) {
      CategoryType.income => Icons.south_west,
      CategoryType.expense => Icons.north_east,
    };
  }
}