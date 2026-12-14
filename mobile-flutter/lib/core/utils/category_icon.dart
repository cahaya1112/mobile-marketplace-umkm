import 'package:flutter/material.dart';

IconData categoryIcon(String name) {
  final value = name.toLowerCase();
  if (value.contains('anyaman') || value.contains('bambu')) {
    return Icons.grass_rounded;
  }
  if (value.contains('furnitur') || value.contains('mebel')) {
    return Icons.chair_alt_rounded;
  }
  if (value.contains('rotan')) return Icons.light_rounded;
  if (value.contains('makan') || value.contains('kuliner')) {
    return Icons.restaurant_rounded;
  }
  if (value.contains('kain') || value.contains('tenun') || value.contains('fashion')) {
    return Icons.checkroom_rounded;
  }
  if (value.contains('tas') || value.contains('aksesori')) {
    return Icons.shopping_bag_rounded;
  }
  if (value.contains('kerajinan') || value.contains('kriya')) {
    return Icons.handyman_rounded;
  }
  return Icons.category_rounded;
}
