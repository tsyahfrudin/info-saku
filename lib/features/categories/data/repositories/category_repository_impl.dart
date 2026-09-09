import 'package:infosaku/core/database/app_database.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_data_source.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._datasource);
  final CategoryLocalDataSource _datasource;

  CategoryEntity _toEntity(Category row) {
    return CategoryEntity(
      id: row.id,
      name: row.name,
      type: CategoryType.fromValue(row.type),
      isDefault: row.isDefault,
      icon: row.icon,
    );
  }

  @override
  Stream<List<CategoryEntity>> watchCategories({CategoryType? type}) {
    return _datasource
        .watchCategories(type: type?.value)
        .map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Future<List<CategoryEntity>> getCategories({CategoryType? type}) async {
    final rows = await _datasource.getCategories(type: type?.value);
    return rows.map(_toEntity).toList();
  }

  @override
  Future<int> createCategory({
    required String name,
    required CategoryType type,
    String? icon,
  }) {
    return _datasource.insert(name, type.value, icon);
  }

  @override
  Future<void> updateCategory({
    required int id,
    required String name,
    String? icon,
  }) {
    return _datasource.updateCategory(id: id, name: name, icon: icon);
  }

  @override
  Future<void> deleteCategory(int id) => _datasource.delete(id);
}