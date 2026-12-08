import 'dart:convert';

import 'package:aflah/providers/cart_provider.dart';
import 'package:aflah/providers/saved_state_sync.dart';
import 'package:aflah/providers/shop_provider.dart';
import 'package:aflah/providers/user_provider.dart';
import 'package:aflah/services/account_service.dart';
import 'package:aflah/services/catalog_service.dart';
import 'package:aflah/services/local_store.dart';
import 'package:aflah/services/order_service.dart';
import 'package:aflah/services/saved_state_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'flows_test.dart' show loadTestCatalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('cart and wishlist: kept for guests, merged into the account on '
      'login, cleared on logout, back on the next login', () async {
    await loadTestCatalog();
    writeLocal(SavedStateSync.guestKey, null);
    final products = Catalog.instance.products.where((p) => !p.isOutOfStock);
    final a = products.first;
    final b = products.elementAt(1);

    final saved = MemorySavedStateService();
    final user = UserProvider(MemoryAccountService(), MemoryOrderService());
    final cart = CartProvider();
    final shop = ShopProvider();
    final sync = SavedStateSync(
      user: user,
      cart: cart,
      shop: shop,
      service: saved,
    )..start();
    await pumpEventQueue();

    // A guest's cart and wishlist are kept in this browser.
    cart.add(a, 0, quantity: 2);
    shop.toggleWishlist(b.id);
    await pumpEventQueue();
    final guest = jsonDecode(readLocal(SavedStateSync.guestKey)!) as Map;
    expect((guest['cart'] as List).single['quantity'], 2);
    expect(guest['wishlist'], [b.id]);

    // The account already had another item saved; logging in merges them.
    const account = 'demo';
    saved.byUser[account] = SavedState(
      cart: [(productId: b.id, variant: b.variants.first.label, quantity: 1)],
    );
    expect(await user.login(demoEmail, demoPassword), isNull);
    await pumpEventQueue();
    expect(user.uid, account);
    expect(cart.quantityOf(a.id, 0), 2);
    expect(cart.quantityOf(b.id, 0), 1);
    expect(shop.isWishlisted(b.id), isTrue);
    expect(saved.byUser[account]!.cart.length, 2);
    expect(readLocal(SavedStateSync.guestKey), isNull);

    // Changes while logged in are saved on the account.
    cart.remove(a.id, 0);
    await pumpEventQueue();
    expect(saved.byUser[account]!.cart.single.productId, b.id);

    // Logging out clears the screen; logging back in restores it.
    await user.logout();
    await pumpEventQueue();
    expect(cart.isEmpty, isTrue);
    expect(shop.wishlist, isEmpty);
    await user.login(demoEmail, demoPassword);
    await pumpEventQueue();
    expect(cart.quantityOf(b.id, 0), 1);
    expect(shop.isWishlisted(b.id), isTrue);

    sync.dispose();
  });
}
