import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/transfer_entity.dart';
import '../providers/transfer_providers.dart';

class TransferDetailPage extends ConsumerWidget {
  const TransferDetailPage({
    super.key,
    required this.transfer,
  });

  final TransferEntity transfer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transfer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit transfer',
            onPressed: () {
              context.push(
                '/transfers/edit/${transfer.id}',
                extra: transfer,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus transfer',
            onPressed: () => _confirmDelete(context, ref),
          ),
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
                    backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.swap_horiz,
                      color: AppColors.secondary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${transfer.fromAccountName} → ${transfer.toAccountName}',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.format(transfer.amount),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy').format(transfer.transferDate),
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
                  label: 'Dari',
                  value: transfer.fromAccountName,
                  icon: Icons.call_made,
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Ke',
                  value: transfer.toAccountName,
                  icon: Icons.call_received,
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Tanggal',
                  value: DateFormat('d MMMM yyyy').format(transfer.transferDate),
                  icon: Icons.calendar_today_outlined,
                ),
                if (transfer.note != null) ...[
                  const Divider(height: 1),
                  _InfoRow(
                    label: 'Catatan',
                    value: transfer.note!,
                    icon: Icons.notes,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Transfer hanya memindahkan dana antar akun (bukan pengeluaran).',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
              textAlign: TextAlign.center,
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
        title: const Text('Hapus transfer?'),
        content: Text(
          'Transfer ${transfer.fromAccountName} → ${transfer.toAccountName} '
          'sebesar Rp${transfer.amountFormatted} akan dihapus.',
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

    await ref.read(transferRepositoryProvider).deleteTransfer(transfer.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transfer dihapus')),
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