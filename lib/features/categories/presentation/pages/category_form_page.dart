import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/category_entity.dart';
import '../providers/category_providers.dart';
import '../widgets/category_icon_data.dart';
import '../widgets/category_type_ui.dart';
import '../widgets/icon_picker_widget.dart';

class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({
    super.key,
    this.category,
  });

  final CategoryEntity? category;

  bool get isEditing => category != null;

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late CategoryType _type;
  late String? _selectedIcon;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _type = widget.category?.type ?? CategoryType.expense;
    _selectedIcon = widget.category?.icon;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final repository = ref.read(categoryRepositoryProvider);

    try {
      if (widget.isEditing) {
        await repository.updateCategory(
          id: widget.category!.id,
          name: _nameController.text.trim(),
          icon: _selectedIcon,
        );
      } else {
        await repository.createCategory(
          name: _nameController.text.trim(),
          type: _type,
          icon: _selectedIcon,
        );
      }
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan kategori: $e')),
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
        title: Text(widget.isEditing ? 'Edit Kategori' : 'Tambah Kategori'),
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
                labelText: 'Nama kategori',
                hintText: 'Contoh: Makanan, Gaji, Transportasi',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama kategori wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              ),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  CategoryIconData.orFallback(_selectedIcon, Icons.label_outline),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: const Text('Ikon kategori'),
              subtitle: Text(
                _selectedIcon != null ? 'Tap untuk mengganti' : 'Tap untuk memilih ikon',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final picked = await showIconPicker(
                  context: context,
                  currentIcon: _selectedIcon,
                );
                if (mounted) setState(() => _selectedIcon = picked);
              },
            ),
            if (!widget.isEditing) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<CategoryType>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Jenis kategori',
                  border: OutlineInputBorder(),
                ),
                items: CategoryType.values
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(CategoryTypeUi.icon(type), size: 18),
                            const SizedBox(width: 8),
                            Text(CategoryTypeUi.label(type)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (type) {
                  if (type != null) {
                    setState(() => _type = type);
                  }
                },
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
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
          ],
        ),
      ),
    );
  }
}