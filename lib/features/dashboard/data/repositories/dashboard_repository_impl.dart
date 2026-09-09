import '../../domain/entities/monthly_summary_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_local_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._dataSource);

  final DashboardLocalDataSource _dataSource;

  @override
  Stream<double> watchTotalBalance() => _dataSource.watchTotalBalance();

  @override
  Stream<MonthlySummaryEntity> watchMonthlySummary(DateTime month) {
    return _dataSource.watchMonthlySummary(month).map(
          (summary) => MonthlySummaryEntity(
            income: summary.income,
            expense: summary.expense,
          ),
        );
  }
}