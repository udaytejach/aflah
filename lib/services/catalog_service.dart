import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:flutter/widgets.dart' show IconData;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/category.dart';
import '../models/product.dart';

/// Raw catalog documents: `categories` and `products` (id + fields).
abstract class CatalogSource {
  Stream<List<(String, Map<String, dynamic>)>> categories();
  Stream<List<(String, Map<String, dynamic>)>> products();
}

class FirestoreCatalogSource implements CatalogSource {
  FirestoreCatalogSource([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  Stream<List<(String, Map<String, dynamic>)>> _watch(String name) => _db
      .collection(name)
      .snapshots()
      .map((s) => [for (final d in s.docs) (d.id, d.data())]);

  @override
  Stream<List<(String, Map<String, dynamic>)>> categories() =>
      _watch('categories');
  @override
  Stream<List<(String, Map<String, dynamic>)>> products() => _watch('products');
}

/// Fixed documents, for tests.
class MemoryCatalogSource implements CatalogSource {
  MemoryCatalogSource({required this.categoryDocs, required this.productDocs});
  final List<Map<String, dynamic>> categoryDocs;
  final List<Map<String, dynamic>> productDocs;

  static List<(String, Map<String, dynamic>)> _pairs(
    List<Map<String, dynamic>> docs,
  ) => [for (final d in docs) (d['id'] as String, d)];

  @override
  Stream<List<(String, Map<String, dynamic>)>> categories() =>
      Stream.value(_pairs(categoryDocs));
  @override
  Stream<List<(String, Map<String, dynamic>)>> products() =>
      Stream.value(_pairs(productDocs));
}

/// The store's categories and products, kept live from the admin panel's
/// edits. Hidden categories, and products that are hidden or in a hidden
/// category, are left out.
class Catalog extends ChangeNotifier {
  Catalog._();
  static final instance = Catalog._();

  List<Category> _categories = [];
  List<Product> _products = [];
  final _subs = <StreamSubscription<Object?>>[];

  List<Category> get categories => _categories;
  List<Product> get products => _products;

  // Raw documents, kept so products can be re-filtered when a category
  // is hidden or shown.
  List<(String, Map<String, dynamic>)> _catDocs = [];
  List<(String, Map<String, dynamic>)> _productDocs = [];

  /// Subscribes to [source]; completes once both lists have loaded, or
  /// with an error if the first load fails.
  Future<void> start(CatalogSource source) {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    final cats = Completer<void>(), prods = Completer<void>();
    void fail(Completer<void> c, Object e) {
      if (!c.isCompleted) c.completeError(e);
    }

    _subs
      ..add(
        source.categories().listen((docs) {
          _catDocs = docs;
          _rebuild();
          if (!cats.isCompleted) cats.complete();
        }, onError: (Object e) => fail(cats, e)),
      )
      ..add(
        source.products().listen((docs) {
          _productDocs = docs;
          _rebuild();
          if (!prods.isCompleted) prods.complete();
        }, onError: (Object e) => fail(prods, e)),
      );
    return Future.wait([cats.future, prods.future]);
  }

  void _rebuild() {
    _categories =
        [
          for (final (id, d) in _catDocs)
            if (d['isActive'] != false) _category(id, d),
        ]..sort(
          (a, b) => a.sortOrder != b.sortOrder
              ? a.sortOrder.compareTo(b.sortOrder)
              : a.name.compareTo(b.name),
        );
    final visible = {for (final c in _categories) c.id};
    final list = <(int, Product)>[
      for (final (id, d) in _productDocs)
        if (d['isActive'] != false && visible.contains(d['categoryId']))
          if (_product(id, d) case final p?)
            (((d['sortOrder'] as num?) ?? 0).toInt(), p),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    _products = [for (final (_, p) in list) p];
    notifyListeners();
  }

  static Category _category(String id, Map<String, dynamic> d) => Category(
    id: id,
    name: (d['name'] as String?) ?? id,
    shortName: (d['shortName'] as String?) ?? (d['name'] as String?) ?? id,
    description: (d['description'] as String?) ?? '',
    imageUrl: (d['imageUrl'] as String?) ?? '',
    icon: iconForCategory(id),
    sortOrder: ((d['sortOrder'] as num?) ?? 0).toInt(),
    subcategories: [
      for (final s in (d['subcategories'] as List?) ?? const []) '$s',
    ],
  );

  /// Null when the product has nothing to sell (no sizes).
  static Product? _product(String id, Map<String, dynamic> d) {
    final rawVariants = (d['variants'] as List?) ?? const [];
    final variants = <ProductVariant>[];
    var stock = 0;
    for (final v in rawVariants) {
      final m = Map<String, dynamic>.from(v as Map);
      stock += ((m['stock'] as num?) ?? 0).toInt();
      variants.add(
        ProductVariant(
          label: (m['label'] as String?) ?? '',
          price: ((m['price'] as num?) ?? 0).toDouble(),
          sku: (m['sku'] as String?) ?? '',
        ),
      );
    }
    if (variants.isEmpty) return null;
    final images = [for (final u in (d['imageUrls'] as List?) ?? const []) '$u']
      ..removeWhere((u) => u.isEmpty);
    return Product(
      id: id,
      name: (d['name'] as String?) ?? id,
      brand: (d['brand'] as String?) ?? '',
      subcategory: (d['subcategory'] as String?) ?? '',
      categoryId: (d['categoryId'] as String?) ?? '',
      shortDescription: (d['shortDescription'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      region: (d['region'] as String?) ?? '',
      images: images.isEmpty ? [placeholderImage] : images,
      variants: variants,
      // Only the badges the admin panel offers.
      badge: switch (d['badge']) {
        'Best Seller' || 'New Launch' => d['badge'] as String,
        _ => null,
      },
      isOutOfStock: stock == 0,
      // Kept up to date by the admin panel as reviews are approved.
      rating: ((d['rating'] as num?) ?? 0).toDouble(),
      reviewCount: ((d['reviewCount'] as num?) ?? 0).toInt(),
      isBestseller: (d['isBestseller'] as bool?) ?? false,
      tags: [for (final t in (d['tags'] as List?) ?? const []) '$t'],
      unit: SaleUnit.parse(d['unit']),
    );
  }
}

const placeholderImage =
    'https://images.unsplash.com/photo-1542838132-92c53300491e'
    '?auto=format&fit=crop&w=900&q=80';

/// Menu icon for a category, by id or name keyword.
IconData iconForCategory(String id) {
  final k = id.toLowerCase();
  if (k.contains('tea') || k.contains('coffee')) return LucideIcons.coffee;
  if (k.contains('oil')) return LucideIcons.droplet;
  if (k.contains('ghee')) return LucideIcons.milk;
  if (k.contains('rice') || k.contains('millet')) return LucideIcons.wheat;
  if (k.contains('flour') || k.contains('bakery')) return LucideIcons.croissant;
  if (k.contains('pulse') || k.contains('dal')) return LucideIcons.bean;
  if (k.contains('spice')) return LucideIcons.flame;
  if (k.contains('super')) return LucideIcons.sprout;
  return LucideIcons.shoppingBasket;
}
