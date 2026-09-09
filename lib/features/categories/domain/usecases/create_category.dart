import '../../../../core/database/enums/account_type.dart';
import '../repositories/category_repository.dart';

class CreateCategory {
  CreateCategory(this._repository);
  final CategoryRepository _repository;

  Future<int> call({
    required String name,
    required CategoryType type,
    String? icon,
  }) {
    return _repository.createCategory(
      name: name,
      type: type,
      icon: icon,
    );
  }
}