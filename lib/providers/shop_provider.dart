import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/category.dart' show subcategorySlug;
import '../models/product.dart';

enum SortOption {
  featured('Featured'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  topRated('Top Rated');

  final String label;
  const SortOption(this.label);
}

const dietaryTags = ['Organic', 'Cold-Pressed'];
const double maxPriceFilter = 200;

class ShopProvider extends ChangeNotifier {
  // Wishlist
  final Set<String> _wishlist = {};
  Set<String> get wishlist => Set.unmodifiable(_wishlist);
  int get wishlistCount => _wishlist.length;
  bool isWishlisted(String id) => _wishlist.contains(id);
  List<Product> get wishlistProducts =>
      products.where((p) => _wishlist.contains(p.id)).toList();

  /// Replaces the wishlist, e.g. with the one saved on the account.
  void setWishlist(Set<String> ids) {
    if (setEquals(ids, _wishlist)) return;
    _wishlist
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  /// Toggles and returns the new saved state.
  bool toggleWishlist(String id) {
    final saved = !_wishlist.remove(id);
    if (saved) _wishlist.add(id);
    notifyListeners();
    return saved;
  }

  // Filters (category comes from the route)
  RangeValues priceRange = const RangeValues(0, maxPriceFilter);
  bool inStockOnly = false;
  final Set<String> selectedTags = {};
  SortOption sort = SortOption.featured;

  int get activeFilterCount =>
      (inStockOnly ? 1 : 0) +
      selectedTags.length +
      (priceRange.start > 0 || priceRange.end < maxPriceFilter ? 1 : 0);

  void setPriceRange(RangeValues v) {
    priceRange = v;
    notifyListeners();
  }

  void setInStockOnly(bool v) {
    inStockOnly = v;
    notifyListeners();
  }

  void toggleTag(String tag) {
    if (!selectedTags.remove(tag)) selectedTags.add(tag);
    notifyListeners();
  }

  void setSort(SortOption s) {
    sort = s;
    notifyListeners();
  }

  void resetFilters() {
    priceRange = const RangeValues(0, maxPriceFilter);
    inStockOnly = false;
    selectedTags.clear();
    sort = SortOption.featured;
    notifyListeners();
  }

  List<Product> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return products.where((p) {
      final cat = categoryById(p.categoryId)?.name.toLowerCase() ?? '';
      return p.name.toLowerCase().contains(q) ||
          p.shortDescription.toLowerCase().contains(q) ||
          cat.contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  /// [subcategory] is a slug, as in the `?sub=` link (see
  /// [subcategorySlug]).
  List<Product> filtered({
    String? categoryId,
    String? subcategory,
    String? query,
  }) {
    var list = (query != null && query.trim().isNotEmpty)
        ? search(query)
        : List<Product>.from(products);
    if (categoryId != null) {
      list = list.where((p) => p.categoryId == categoryId).toList();
    }
    if (subcategory != null) {
      list = list
          .where((p) => subcategorySlug(p.subcategory) == subcategory)
          .toList();
    }
    list = list
        .where(
          (p) =>
              p.basePrice >= priceRange.start && p.basePrice <= priceRange.end,
        )
        .toList();
    if (inStockOnly) list = list.where((p) => !p.isOutOfStock).toList();
    if (selectedTags.isNotEmpty) {
      list = list
          .where((p) => selectedTags.every((t) => p.tags.contains(t)))
          .toList();
    }
    // Ties keep the catalog order (List.sort is not stable).
    final position = {for (var i = 0; i < list.length; i++) list[i].id: i};
    int byPosition(Product a, Product b) =>
        position[a.id]!.compareTo(position[b.id]!);
    switch (sort) {
      case SortOption.featured:
        list.sort((a, b) {
          if (a.isOutOfStock != b.isOutOfStock) return a.isOutOfStock ? 1 : -1;
          if (a.isBestseller != b.isBestseller) return a.isBestseller ? -1 : 1;
          return byPosition(a, b);
        });
      case SortOption.priceLowHigh:
        list.sort((a, b) {
          final c = a.basePrice.compareTo(b.basePrice);
          return c != 0 ? c : byPosition(a, b);
        });
      case SortOption.priceHighLow:
        list.sort((a, b) {
          final c = b.basePrice.compareTo(a.basePrice);
          return c != 0 ? c : byPosition(a, b);
        });
      case SortOption.topRated:
        list.sort((a, b) {
          final c = b.rating.compareTo(a.rating);
          return c != 0 ? c : byPosition(a, b);
        });
    }
    return list;
  }
}
