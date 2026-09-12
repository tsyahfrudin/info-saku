import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transactions_stream_provider.dart';
import '../widgets/transaction_type_ui.dart';

enum _TransactionFilter {
  all('Semua', null),
  income('Pemasukan', TransactionType.income),
  expense('Pengeluaran', TransactionType.expense);

  const _TransactionFilter(this.label, this.type);
  final String label;
  final TransactionType? type;
}

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  var _filter = _TransactionFilter.all;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync =
        ref.watch(transactionsStreamProvider(_filter.type));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Riwayat transfer',
            onPressed: () => context.push('/transfers'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/add'),
        tooltip: 'Tambah transaksi',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<_TransactionFilter>(
              segments: _TransactionFilter.values
                  .map(
                    (f) => ButtonSegment(
                      value: f,
                      label: Text(f.label),
                    ),
                  )
                  .toList(),
              selected: {_filter},
              onSelectionChanged: (selection) {
                setState(() => _filter = selection.first);
              },
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const SharedLoading(),
              error: (error, _) => SharedErrorView(
                error: error,
                onRetry: () => ref.invalidate(transactionsStreamProvider(_filter.type)),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return SharedEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    subtitle: _filter == _TransactionFilter.all
                        ? 'Tambahkan pemasukan atau pengeluaran pertama kamu'
                        : 'Belum ada data untuk filter ini',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _TransactionTile(transaction: transaction);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.transaction});

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = TransactionTypeUi.color(transaction.type);
    final date = DateFormat('d MMM yyyy').format(transaction.transactionDate);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(TransactionTypeUi.icon(transaction.type), color: color, size: 20),
        ),
        title: Text(transaction.categoryName ?? transaction.typeLabel),
        subtitle: Text(
          '${transaction.accountName} · $date',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Text(
          '${transaction.isIncome || transaction.isInitialBalance ? '+' : '-'}Rp ${_format(transaction.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        onTap: () => context.push('/transactions/${transaction.id}', extra: transaction),
      ),
    );
  }
}

String _format(double value) {
  return NumberFormat.currency(
    locale: 'id',
    symbol: '',
    decimalDigits: value == value.roundToDouble() ? 0 : 2,
  ).format(value).trim();
}