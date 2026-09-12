import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../../../accounts/presentation/providers/accounts_stream_provider.dart';
import '../../../accounts/presentation/widgets/account_type_ui.dart';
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
  var _typeFilter = _TransactionFilter.all;
  late int _year;
  late int _month;
  int? _accountId;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
  }

  TransactionFilter get _filter => TransactionFilter(
        type: _typeFilter.type,
        accountId: _accountId,
        year: _year,
        month: _month,
      );

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsStreamProvider(_filter));
    final accountsAsync = ref.watch(accountsStreamProvider);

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
              selected: {_typeFilter},
              onSelectionChanged: (selection) {
                setState(() => _typeFilter = selection.first);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _month,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Bulan',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: List.generate(12, (index) {
                      final month = index + 1;
                      return DropdownMenuItem(
                        value: month,
                        child: Text(
                          DateFormat('MMMM').format(DateTime(2000, month)),
                        ),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _month = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _year,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Tahun',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: _yearOptions()
                        .map(
                          (year) => DropdownMenuItem(
                            value: year,
                            child: Text('$year'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _year = value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: accountsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text('Gagal memuat akun: $error'),
              data: (accounts) => DropdownButtonFormField<int?>(
                initialValue: _accountId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Akun',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Semua Akun'),
                  ),
                  ...accounts.map(
                    (account) => DropdownMenuItem<int?>(
                      value: account.id,
                      child: Row(
                        children: [
                          Icon(
                            AccountTypeUi.icon(account.type),
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(account.name)),
                        ],
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _accountId = value);
                },
              ),
            ),
          ),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const SharedLoading(),
              error: (error, _) => SharedErrorView(
                error: error,
                onRetry: () => ref.invalidate(transactionsStreamProvider(_filter)),
              ),
              data: (transactions) {
                if (transactions.isEmpty) {
                  return SharedEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    subtitle: _typeFilter == _TransactionFilter.all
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

  List<int> _yearOptions() {
    final current = DateTime.now().year;
    return List.generate(6, (index) => current - 5 + index + 1);
  }
}

class _TransactionTile extends ConsumerWidget {
  const _TransactionTile({required this.transaction});

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = TransactionTypeUi.color(transaction.type);
    final date = DateFormat('d MMM yyyy').format(transaction.transactionDate);
    final title =
        (transaction.note != null && transaction.note!.trim().isNotEmpty)
            ? transaction.note!
            : (transaction.categoryName ?? transaction.typeLabel);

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
        title: Text(title),
        subtitle: Text(
          '${transaction.accountName} · ${transaction.typeLabel} · $date',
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