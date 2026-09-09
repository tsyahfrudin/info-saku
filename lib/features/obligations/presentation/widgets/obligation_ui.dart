import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/obligation_enums.dart';

class ObligationTypeUi {
  ObligationTypeUi._();

  static String label(ObligationType type) {
    return switch (type) {
      ObligationType.bill => 'Tagihan',
      ObligationType.debt => 'Hutang',
      ObligationType.receivable => 'Piutang',
    };
  }

  static IconData icon(ObligationType type) {
    return switch (type) {
      ObligationType.bill => Icons.receipt_long_outlined,
      ObligationType.debt => Icons.arrow_upward,
      ObligationType.receivable => Icons.arrow_downward,
    };
  }

  static Color color(ObligationType type) {
    return switch (type) {
      ObligationType.bill => AppColors.warning,
      ObligationType.debt => AppColors.expense,
      ObligationType.receivable => AppColors.income,
    };
  }
}

class ObligationStatusUi {
  ObligationStatusUi._();

  static String label(ObligationStatus status) {
    return switch (status) {
      ObligationStatus.upcoming => 'Akan Datang',
      ObligationStatus.pending => 'Pending',
      ObligationStatus.paid => 'Dibayar',
      ObligationStatus.overdue => 'Terlambat',
    };
  }

  static IconData icon(ObligationStatus status) {
    return switch (status) {
      ObligationStatus.upcoming => Icons.schedule,
      ObligationStatus.pending => Icons.hourglass_top,
      ObligationStatus.paid => Icons.check_circle,
      ObligationStatus.overdue => Icons.error_outline,
    };
  }

  static Color color(ObligationStatus status) {
    return switch (status) {
      ObligationStatus.upcoming => AppColors.secondary,
      ObligationStatus.pending => AppColors.warning,
      ObligationStatus.paid => AppColors.income,
      ObligationStatus.overdue => AppColors.overdue,
    };
  }
}