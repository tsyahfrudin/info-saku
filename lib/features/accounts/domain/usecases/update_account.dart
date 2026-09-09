import '../../../../core/database/enums/account_type.dart';
import '../repositories/account_repository.dart';

class UpdateAccount {
  UpdateAccount(this._repository);
  final AccountRepository _repository;

  Future<void> call({
    required int id,
    required String name,
    required AccountType type,
    String? icon,
    bool isActive = true,
  }) {
    return _repository.updateAccount(
      id: id,
      name: name,
      type: type.value,
      icon: icon,
      isActive: isActive,
    );
  }
}