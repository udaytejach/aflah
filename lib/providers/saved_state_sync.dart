import 'dart:async';
import 'dart:convert';

import '../models/product.dart';
import '../services/catalog_service.dart';
import '../services/local_store.dart';
import '../services/saved_state_service.dart';
import 'cart_provider.dart';
import 'shop_provider.dart';
import 'user_provider.dart';

/// Keeps the cart and wishlist across reloads and devices. A guest's are
/// kept in this browser; when they log in, those are merged into the ones
/// saved on their account, and from then on every change is saved there.
/// Logging out clears both from the screen.
class SavedStateSync {
  SavedStateSync({
    required this.user,
    required this.cart,
    required this.shop,
    required this.service,
    Catalog? catalog,
  }) : catalog = catalog ?? Catalog.instance;

  final UserProvider user;
  final CartProvider cart;
  final ShopProvider shop;
  final SavedStateService service;
  final Catalog catalog;

  static const guestKey = 'aflah.guestState';

  String? _uid;

  /// True while the screen is being filled from saved data, so that filling
  /// it isn't saved straight back.
  bool _applying = false;

  /// Waiting to be applied until the catalog has loaded its products.
  SavedState? _waiting;

  /// False until the account's saved state has been loaded; changes made
  /// before then are kept and merged in, never saved over it.
  bool _ready = false;
  bool _saveQueued = false;

  /// Begins after the current build: restoring notifies the cart and
  /// wishlist, which must not happen while the app is being built.
  void start() => scheduleMicrotask(_start);

  bool _disposed = false;

  void _start() {
    if (_disposed) return;
    _uid = user.uid;
    user.addListener(_onUser);
    cart.addListener(_onChange);
    shop.addListener(_onChange);
    catalog.addListener(_onCatalog);
    if (_uid == null) {
      _apply(_readGuest());
      _ready = true;
    } else {
      _loadAccount(_uid!, const SavedState());
    }
  }

  void dispose() {
    _disposed = true;
    user.removeListener(_onUser);
    cart.removeListener(_onChange);
    shop.removeListener(_onChange);
    catalog.removeListener(_onCatalog);
  }

  SavedState get _current =>
      SavedState(cart: cart.savedLines, wishlist: shop.wishlist);

  SavedState _readGuest() {
    final raw = readLocal(guestKey);
    if (raw == null) return const SavedState();
    try {
      return SavedState.fromMap(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return const SavedState(); // unreadable: start afresh
    }
  }

  void _onUser() {
    final uid = user.uid;
    if (uid == _uid) return;
    final guest = _uid == null ? _current : const SavedState();
    _uid = uid;
    if (uid == null) {
      // Logged out: nothing private stays on screen.
      _ready = true;
      _apply(const SavedState());
      writeLocal(guestKey, null);
    } else {
      _loadAccount(uid, guest);
    }
  }

  Future<void> _loadAccount(String uid, SavedState guest) async {
    _ready = false;
    SavedState saved;
    try {
      saved = await service.load(uid);
    } catch (_) {
      saved = const SavedState(); // offline: keep what's on screen
    }
    if (_uid != uid) return; // switched account meanwhile
    // Anything added while loading is kept too.
    final merged = saved.merge(guest).merge(_current);
    writeLocal(guestKey, null);
    _ready = true;
    _apply(merged);
    _queueSave();
  }

  void _onCatalog() {
    final w = _waiting;
    if (w != null && catalog.products.isNotEmpty) _apply(w);
  }

  Product? _find(String id) {
    for (final p in catalog.products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _apply(SavedState s) {
    // Cart lines need products; wait for the catalog if it isn't in yet.
    _waiting = s.cart.isNotEmpty && catalog.products.isEmpty ? s : null;
    if (s.isEmpty && cart.isEmpty && shop.wishlist.isEmpty) return;
    _applying = true;
    try {
      cart.restore(s.cart, _find);
      shop.setWishlist(s.wishlist);
    } finally {
      _applying = false;
    }
  }

  void _onChange() {
    if (_applying || !_ready) return;
    _waiting = null; // the person changed things; don't overwrite them
    _queueSave();
  }

  /// Saves once per burst of changes.
  void _queueSave() {
    if (_saveQueued) return;
    _saveQueued = true;
    scheduleMicrotask(() {
      _saveQueued = false;
      final uid = _uid;
      final state = _current;
      if (uid == null) {
        writeLocal(guestKey, state.isEmpty ? null : jsonEncode(state.toMap()));
      } else {
        unawaited(service.save(uid, state).catchError((Object _) {}));
      }
    });
  }
}
