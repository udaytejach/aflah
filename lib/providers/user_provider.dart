import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../models/order.dart';

class UserProvider extends ChangeNotifier {
  bool _loggedIn = false;
  String name = 'Demo User';
  String email = 'demo@aflah.qa';
  String phone = '+974 3312 4567';
  final List<Address> addresses = [demoAddress, demoOfficeAddress];
  final List<Order> _orders = buildSampleOrders();

  bool get isLoggedIn => _loggedIn;
  List<Order> get orders => List.unmodifiable(_orders);

  void loginDemo() {
    _loggedIn = true;
    name = 'Demo User';
    email = 'demo@aflah.qa';
    notifyListeners();
  }

  void login({required String email, String? name}) {
    _loggedIn = true;
    this.email = email;
    this.name = (name == null || name.trim().isEmpty)
        ? email.split('@').first
        : name.trim();
    notifyListeners();
  }

  void logout() {
    _loggedIn = false;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    this.name = name;
    this.email = email;
    this.phone = phone;
    notifyListeners();
  }

  void addAddress(Address a) {
    addresses.add(a);
    notifyListeners();
  }

  void removeAddress(Address a) {
    addresses.remove(a);
    notifyListeners();
  }

  void addOrder(Order order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  Order? findOrder(String id) {
    final normalized = id.trim().toUpperCase().replaceAll('#', '');
    for (final o in _orders) {
      if (o.id == normalized) return o;
    }
    return null;
  }
}
