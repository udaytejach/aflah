import 'package:flutter/widgets.dart';

class Category {
  final String id;
  final String name;
  final String shortName;
  final String description;
  final String imageUrl;
  final IconData icon;

  const Category({
    required this.id,
    required this.name,
    required this.shortName,
    required this.description,
    required this.imageUrl,
    required this.icon,
  });
}
