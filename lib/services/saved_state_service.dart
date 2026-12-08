import 'package:cloud_firestore/cloud_firestore.dart';

/// One cart line as stored: product, size label and quantity.
typedef SavedCartLine = ({String productId, String variant, int quantity});

/// A person's cart and wishlist.
class SavedState {
  const SavedState({this.cart = const [], this.wishlist = const {}});
  final List<SavedCartLine> cart;
  final Set<String> wishlist;

  bool get isEmpty => cart.isEmpty && wishlist.isEmpty;

  Map<String, Object?> toMap() => {
    'cart': [
      for (final l in cart)
        {
          'productId': l.productId,
          'variant': l.variant,
          'quantity': l.quantity,
        },
    ],
    'wishlist': wishlist.toList()..sort(),
  };

  factory SavedState.fromMap(Map<String, dynamic>? m) => SavedState(
    cart: [
      for (final raw in (m?['cart'] as List?) ?? const [])
        if (raw is Map)
          (
            productId: '${raw['productId'] ?? ''}',
            variant: '${raw['variant'] ?? ''}',
            quantity: ((raw['quantity'] as num?) ?? 0).toInt(),
          ),
    ]..removeWhere((l) => l.productId.isEmpty || l.quantity <= 0),
    wishlist: {for (final id in (m?['wishlist'] as List?) ?? const []) '$id'}
      ..remove(''),
  );

  /// This state with [other] added: wishlists combined, and for a line in
  /// both carts the larger quantity kept.
  SavedState merge(SavedState other) {
    final lines = <String, SavedCartLine>{};
    for (final l in [...cart, ...other.cart]) {
      final k = '${l.productId}::${l.variant}';
      final had = lines[k];
      if (had == null || l.quantity > had.quantity) lines[k] = l;
    }
    return SavedState(
      cart: lines.values.toList(),
      wishlist: {...wishlist, ...other.wishlist},
    );
  }
}

/// The signed-in person's cart and wishlist, in
/// `users/{uid}/private/state`. Only they may read or write it.
abstract class SavedStateService {
  Future<SavedState> load(String uid);
  Future<void> save(String uid, SavedState state);
}

class FirestoreSavedStateService implements SavedStateService {
  FirestoreSavedStateService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.doc('users/$uid/private/state');

  @override
  Future<SavedState> load(String uid) async =>
      SavedState.fromMap((await _doc(uid).get()).data());

  @override
  Future<void> save(String uid, SavedState s) =>
      _doc(uid).set({...s.toMap(), 'updatedAt': FieldValue.serverTimestamp()});
}

/// In-memory saved state, for tests.
class MemorySavedStateService implements SavedStateService {
  final byUser = <String, SavedState>{};

  @override
  Future<SavedState> load(String uid) async =>
      byUser[uid] ?? const SavedState();

  @override
  Future<void> save(String uid, SavedState s) async => byUser[uid] = s;
}
