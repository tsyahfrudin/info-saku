import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/transaction_entity.dart';
import 'transaction_providers.dart';

final transactionsStreamProvider =
    StreamProvider.family<List<TransactionEntity>, TransactionType?>((ref, type) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactions(type: type);
});