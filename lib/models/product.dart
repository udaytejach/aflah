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

class Review {
  final String name;
  final String city;
  final double rating;
  final String text;
  final String date;

  const Review({
    required this.name,
    required this.city,
    required this.rating,
    required this.text,
    required this.date,
  });
}

class FarmOrigin {
  final String region;
  final String batch;
  final String harvested;

  const FarmOrigin({
    required this.region,
    required this.batch,
    required this.harvested,
  });
}

class Product {
  final String id;
  final String name;
  final String categoryId;
  final String shortDescription;
  final String description;
  final String ingredients;
  final Map<String, String> nutrition;
  final List<String> images;
  final List<ProductVariant> variants;
  final double rating;
  int reviewCount;
  final String? badge; // Best Seller, New Launch, Low GI
  final bool isOutOfStock;
  final bool isBestseller;
  final List<String> tags; // Gluten-Free, Cold-Pressed, Zero Preservatives
  final FarmOrigin origin;
  final List<String> labTests;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.shortDescription,
    required this.description,
    required this.ingredients,
    required this.nutrition,
    required this.images,
    required this.variants,
    required this.rating,
    required this.reviewCount,
    required this.origin,
    required this.labTests,
    required this.reviews,
    this.badge,
    this.isOutOfStock = false,
    this.isBestseller = false,
    this.tags = const [],
  });

  double get basePrice => variants.first.price;
  String get displayBadge => isOutOfStock ? 'Out of Stock' : (badge ?? '');
}
