import '../entities/obligation_entity.dart';
import '../entities/obligation_enums.dart';
import '../repositories/obligation_repository.dart';

class WatchObligations {
  const WatchObligations(this._repository);

  final ObligationRepository _repository;

  Stream<List<ObligationEntity>> call({ObligationType? type}) {
    return _repository.watchObligations(type: type);
  }
}