import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/backup/backup_providers.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/status_widgets.dart';

class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(backupHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Buat Backup',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Seluruh data diekspor ke file JSON dan disimpan di perangkat / dibagikan.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _export(context, ref),
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Buat Backup'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Restore',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pilih file backup JSON. Seluruh data saat ini akan diganti.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => _import(context, ref),
                    icon: const Icon(Icons.restore),
                    label: const Text('Pilih File & Restore'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Riwayat Backup',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          historyAsync.when(
            loading: () => const SharedLoading(),
            error: (error, _) =>
                SharedErrorView(error: error, onRetry: () => ref.invalidate(backupHistoryProvider)),
            data: (history) {
              if (history.isEmpty) {
                return SharedEmptyState(
                  icon: Icons.backup_outlined,
                  title: 'Belum ada backup',
                  subtitle: 'Buat backup pertama kamu dari tombol di atas',
                );
              }
              return Column(
                children: history
                    .map((row) => _HistoryTile(
                          filename: row.filename,
                          size: row.size,
                          createdAt: row.createdAt,
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final service = ref.read(backupServiceProvider);
      final backup = await service.createBackup();

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}${Platform.pathSeparator}${backup.filename}');
      await file.writeAsBytes(backup.bytes);

      // Riwayat dicatat lewat dao langsung.
      final daos = ref.read(daoProvider);
      await daos.backupHistory.insert(
        BackupHistoryCompanion(
          filename: Value(backup.filename),
          size: Value(backup.size),
          createdAt: Value(DateTime.now()),
        ),
      );

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Backup InfoSaku',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup berhasil dibuat')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat backup: $e')),
        );
      }
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result.isEmpty || result.single.path == null) return;

      final file = File(result.single.path!);
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('File bukan backup JSON yang valid');
      }
      if (!context.mounted) return;

      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Restore data?'),
          content: const Text(
            'Seluruh data saat ini akan diganti dengan isi file backup. '
            'Tindakan ini tidak dapat dibatalkan.',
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
              child: const Text('Restore'),
            ),
          ],
        ),
      );
      if (confirm != true) return;

      final service = ref.read(backupServiceProvider);
      final resultData = await service.restoreFromJson(decoded);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restore berhasil (${resultData.total} data dipulihkan)',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal restore: $e')),
        );
      }
    }
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.filename,
    required this.size,
    required this.createdAt,
  });

  final String filename;
  final int size;
  final DateTime createdAt;

  @override
  Widget build(BuildContext context) {
    final formattedSize = size >= 1024
        ? '${(size / 1024).toStringAsFixed(1)} KB'
        : '$size B';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.description_outlined,
            color: AppColors.secondary),
        title: Text(filename),
        subtitle: Text(
          '${DateFormat('d MMM yyyy HH:mm').format(createdAt)} · $formattedSize',
        ),
      ),
    );
  }
}