import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../../../accounts/presentation/providers/accounts_stream_provider.dart';
import '../../../accounts/presentation/widgets/account_type_ui.dart';
import '../../../transfers/domain/entities/transfer_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/ledger_provider.dart';
import '../widgets/transaction_type_ui.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  var _mode = LedgerFilterMode.all;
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

  LedgerFilter get _filter => LedgerFilter(
        mode: _mode,
        accountId: _accountId,
        year: _year,
        month: _month,
      );

  @override
  Widget build(BuildContext context) {
    final ledgerAsync = ref.watch(ledgerProvider(_filter));
    final accountsAsync = ref.watch(accountsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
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
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<LedgerFilterMode>(
                  segments: LedgerFilterMode.values
                      .map(
                        (mode) => ButtonSegment(
                          value: mode,
                          label: Text(_modeLabel(mode)),
                        ),
                      )
                      .toList(),
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() => _mode = selection.first);
                  },
                ),
              ),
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
            child: ledgerAsync.when(
              loading: () => const SharedLoading(),
              error: (error, _) => SharedErrorView(
                error: error,
                onRetry: () => ref.invalidate(ledgerProvider(_filter)),
              ),
              data: (entries) {
                if (entries.isEmpty) {
                  return SharedEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    subtitle: _mode == LedgerFilterMode.all
                        ? 'Tambahkan pemasukan, pengeluaran, atau transfer pertama kamu'
                        : 'Belum ada data untuk filter ini',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    if (entry.isTransfer) {
                      return _TransferTile(transfer: entry.transfer!);
                    }
                    return _TransactionTile(transaction: entry.transaction!);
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

String _modeLabel(LedgerFilterMode mode) {
  return switch (mode) {
    LedgerFilterMode.all => 'Semua',
    LedgerFilterMode.income => 'Pemasukan',
    LedgerFilterMode.expense => 'Pengeluaran',
    LedgerFilterMode.transfer => 'Transfer',
  };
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

class _TransferTile extends ConsumerWidget {
  const _TransferTile({required this.transfer});

  final TransferEntity transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = DateFormat('d MMM yyyy').format(transfer.transferDate);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.secondary.withValues(alpha: 0.4)),
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
          child: const Icon(Icons.swap_horiz, color: AppColors.secondary),
        ),
        title: Text('${transfer.fromAccountName} → ${transfer.toAccountName}'),
        subtitle: Text(
          'Transfer · $date',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Text(
          'Rp ${_format(transfer.amount)}',
          style: const TextStyle(
            color: AppColors.secondary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        onTap: () => context.push('/transfers/${transfer.id}', extra: transfer),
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
