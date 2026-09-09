import '../repositories/account_repository.dart';

class DeleteAccount {
  DeleteAccount(this._repository);
  final AccountRepository _repository;

  Future<void> call(int id) => _repository.deleteAccount(id);
}

class SoftDeleteAccount {
  SoftDeleteAccount(this._repository);
  final AccountRepository _repository;

  Future<void> call(int id) => _repository.softDeleteAccount(id);
}