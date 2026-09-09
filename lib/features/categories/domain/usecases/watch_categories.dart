import '../../../../core/database/enums/account_type.dart';
import '../entities/category_entity.dart';
import '../repositories/category_repository.dart';

class WatchCategories {
  WatchCategories(this._repository);
  final CategoryRepository _repository;

  Stream<List<CategoryEntity>> call({CategoryType? type}) {
    return _repository.watchCategories(type: type);
  }
}

class GetCategories {
  GetCategories(this._repository);
  final CategoryRepository _repository;

  Future<List<CategoryEntity>> call({CategoryType? type}) {
    return _repository.getCategories(type: type);
  }
}