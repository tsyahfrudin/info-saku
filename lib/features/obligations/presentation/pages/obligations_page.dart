import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/notification/notification_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/status_widgets.dart';
import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import '../providers/obligation_providers.dart';
import '../providers/obligations_stream_provider.dart';
import '../widgets/obligation_ui.dart';

enum _ObligationFilter {
  all('Semua', null),
  bill('Tagihan', ObligationType.bill),
  debt('Hutang', ObligationType.debt),
  receivable('Piutang', ObligationType.receivable);

  const _ObligationFilter(this.label, this.type);
  final String label;
  final ObligationType? type;
}

class ObligationsPage extends ConsumerStatefulWidget {
  const ObligationsPage({super.key});

  @override
  ConsumerState<ObligationsPage> createState() => _ObligationsPageState();
}

class _ObligationsPageState extends ConsumerState<ObligationsPage> {
  var _filter = _ObligationFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(refreshRecurringObligationsProvider)();
      if (mounted) {
        unawaited(ref.read(reminderCoordinatorProvider).syncAll());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final obligationsAsync =
        ref.watch(obligationsStreamProvider(_filter.type));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tagihan & Kewajiban'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/obligations/add'),
        tooltip: 'Tambah kewajiban',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const _ObligationSummaryCard(),
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: SegmentedButton<_ObligationFilter>(
                segments: _ObligationFilter.values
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
          ),
          Expanded(
            child: obligationsAsync.when(
              loading: () => const SharedLoading(),
              error: (error, _) => SharedErrorView(
                error: error,
                onRetry: () => ref.invalidate(obligationsStreamProvider(_filter.type)),
              ),
              data: (obligations) {
                if (obligations.isEmpty) {
                  return SharedEmptyState(
                    icon: Icons.event_note,
                    title: 'Belum ada kewajiban',
                    subtitle: 'Catat tagihan, hutang, atau piutang',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24, top: 4),
                  itemCount: obligations.length,
                  itemBuilder: (context, index) =>
                      _ObligationTile(obligation: obligations[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ObligationSummaryCard extends ConsumerWidget {
  const _ObligationSummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(obligationSummaryProvider);

    return summaryAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: LinearProgressIndicator(),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text('Gagal memuat ringkasan: $error'),
      ),
      data: (summary) => Card(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Periode ${DateFormat('MMMM yyyy').format(summary.period)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _SummaryStat(
                      label: 'Total',
                      value: summary.total,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryStat(
                      label: 'Sudah Terbayar',
                      value: summary.paid,
                      color: AppColors.income,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SummaryStat(
                      label: 'Belum Dibayar',
                      value: summary.unpaid,
                      color: AppColors.expense,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            'Rp ${_format(value)}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ObligationTile extends ConsumerWidget {
  const _ObligationTile({required this.obligation});

  final ObligationEntity obligation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeColor = ObligationTypeUi.color(obligation.type);
    final status = obligation.effectiveStatus;
    final statusColor = ObligationStatusUi.color(status);
    final dueText = obligation.dueDate == null
        ? 'Tanpa jatuh tempo'
        : 'Jatuh tempo: ${DateFormat('d MMM yyyy').format(obligation.dueDate!)}';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: typeColor.withValues(alpha: 0.4)),
        ),
        leading: CircleAvatar(
          backgroundColor: typeColor.withValues(alpha: 0.15),
          child: Icon(ObligationTypeUi.icon(obligation.type), color: typeColor),
        ),
        title: Text(obligation.name),
        subtitle: Text(dueText, style: Theme.of(context).textTheme.bodySmall),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${obligation.isReceivable ? '+' : '-'}Rp ${_format(obligation.amount)}',
              style: TextStyle(
                color: typeColor,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            _StatusChip(status: status, color: statusColor),
          ],
        ),
        onTap: () => context.push('/obligations/${obligation.id}', extra: obligation),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status, required this.color});

  final ObligationStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ObligationStatusUi.icon(status), size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            ObligationStatusUi.label(status),
            style: TextStyle(fontSize: 11, color: color),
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