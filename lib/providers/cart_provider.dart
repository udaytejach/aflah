import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../providers/user_provider.dart';
import '../services/saved_state_service.dart';
import '../services/store_settings.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  int get count => _items.values.fold(0, (s, i) => s + i.quantity);

  int quantityOf(String productId, int variantIndex) =>
      _items[CartItem.keyFor(productId, variantIndex)]?.quantity ?? 0;

  double get subtotal => _items.values.fold(0.0, (s, i) => s + i.regularTotal);

  /// Current delivery charges from the admin panel. The order re-reads
  /// them when it is placed.
  DeliverySettings get _delivery => StoreSettings.instance.delivery;

  double get freeShippingThreshold => _delivery.freeAbove;
  double get deliveryFee => _delivery.fee;

  /// Business accounts never pay delivery.
  bool _business = false;
  bool get businessDelivery => _business;

  UserProvider? _user;

  /// Follows who is signed in, so a business account sees free delivery.
  void follow(UserProvider user) {
    _user = user;
    user.addListener(_syncAccount);
    _syncAccount();
  }

  void _syncAccount() {
    final business = _user?.isBusiness ?? false;
    if (business == _business) return;
    _business = business;
    notifyListeners();
  }

  @override
  void dispose() {
    _user?.removeListener(_syncAccount);
    super.dispose();
  }

  double get remainingForFreeShipping => _business
      ? 0
      : (freeShippingThreshold - subtotal).clamp(0, freeShippingThreshold);

  bool get hasFreeShipping => _business || subtotal >= freeShippingThreshold;

  double get freeShippingProgress => _business || freeShippingThreshold <= 0
      ? 1
      : (subtotal / freeShippingThreshold).clamp(0.0, 1.0);

  /// No taxes: delivery is the only charge on top of the items.
  double get shipping =>
      isEmpty ? 0 : _delivery.shippingFor(subtotal, business: _business);

  double get total => subtotal + shipping;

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

  /// The cart as stored: product, size label and quantity per line.
  List<SavedCartLine> get savedLines => [
    for (final i in _items.values)
      (productId: i.product.id, variant: i.variant.label, quantity: i.quantity),
  ];

  /// Replaces the cart with saved [lines]. Lines whose product or size no
  /// longer exists, or that are out of stock, are left out.
  void restore(
    Iterable<SavedCartLine> lines,
    Product? Function(String id) findProduct,
  ) {
    _items.clear();
    for (final l in lines) {
      final p = findProduct(l.productId);
      if (p == null || p.isOutOfStock) continue;
      final vi = p.variants.indexWhere((v) => v.label == l.variant);
      if (vi < 0 || l.quantity <= 0) continue;
      _items[CartItem.keyFor(p.id, vi)] = CartItem(
        product: p,
        variantIndex: vi,
        quantity: l.quantity,
      );
    }
    notifyListeners();
  }
}
