import '../../../../core/database/enums/account_type.dart';
import '../repositories/account_repository.dart';

class CreateAccount {
  CreateAccount(this._repository);
  final AccountRepository _repository;

  Future<int> call({
    required String name,
    required AccountType type,
    String? icon,
    double initialBalance = 0,
  }) {
    return _repository.createAccount(
      name,
      type.value,
      icon,
      initialBalance,
    );
  }
}