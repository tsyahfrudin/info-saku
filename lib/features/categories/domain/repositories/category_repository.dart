import '../../../../core/database/enums/account_type.dart';
import '../entities/category_entity.dart';

abstract class CategoryRepository {
  Stream<List<CategoryEntity>> watchCategories({CategoryType? type});

  Future<List<CategoryEntity>> getCategories({CategoryType? type});

  Future<int> createCategory({
    required String name,
    required CategoryType type,
    String? icon,
  });

  Future<void> updateCategory({
    required int id,
    required String name,
    String? icon,
  });

  Future<void> deleteCategory(int id);
}