import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/notification/notification_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import '../providers/obligation_providers.dart';
import '../widgets/obligation_ui.dart';

class ObligationDetailPage extends ConsumerWidget {
  const ObligationDetailPage({
    super.key,
    required this.obligation,
  });

  final ObligationEntity obligation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeColor = ObligationTypeUi.color(obligation.type);
    final status = obligation.effectiveStatus;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kewajiban'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit kewajiban',
            onPressed: () {
              context.push(
                '/obligations/edit/${obligation.id}',
                extra: obligation,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Hapus kewajiban',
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
                    backgroundColor: typeColor.withValues(alpha: 0.15),
                    child: Icon(
                      ObligationTypeUi.icon(obligation.type),
                      color: typeColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    obligation.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${obligation.isReceivable ? '+' : '-'}${CurrencyFormatter.format(obligation.amount)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: typeColor,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    avatar: Icon(
                      ObligationStatusUi.icon(status),
                      size: 16,
                      color: ObligationStatusUi.color(status),
                    ),
                    label: Text(ObligationStatusUi.label(status)),
                    labelStyle: TextStyle(
                      color: ObligationStatusUi.color(status),
                    ),
                    side: BorderSide(
                      color: ObligationStatusUi.color(status).withValues(
                        alpha: 0.5,
                      ),
                    ),
                    backgroundColor: ObligationStatusUi.color(status).withValues(
                      alpha: 0.1,
                    ),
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
                  label: 'Jenis',
                  value: ObligationTypeUi.label(obligation.type),
                  icon: ObligationTypeUi.icon(obligation.type),
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Jatuh tempo',
                  value: obligation.dueDate == null
                      ? 'Tidak ada'
                      : DateFormat('EEEE, d MMMM yyyy')
                          .format(obligation.dueDate!),
                  icon: Icons.event,
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Reminder',
                  value: obligation.reminderDays > 0
                      ? 'H-${obligation.reminderDays}'
                      : 'Tidak ada',
                  icon: Icons.notifications_outlined,
                ),
                const Divider(height: 1),
                _InfoRow(
                  label: 'Ulangi',
                  value: _repeatLabel(obligation.repeatType),
                  icon: Icons.repeat,
                ),
                if (obligation.note != null && obligation.note!.isNotEmpty) ...[
                  const Divider(height: 1),
                  _InfoRow(
                    label: 'Catatan',
                    value: obligation.note!,
                    icon: Icons.notes,
                  ),
                ],
              ],
            ),
          ),
          if (!obligation.isPaid) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                await ref
                    .read(obligationRepositoryProvider)
                    .markPaid(obligation.id);
                unawaited(ref.read(reminderCoordinatorProvider).syncAll());
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kewajiban ditandai dibayar')),
                  );
                }
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Tandai Dibayar'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _repeatLabel(ObligationRepeat repeat) {
    return switch (repeat) {
      ObligationRepeat.none => 'Tidak berulang',
      ObligationRepeat.monthly => 'Bulanan',
      ObligationRepeat.yearly => 'Tahunan',
    };
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus kewajiban?'),
        content: Text('"${obligation.name}" akan dihapus.'),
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

    await ref.read(obligationRepositoryProvider).deleteObligation(obligation.id);
    unawaited(ref.read(reminderCoordinatorProvider).syncAll());
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kewajiban dihapus')),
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