import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_type_ui.dart';

class TransactionDetailPage extends ConsumerWidget {
  const TransactionDetailPage({
    super.key,
    required this.transaction,
  });

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = TransactionTypeUi.color(transaction.type);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        actions: [
          if (!transaction.isInitialBalance) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit transaksi',
              onPressed: () {
                context.push(
                  '/transactions/edit/${transaction.id}',
                  extra: transaction,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus transaksi',
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(TransactionTypeUi.icon(transaction.type), color: color, size: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transaction.categoryName ?? transaction.typeLabel,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${transaction.isIncome || transaction.isInitialBalance ? '+' : '-'}${CurrencyFormatter.format(transaction.amount)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${transaction.typeLabel} · '
                    '${DateFormat('EEEE, d MMMM yyyy').format(transaction.transactionDate)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _InfoRow(
                  label: 'Akun',
                  value: transaction.accountName,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Jenis',
                  value: transaction.typeLabel,
                  icon: TransactionTypeUi.icon(transaction.type),
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Kategori',
                  value: transaction.categoryName ?? '-',
                  icon: TransactionTypeUi.icon(transaction.type),
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Tanggal',
                  value: DateFormat('d MMMM yyyy')
                      .format(transaction.transactionDate),
                  icon: Icons.calendar_today_outlined,
                ),
                if (transaction.note != null) ...[
                  const Divider(height: 1),
                  _InfoRow(
                    label: 'Catatan',
                    value: transaction.note!,
                    icon: Icons.notes,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text(
          'Transaksi "${transaction.categoryName ?? transaction.typeLabel}" '
          'sebesar ${transaction.amountFormatted} akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.expense,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    await ref
        .read(transactionRepositoryProvider)
        .deleteTransaction(transaction.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaksi dihapus')),
      );
      context.pop();
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.secondary),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(
        value,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}