import '../repositories/obligation_repository.dart';

class DeleteObligation {
  const DeleteObligation(this._repository);

  final ObligationRepository _repository;

  Future<void> call(int id) => _repository.deleteObligation(id);
}