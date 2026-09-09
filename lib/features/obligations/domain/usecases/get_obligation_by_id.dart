import '../entities/obligation_entity.dart';
import '../repositories/obligation_repository.dart';

class GetObligationById {
  const GetObligationById(this._repository);

  final ObligationRepository _repository;

  Future<ObligationEntity?> call(int id) =>
      _repository.getObligationById(id);
}