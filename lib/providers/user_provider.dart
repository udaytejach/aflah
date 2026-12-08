import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../services/account_service.dart';
import '../services/address_service.dart';
import '../services/order_service.dart';

/// The signed-in customer or business owner. Identity, orders and saved
/// addresses all come from Firebase.
class UserProvider extends ChangeNotifier {
  UserProvider(this._service, this._orderService, [AddressService? addresses])
    : _addressService = addresses ?? MemoryAddressService() {
    _sub = _service.accountChanges().listen((a) {
      final uidChanged = a?.uid != _account?.uid;
      _account = a;
      if (uidChanged) {
        _watchOrders();
        _watchAddresses();
      }
      notifyListeners();
    });
  }

  final AccountService _service;
  final OrderService _orderService;
  final AddressService _addressService;
  StreamSubscription<List<Address>>? _addressesSub;
  List<Address> _addresses = [];

  /// The signed-in person's saved addresses, oldest first.
  List<Address> get addresses => List.unmodifiable(_addresses);

  void _watchAddresses() {
    _addressesSub?.cancel();
    _addressesSub = null;
    _addresses = [];
    final uid = _account?.uid;
    if (uid == null) return;
    _addressesSub = _addressService.addressesOf(uid).listen((list) {
      _addresses = list;
      notifyListeners();
    }, onError: (Object _) {});
  }

  late final StreamSubscription<Account?> _sub;
  StreamSubscription<List<Order>>? _ordersSub;
  Account? _account;
  bool _busy = false;

  List<Order> _orders = [];
  bool _ordersLoaded = false;

  /// False until the signed-in person's orders have arrived.
  bool get ordersLoaded => _ordersLoaded;

  void _watchOrders() {
    _ordersSub?.cancel();
    _ordersSub = null;
    _orders = [];
    _ordersLoaded = false;
    final uid = _account?.uid;
    if (uid == null) return;
    _ordersSub = _orderService
        .ordersOf(uid)
        .listen(
          (list) {
            _orders = list;
            _ordersLoaded = true;
            notifyListeners();
          },
          onError: (Object _) {
            // Show the page (empty) rather than a spinner forever.
            _ordersLoaded = true;
            notifyListeners();
          },
        );
  }

  bool get isLoggedIn => _account != null;
  String? get uid => _account?.uid;
  bool get busy => _busy;
  String get name {
    final n = _account?.name.trim() ?? '';
    return n.isEmpty ? (_account?.email.split('@').first ?? '') : n;
  }

  String get email => _account?.email ?? '';
  String get phone => _account?.phone ?? '';
  bool get isBusiness => _account?.isBusiness ?? false;
  String get businessName => _account?.businessName ?? '';
  List<Order> get orders => List.unmodifiable(_orders);

  /// Why the last sign-out happened without the user asking, if it did.
  String? get signedOutReason => _service.signedOutReason;

  /// Each returns an error message, or null on success.
  Future<String?> login(String email, String password) =>
      _run(() => _service.signIn(email.trim().toLowerCase(), password));

  Future<String?> loginDemo() => login(demoEmail, demoPassword);

  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) => _run(
    () => _service.register(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      password: password,
    ),
  );

  Future<String?> updateProfile({
    required String name,
    required String phone,
  }) => _run(
    () => _service.updateProfile(name: name.trim(), phone: phone.trim()),
  );

  Future<void> logout() => _service.signOut();

  Future<String?> _run(Future<void> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on AccountFailure catch (f) {
      return f.message;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _addressesSub?.cancel();
    _ordersSub?.cancel();
    _sub.cancel();
    super.dispose();
  }

  /// Each returns an error message, or null once saved.
  Future<String?> addAddress(Address a) => _saveAddress(
    (uid) => _addressService.add(uid, a),
    'Could not save the address.',
  );

  Future<String?> updateAddress(Address a) => _saveAddress(
    (uid) => _addressService.update(uid, a),
    'Could not update the address.',
  );

  Future<String?> removeAddress(Address a) => _saveAddress(
    (uid) => _addressService.remove(uid, a.id),
    'Could not remove the address.',
  );

  Future<String?> _saveAddress(
    Future<void> Function(String uid) write,
    String failure,
  ) async {
    final uid = _account?.uid;
    if (uid == null) return 'Please log in first.';
    try {
      await write(uid);
      return null;
    } catch (_) {
      return '$failure Check your connection and try again.';
    }
  }

  /// Places an order for the signed-in account. Throws [OrderFailure].
  Future<Order> placeOrder({
    required List<OrderLine> lines,
    required Address address,
    required String paymentMethod,
  }) async {
    final account = _account;
    if (account == null) {
      throw const OrderFailure('Please log in to place your order.');
    }
    final order = await _orderService.place(
      NewOrder(
        account: account,
        lines: lines,
        address: address,
        paymentMethod: paymentMethod,
      ),
    );
    // Show it straight away; the live list confirms it shortly after.
    if (!_orders.any((o) => o.id == order.id)) {
      _orders = [order, ..._orders];
      notifyListeners();
    }
    return order;
  }

  Order? findOrder(String id) {
    final normalized = id.trim().toUpperCase().replaceAll('#', '');
    for (final o in _orders) {
      if (o.id == normalized) return o;
    }
    return null;
  }
}
