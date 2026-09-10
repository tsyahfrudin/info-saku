import 'package:flutter/material.dart';

abstract final class CategoryIconData {
  static const _icons = <String, IconData>{
    'restaurant': Icons.restaurant,
    'lunch_dining': Icons.lunch_dining,
    'local_cafe': Icons.local_cafe,
    'local_bar': Icons.local_bar,
    'directions_car': Icons.directions_car,
    'directions_bus': Icons.directions_bus,
    'flight': Icons.flight,
    'hotel': Icons.hotel,
    'home': Icons.home,
    'shopping_cart': Icons.shopping_cart,
    'shopping_bag': Icons.shopping_bag,
    'store': Icons.store,
    'receipt': Icons.receipt,
    'work': Icons.work,
    'school': Icons.school,
    'health_and_safety': Icons.health_and_safety,
    'favorite': Icons.favorite,
    'sports_esports': Icons.sports_esports,
    'movie': Icons.movie,
    'music_note': Icons.music_note,
    'card_giftcard': Icons.card_giftcard,
    'pets': Icons.pets,
    'child_care': Icons.child_care,
    'fitness_center': Icons.fitness_center,
    'build': Icons.build,
    'phone': Icons.phone,
    'wifi': Icons.wifi,
    'bolt': Icons.bolt,
    'water_drop': Icons.water_drop,
    'savings': Icons.savings,
    'account_balance': Icons.account_balance,
    'trending_up': Icons.trending_up,
    'paid': Icons.paid,
    'redeem': Icons.redeem,
    'celebration': Icons.celebration,
    'more_horiz': Icons.more_horiz,
    'category': Icons.category,
    'payments': Icons.payments,
    'receipt_long': Icons.receipt_long,
    'local_shipping': Icons.local_shipping,
    'card_travel': Icons.card_travel,
    'coffee': Icons.coffee,
    'cake': Icons.cake,
    'eco': Icons.eco,
    'spa': Icons.spa,
    'brush': Icons.brush,
    'camera_alt': Icons.camera_alt,
    'videocam': Icons.videocam,
    'book': Icons.book,
    'menu_book': Icons.menu_book,
    'computer': Icons.computer,
    'smartphone': Icons.smartphone,
    'local_hospital': Icons.local_hospital,
    'medication': Icons.medication,
    'psychology': Icons.psychology,
    'analytics': Icons.analytics,
    'code': Icons.code,
    'architecture': Icons.architecture,
  };

  static final List<String> keys = _icons.keys.toList();

  static IconData? fromName(String? name) {
    if (name == null) return null;
    return _icons[name];
  }

  static IconData orFallback(String? name, IconData fallback) {
    return fromName(name) ?? fallback;
  }
}
