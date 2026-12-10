import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

/// Delivery charges set in the admin panel (`settings/delivery`). No
/// taxes are added to orders.
class DeliverySettings {
  const DeliverySettings({required this.fee, required this.freeAbove});

  /// Charged when the order subtotal is below [freeAbove].
  final double fee;

  /// Orders of this subtotal or more deliver free.
  final double freeAbove;

  /// Used until the admin's settings have loaded.
  static const fallback = DeliverySettings(fee: 20, freeAbove: 100);

  /// Business accounts never pay delivery; everyone else pays [fee] below
  /// [freeAbove].
  double shippingFor(double subtotal, {bool business = false}) =>
      business || subtotal >= freeAbove ? 0 : fee;

  factory DeliverySettings.fromMap(Map<String, dynamic>? m) => m == null
      ? fallback
      : DeliverySettings(
          fee: ((m['fee'] as num?) ?? fallback.fee).toDouble(),
          freeAbove: ((m['freeAbove'] as num?) ?? fallback.freeAbove)
              .toDouble(),
        );
}

abstract class SettingsSource {
  Stream<DeliverySettings> delivery();
}

class FirestoreSettingsSource implements SettingsSource {
  FirestoreSettingsSource([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  @override
  Stream<DeliverySettings> delivery() => _db
      .doc('settings/delivery')
      .snapshots()
      .map((s) => DeliverySettings.fromMap(s.data()));
}

class MemorySettingsSource implements SettingsSource {
  MemorySettingsSource([this.value = DeliverySettings.fallback]);
  final DeliverySettings value;
  @override
  Stream<DeliverySettings> delivery() => Stream.value(value);
}

/// Live store settings, for showing charges in the cart and checkout. The
/// order itself re-reads them when it is placed (see OrderService).
class StoreSettings extends ChangeNotifier {
  StoreSettings._();
  static final instance = StoreSettings._();

  DeliverySettings _delivery = DeliverySettings.fallback;
  DeliverySettings get delivery => _delivery;
  StreamSubscription<DeliverySettings>? _sub;

  /// Completes once the settings have loaded (or failed; the fallback
  /// stays in place then).
  Future<void> start(SettingsSource source) {
    _sub?.cancel();
    final first = Completer<void>();
    _sub = source.delivery().listen(
      (d) {
        _delivery = d;
        if (!first.isCompleted) first.complete();
        notifyListeners();
      },
      onError: (Object _) {
        if (!first.isCompleted) first.complete();
      },
    );
    return first.future;
  }
}
