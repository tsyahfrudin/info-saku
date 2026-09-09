import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../data/datasources/obligation_local_data_source.dart';
import '../../data/repositories/obligation_repository_impl.dart';
import '../../domain/repositories/obligation_repository.dart';

final obligationRepositoryProvider = Provider<ObligationRepository>((ref) {
  final daoSet = ref.watch(daoProvider);
  return ObligationRepositoryImpl(ObligationLocalDataSource(daoSet));
});