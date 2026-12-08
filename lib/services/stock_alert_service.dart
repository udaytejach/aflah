import 'package:cloud_firestore/cloud_firestore.dart';

import 'local_store.dart';

/// "Notify me when back in stock" requests, in `stockAlerts`. Anyone may
/// add one; only admins can read them, in the admin panel.
abstract class StockAlertService {
  /// Throws on failure.
  Future<void> request({
    required String productId,
    required String productName,
    required String email,
    String? uid,
  });
}

/// Products this browser already asked about, so the page can say so after
/// a reload (the requests themselves are not readable by customers).
class StockAlertMemory {
  StockAlertMemory._();
  static const _key = 'aflah.stockAlerts';

  static Set<String> get products =>
      (readLocal(_key) ?? '').split(',').where((s) => s.isNotEmpty).toSet();

  static void remember(String productId) =>
      writeLocal(_key, ({...products, productId}.toList()..sort()).join(','));
}

class FirestoreStockAlertService implements StockAlertService {
  FirestoreStockAlertService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  @override
  Future<void> request({
    required String productId,
    required String productName,
    required String email,
    String? uid,
  }) => _db.collection('stockAlerts').add({
    'productId': productId,
    'productName': productName,
    'email': email.trim().toLowerCase(),
    'uid': uid,
    'status': 'waiting',
    'createdAt': FieldValue.serverTimestamp(),
  });
}

/// In-memory requests, for tests.
class MemoryStockAlertService implements StockAlertService {
  final requests = <({String productId, String email})>[];

  @override
  Future<void> request({
    required String productId,
    required String productName,
    required String email,
    String? uid,
  }) async => requests.add((productId: productId, email: email));
}
