import 'package:flutter/widgets.dart';

class Category {
  final String id;
  final String name;
  final String shortName;
  final String description;
  final String imageUrl;
  final IconData icon;
  final int sortOrder;

  /// e.g. Organic, General Grocery.
  final List<String> subcategories;

  const Category({
    required this.id,
    required this.name,
    required this.shortName,
    required this.description,
    required this.imageUrl,
    required this.icon,
    this.sortOrder = 0,
    this.subcategories = const [],
  });
}

/// URL form of a sub-category: "General Grocery" -> "general-grocery".
String subcategorySlug(String name) =>
    name.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
