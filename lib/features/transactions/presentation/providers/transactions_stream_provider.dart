import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/transaction_entity.dart';
import 'transaction_providers.dart';

class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.accountId,
    this.year,
    this.month,
  });

  final TransactionType? type;
  final int? accountId;
  final int? year;
  final int? month;

  TransactionFilter copyWith({
    TransactionType? type,
    bool clearType = false,
    int? accountId,
    bool clearAccount = false,
    int? year,
    bool clearYear = false,
    int? month,
    bool clearMonth = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : (type ?? this.type),
      accountId: clearAccount ? null : (accountId ?? this.accountId),
      year: clearYear ? null : (year ?? this.year),
      month: clearMonth ? null : (month ?? this.month),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionFilter &&
        other.type == type &&
        other.accountId == accountId &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(type, accountId, year, month);
}

final transactionsStreamProvider =
    StreamProvider.family<List<TransactionEntity>, TransactionFilter>(
        (ref, filter) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactions(
    type: filter.type,
    accountId: filter.accountId,
    year: filter.year,
    month: filter.month,
  );
});