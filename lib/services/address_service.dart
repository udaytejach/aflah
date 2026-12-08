import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order.dart';

/// A person's saved delivery addresses, kept in `users/{uid}/addresses`.
/// Only that person may read or change them.
abstract class AddressService {
  /// Saved addresses, oldest first.
  Stream<List<Address>> addressesOf(String uid);

  Future<void> add(String uid, Address address);

  Future<void> update(String uid, Address address);

  Future<void> remove(String uid, String addressId);
}

class FirestoreAddressService implements AddressService {
  FirestoreAddressService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users/$uid/addresses');

  @override
  Stream<List<Address>> addressesOf(String uid) => _col(uid)
      .orderBy('createdAt')
      .snapshots()
      .map((s) => [for (final d in s.docs) Address.fromSaved(d.id, d.data())]);

  @override
  Future<void> add(String uid, Address a) =>
      _col(uid)
          .add({...a.toSavedMap(), 'createdAt': FieldValue.serverTimestamp()});

  @override
  Future<void> update(String uid, Address a) =>
      _col(uid).doc(a.id).update(a.toSavedMap());

  @override
  Future<void> remove(String uid, String id) => _col(uid).doc(id).delete();
}

/// In-memory addresses, for tests.
class MemoryAddressService implements AddressService {
  final _byUser = <String, List<Address>>{};
  final _changes = StreamController<void>.broadcast();
  var _next = 0;

  List<Address> _of(String uid) => List.unmodifiable(_byUser[uid] ?? const []);

  @override
  Stream<List<Address>> addressesOf(String uid) async* {
    yield _of(uid);
    await for (final _ in _changes.stream) {
      yield _of(uid);
    }
  }

  @override
  Future<void> add(String uid, Address a) async {
    (_byUser[uid] ??= []).add(a.copyWith(id: 'a${++_next}'));
    _changes.add(null);
  }

  @override
  Future<void> update(String uid, Address a) async {
    final list = _byUser[uid] ?? [];
    final i = list.indexWhere((x) => x.id == a.id);
    if (i >= 0) list[i] = a;
    _changes.add(null);
  }

  @override
  Future<void> remove(String uid, String id) async {
    _byUser[uid]?.removeWhere((a) => a.id == id);
    _changes.add(null);
  }
}
