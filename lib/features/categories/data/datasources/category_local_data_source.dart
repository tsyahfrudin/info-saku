import 'package:drift/drift.dart';
import 'package:infosaku/core/database/app_database.dart';
import 'package:infosaku/core/database/dao_set.dart';

class CategoryLocalDataSource {
  CategoryLocalDataSource(this._daoSet);
  final DaoSet _daoSet;

  Stream<List<Category>> watchCategories({String? type}) {
    if (type != null) {
      return _daoSet.categories.watchByType(type);
    }
    return _daoSet.categories.watchAll();
  }

  Future<List<Category>> getCategories({String? type}) {
    if (type != null) {
      return _daoSet.categories.getByType(type);
    }
    return _daoSet.categories.getAll();
  }

  Future<Category?> getById(int id) => _daoSet.categories.getById(id);

  Future<int> insert(String name, String type, String? icon) {
    return _daoSet.categories.insert(
      CategoriesCompanion(
        name: Value(name),
        type: Value(type),
        icon: Value(icon),
        isDefault: const Value(false),
      ),
    );
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? icon,
  }) {
    return _daoSet.categories.update(
      CategoriesCompanion(
        id: Value(id),
        name: Value(name),
        icon: Value(icon),
      ),
    );
  }

  Future<void> delete(int id) => _daoSet.categories.delete(id);
}