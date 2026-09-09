import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/account_entity.dart';
import 'account_providers.dart';

/// Stream daftar akun dengan saldo terhitung.
final accountsStreamProvider = StreamProvider<List<AccountEntity>>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  return repository.watchAccounts(onlyActive: true);
});