import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import 'obligation_providers.dart';

final obligationsStreamProvider =
    StreamProvider.family<List<ObligationEntity>, ObligationType?>((ref, type) {
  final repository = ref.watch(obligationRepositoryProvider);
  return repository.watchObligations(type: type);
});