import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../models/order.dart';
import 'account_service.dart';
import 'store_settings.dart';

/// Thrown with a message fit to show on screen.
class OrderFailure implements Exception {
  const OrderFailure(this.message);
  final String message;
}

/// What checkout sends to place an order.
class NewOrder {
  const NewOrder({
    required this.account,
    required this.lines,
    required this.address,
    required this.paymentMethod,
    this.creditUntil,
  });

  final Account account;
  final List<OrderLine> lines;
  final Address address;
  final String paymentMethod;

  /// For a credit order: the day the customer proposes to pay by. The admin
  /// may change it later; the proposal is kept as `creditRequested`.
  final DateTime? creditUntil;

  double get subtotal => lines.fold(0.0, (s, l) => s + l.total);
}

/// Order number series: business owners POB, everyone else POU.
String seriesFor(AccountType type) =>
    type == AccountType.business ? 'POB' : 'POU';

/// POU + 7 -> POU_000007.
String orderNumber(String series, int seq) =>
    '${series}_${seq.toString().padLeft(6, '0')}';

abstract class OrderService {
  /// The signed-in person's orders, newest first.
  Stream<List<Order>> ordersOf(String uid);

  /// Numbers the order, applies the current delivery charges and saves it.
  /// Throws [OrderFailure].
  Future<Order> place(NewOrder order);
}

class FirestoreOrderService implements OrderService {
  FirestoreOrderService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  @override
  Stream<List<Order>> ordersOf(String uid) => _db
      .collection('orders')
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map(
        (s) =>
            [for (final d in s.docs) Order.fromMap(d.id, d.data())]
              ..sort((a, b) => b.placedOn.compareTo(a.placedOn)),
      );

  @override
  Future<Order> place(NewOrder o) async {
    final series = seriesFor(o.account.type);
    final counterRef = _db.doc('counters/$series');
    final settingsRef = _db.doc('settings/delivery');
    // Kept outside the transaction: on the web its return value passes
    // through JavaScript, which can't carry Dart values.
    late String id;
    late Map<String, Object?> data;
    try {
      await _db.runTransaction<void>((tx) async {
        // Delivery charges are read from the admin's settings at the moment
        // the order is placed; the security rules check them again.
        final settingsSnap = await tx.get(settingsRef);
        if (!settingsSnap.exists) {
          throw const OrderFailure(
            'Delivery charges are not set up yet. Please try again later.',
          );
        }
        final settings = DeliverySettings.fromMap(settingsSnap.data());
        final rawFee = settingsSnap.data()!['fee'] as num;
        final rawFreeAbove = settingsSnap.data()!['freeAbove'] as num;

        final counter = await tx.get(counterRef);
        final seq = ((counter.data()?['last'] as num?) ?? 0).toInt() + 1;
        id = orderNumber(series, seq);

        final subtotal = o.subtotal;
        // Business accounts never pay delivery.
        final shipping = series == 'POB' || subtotal >= settings.freeAbove
            ? 0
            : rawFee;
        data = <String, Object?>{
          'uid': o.account.uid,
          'series': series,
          'seq': seq,
          'customer': {
            'name': o.account.name,
            'email': o.account.email,
            'phone': o.account.phone,
            'type': o.account.type.name,
            'businessName': o.account.businessName,
          },
          'address': o.address.toMap(),
          'lines': [for (final l in o.lines) l.toMap()],
          'subtotal': subtotal,
          'deliveryFee': rawFee,
          'freeDeliveryAbove': rawFreeAbove,
          'shipping': shipping,
          'total': subtotal + shipping,
          'deliveryMethod': shipping == 0 ? 'Free Delivery' : 'Delivery',
          'paymentMethod': o.paymentMethod,
          if (o.creditUntil case final until?) ...{
            'credit': {'dueDate': Timestamp.fromDate(until)},
            'creditRequested': {'dueDate': Timestamp.fromDate(until)},
          },
          'paymentStatus': 'pending',
          'status': OrderStatus.placed.name,
          'history': [
            {'status': OrderStatus.placed.name, 'at': Timestamp.now()},
          ],
          'createdAt': FieldValue.serverTimestamp(),
        };
        tx.set(_db.doc('orders/$id'), data);
        tx.set(counterRef, {'last': seq});
      });
      return Order.fromMap(id, {...data, 'createdAt': Timestamp.now()});
    } on OrderFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw OrderFailure(switch (e.code) {
        'permission-denied' =>
          'Your order could not be placed. Delivery charges may have just '
              'changed; please review your order and try again.',
        'unavailable' => 'No connection. Check your internet and try again.',
        _ => 'Your order could not be placed (${e.code}). Please try again.',
      });
    }
  }
}

/// In-memory orders, for tests. Same numbering and delivery rules.
class MemoryOrderService implements OrderService {
  MemoryOrderService({this.settings = DeliverySettings.fallback});
  DeliverySettings settings;
  final _orders = <String, (String uid, Order order)>{};
  final _last = <String, int>{};
  final _changes = StreamController<void>.broadcast();

  List<Order> _of(String uid) => [
    for (final (u, o) in _orders.values)
      if (u == uid) o,
  ]..sort((a, b) => b.placedOn.compareTo(a.placedOn));

  @override
  Stream<List<Order>> ordersOf(String uid) async* {
    yield _of(uid);
    await for (final _ in _changes.stream) {
      yield _of(uid);
    }
  }

  @override
  Future<Order> place(NewOrder o) async {
    final series = seriesFor(o.account.type);
    final seq = (_last[series] ?? 0) + 1;
    _last[series] = seq;
    final shipping = settings.shippingFor(
      o.subtotal,
      business: o.account.isBusiness,
    );
    final order = Order(
      id: orderNumber(series, seq),
      placedOn: DateTime.now(),
      lines: o.lines,
      subtotal: o.subtotal,
      shipping: shipping,
      total: o.subtotal + shipping,
      status: OrderStatus.placed,
      address: o.address,
      deliveryMethod: shipping == 0 ? 'Free Delivery' : 'Delivery',
      paymentMethod: o.paymentMethod,
      creditUntil: o.creditUntil,
      estimatedDelivery: DateTime.now().add(const Duration(days: 3)),
    );
    _orders[order.id] = (o.account.uid, order);
    _changes.add(null);
    return order;
  }
}
