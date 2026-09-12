import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../../domain/entities/transfer_entity.dart';
import '../providers/transfers_stream_provider.dart';

class TransfersPage extends ConsumerWidget {
  const TransfersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transfersAsync = ref.watch(transfersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: transfersAsync.when(
        loading: () => const SharedLoading(),
        error: (error, _) => SharedErrorView(
          error: error,
          onRetry: () => ref.invalidate(transfersStreamProvider),
        ),
        data: (transfers) {
          if (transfers.isEmpty) {
            return SharedEmptyState(
              icon: Icons.swap_horiz,
              title: 'Belum ada transfer',
              subtitle: 'Pindahkan uang antar akun',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: transfers.length,
            itemBuilder: (context, index) =>
                _TransferTile(transfer: transfers[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah transfer',
        onPressed: () => context.push('/transfers/add'),
        child: const Icon(Icons.add),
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
        title: Text(
          '${transfer.fromAccountName} → ${transfer.toAccountName}',
        ),
        subtitle: Text(date, style: Theme.of(context).textTheme.bodySmall),
        trailing: Text(
          CurrencyFormatter.format(transfer.amount),
          style: const TextStyle(
            color: AppColors.secondary,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        onTap: () =>
            context.push('/transfers/${transfer.id}', extra: transfer),
      ),
    );
  }
}