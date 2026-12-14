/// How a product is counted and sold: by the piece or by the box.
enum SaleUnit {
  piece('piece', 'pieces'),
  box('box', 'boxes');

  const SaleUnit(this.one, this.many);
  final String one;
  final String many;

  /// e.g. "1 box", "3 pieces".
  String count(int n) => '$n ${n == 1 ? one : many}';

  static SaleUnit parse(Object? v) => v == 'box' ? box : piece;
}

class ProductVariant {
  final String label;
  final double price;
  final String sku;

  const ProductVariant({
    required this.label,
    required this.price,
    required this.sku,
  });
}

enum ReviewStatus {
  pending,
  approved,
  rejected;

  static ReviewStatus parse(Object? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => pending);
}

class Review {
  /// The reviewer's account; one review per person per product.
  final String uid;
  final String name;
  final String city;
  final double rating;
  final String text;
  final DateTime? createdAt;
  final ReviewStatus status;

  const Review({
    this.uid = '',
    required this.name,
    required this.city,
    required this.rating,
    required this.text,
    this.createdAt,
    this.status = ReviewStatus.approved,
  });
}

class Product {
  final String id;
  final String name;
  final String brand;

  /// "Organic" or "General Grocery".
  final String subcategory;
  final String categoryId;
  final String shortDescription;
  final String description;

  /// Where it is grown or made. Empty when not known.
  final String region;
  final String ingredients;
  final Map<String, String> nutrition;
  final List<String> images;
  final List<ProductVariant> variants;
  final double rating;

  /// From approved reviews, kept on the product by the admin panel.
  final int reviewCount;
  final String? badge; // Best Seller, New Launch, Low GI
  final bool isOutOfStock;
  final bool isBestseller;
  final List<String> tags; // Organic, Cold-Pressed
  final List<String> labTests;

  Product({
    required this.id,
    required this.name,
    this.brand = '',
    this.subcategory = '',
    required this.categoryId,
    required this.shortDescription,
    this.description = '',
    this.region = '',
    this.ingredients = '',
    this.nutrition = const {},
    required this.images,
    required this.variants,
    this.rating = 0,
    this.reviewCount = 0,
    this.labTests = const [],
    this.badge,
    this.isOutOfStock = false,
    this.isBestseller = false,
    this.tags = const [],
    this.unit = SaleUnit.piece,
  });

  /// Sold by the piece or by the box.
  final SaleUnit unit;

  double get basePrice => variants.first.price;
  String get displayBadge => isOutOfStock ? 'Out of Stock' : (badge ?? '');
  bool get hasReviews => reviewCount > 0;
}
