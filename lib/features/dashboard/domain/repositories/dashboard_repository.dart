import '../entities/monthly_summary_entity.dart';

abstract class DashboardRepository {
  Stream<double> watchTotalBalance();

  Stream<MonthlySummaryEntity> watchMonthlySummary(DateTime month);
}