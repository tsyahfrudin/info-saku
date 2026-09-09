import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';
import 'package:infosaku/core/database/enums/account_type.dart';
import 'package:infosaku/features/categories/data/datasources/category_local_data_source.dart';
import 'package:infosaku/features/categories/data/repositories/category_repository_impl.dart';
import 'package:infosaku/features/categories/domain/repositories/category_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final dao = DaoSet(db);
    repository = CategoryRepositoryImpl(CategoryLocalDataSource(dao));
  });

  tearDown(() async {
    await db.close();
  });

  group('CategoryRepository', () {
    test('seed kategori default tersedia saat create', () async {
      final income = await repository.getCategories(type: CategoryType.income);
      final expense = await repository.getCategories(type: CategoryType.expense);

      expect(income.length, 4);
      expect(expense.length, 7);
    });

    test('createCategory menambah kategori custom', () async {
      final id = await repository.createCategory(
        name: 'Investasi',
        type: CategoryType.income,
      );

      final income = await repository.getCategories(type: CategoryType.income);
      expect(income.length, 5);
      expect(income.any((c) => c.id == id && c.name == 'Investasi'), isTrue);
    });

    test('updateCategory mengubah nama kategori custom', () async {
      await repository.createCategory(
        name: 'Gadget',
        type: CategoryType.expense,
      );

      final categories = await repository.getCategories(type: CategoryType.expense);
      final created = categories.firstWhere((c) => c.name == 'Gadget');

      await repository.updateCategory(
        id: created.id,
        name: 'Gadget & Elektronik',
      );

      final updated = await repository.getCategories(type: CategoryType.expense);
      expect(
        updated.any((c) =>
            c.id == created.id && c.name == 'Gadget & Elektronik'),
        isTrue,
      );
    });

    test('deleteCategory menghapus kategori custom', () async {
      await repository.createCategory(
        name: 'Langganan',
        type: CategoryType.expense,
      );

      final before = await repository.getCategories(type: CategoryType.expense);
      final created = before.firstWhere((c) => c.name == 'Langganan');

      await repository.deleteCategory(created.id);

      final after = await repository.getCategories(type: CategoryType.expense);
      expect(after.any((c) => c.id == created.id), isFalse);
    });
  });
}