import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/catalog_service.dart';
import '../services/store_settings.dart';

/// Builds a sized Unsplash image URL.
String unsplash(String id, {int w = 900}) =>
    'https://images.unsplash.com/photo-$id?auto=format&fit=crop&w=$w&q=80';

/// Curated image ids (all verified to resolve).
class Img {
  Img._();
  static const oil = '1474979266404-7eaacbcd87c5';
  static const kitchen = '1556910103-1c02745aae4d';
  static const rice = '1586201375761-83865001e31c';
  static const bread = '1509440159596-0249088772ff';
  static const pulses = '1515543904379-3d757afe72e4';
  static const spices = '1596040033229-a9821ebd058d';
  static const spices2 = '1532336414038-cf19250c5757';
  static const honey = '1587049352851-8d4e89133924';
  static const honey2 = '1558642452-9d2a7deb7f62';
  static const snacks = '1601050690597-df0568f70950';
  static const tea = '1564890369478-c89ca6d9cde9';
  static const coffee = '1447933601403-0c6688de566e';
  static const coffeeCup = '1495474472287-4d71bcdd2085';
  static const superfood = '1490474418585-ba9bad8fd0ea';
  static const jars = '1471193945509-9ad0617afabf';
  static const gourmet = '1513201099705-a9746e1e201f';
  static const grocery = '1542838132-92c53300491e';
  static const market = '1488459716781-31db52582fe9';
  static const farmCows = '1500937386664-56d1dfef3854';
  static const farmField = '1464226184884-fa280b87c399';
  static const wheat = '1574323347407-f5e1ad6d020b';
  static const seedlings = '1416879595882-3373a0480b5b';
  static const plate = '1546833999-b9f581a1996d';
  static const breakfast = '1505576399279-565b52d4ac71';
  static const misc1 = '1606914501449-5a96b6ce24ca';
  static const misc2 = '1601493700631-2b16ec4b4716';
  static const misc3 = '1471943311424-646960669fbc';
  static const misc4 = '1585032226651-759b368d7246';
  static const misc5 = '1610725664285-7c57e6eeac3f';
  static const misc6 = '1473093295043-cdd812d0e601';
  static const misc7 = '1498837167922-ddd27525d352';
  static const leaves = '1501004318641-b39e6451bec6';
  static const almonds = '1508061253366-f7da158b6d46';
  static const curry = '1585937421612-70a008356fbe';
}

// ---------------------------------------------------------------------------
// Catalog: live from Firestore (see services/catalog_service.dart)
// ---------------------------------------------------------------------------

List<Category> get categories => Catalog.instance.categories;
List<Product> get products => Catalog.instance.products;

Category? categoryById(String? id) {
  for (final c in categories) {
    if (c.id == id) return c;
  }
  return null;
}

Product? productById(String id) {
  for (final p in products) {
    if (p.id == id) return p;
  }
  return null;
}

/// Products marked as bestsellers in the admin panel, or the first few
/// in-stock products while none are marked.
/// Average rating across all approved reviews, and how many there are.
({double average, int count}) get storeRating {
  var sum = 0.0;
  var count = 0;
  for (final p in products) {
    sum += p.rating * p.reviewCount;
    count += p.reviewCount;
  }
  return (average: count == 0 ? 0 : sum / count, count: count);
}

List<Product> get bestsellers {
  final marked = products.where((p) => p.isBestseller).toList();
  if (marked.isNotEmpty) return marked;
  return products.where((p) => !p.isOutOfStock).take(8).toList();
}

// ---------------------------------------------------------------------------
// Testimonials
// ---------------------------------------------------------------------------

class Testimonial {
  final String name;
  final String city;
  final String product;
  final String duration;
  final String quote;

  const Testimonial({
    required this.name,
    required this.city,
    required this.product,
    required this.duration,
    required this.quote,
  });
}

const List<Testimonial> testimonials = [
  Testimonial(
    name: 'Meera',
    city: 'Doha',
    product: 'Cold-Pressed Coconut Oil',
    duration: '3 years',
    quote: 'I started with one bottle of coconut oil. Now my whole pantry is AFLAH. I never have to read the label twice.',
  ),
  Testimonial(
    name: 'Arjun',
    city: 'Lusail',
    product: 'Low GI Sonamasuri Rice',
    duration: '2 years',
    quote: 'My father\'s sugar readings improved after we switched rice and oil. The lab reports convinced me.',
  ),
  Testimonial(
    name: 'Fatima',
    city: 'Al Wakrah',
    product: 'A2 Gir Cow Desi Ghee',
    duration: '4 years',
    quote: 'The lab reports on every product page are why I stayed. Nothing else I buy is this transparent.',
  ),
  Testimonial(
    name: 'Rohan',
    city: 'Al Rayyan',
    product: 'Filter Coffee Powder',
    duration: '18 months',
    quote: 'Delivery is always on time and plastic-light. The coffee is consistently fresh, batch after batch.',
  ),
];

// ---------------------------------------------------------------------------
// Addresses & sample orders
// ---------------------------------------------------------------------------

const Address demoAddress = Address(
  label: 'Home',
  name: 'Demo User',
  phone: '+974 3312 4567',
  line1: 'Building 24, Street 850, Flat 402',
  line2: 'Near Al Bidda Park',
  city: 'Doha',
  area: 'Al Bidda',
  zone: '3',
);

const Address demoOfficeAddress = Address(
  label: 'Office',
  name: 'Demo User',
  phone: '+974 3312 4567',
  line1: 'Tornado Tower, Majlis Al Taawon Street',
  city: 'Doha',
  area: 'West Bay',
  zone: '61',
);

// ---------------------------------------------------------------------------
// Misc copy
// ---------------------------------------------------------------------------

/// Banner lines; the first follows the admin's delivery settings.
List<String> get announcements => [
  'Free delivery across Qatar on orders of '
      'QAR ${_amount(StoreSettings.instance.delivery.freeAbove)} or more',
  'Fresh stock every week • Easy 7-day returns',
  'Organic and General Grocery ranges • Delivered across Qatar',
];

String _amount(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

// ---------------------------------------------------------------------------
// Company contact details
// ---------------------------------------------------------------------------

class ContactInfo {
  ContactInfo._();
  static const company = 'Aflah Tech Trading and Contracting and Services';
  static const email = 'info@aflah.qa';
  static const phone = '(974) 4447 8864';
  static const mobile = '(974) 5586 0572';
}
