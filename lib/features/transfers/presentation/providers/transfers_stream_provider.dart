import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/transfer_entity.dart';
import 'transfer_providers.dart';

final transfersStreamProvider = StreamProvider<List<TransferEntity>>((ref) {
  final repository = ref.watch(transferRepositoryProvider);
  return repository.watchTransfers();
});