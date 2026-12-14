import 'package:cloud_firestore/cloud_firestore.dart';

/// A slide in the home-page slider, set up in the admin panel.
class Promotion {
  const Promotion({
    required this.id,
    required this.imageUrl,
    this.title = '',
    this.subtitle = '',
    this.buttonText = '',
    this.link = '',
    this.sortOrder = 0,
  });

  final String id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final String buttonText;

  /// A store path, e.g. /shop; the shop when empty.
  final String link;
  final int sortOrder;

  static Promotion? fromMap(String id, Map<String, dynamic> m) {
    final url = '${m['imageUrl'] ?? ''}';
    if (m['active'] == false || url.isEmpty) return null;
    return Promotion(
      id: id,
      imageUrl: url,
      title: '${m['title'] ?? ''}',
      subtitle: '${m['subtitle'] ?? ''}',
      buttonText: '${m['buttonText'] ?? ''}',
      link: '${m['link'] ?? ''}',
      sortOrder: ((m['sortOrder'] as num?) ?? 0).toInt(),
    );
  }
}

/// Active promotions, in slider order.
abstract class PromotionService {
  Stream<List<Promotion>> watch();
}

List<Promotion> _ordered(Iterable<Promotion> xs) => [...xs]
  ..sort((a, b) {
    final c = a.sortOrder.compareTo(b.sortOrder);
    return c != 0 ? c : a.id.compareTo(b.id);
  });

class FirestorePromotionService implements PromotionService {
  FirestorePromotionService([FirebaseFirestore? db])
    : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  @override
  Stream<List<Promotion>> watch() => _db
      .collection('promotions')
      .snapshots()
      .map(
        (s) => _ordered([
          for (final d in s.docs) ?Promotion.fromMap(d.id, d.data()),
        ]),
      )
      // No slider rather than an error, e.g. before the rules are deployed.
      .handleError((Object _) {});
}

class MemoryPromotionService implements PromotionService {
  MemoryPromotionService([this.items = const []]);
  final List<Promotion> items;

  @override
  Stream<List<Promotion>> watch() => Stream.value(_ordered(items));
}
