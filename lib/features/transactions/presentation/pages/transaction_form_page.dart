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
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_providers.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    this.transaction,
    this.obligationToSettle,
  });

  final TransactionEntity? transaction;

  /// Kewajiban yang ditandai dibayar saat transaksi berhasil disimpan.
  /// Form terisi otomatis dari data kewajiban, user masih bisa mengubahnya.
  final ObligationEntity? obligationToSettle;

  bool get isEditing => transaction != null;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late AccountEntity? _account;
  late CategoryEntity? _category;
  late DateTime _date;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    final obligation = widget.obligationToSettle;
    _type = transaction == null
        ? (obligation?.isReceivable == true
            ? TransactionType.income
            : TransactionType.expense)
        : transaction.type;
    _amountController = TextEditingController(
      text: transaction == null
          ? (obligation == null ? '' : _formatAmount(obligation.amount))
          : _formatAmount(transaction.amount),
    );
    _noteController = TextEditingController(
      text: transaction?.note ?? obligation?.name ?? '',
    );
    _account = null;
    _category = null;
    final obligationDate = obligation?.dueDate;
    final now = DateTime.now();
    _date = transaction?.transactionDate ??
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

  void _onTypeChanged(TransactionType type) {
    setState(() {
      _type = type;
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
    final account = _account;
    if (account == null) return;

    setState(() => _isSaving = true);
    final repository = ref.read(transactionRepositoryProvider);
    final amount =
        double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0;

    try {
      if (widget.isEditing) {
        await repository.updateTransaction(
          id: widget.transaction!.id,
          accountId: account.id,
          categoryId: _category?.id,
          type: _type,
          amount: amount,
          transactionDate: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
      } else {
        await repository.createTransaction(
          accountId: account.id,
          categoryId: _category?.id,
          type: _type,
          amount: amount,
          transactionDate: _date,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
        );
        final settledObligation = widget.obligationToSettle;
        if (settledObligation != null) {
          await ref
              .read(obligationRepositoryProvider)
              .markPaid(settledObligation.id);
          unawaited(ref.read(reminderCoordinatorProvider).syncAll());
        }
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan transaksi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(
      _type == TransactionType.income
          ? incomeCategoriesProvider
          : expenseCategoriesProvider,
    );
    final accountsAsync = ref.watch(accountsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Transaksi' : 'Tambah Transaksi'),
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
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.north_east),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.south_west),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                _onTypeChanged(selection.first);
              },
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _type == TransactionType.income
                        ? AppColors.income
                        : AppColors.expense,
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
                _account ??= accounts.firstWhere(
                  (a) => a.id == widget.transaction?.accountId,
                  orElse: () => accounts.first,
                );
                _category ??= _initialCategory(categoriesAsync.valueOrNull);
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
                    categoriesAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (error, _) => Text('Gagal memuat kategori: $error'),
                      data: (categories) {
                        _category ??= categories.firstOrNull;
                        final selected = categories
                            .where((c) => c.id == _category?.id)
                            .firstOrNull;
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

  CategoryEntity? _initialCategory(List<CategoryEntity>? categories) {
    if (widget.transaction?.categoryId == null) return null;
    final categoriesList = categories;
    if (categoriesList == null) return null;
    final id = widget.transaction!.categoryId!;
    return categoriesList.where((c) => c.id == id).firstOrNull;
  }
}