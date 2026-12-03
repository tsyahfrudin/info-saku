import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../../../core/notification/notification_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../accounts/domain/entities/account_entity.dart';
import '../../../accounts/presentation/providers/accounts_stream_provider.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../categories/presentation/providers/categories_stream_provider.dart';
import '../../../obligations/domain/entities/obligation_entity.dart';
import '../../../obligations/presentation/providers/obligation_providers.dart';
import '../../../transfers/domain/entities/transfer_entity.dart';
import '../../../transfers/presentation/providers/transfer_providers.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';

enum _EntryType { expense, income, transfer }

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    this.transaction,
    this.obligationToSettle,
    this.transfer,
    this.initialTransfer = false,
  });

  final TransactionEntity? transaction;

  /// Kewajiban yang ditandai dibayar saat transaksi berhasil disimpan.
  /// Form terisi otomatis dari data kewajiban, user masih bisa mengubahnya.
  final ObligationEntity? obligationToSettle;

  /// Data transfer saat mengedit transfer.
  final TransferEntity? transfer;

  /// Membuka form langsung pada tab Transfer (untuk tambah transfer).
  final bool initialTransfer;

  bool get isEditingTransaction => transaction != null;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late _EntryType _entryType;
  late DateTime _date;
  AccountEntity? _account;
  AccountEntity? _from;
  AccountEntity? _to;
  CategoryEntity? _category;
  bool _isSaving = false;

  bool get _isTransfer => _entryType == _EntryType.transfer;

  bool get _isEditing =>
      widget.transaction != null || widget.transfer != null;

  TransactionType get _transactionType => switch (_entryType) {
        _EntryType.income => TransactionType.income,
        _EntryType.expense => TransactionType.expense,
        _EntryType.transfer => TransactionType.expense,
      };

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    final transfer = widget.transfer;
    final obligation = widget.obligationToSettle;

    if (transfer != null || widget.initialTransfer) {
      _entryType = _EntryType.transfer;
    } else if (transaction != null) {
      _entryType = transaction.type == TransactionType.income
          ? _EntryType.income
          : _EntryType.expense;
    } else if (obligation?.isReceivable == true) {
      _entryType = _EntryType.income;
    } else {
      _entryType = _EntryType.expense;
    }

    final amount = transfer?.amount ?? transaction?.amount ?? obligation?.amount;
    _amountController = TextEditingController(
      text: amount == null ? '' : _formatAmount(amount),
    );
    _noteController = TextEditingController(
      text: transfer?.note ?? transaction?.note ?? obligation?.name ?? '',
    );

    final obligationDate = obligation?.dueDate;
    final now = DateTime.now();
    _date = transfer?.transferDate ??
        transaction?.transactionDate ??
        (obligationDate != null && obligationDate.isAfter(now)
            ? obligationDate
            : now);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  static String _formatAmount(double amount) {
    final digits = amount == amount.roundToDouble() ? 0 : 2;
    return amount.toStringAsFixed(digits);
  }

  void _onEntryTypeChanged(_EntryType type) {
    setState(() {
      _entryType = type;
      _category = null;
    });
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
    final amount =
        double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;
    setState(() => _isSaving = true);

    final note =
        _noteController.text.trim().isEmpty ? null : _noteController.text.trim();

    try {
      if (_isTransfer) {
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
        final repository = ref.read(transferRepositoryProvider);
        if (widget.transfer != null) {
          await repository.updateTransfer(
            id: widget.transfer!.id,
            fromAccountId: from.id,
            toAccountId: to.id,
            amount: amount,
            transferDate: _date,
            note: note,
          );
        } else {
          await repository.createTransfer(
            fromAccountId: from.id,
            toAccountId: to.id,
            amount: amount,
            transferDate: _date,
            note: note,
          );
        }
      } else {
        final account = _account;
        if (account == null) return;
        final repository = ref.read(transactionRepositoryProvider);
        if (widget.transaction != null) {
          await repository.updateTransaction(
            id: widget.transaction!.id,
            accountId: account.id,
            categoryId: _category?.id,
            type: _transactionType,
            amount: amount,
            transactionDate: _date,
            note: note,
          );
        } else {
          await repository.createTransaction(
            accountId: account.id,
            categoryId: _category?.id,
            type: _transactionType,
            amount: amount,
            transactionDate: _date,
            note: note,
          );
          final settledObligation = widget.obligationToSettle;
          if (settledObligation != null) {
            await ref
                .read(obligationRepositoryProvider)
                .markPaid(settledObligation.id);
            unawaited(ref.read(reminderCoordinatorProvider).syncAll());
          }
        }
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan ${_isTransfer ? 'transfer' : 'transaksi'}: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<CategoryEntity>>? categoriesAsync = _isTransfer
        ? null
        : ref.watch(
            _entryType == _EntryType.income
                ? incomeCategoriesProvider
                : expenseCategoriesProvider,
          );
    final accountsAsync = ref.watch(accountsStreamProvider);

    final amountColor = _isTransfer
        ? AppColors.secondary
        : (_entryType == _EntryType.income
            ? AppColors.income
            : AppColors.expense);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transfer != null
              ? 'Edit Transfer'
              : widget.isEditingTransaction
                  ? 'Edit Transaksi'
                  : 'Tambah Transaksi',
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
                  : Text(_isEditing ? 'Simpan Perubahan' : 'Simpan'),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<_EntryType>(
                  segments: const [
                    ButtonSegment(
                      value: _EntryType.expense,
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.north_east),
                    ),
                    ButtonSegment(
                      value: _EntryType.income,
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.south_west),
                    ),
                    ButtonSegment(
                      value: _EntryType.transfer,
                      label: Text('Transfer'),
                      icon: Icon(Icons.swap_horiz),
                    ),
                  ],
                  selected: {_entryType},
                  onSelectionChanged: (selection) {
                    _onEntryTypeChanged(selection.first);
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: amountColor,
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
            accountsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text('Gagal memuat akun: $error'),
              data: (accounts) {
                if (accounts.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Belum ada akun. Buat akun terlebih dahulu di tab Akun.',
                      ),
                    ),
                  );
                }
                if (_isTransfer) {
                  return _buildTransferFields(accounts);
                }
                return _buildTransactionFields(accounts, categoriesAsync);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransferFields(List<AccountEntity> accounts) {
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
          onFromChanged: (account) => setState(() => _from = account),
          onToChanged: (account) => setState(() => _to = account),
          onSwap: () => setState(() {
            final temp = _from;
            _from = _to;
            _to = temp;
          }),
        ),
        const SizedBox(height: 16),
        _buildDateButton(),
        const SizedBox(height: 16),
        _buildNoteField(),
      ],
    );
  }

  Widget _buildTransactionFields(
    List<AccountEntity> accounts,
    AsyncValue<List<CategoryEntity>>? categoriesAsync,
  ) {
    _account ??= accounts.firstWhere(
      (a) => a.id == widget.transaction?.accountId,
      orElse: () => accounts.first,
    );
    _category ??= _initialCategory(categoriesAsync?.valueOrNull);

    return Column(
      children: [
        DropdownButtonFormField<AccountEntity>(
          initialValue: _account,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Akun',
            border: OutlineInputBorder(),
          ),
          items: accounts
              .map(
                (a) => DropdownMenuItem(
                  value: a,
                  child: Text(a.name),
                ),
              )
              .toList(),
          onChanged: (account) {
            if (account != null) {
              setState(() => _account = account);
            }
          },
        ),
        const SizedBox(height: 16),
        if (categoriesAsync != null)
          categoriesAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text('Gagal memuat kategori: $error'),
            data: (categories) {
              _category ??= categories.firstOrNull;
              final selected =
                  categories.where((c) => c.id == _category?.id).firstOrNull;
              return DropdownButtonFormField<CategoryEntity>(
                initialValue: selected,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (category) {
                  if (category != null) {
                    setState(() => _category = category);
                  }
                },
              );
            },
          ),
        const SizedBox(height: 16),
        _buildDateButton(),
        const SizedBox(height: 16),
        _buildNoteField(),
      ],
    );
  }

  Widget _buildDateButton() {
    return OutlinedButton.icon(
      onPressed: _pickDate,
      icon: const Icon(Icons.calendar_today_outlined),
      label: Text(
        'Tanggal: ${DateFormat('d MMMM yyyy').format(_date)}',
      ),
    );
  }

  Widget _buildNoteField() {
    return TextFormField(
      controller: _noteController,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Catatan',
        hintText: 'Opsional',
        border: OutlineInputBorder(),
      ),
      maxLines: 2,
    );
  }

  CategoryEntity? _initialCategory(List<CategoryEntity>? categories) {
    if (widget.transaction?.categoryId == null) return null;
    final categoriesList = categories;
    if (categoriesList == null) return null;
    final id = widget.transaction!.categoryId!;
    return categoriesList.where((c) => c.id == id).firstOrNull;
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
