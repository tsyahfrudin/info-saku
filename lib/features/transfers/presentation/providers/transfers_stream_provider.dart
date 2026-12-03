import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/transfer_entity.dart';
import 'transfer_providers.dart';

class TransferFilter {
  const TransferFilter({
    this.accountId,
    this.year,
    this.month,
  });

  final int? accountId;
  final int? year;
  final int? month;

  @override
  bool operator ==(Object other) {
    return other is TransferFilter &&
        other.accountId == accountId &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(accountId, year, month);
}

final transfersStreamProvider =
    StreamProvider.family<List<TransferEntity>, TransferFilter>((ref, filter) {
  final repository = ref.watch(transferRepositoryProvider);
  return repository.watchTransfers(
    accountId: filter.accountId,
    year: filter.year,
    month: filter.month,
  );
});
