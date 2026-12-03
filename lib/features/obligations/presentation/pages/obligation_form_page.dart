import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../core/notification/notification_providers.dart';
import '../../domain/entities/obligation_entity.dart';
import '../../domain/entities/obligation_enums.dart';
import '../providers/obligation_providers.dart';
import '../widgets/obligation_ui.dart';

class ObligationFormPage extends ConsumerStatefulWidget {
  const ObligationFormPage({
    super.key,
    this.obligation,
  });

  final ObligationEntity? obligation;

  bool get isEditing => obligation != null;

  @override
  ConsumerState<ObligationFormPage> createState() => _ObligationFormPageState();
}

class _ObligationFormPageState extends ConsumerState<ObligationFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _reminderController;
  late final TextEditingController _noteController;
  late ObligationType _type;
  late ObligationRepeat _repeat;
  DateTime? _dueDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final obligation = widget.obligation;
    _type = obligation?.type ?? ObligationType.bill;
    _repeat = obligation?.repeatType ?? ObligationRepeat.none;
    _dueDate = obligation?.dueDate;
    _nameController = TextEditingController(text: obligation?.name ?? '');
    _amountController = TextEditingController(
      text: obligation == null
          ? ''
          : (obligation.amount == obligation.amount.roundToDouble()
              ? obligation.amount.toStringAsFixed(0)
              : obligation.amount.toStringAsFixed(2)),
    );
    _reminderController = TextEditingController(
      text: obligation == null || obligation.reminderDays == 0
          ? ''
          : obligation.reminderDays.toString(),
    );
    _noteController = TextEditingController(text: obligation?.note ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _reminderController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final repository = ref.read(obligationRepositoryProvider);
    final amount = double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;
    final reminderDays =
        int.tryParse(_reminderController.text.replaceAll('.', '')) ?? 0;

    try {
      if (widget.isEditing) {
        await repository.updateObligation(
          id: widget.obligation!.id,
          type: _type,
          name: _nameController.text.trim(),
          amount: amount,
          dueDate: _dueDate,
          reminderDays: reminderDays,
          repeatType: _repeat,
          status: widget.obligation!.status,
          lastRolloverPeriod: widget.obligation!.lastRolloverPeriod,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
      } else {
        await repository.createObligation(
          type: _type,
          name: _nameController.text.trim(),
          amount: amount,
          dueDate: _dueDate,
          reminderDays: reminderDays,
          repeatType: _repeat,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
      }
      unawaited(ref.read(reminderCoordinatorProvider).syncAll());
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan kewajiban: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? 'Edit Kewajiban' : 'Tambah Kewajiban',
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _isSaving ? null : _save,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.isEditing ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama',
                hintText: 'Contoh: Listrik, Token, Cicilan Motor',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ObligationType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Jenis',
                border: OutlineInputBorder(),
              ),
              items: ObligationType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(ObligationTypeUi.icon(type), size: 18),
                          const SizedBox(width: 8),
                          Text(ObligationTypeUi.label(type)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (type) {
                if (type != null) setState(() => _type = type);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                if (amount == null || amount <= 0) {
                  return 'Nominal wajib diisi (lebih dari 0)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDueDate,
              icon: const Icon(Icons.event),
              label: Text(
                _dueDate == null
                    ? 'Jatuh tempo (opsional)'
                    : 'Jatuh tempo: '
                        '${DateFormat('d MMMM yyyy').format(_dueDate!)}',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reminderController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Reminder (hari sebelum jatuh tempo)',
                hintText: 'Contoh: 3',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ObligationRepeat>(
              initialValue: _repeat,
              decoration: const InputDecoration(
                labelText: 'Ulangi',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: ObligationRepeat.none,
                  child: Text('Tidak berulang'),
                ),
                DropdownMenuItem(
                  value: ObligationRepeat.monthly,
                  child: Text('Bulanan'),
                ),
                DropdownMenuItem(
                  value: ObligationRepeat.yearly,
                  child: Text('Tahunan'),
                ),
              ],
              onChanged: (repeat) {
                if (repeat != null) setState(() => _repeat = repeat);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan',
                hintText: 'Opsional',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}