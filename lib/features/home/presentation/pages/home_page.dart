import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../accounts/domain/entities/account_entity.dart';
import '../../../accounts/presentation/providers/accounts_stream_provider.dart';
import '../../../accounts/presentation/widgets/account_type_ui.dart';
import '../../../obligations/domain/entities/obligation_entity.dart';
import '../../../obligations/presentation/providers/obligations_stream_provider.dart';
import '../../../obligations/presentation/widgets/obligation_ui.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/providers/ledger_provider.dart';
import '../../../transactions/presentation/widgets/transaction_type_ui.dart';
import '../../../transfers/domain/entities/transfer_entity.dart';
import '../../../dashboard/presentation/providers/dashboard_stream_providers.dart';
import '../../../../shared/widgets/status_widgets.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            style: const TextStyle(fontWeight: FontWeight.bold),
            children: [
              const TextSpan(
                text: 'Info',
                style: TextStyle(color: Colors.black),
              ),
              TextSpan(text: 'Saku', style: TextStyle(color: AppColors.primary)),
            ],
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: ClipOval(
            child: Image.asset('assets/infosaku-icon.png', fit: BoxFit.cover),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/add'),
        tooltip: 'Tambah transaksi',
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const _BalanceCard(),
          const SizedBox(height: 16),
          const _MonthlySummaryCard(),
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'Akun Saya',
            actionLabel: 'Kelola',
            onPressed: () => context.push('/accounts'),
          ),
          const _AccountList(),
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'Tagihan Terdekat',
            actionLabel: 'Kelola',
            onPressed: () => context.push('/obligations'),
          ),
          const _UpcomingObligations(),
          const SizedBox(height: 16),
          _SectionHeader(
            title: 'Transaksi Terakhir',
            actionLabel: 'Lihat semua',
            onPressed: () => context.push('/transactions'),
          ),
          const _RecentTransactions(),
        ],
      ),
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(totalBalanceProvider);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF4C7A37)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Saldo',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 16,
                ),
          ),
          const SizedBox(height: 8),
          balanceAsync.when(
            loading: () => const SizedBox(
              height: 32,
              width: 32,
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (error, _) => Text(
              'Error: $error',
              style: const TextStyle(color: Colors.white),
            ),
            data: (balance) => Text(
              'Rp ${_format(balance)}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlySummaryCard extends ConsumerWidget {
  const _MonthlySummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final month = DateFormat('MMMM yyyy').format(DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: Theme.of(context).textTheme.titleMedium,
                children: [
                  const TextSpan(text: 'Ringkasan '),
                  TextSpan(
                    text: month,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            summaryAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Text('Error: $error'),
              data: (summary) => Row(
                children: [
                  Expanded(
                    child: _SummaryItem(
                      label: 'Pemasukan',
                      value: summary.income,
                      color: AppColors.income,
                      icon: Icons.south_west,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryItem(
                      label: 'Pengeluaran',
                      value: summary.expense,
                      color: AppColors.expense,
                      icon: Icons.north_east,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Rp ${_format(value)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountList extends ConsumerStatefulWidget {
  const _AccountList();

  @override
  ConsumerState<_AccountList> createState() => _AccountListState();
}

class _AccountListState extends ConsumerState<_AccountList> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsStreamProvider);

    return accountsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: SharedLoading(),
      ),
      error: (error, _) =>
          SharedErrorView(error: error, onRetry: () => ref.invalidate(accountsStreamProvider)),
      data: (accounts) {
        if (accounts.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SharedEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Belum ada akun',
              subtitle: 'Tambahkan akun untuk mulai mencatat',
            ),
          );
        }
        final visible = _showAll ? accounts : [accounts.first];
        return Column(
          children: [
            ...visible.map((account) => _AccountTile(account: account)),
            if (accounts.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _showAll = !_showAll),
                    icon: Icon(
                      _showAll ? Icons.expand_less : Icons.expand_more,
                    ),
                    label: Text(
                      _showAll
                          ? 'Sembunyikan'
                          : 'Lihat semua (${accounts.length - 1} lainnya)',
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile({required this.account});

  final AccountEntity account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
          child: Icon(
            AccountTypeUi.icon(account.type),
            color: AppColors.secondary,
            size: 20,
          ),
        ),
        title: Text(account.name),
        subtitle: Text(AccountTypeUi.label(account.type)),
        trailing: Text(
          'Rp ${_format(account.balance)}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
    );
  }
}

class _UpcomingObligations extends ConsumerWidget {
  const _UpcomingObligations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final obligationsAsync = ref.watch(obligationsStreamProvider(null));

    return obligationsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: SharedLoading(),
      ),
      error: (error, _) =>
          SharedErrorView(error: error, onRetry: () => ref.invalidate(obligationsStreamProvider(null))),
      data: (obligations) {
        final upcoming = obligations
            .where((o) => !o.isPaid)
            .toList()
          ..sort((a, b) {
            final da = a.dueDate;
            final db = b.dueDate;
            if (da == null) return 1;
            if (db == null) return -1;
            return da.compareTo(db);
          });
        if (upcoming.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          children: upcoming
              .take(3)
              .map((obligation) => _ObligationTile(obligation: obligation))
              .toList(),
        );
      },
    );
  }
}

class _ObligationTile extends ConsumerWidget {
  const _ObligationTile({required this.obligation});

  final ObligationEntity obligation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = ObligationTypeUi.color(obligation.type);
    final statusColor = ObligationStatusUi.color(obligation.effectiveStatus);
    final dueText = obligation.dueDate == null
        ? 'Tanpa jatuh tempo'
        : 'Jatuh tempo ${DateFormat('d MMM').format(obligation.dueDate!)}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(ObligationTypeUi.icon(obligation.type), color: color),
        ),
        title: Text(obligation.name),
        subtitle: Text(
          dueText,
          style: TextStyle(
            color: statusColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Text(
          '${obligation.isReceivable ? '+' : '-'}Rp ${_format(obligation.amount)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        onTap: () => context.push('/obligations/${obligation.id}', extra: obligation),
      ),
    );
  }
}

class _RecentTransactions extends ConsumerWidget {
  const _RecentTransactions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const filter = LedgerFilter();
    final ledgerAsync = ref.watch(ledgerProvider(filter));

    return ledgerAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: SharedLoading(),
      ),
      error: (error, _) =>
          SharedErrorView(error: error, onRetry: () => ref.invalidate(ledgerProvider(filter))),
      data: (entries) {
        if (entries.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SharedEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada transaksi',
            ),
          );
        }
        final recent = entries.take(5).toList();
        return Column(
          children: recent.map((entry) {
            if (entry.isTransfer) {
              return _RecentTransferTile(transfer: entry.transfer!);
            }
            return _RecentTile(transaction: entry.transaction!);
          }).toList(),
        );
      },
    );
  }
}

class _RecentTile extends ConsumerWidget {
  const _RecentTile({required this.transaction});

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = TransactionTypeUi.color(transaction.type);
    final date = DateFormat('d MMM').format(transaction.transactionDate);
    final title =
        (transaction.note != null && transaction.note!.trim().isNotEmpty)
            ? transaction.note!
            : (transaction.categoryName ?? transaction.typeLabel);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(
            TransactionTypeUi.icon(transaction.type),
            color: color,
            size: 20,
          ),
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

class _RecentTransferTile extends ConsumerWidget {
  const _RecentTransferTile({required this.transfer});

  final TransferEntity transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = DateFormat('d MMM').format(transfer.transferDate);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
          child: const Icon(
            Icons.swap_horiz,
            color: AppColors.secondary,
            size: 20,
          ),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onPressed,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          TextButton(
            onPressed: onPressed,
            child: Text(actionLabel),
          ),
        ],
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