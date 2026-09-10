import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/delete_category.dart';
import '../providers/categories_stream_provider.dart';
import '../providers/category_providers.dart';
import '../widgets/category_icon_data.dart';
import '../widgets/category_type_ui.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/categories/add'),
        tooltip: 'Tambah kategori',
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _CategorySection(
            title: 'Pemasukan',
            type: CategoryType.income,
            provider: incomeCategoriesProvider,
            onDelete: (category) => _delete(context, ref, category),
          ),
          _CategorySection(
            title: 'Pengeluaran',
            type: CategoryType.expense,
            provider: expenseCategoriesProvider,
            onDelete: (category) => _delete(context, ref, category),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    CategoryEntity category,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _confirmDelete(context, category.name);
    if (ok != true) return;

    await DeleteCategory(ref.read(categoryRepositoryProvider)).call(category.id);
    messenger.showSnackBar(
      SnackBar(content: Text('Kategori "${category.name}" dihapus')),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, String name) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text(
          'Kategori "$name" akan dihapus. Kategori bawaan tidak bisa dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection({
    required this.title,
    required this.type,
    required this.provider,
    required this.onDelete,
  });

  final String title;
  final CategoryType type;
  final StreamProvider<List<CategoryEntity>> provider;
  final void Function(CategoryEntity category) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Icon(CategoryTypeUi.icon(type), size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        categoriesAsync.when(
          data: (categories) {
            if (categories.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Belum ada kategori'),
              );
            }
            return Column(
              children: categories
                  .map((category) => _CategoryTile(
                        category: category,
                        onDelete: () => onDelete(category),
                      ))
                  .toList(),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Gagal memuat: $error'),
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.onDelete,
  });

  final CategoryEntity category;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDefault = category.isDefault;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
          child: Icon(
            CategoryIconData.orFallback(category.icon, Icons.label_outline),
            color: theme.colorScheme.primary,
          ),
        ),
        title: Text(category.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isDefault)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  'default',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              )
            else ...[
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit kategori',
                onPressed: () => context.push(
                  '/categories/edit/${category.id}',
                  extra: category,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus kategori',
                onPressed: onDelete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}