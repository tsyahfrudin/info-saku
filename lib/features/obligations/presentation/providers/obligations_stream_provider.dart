import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import '../../domain/entities/obligation_summary.dart';
import '../../domain/services/obligation_summary_service.dart';
import 'obligation_providers.dart';

final obligationsStreamProvider =
    StreamProvider.family<List<ObligationEntity>, ObligationType?>((ref, type) {
  final repository = ref.watch(obligationRepositoryProvider);
  return repository.watchObligations(type: type);
});

/// Ringkasan tagihan & hutang periode bulan berjalan.
final obligationSummaryProvider = Provider<AsyncValue<ObligationSummary>>((ref) {
  final obligationsAsync = ref.watch(obligationsStreamProvider(null));
  return obligationsAsync.whenData(
    (obligations) =>
        const ObligationSummaryService().build(obligations, DateTime.now()),
  );
});

/// Kewajiban terbaru berdasarkan id, reaktif terhadap perubahan database.
final obligationByIdProvider =
    StreamProvider.family<ObligationEntity?, int>((ref, id) {
  final repository = ref.watch(obligationRepositoryProvider);
  return repository
      .watchObligations()
      .map((obligations) => obligations.where((o) => o.id == id).firstOrNull);
});
