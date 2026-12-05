import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  int get count => _items.values.fold(0, (s, i) => s + i.quantity);

  int quantityOf(String productId, int variantIndex) =>
      _items[CartItem.keyFor(productId, variantIndex)]?.quantity ?? 0;

  double get subtotal => _items.values.fold(0.0, (s, i) => s + i.regularTotal);

  double get remainingForFreeShipping =>
      (freeShippingThreshold - subtotal).clamp(0, freeShippingThreshold);

  bool get hasFreeShipping => subtotal >= freeShippingThreshold;

  double get freeShippingProgress =>
      (subtotal / freeShippingThreshold).clamp(0.0, 1.0);

  double shippingFor({bool express = false}) {
    if (isEmpty) return 0;
    if (express) return expressShippingFee;
    return hasFreeShipping ? 0 : standardShippingFee;
  }

  double totalFor({bool express = false}) =>
      subtotal + shippingFor(express: express);

  void add(Product product, int variantIndex, {int quantity = 1}) {
    if (product.isOutOfStock) return;
    final key = CartItem.keyFor(product.id, variantIndex);
    final existing = _items[key];
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items[key] = CartItem(
        product: product,
        variantIndex: variantIndex,
        quantity: quantity,
      );
    }
    notifyListeners();
  }

  void increment(String productId, int variantIndex) {
    final item = _items[CartItem.keyFor(productId, variantIndex)];
    if (item == null) return;
    item.quantity++;
    notifyListeners();
  }

  void decrement(String productId, int variantIndex) {
    final key = CartItem.keyFor(productId, variantIndex);
    final item = _items[key];
    if (item == null) return;
    if (item.quantity <= 1) {
      _items.remove(key);
    } else {
      item.quantity--;
    }
    notifyListeners();
  }

  void remove(String productId, int variantIndex) {
    _items.remove(CartItem.keyFor(productId, variantIndex));
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
