import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../../transfers/domain/entities/transfer_entity.dart';
import '../../../transfers/presentation/providers/transfers_stream_provider.dart';
import '../../domain/entities/ledger_entry.dart';
import '../../domain/entities/transaction_entity.dart';
import 'transactions_stream_provider.dart';

enum LedgerFilterMode { all, income, expense, transfer }

class LedgerFilter {
  const LedgerFilter({
    this.mode = LedgerFilterMode.all,
    this.accountId,
    this.year,
    this.month,
  });

  final LedgerFilterMode mode;
  final int? accountId;
  final int? year;
  final int? month;

  @override
  bool operator ==(Object other) {
    return other is LedgerFilter &&
        other.mode == mode &&
        other.accountId == accountId &&
        other.year == year &&
        other.month == month;
  }

  @override
  int get hashCode => Object.hash(mode, accountId, year, month);
}

final ledgerProvider =
    Provider.family<AsyncValue<List<LedgerEntry>>, LedgerFilter>((ref, filter) {
  final transactionsAsync = ref.watch(
    transactionsStreamProvider(
      TransactionFilter(
        type: switch (filter.mode) {
          LedgerFilterMode.income => TransactionType.income,
          LedgerFilterMode.expense => TransactionType.expense,
          _ => null,
        },
        accountId: filter.accountId,
        year: filter.year,
        month: filter.month,
      ),
    ),
  );

  if (filter.mode != LedgerFilterMode.all) {
    if (filter.mode == LedgerFilterMode.transfer) {
      final transfersAsync = ref.watch(
        transfersStreamProvider(
          TransferFilter(
            accountId: filter.accountId,
            year: filter.year,
            month: filter.month,
          ),
        ),
      );
      return transfersAsync.whenData(
        (transfers) => transfers.map(LedgerEntry.transfer).toList(),
      );
    }
    return transactionsAsync.whenData(
      (transactions) => transactions.map(LedgerEntry.transaction).toList(),
    );
  }

  final transfersAsync = ref.watch(
    transfersStreamProvider(
      TransferFilter(
        accountId: filter.accountId,
        year: filter.year,
        month: filter.month,
      ),
    ),
  );
  return _combine(transactionsAsync, transfersAsync);
});

AsyncValue<List<LedgerEntry>> _combine(
  AsyncValue<List<TransactionEntity>> transactionsAsync,
  AsyncValue<List<TransferEntity>> transfersAsync,
) {
  if (transactionsAsync is AsyncError) {
    return AsyncError(
      transactionsAsync.error!,
      transactionsAsync.stackTrace ?? StackTrace.current,
    );
  }
  if (transfersAsync is AsyncError) {
    return AsyncError(
      transfersAsync.error!,
      transfersAsync.stackTrace ?? StackTrace.current,
    );
  }
  if (transactionsAsync is AsyncLoading || transfersAsync is AsyncLoading) {
    return const AsyncLoading();
  }

  final entries = <LedgerEntry>[
    ...(transactionsAsync.valueOrNull ?? const <TransactionEntity>[])
        .map(LedgerEntry.transaction),
    ...(transfersAsync.valueOrNull ?? const <TransferEntity>[])
        .map(LedgerEntry.transfer),
  ]..sort((a, b) => b.date.compareTo(a.date));

  return AsyncData(entries);
}
