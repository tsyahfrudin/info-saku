import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/monthly_summary_entity.dart';
import 'dashboard_providers.dart';

final totalBalanceProvider = StreamProvider<double>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.watchTotalBalance();
});

final monthlySummaryProvider = StreamProvider<MonthlySummaryEntity>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.watchMonthlySummary(DateTime.now());
});