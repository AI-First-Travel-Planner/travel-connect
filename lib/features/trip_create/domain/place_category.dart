import 'package:flutter/material.dart';

enum PlaceCategory {
  sightseeing('Tham quan', Icons.museum_outlined, Color(0xFF0F766E)),
  food('Ăn uống', Icons.restaurant_outlined, Color(0xFFEA580C)),
  cafe('Cà phê', Icons.local_cafe_outlined, Color(0xFF92400E)),
  lodging('Lưu trú', Icons.hotel_outlined, Color(0xFF7C3AED)),
  shopping('Mua sắm', Icons.shopping_bag_outlined, Color(0xFFDB2777)),
  entertainment('Vui chơi', Icons.attractions_outlined, Color(0xFF2563EB));

  const PlaceCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

const List<PlaceCategory> mapFilterCategories = [
  PlaceCategory.sightseeing,
  PlaceCategory.food,
  PlaceCategory.lodging,
];
