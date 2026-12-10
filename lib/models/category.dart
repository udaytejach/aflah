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

/// Categories grouped by range ("Organic", "General Grocery", ...), ranges in
/// first-seen order. A category in two ranges is listed under both; one with
/// no range goes under "More".
List<(String, List<Category>)> categoriesByRange(List<Category> categories) {
  final groups = <String, List<Category>>{};
  for (final c in categories) {
    for (final range in c.subcategories.isEmpty ? ['More'] : c.subcategories) {
      (groups[range] ??= []).add(c);
    }
  }
  final more = groups.remove('More');
  return [
    for (final e in groups.entries) (e.key, e.value),
    if (more != null) ('More', more),
  ];
}

/// Shop link for a category within a range; "More" has no range filter.
String rangeLink(String range, [Category? category]) {
  final path = category == null ? '/shop' : '/shop/${category.id}';
  return range == 'More' ? path : '$path?sub=${subcategorySlug(range)}';
}
