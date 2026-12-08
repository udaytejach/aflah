import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product.dart';

/// Thrown with a message fit to show on screen.
class ReviewFailure implements Exception {
  const ReviewFailure(this.message);
  final String message;
}

/// Product reviews in `products/{productId}/reviews/{uid}`: one per person
/// per product. New reviews wait for an admin; only approved ones are shown
/// to everyone, and approving updates the product's rating.
abstract class ReviewService {
  /// Approved reviews, newest first.
  Stream<List<Review>> approved(String productId);

  /// The signed-in person's own review of [productId], in any status.
  Stream<Review?> mine(String productId, String uid);

  /// Throws [ReviewFailure].
  Future<void> submit({
    required String productId,
    required String productName,
    required String uid,
    required String name,
    required int rating,
    required String text,
  });
}

Review _review(String id, Map<String, dynamic> m) => Review(
  uid: id,
  name: '${m['name'] ?? ''}',
  city: 'Verified buyer',
  rating: ((m['rating'] as num?) ?? 0).toDouble(),
  text: '${m['text'] ?? ''}',
  createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  status: ReviewStatus.parse(m['status']),
);

class FirestoreReviewService implements ReviewService {
  FirestoreReviewService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String productId) =>
      _db.collection('products/$productId/reviews');

  @override
  Stream<List<Review>> approved(String productId) => _col(productId)
      .where('status', isEqualTo: ReviewStatus.approved.name)
      .snapshots()
      .map(
        (s) => [for (final d in s.docs) _review(d.id, d.data())]
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
              a.createdAt ?? DateTime(0),
            ),
          ),
      );

  @override
  Stream<Review?> mine(String productId, String uid) =>
      _col(productId)
          .doc(uid)
          .snapshots()
          .map((d) => d.exists ? _review(d.id, d.data()!) : null);

  @override
  Future<void> submit({
    required String productId,
    required String productName,
    required String uid,
    required String name,
    required int rating,
    required String text,
  }) async {
    try {
      await _col(productId).doc(uid).set({
        'uid': uid,
        'productId': productId,
        'productName': productName,
        'name': name,
        'rating': rating,
        'text': text,
        'status': ReviewStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ReviewFailure(switch (e.code) {
        // The rules allow one review per person, never rewritten.
        'permission-denied' => 'You have already reviewed this product.',
        'unavailable' => 'No connection. Check your internet and try again.',
        _ => 'Your review could not be sent (${e.code}). Please try again.',
      });
    }
  }
}

/// In-memory reviews, for tests. [approveAll] publishes on submit.
class MemoryReviewService implements ReviewService {
  MemoryReviewService({this.approveAll = false});
  final bool approveAll;
  final _byProduct = <String, Map<String, Review>>{};
  final _changes = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<List<Review>> approved(String productId) => _watch(
    () => [
      for (final r in (_byProduct[productId] ?? const {}).values)
        if (r.status == ReviewStatus.approved) r,
    ],
  );

  @override
  Stream<Review?> mine(String productId, String uid) =>
      _watch(() => _byProduct[productId]?[uid]);

  @override
  Future<void> submit({
    required String productId,
    required String productName,
    required String uid,
    required String name,
    required int rating,
    required String text,
  }) async {
    final reviews = _byProduct[productId] ??= {};
    if (reviews.containsKey(uid)) {
      throw const ReviewFailure('You have already reviewed this product.');
    }
    reviews[uid] = Review(
      uid: uid,
      name: name,
      city: 'Verified buyer',
      rating: rating.toDouble(),
      text: text,
      createdAt: DateTime.now(),
      status: approveAll ? ReviewStatus.approved : ReviewStatus.pending,
    );
    _changes.add(null);
  }
}
