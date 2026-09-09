import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../accounts/domain/entities/account_entity.dart';
import '../../../accounts/presentation/providers/accounts_stream_provider.dart';
import '../../domain/entities/transfer_entity.dart';
import '../providers/transfer_providers.dart';

class TransferFormPage extends ConsumerStatefulWidget {
  const TransferFormPage({
    super.key,
    this.transfer,
  });

  final TransferEntity? transfer;

  bool get isEditing => transfer != null;

  @override
  ConsumerState<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends ConsumerState<TransferFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late AccountEntity? _from;
  late AccountEntity? _to;
  late DateTime _date;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final transfer = widget.transfer;
    _from = null;
    _to = null;
    _amountController = TextEditingController(
      text: transfer == null
          ? ''
          : (transfer.amount == transfer.amount.roundToDouble()
              ? transfer.amount.toStringAsFixed(0)
              : transfer.amount.toStringAsFixed(2)),
    );
    _noteController = TextEditingController(text: transfer?.note ?? '');
    _date = transfer?.transferDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final from = _from;
    final to = _to;
    if (from == null || to == null) return;
    if (from.id == to.id) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun asal dan tujuan harus berbeda'),
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);
    final repository = ref.read(transferRepositoryProvider);
    final amount = double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;

    try {
      if (widget.isEditing) {
        await repository.updateTransfer(
          id: widget.transfer!.id,
          fromAccountId: from.id,
          toAccountId: to.id,
          amount: amount,
          transferDate: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
      } else {
        await repository.createTransfer(
          fromAccountId: from.id,
          toAccountId: to.id,
          amount: amount,
          transferDate: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan transfer: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Transfer' : 'Transfer Antar Akun'),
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
            accountsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text('Gagal memuat akun: $error'),
              data: (accounts) {
                if (accounts.length < 2) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Transfer membutuhkan minimal 2 akun. Tambahkan akun baru di tab Akun.',
                      ),
                    ),
                  );
                }
                _from ??= accounts.firstWhere(
                  (a) => a.id == widget.transfer?.fromAccountId,
                  orElse: () => accounts.first,
                );
                _to ??= accounts.firstWhere(
                  (a) => a.id == widget.transfer?.toAccountId,
                  orElse: () => accounts.last,
                );
                return Column(
                  children: [
                    _AccountPair(
                      from: _from!,
                      to: _to!,
                      accounts: accounts,
                      onFromChanged: (account) =>
                          setState(() => _from = account),
                      onToChanged: (account) => setState(() => _to = account),
                      onSwap: () => setState(() {
                        final temp = _from;
                        _from = _to;
                        _to = temp;
                      }),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        labelText: 'Nominal',
                        prefixText: 'Rp ',
                        hintText: '0',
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
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        'Tanggal: ${DateFormat('d MMMM yyyy').format(_date)}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noteController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        hintText: 'Opsional',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountPair extends StatelessWidget {
  const _AccountPair({
    required this.from,
    required this.to,
    required this.accounts,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onSwap,
  });

  final AccountEntity from;
  final AccountEntity to;
  final List<AccountEntity> accounts;
  final ValueChanged<AccountEntity> onFromChanged;
  final ValueChanged<AccountEntity> onToChanged;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<AccountEntity>(
            initialValue: from,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Dari',
              border: OutlineInputBorder(),
            ),
            items: accounts
                .map(
                  (a) => DropdownMenuItem(value: a, child: Text(a.name)),
                )
                .toList(),
            onChanged: (account) {
              if (account != null) onFromChanged(account);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: IconButton.filledTonal(
            tooltip: 'Tukar arah',
            onPressed: onSwap,
            icon: const Icon(Icons.swap_vert),
          ),
        ),
        Expanded(
          child: DropdownButtonFormField<AccountEntity>(
            initialValue: to,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Ke',
              border: OutlineInputBorder(),
            ),
            items: accounts
                .map(
                  (a) => DropdownMenuItem(value: a, child: Text(a.name)),
                )
                .toList(),
            onChanged: (account) {
              if (account != null) onToChanged(account);
            },
          ),
        ),
      ],
    );
  }
}