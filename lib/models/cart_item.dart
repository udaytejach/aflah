import 'product.dart';

class CartItem {
  final Product product;
  final int variantIndex;
  int quantity;

  CartItem({
    required this.product,
    required this.variantIndex,
    this.quantity = 1,
  });

  ProductVariant get variant => product.variants[variantIndex];
  String get key => keyFor(product.id, variantIndex);
  double get regularTotal => variant.price * quantity;

  static String keyFor(String productId, int variantIndex) =>
      '$productId::$variantIndex';
}
