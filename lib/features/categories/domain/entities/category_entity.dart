import '../../../../core/database/enums/account_type.dart';

class CategoryEntity {
  const CategoryEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.isDefault,
    this.icon,
  });

  final int id;
  final String name;
  final CategoryType type;
  final bool isDefault;
  final String? icon;
}