import '../repositories/obligation_repository.dart';

class MarkObligationPaid {
  const MarkObligationPaid(this._repository);

  final ObligationRepository _repository;

  Future<void> call(int id) => _repository.markPaid(id);
}