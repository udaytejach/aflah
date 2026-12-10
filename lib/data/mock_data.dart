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

  /// Commercial Registration (CR) number. Shown in the Terms &
  /// Conditions once filled in; Qatar's e-commerce law expects it.
  static const crNumber = '';
}
