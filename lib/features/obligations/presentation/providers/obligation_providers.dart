import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../data/datasources/obligation_local_data_source.dart';
import '../../data/repositories/obligation_repository_impl.dart';
import '../../domain/repositories/obligation_repository.dart';
import '../../domain/usecases/refresh_recurring_obligations.dart';

final obligationRepositoryProvider = Provider<ObligationRepository>((ref) {
  final daoSet = ref.watch(daoProvider);
  return ObligationRepositoryImpl(ObligationLocalDataSource(daoSet));
});

final refreshRecurringObligationsProvider =
    Provider<RefreshRecurringObligations>((ref) {
  return RefreshRecurringObligations(
    ref.watch(obligationRepositoryProvider),
    now: DateTime.now,
  );
});
