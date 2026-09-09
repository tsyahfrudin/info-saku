import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/enums/account_type.dart';
import '../../domain/entities/category_entity.dart';
import 'category_providers.dart';

final incomeCategoriesProvider = StreamProvider<List<CategoryEntity>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.watchCategories(type: CategoryType.income);
});

final expenseCategoriesProvider = StreamProvider<List<CategoryEntity>>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.watchCategories(type: CategoryType.expense);
});