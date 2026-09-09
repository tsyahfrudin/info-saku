import '../repositories/category_repository.dart';

class UpdateCategory {
  UpdateCategory(this._repository);
  final CategoryRepository _repository;

  Future<void> call({
    required int id,
    required String name,
    String? icon,
  }) {
    return _repository.updateCategory(id: id, name: name, icon: icon);
  }
}