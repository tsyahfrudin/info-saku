import '../../../../core/database/enums/account_type.dart';

class AccountEntity {
  const AccountEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
    required this.isActive,
    this.icon,
    this.balance = 0,
  });

  final int id;
  final String name;
  final AccountType type;
  final double initialBalance;
  final bool isActive;
  final String? icon;
  final double balance;

  AccountEntity copyWith({
    String? name,
    AccountType? type,
    double? initialBalance,
    bool? isActive,
    String? icon,
    double? balance,
  }) {
    return AccountEntity(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialBalance: initialBalance ?? this.initialBalance,
      isActive: isActive ?? this.isActive,
      icon: icon ?? this.icon,
      balance: balance ?? this.balance,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AccountEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
