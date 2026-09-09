import '../entities/account_entity.dart';
import '../repositories/account_repository.dart';

class WatchAccounts {
  WatchAccounts(this._repository);
  final AccountRepository _repository;

  Stream<List<AccountEntity>> call({bool onlyActive = false}) {
    return _repository.watchAccounts(onlyActive: onlyActive);
  }
}

class GetAccountBalance {
  GetAccountBalance(this._repository);
  final AccountRepository _repository;

  Future<double> call(int accountId) =>
      _repository.getAccountBalance(accountId);
}