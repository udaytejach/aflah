import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/category.dart';
import '../models/order.dart';
import '../models/product.dart';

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
// Categories
// ---------------------------------------------------------------------------

final List<Category> categories = [
  Category(
    id: 'oils-ghee',
    name: 'Cold Pressed Oils & Ghee',
    shortName: 'Oils & Ghee',
    description:
        'Wood-pressed at low temperatures, never refined, never blended.',
    imageUrl: unsplash(Img.oil, w: 500),
    icon: LucideIcons.droplet,
  ),
  Category(
    id: 'rice-millets',
    name: 'Rice, Millets & Pasta',
    shortName: 'Rice & Millets',
    description: 'Heritage and low-GI grains, hand-sorted and unpolished.',
    imageUrl: unsplash(Img.rice, w: 500),
    icon: LucideIcons.wheat,
  ),
  Category(
    id: 'flours',
    name: 'Flours (Atta & Specialty)',
    shortName: 'Flours',
    description: 'Stone-ground in small batches to keep the bran and germ.',
    imageUrl: unsplash(Img.bread, w: 500),
    icon: LucideIcons.croissant,
  ),
  Category(
    id: 'pulses',
    name: 'Pulses & Dals',
    shortName: 'Pulses & Dals',
    description: 'Unpolished dals with no oil, no colour, no shortcuts.',
    imageUrl: unsplash(Img.pulses, w: 500),
    icon: LucideIcons.bean,
  ),
  Category(
    id: 'spices',
    name: 'Spices, Pastes & Masalas',
    shortName: 'Spices',
    description: 'Single-origin spices with their natural oils intact.',
    imageUrl: unsplash(Img.spices, w: 500),
    icon: LucideIcons.flame,
  ),
  Category(
    id: 'sweeteners',
    name: 'Sweeteners (Jaggery, Honey, Sugar)',
    shortName: 'Sweeteners',
    description: 'Unrefined sweetness, the way your grandmother knew it.',
    imageUrl: unsplash(Img.honey, w: 500),
    icon: LucideIcons.droplet,
  ),
  Category(
    id: 'snacks',
    name: 'Healthy Snacks',
    shortName: 'Snacks',
    description:
        'Millet-based, cold-pressed-oil snacks for guilt-free munching.',
    imageUrl: unsplash(Img.snacks, w: 500),
    icon: LucideIcons.cookie,
  ),
  Category(
    id: 'tea-coffee',
    name: 'Tea & Coffee',
    shortName: 'Tea & Coffee',
    description: 'Estate-direct brews from the Nilgiris and Chikmagalur.',
    imageUrl: unsplash(Img.coffee, w: 500),
    icon: LucideIcons.coffee,
  ),
  Category(
    id: 'superfoods',
    name: 'Superfoods',
    shortName: 'Superfoods',
    description: 'Nutrient-dense seeds, powders and greens.',
    imageUrl: unsplash(Img.superfood, w: 500),
    icon: LucideIcons.sprout,
  ),
  Category(
    id: 'condiments',
    name: 'Condiments & Pickles',
    shortName: 'Pickles',
    description: 'Sun-cured pickles and thokkus in cold-pressed oil.',
    imageUrl: unsplash(Img.misc2, w: 500),
    icon: LucideIcons.cookingPot,
  ),
  Category(
    id: 'gourmet',
    name: 'Gourmet & Combos',
    shortName: 'Combos',
    description: 'Curated boxes for gifting and first-time switchers.',
    imageUrl: unsplash(Img.gourmet, w: 500),
    icon: LucideIcons.gift,
  ),
];

Category? categoryById(String? id) {
  for (final c in categories) {
    if (c.id == id) return c;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Products
// ---------------------------------------------------------------------------

const _reviewers = [
  ['Meera', 'Doha'],
  ['Arjun', 'Al Wakrah'],
  ['Fatima', 'Lusail'],
  ['Rohan', 'Al Rayyan'],
  ['Lakshmi', 'The Pearl'],
  ['Omar', 'West Bay'],
  ['Ananya', 'Al Sadd'],
  ['Khalid', 'Al Khor'],
  ['Sana', 'Umm Salal'],
];

const _defaultLabTests = [
  'Pesticide residue (250+ molecules): Not detected',
  'Heavy metals (Pb, Cd, As, Hg): Within FSSAI & GSO limits',
  'Aflatoxin & microbial load: Within safe limits',
  'Adulteration & colour screen: Negative',
];

const Map<String, Map<String, String>> _nutritionByCategory = {
  'oils-ghee': {
    'Energy': '900 kcal',
    'Total Fat': '100 g',
    'Saturated Fat': '18 g',
    'Trans Fat': '0 g',
    'Cholesterol': '0 mg',
  },
  'rice-millets': {
    'Energy': '350 kcal',
    'Carbohydrates': '76 g',
    'Protein': '7.5 g',
    'Dietary Fibre': '3.2 g',
    'Fat': '0.9 g',
  },
  'flours': {
    'Energy': '340 kcal',
    'Carbohydrates': '70 g',
    'Protein': '11 g',
    'Dietary Fibre': '10 g',
    'Fat': '1.7 g',
  },
  'pulses': {
    'Energy': '345 kcal',
    'Carbohydrates': '58 g',
    'Protein': '22 g',
    'Dietary Fibre': '15 g',
    'Fat': '1.5 g',
  },
  'spices': {
    'Energy': '312 kcal',
    'Carbohydrates': '65 g',
    'Protein': '9.7 g',
    'Dietary Fibre': '22 g',
    'Fat': '3.3 g',
  },
  'sweeteners': {
    'Energy': '380 kcal',
    'Carbohydrates': '95 g',
    'Sugars': '82 g',
    'Iron': '11 mg',
    'Fat': '0.1 g',
  },
};

const Map<String, String> _defaultNutrition = {
  'Energy': '420 kcal',
  'Carbohydrates': '55 g',
  'Protein': '12 g',
  'Dietary Fibre': '8 g',
  'Fat': '14 g',
};

int _reviewerSeed = 0;

Product _p({
  required String id,
  required String name,
  required String cat,
  required String short,
  required String desc,
  required String ingredients,
  required List<String> imgs,
  required List<String> sizes,
  required List<double> prices,
  required double rating,
  required int reviewCount,
  required String region,
  required List<String> reviewTexts,
  String? badge,
  bool outOfStock = false,
  bool bestseller = false,
  List<String> tags = const ['Zero Preservatives'],
  List<String>? labTests,
}) {
  final variants = <ProductVariant>[];
  for (var i = 0; i < sizes.length; i++) {
    final price = prices[i];
    variants.add(
      ProductVariant(
        label: sizes[i],
        price: price,
        sku:
            'AFL-${id.toUpperCase().replaceAll('-', '')}-${sizes[i].replaceAll(' ', '').toUpperCase()}',
      ),
    );
  }
  final reviews = <Review>[];
  for (var i = 0; i < reviewTexts.length; i++) {
    final r = _reviewers[(_reviewerSeed++) % _reviewers.length];
    reviews.add(
      Review(
        name: r[0],
        city: r[1],
        rating: i == 1 ? 4 : 5,
        text: reviewTexts[i],
        date: ['12 Oct 2026', '28 Sep 2026', '03 Aug 2026'][i % 3],
      ),
    );
  }
  return Product(
    id: id,
    name: name,
    categoryId: cat,
    shortDescription: short,
    description: desc,
    ingredients: ingredients,
    nutrition: _nutritionByCategory[cat] ?? _defaultNutrition,
    images: imgs.map((e) => unsplash(e)).toList(),
    variants: variants,
    rating: rating,
    reviewCount: reviewCount,
    badge: badge,
    isOutOfStock: outOfStock,
    isBestseller: bestseller,
    tags: tags,
    origin: FarmOrigin(
      region: region,
      batch: 'B-${2600 + id.length * 37}-${name.length}',
      harvested: ['Oct 2026', 'Sep 2026', 'Aug 2026'][id.length % 3],
    ),
    labTests: labTests ?? _defaultLabTests,
    reviews: reviews,
  );
}

const _oil = ['250 ml', '500 ml', '1 L'];
const _wt = ['250 g', '500 g', '1 kg'];
const _wtBig = ['500 g', '1 kg', '5 kg'];

final List<Product> products = [
  // ---- Oils & Ghee ----
  _p(
    id: 'groundnut-oil',
    name: 'Cold-Pressed Groundnut Oil',
    cat: 'oils-ghee',
    short: 'Wood-pressed from bold Kadiri peanuts',
    desc: 'Our groundnut oil is wood-pressed (marachekku) below 45°C from sun-dried Kadiri peanuts. It keeps its natural nutty aroma, vitamin E and golden colour — no hexane, no bleaching, no deodorising.',
    ingredients: '100% cold-pressed groundnut oil. Nothing else.',
    imgs: [Img.oil, Img.kitchen, Img.misc1],
    sizes: _oil,
    prices: [10, 19, 35.5],
    rating: 4.9,
    reviewCount: 412,
    region: 'Anantapur, Andhra Pradesh',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Cold-Pressed', 'Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Smells exactly like the oil from our village mill. Pooris taste so much better.',
      'Thick, golden and honest. I have stopped buying refined oil completely.',
      'Three years and counting. Consistent batch after batch.',
    ],
  ),
  _p(
    id: 'coconut-oil',
    name: 'Organic Cold-Pressed Coconut Oil',
    cat: 'oils-ghee',
    short: 'From sun-dried Kerala copra',
    desc: 'Made from sun-dried copra of tall West Coast coconut trees, pressed slowly to keep its delicate aroma. Perfect for cooking, oil pulling, hair and skin.',
    ingredients: '100% cold-pressed coconut oil.',
    imgs: [Img.kitchen, Img.oil, Img.misc3],
    sizes: _oil,
    prices: [9.5, 18, 33.5],
    rating: 4.9,
    reviewCount: 128,
    region: 'Kuttanad, Kerala',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Cold-Pressed', 'Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'I use it for cooking and on my daughter\'s hair. Pure, clean fragrance.',
      'Solidifies beautifully in winter — that\'s how you know it is real.',
    ],
  ),
  _p(
    id: 'a2-ghee',
    name: 'A2 Gir Cow Desi Ghee',
    cat: 'oils-ghee',
    short: 'Bilona-churned from curd, not cream',
    desc: 'Slow-cooked from hand-churned curd of grass-fed Gir cows, the traditional bilona way. Granular texture, deep aroma and the golden hue of pasture-raised milk.',
    ingredients: 'Cultured A2 Gir cow milk butter.',
    imgs: [Img.misc3, Img.kitchen, Img.farmCows],
    sizes: ['250 ml', '500 ml', '1 L'],
    prices: [40, 76.5, 147],
    rating: 4.8,
    reviewCount: 356,
    region: 'Gir, Gujarat',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Grainy, aromatic, golden. Exactly like the ghee my nani made.',
      'Expensive but worth every rupee. Lasts us a whole month.',
    ],
  ),
  _p(
    id: 'sesame-oil',
    name: 'Cold-Pressed Sesame (Gingelly) Oil',
    cat: 'oils-ghee',
    short: 'Black & white sesame, palm-jaggery pressed',
    desc: 'Pressed with a little palm jaggery in the traditional Tamil way to mellow the bitterness. Rich in sesamol — ideal for tempering, pickles and oil baths.',
    ingredients:
        'Cold-pressed sesame oil, a trace of palm jaggery used in pressing.',
    imgs: [Img.oil, Img.misc4],
    sizes: _oil,
    prices: [11.5, 22, 42],
    rating: 4.7,
    reviewCount: 98,
    region: 'Erode, Tamil Nadu',
    tags: ['Cold-Pressed', 'Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Lovely, mild and nutty. Our idli podi finally tastes right.',
      'Great for oil pulling as well.',
    ],
  ),
  _p(
    id: 'castor-oil',
    name: 'Cold-Pressed Castor Oil',
    cat: 'oils-ghee',
    short: 'Hexane-free, for hair, skin & wellness',
    desc: 'Pure, thick, pale-golden castor oil pressed from organically grown castor seeds. Traditionally used for hair growth, skin care and Ayurvedic wellness rituals.',
    ingredients: '100% cold-pressed castor oil.',
    imgs: [Img.misc1, Img.oil],
    sizes: ['100 ml', '250 ml', '500 ml'],
    prices: [8, 16, 30],
    rating: 4.6,
    reviewCount: 64,
    region: 'Anantapur, Andhra Pradesh',
    outOfStock: true,
    tags: ['Cold-Pressed', 'Zero Preservatives'],
    reviewTexts: [
      'Thick and pure. My hair fall has reduced noticeably.',
      'Please restock soon!',
    ],
  ),
  // ---- Rice, Millets & Pasta ----
  _p(
    id: 'sonamasuri-rice',
    name: 'Low GI Sonamasuri Rice',
    cat: 'rice-millets',
    short: 'Semi-polished, aged 12 months',
    desc: 'Lightweight, aromatic Sonamasuri grown without synthetic inputs and aged for a year. Semi-polished to keep the bran layer, giving a lower glycaemic index than regular white rice.',
    ingredients: '100% organic semi-polished Sonamasuri rice.',
    imgs: [Img.rice, Img.plate, Img.farmField],
    sizes: ['1 kg', '5 kg', '10 kg'],
    prices: [7.5, 35.5, 69],
    rating: 4.8,
    reviewCount: 287,
    region: 'Raichur, Karnataka',
    badge: 'Low GI',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'My father is diabetic — this has been a great swap for him.',
      'Cooks fluffy and separate. Aroma is lovely.',
      'Aged rice really makes a difference.',
    ],
  ),
  _p(
    id: 'navara-rice',
    name: 'Heritage Navara Red Rice',
    cat: 'rice-millets',
    short: 'Ancient Kerala medicinal rice',
    desc: 'A 2,000-year-old heritage variety revered in Ayurveda. Naturally red, fibre-rich and deeply nourishing — perfect for kanji, payasam and everyday meals.',
    ingredients: '100% organic Navara rice (unpolished).',
    imgs: [Img.misc4, Img.rice],
    sizes: ['500 g', '1 kg', '2 kg'],
    prices: [10, 19, 36],
    rating: 4.7,
    reviewCount: 76,
    region: 'Palakkad, Kerala',
    badge: 'New Launch',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Earthy and wholesome. My kids love it as kanji.',
      'Great texture, a bit chewy — as it should be.',
    ],
  ),
  _p(
    id: 'foxtail-millet',
    name: 'Organic Foxtail Millet',
    cat: 'rice-millets',
    short: 'Cleaned, de-stoned, ready to cook',
    desc: 'Foxtail millet (kangni / korralu) is a protein- and fibre-rich grain that cooks like rice. Triple-cleaned and de-stoned at our facility.',
    ingredients: '100% organic foxtail millet.',
    imgs: [Img.misc5, Img.pulses],
    sizes: _wt,
    prices: [4, 7, 13.5],
    rating: 4.6,
    reviewCount: 143,
    region: 'Mahbubnagar, Telangana',
    badge: 'Low GI',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Easy to cook and keeps me full for hours.',
      'Very clean, not a single stone.',
    ],
  ),
  _p(
    id: 'millet-pasta',
    name: 'Ragi & Jowar Millet Pasta',
    cat: 'rice-millets',
    short: 'Maida-free fusilli for little ones',
    desc: 'Bronze-die fusilli made from ragi, jowar and whole wheat — no maida, no added gum. Holds sauce beautifully and cooks in 8 minutes.',
    ingredients:
        'Ragi flour (40%), jowar flour (35%), whole wheat flour (25%).',
    imgs: [Img.misc6, Img.plate],
    sizes: ['250 g', '500 g'],
    prices: [6.5, 12.5],
    rating: 4.5,
    reviewCount: 58,
    region: 'Nashik, Maharashtra',
    badge: 'New Launch',
    tags: ['Zero Preservatives'],
    reviewTexts: [
      'My kids had no idea it was millet. Win!',
      'Good bite, does not go mushy.',
    ],
  ),
  // ---- Flours ----
  _p(
    id: 'wheat-atta',
    name: 'Stone-Ground Khapli Wheat Atta',
    cat: 'flours',
    short: 'Ancient emmer wheat, chakki fresh',
    desc: 'Khapli (emmer) is an ancient wheat with lower gluten and a lower glycaemic response. Stone-ground in small batches every week so it reaches you fresh.',
    ingredients: '100% organic Khapli (emmer) whole wheat.',
    imgs: [Img.bread, Img.wheat],
    sizes: ['1 kg', '5 kg', '10 kg'],
    prices: [6, 29, 55.5],
    rating: 4.8,
    reviewCount: 231,
    region: 'Satara, Maharashtra',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Zero Preservatives'],
    reviewTexts: [
      'Soft rotis that stay soft. Digestion feels lighter.',
      'Fresh smell when you open the pack.',
    ],
  ),
  _p(
    id: 'jackfruit-flour',
    name: 'Raw Jackfruit Flour',
    cat: 'flours',
    short: 'Mix 1 spoon in atta to lower sugar spikes',
    desc: 'Made from sun-dried raw green jackfruit. Replace 30% of your atta or rice batter with it to add soluble fibre and blunt post-meal sugar spikes.',
    ingredients: '100% raw green jackfruit (dried & milled).',
    imgs: [Img.misc7, Img.bread],
    sizes: ['200 g', '500 g', '1 kg'],
    prices: [10.5, 25, 48],
    rating: 4.7,
    reviewCount: 89,
    region: 'Wayanad, Kerala',
    badge: 'Low GI',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Doctor recommended it. Easy to mix into dosa batter.',
      'No taste difference in rotis at all.',
    ],
  ),
  _p(
    id: 'ragi-flour',
    name: 'Sprouted Ragi Flour',
    cat: 'flours',
    short: 'Calcium-rich, sprouted for digestibility',
    desc: 'Finger millet that is soaked, sprouted, dried and milled — making calcium and iron more bio-available. Ideal for ragi malt, dosa and baby food.',
    ingredients: '100% sprouted organic finger millet (ragi).',
    imgs: [Img.misc5, Img.breakfast],
    sizes: _wt,
    prices: [4.5, 9, 16.5],
    rating: 4.8,
    reviewCount: 167,
    region: 'Tumkur, Karnataka',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Best ragi malt ever. Smooth and non-gritty.',
      'Great for my toddler\'s porridge.',
    ],
  ),
  // ---- Pulses ----
  _p(
    id: 'toor-dal',
    name: 'Organic Unpolished Toor Dal',
    cat: 'pulses',
    short: 'No oil, no water polish, no colour',
    desc: 'Unpolished pigeon pea from rain-fed farms of Gulbarga. Cooks faster, tastes richer and keeps its natural protein and fibre.',
    ingredients: '100% organic unpolished toor dal.',
    imgs: [Img.pulses, Img.plate],
    sizes: _wtBig,
    prices: [7, 13.5, 64],
    rating: 4.9,
    reviewCount: 389,
    region: 'Gulbarga, Karnataka',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'You can taste the difference in sambar. Rich and creamy.',
      'Cooks in 3 whistles. No oily film on the water.',
      'Been a regular for two years now.',
    ],
  ),
  _p(
    id: 'moong-dal',
    name: 'Organic Yellow Moong Dal',
    cat: 'pulses',
    short: 'Light, split & de-husked',
    desc: 'Easy-to-digest split moong, perfect for khichdi, dal tadka and sprouts. Sourced from Rajasthan farmer groups practising crop rotation.',
    ingredients: '100% organic split yellow moong dal.',
    imgs: [Img.misc4, Img.pulses],
    sizes: _wtBig,
    prices: [7.5, 14.5, 69.5],
    rating: 4.7,
    reviewCount: 172,
    region: 'Nagaur, Rajasthan',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Perfect for khichdi. Very clean.',
      'Light on the stomach, as moong should be.',
    ],
  ),
  _p(
    id: 'kabuli-chana',
    name: 'Organic Kabuli Chana',
    cat: 'pulses',
    short: 'Bold, creamy chickpeas',
    desc: 'Large, creamy chickpeas from the black-soil farms of Madhya Pradesh. Perfect for chole, hummus and salads.',
    ingredients: '100% organic kabuli chana.',
    imgs: [Img.pulses, Img.misc6],
    sizes: _wtBig,
    prices: [6.5, 13, 61],
    rating: 4.6,
    reviewCount: 94,
    region: 'Vidisha, Madhya Pradesh',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Soaks and cooks evenly. Makes great hummus.',
      'Good size, no broken pieces.',
    ],
  ),
  // ---- Spices ----
  _p(
    id: 'lakadong-turmeric',
    name: 'Lakadong Turmeric Powder',
    cat: 'spices',
    short: '7–9% curcumin, from Meghalaya',
    desc: 'Lakadong turmeric has among the highest curcumin levels in the world (7–9%). Grown by Jaintia hill farmers, sun-dried and slow-ground to keep its essential oils.',
    ingredients: '100% Lakadong turmeric rhizome powder.',
    imgs: [Img.spices, Img.spices2],
    sizes: ['100 g', '250 g', '500 g'],
    prices: [8.5, 19, 35.5],
    rating: 4.9,
    reviewCount: 301,
    region: 'Jaintia Hills, Meghalaya',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'The colour! A pinch is enough. Amazing for haldi doodh.',
      'Lab report on the website gave me confidence.',
    ],
  ),
  _p(
    id: 'kashmiri-chilli',
    name: 'Kashmiri Chilli Powder',
    cat: 'spices',
    short: 'Deep colour, gentle heat',
    desc: 'Sun-dried, stemless Kashmiri chillies ground in small batches. Vibrant natural colour with mild heat — no added colour, ever.',
    ingredients: '100% Kashmiri red chilli powder.',
    imgs: [Img.spices2, Img.spices],
    sizes: ['100 g', '250 g', '500 g'],
    prices: [6, 14, 26],
    rating: 4.7,
    reviewCount: 112,
    region: 'Pulwama, Kashmir',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Gorgeous red colour in my rogan josh.',
      'No artificial colour — water test passed!',
    ],
  ),
  _p(
    id: 'garam-masala',
    name: 'Stone-Ground Garam Masala',
    cat: 'spices',
    short: '13 whole spices, roasted in-house',
    desc: 'A family recipe of 13 whole spices, gently roasted and stone-ground in small batches every fortnight for peak aroma.',
    ingredients: 'Coriander, cumin, black pepper, cinnamon, cardamom, cloves, bay leaf, nutmeg, mace, star anise, black cardamom, fennel, dry ginger.',
    imgs: [Img.spices, Img.spices2],
    sizes: ['50 g', '100 g', '200 g'],
    prices: [5.5, 9.5, 18.5],
    rating: 4.8,
    reviewCount: 143,
    region: 'Idukki, Kerala',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Aroma fills the kitchen. A little goes a long way.',
      'Balanced, not too much clove.',
    ],
  ),
  // ---- Sweeteners ----
  _p(
    id: 'forest-honey',
    name: 'Wild Forest Honey',
    cat: 'sweeteners',
    short: 'Raw, unheated, multi-floral',
    desc: 'Harvested by tribal honey-hunters from the Western Ghats. Raw, unheated and unfiltered beyond a cloth strain — may crystallise naturally.',
    ingredients: '100% raw wild forest honey.',
    imgs: [Img.honey, Img.honey2],
    sizes: ['250 g', '500 g', '1 kg'],
    prices: [16, 30.5, 58.5],
    rating: 4.9,
    reviewCount: 264,
    region: 'BR Hills, Karnataka',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Tastes wild and floral. Crystallised in winter — proof it\'s real.',
      'NMR tested, which I appreciate.',
    ],
    labTests: [
      'NMR purity profile: Pass (no sugar syrup detected)',
      'C4 sugar adulteration: Not detected',
      'Antibiotic residues: Not detected',
      'HMF (heat damage): < 15 mg/kg',
    ],
  ),
  _p(
    id: 'palm-jaggery',
    name: 'Palm Jaggery Powder',
    cat: 'sweeteners',
    short: 'Karupatti, mineral-rich sweetener',
    desc: 'Made from the sap of palmyra trees, slow-boiled in open pans. A mineral-rich, caramel-toned replacement for white sugar in tea, coffee and desserts.',
    ingredients: '100% palmyra palm jaggery.',
    imgs: [Img.honey2, Img.misc3],
    sizes: _wt,
    prices: [9, 16.5, 32],
    rating: 4.7,
    reviewCount: 187,
    region: 'Tirunelveli, Tamil Nadu',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Dissolves well in coffee. Lovely caramel notes.',
      'Switched the whole family off white sugar.',
    ],
  ),
  _p(
    id: 'khandsari-sugar',
    name: 'Organic Khandsari Sugar',
    cat: 'sweeteners',
    short: 'Unbleached, sulphur-free',
    desc: 'Traditional khandsari made without sulphur or bone char — just evaporated, centrifuged cane juice with its natural minerals intact.',
    ingredients: '100% organic sugarcane (khandsari).',
    imgs: [Img.misc7, Img.honey],
    sizes: _wtBig,
    prices: [5, 9.5, 45.5],
    rating: 4.5,
    reviewCount: 66,
    region: 'Kolhapur, Maharashtra',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Good for baking, slightly golden.',
      'Clean sweetness without the chemical aftertaste.',
    ],
  ),
  // ---- Snacks ----
  _p(
    id: 'ragi-chakli',
    name: 'Organic Ragi Chakli',
    cat: 'snacks',
    short: 'Crunchy, fried in cold-pressed oil',
    desc: 'Our grandmother-style ragi chakli, fried in cold-pressed groundnut oil with no palm oil and no preservatives.',
    ingredients: 'Ragi flour, rice flour, cold-pressed groundnut oil, sesame, ajwain, rock salt, chilli.',
    imgs: [Img.snacks, Img.misc6],
    sizes: ['150 g', '300 g'],
    prices: [5.5, 10.5],
    rating: 4.6,
    reviewCount: 121,
    region: 'Mysuru, Karnataka',
    badge: 'New Launch',
    tags: ['Zero Preservatives'],
    reviewTexts: [
      'Addictive! Not oily at all.',
      'Perfect evening snack with chai.',
    ],
  ),
  _p(
    id: 'roasted-makhana',
    name: 'Peri-Peri Roasted Makhana',
    cat: 'snacks',
    short: 'Bihar fox nuts, slow roasted',
    desc: 'Mithila fox nuts slow-roasted in A2 ghee and tossed in our house peri-peri spice blend.',
    ingredients: 'Makhana, A2 ghee, peri-peri spice blend, rock salt.',
    imgs: [Img.almonds, Img.snacks],
    sizes: ['80 g', '160 g'],
    prices: [8.5, 15.5],
    rating: 4.7,
    reviewCount: 88,
    region: 'Darbhanga, Bihar',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Crunchy and not stale like most packs.',
      'Great office snack.',
    ],
  ),
  // ---- Tea & Coffee ----
  _p(
    id: 'filter-coffee',
    name: 'Filter Coffee Powder (80:20)',
    cat: 'tea-coffee',
    short: 'Chikmagalur peaberry + chicory',
    desc: 'Shade-grown Arabica and Robusta peaberry from Chikmagalur estates, medium-dark roasted and blended 80:20 with chicory for that strong, frothy South Indian filter kaapi.',
    ingredients: 'Coffee (80%), chicory (20%).',
    imgs: [Img.coffee, Img.coffeeCup],
    sizes: ['250 g', '500 g', '1 kg'],
    prices: [14.5, 27, 52],
    rating: 4.9,
    reviewCount: 247,
    region: 'Chikmagalur, Karnataka',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free'],
    reviewTexts: [
      'Thick decoction, beautiful aroma. Morning sorted.',
      'Tastes like my Chennai home.',
    ],
  ),
  _p(
    id: 'green-tea',
    name: 'Nilgiri Whole-Leaf Green Tea',
    cat: 'tea-coffee',
    short: 'High-grown, hand-plucked',
    desc: 'Whole leaves from 6,000-ft Nilgiri gardens, steamed and rolled by hand. Smooth, grassy and never bitter when brewed at 80°C.',
    ingredients: '100% organic Camellia sinensis leaves.',
    imgs: [Img.tea, Img.leaves],
    sizes: ['50 g', '100 g', '250 g'],
    prices: [10, 18.5, 43.5],
    rating: 4.6,
    reviewCount: 73,
    region: 'Coonoor, Tamil Nadu',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Beautiful whole leaves. Can re-steep twice.',
      'Light and refreshing.',
    ],
  ),
  // ---- Superfoods ----
  _p(
    id: 'moringa-powder',
    name: 'Moringa Leaf Powder',
    cat: 'superfoods',
    short: 'Shade-dried for maximum nutrients',
    desc: 'Young moringa leaves, shade-dried to protect chlorophyll and vitamins, then finely milled. Add a spoon to smoothies, dals or chapati dough.',
    ingredients: '100% organic moringa oleifera leaf powder.',
    imgs: [Img.leaves, Img.superfood],
    sizes: ['100 g', '250 g'],
    prices: [9, 20],
    rating: 4.6,
    reviewCount: 95,
    region: 'Anantapur, Andhra Pradesh',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Bright green and fresh — not the dull brown kind.',
      'Mixes well into my morning smoothie.',
    ],
  ),
  _p(
    id: 'chia-seeds',
    name: 'Organic Chia Seeds',
    cat: 'superfoods',
    short: 'Omega-3 rich, Indian grown',
    desc: 'Grown by farmers in Mysuru district, these chia seeds are rich in omega-3, fibre and protein. Cleaned and sortexed for purity.',
    ingredients: '100% organic chia seeds.',
    imgs: [Img.superfood, Img.breakfast],
    sizes: ['150 g', '300 g', '500 g'],
    prices: [9.5, 18, 28.5],
    rating: 4.7,
    reviewCount: 138,
    region: 'Mysuru, Karnataka',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Clean, no dust. Great for overnight puddings.',
      'Love that these are Indian grown.',
    ],
  ),
  // ---- Condiments ----
  _p(
    id: 'mango-pickle',
    name: 'Grandma\'s Cut Mango Pickle',
    cat: 'condiments',
    short: 'Sun-cured in cold-pressed sesame oil',
    desc: 'Raw Totapuri mangoes, sun-cured for 21 days with mustard, fenugreek and Kashmiri chilli in cold-pressed sesame oil. No vinegar, no preservatives.',
    ingredients: 'Raw mango, cold-pressed sesame oil, rock salt, chilli, mustard, fenugreek, turmeric, asafoetida.',
    imgs: [Img.misc2, Img.misc3],
    sizes: ['200 g', '400 g'],
    prices: [10, 19],
    rating: 4.8,
    reviewCount: 201,
    region: 'Krishnagiri, Tamil Nadu',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: [
      'Exactly like homemade. Gone in a week!',
      'Perfect spice and tang.',
    ],
  ),
  _p(
    id: 'tomato-thokku',
    name: 'Tomato Thokku',
    cat: 'condiments',
    short: 'Slow-cooked Andhra-style relish',
    desc: 'Country tomatoes slow-cooked for hours with tamarind and spices in cold-pressed groundnut oil. Great with dosa, curd rice or as a sandwich spread.',
    ingredients: 'Country tomatoes, cold-pressed groundnut oil, tamarind, chilli, garlic, mustard, rock salt.',
    imgs: [Img.curry, Img.misc3],
    sizes: ['200 g', '400 g'],
    prices: [8.5, 15.5],
    rating: 4.6,
    reviewCount: 77,
    region: 'Guntur, Andhra Pradesh',
    tags: ['Gluten-Free', 'Zero Preservatives'],
    reviewTexts: ['Spicy and tangy, just right.', 'My go-to for lunchboxes.'],
  ),
  // ---- Gourmet & Combos ----
  _p(
    id: 'starter-combo',
    name: 'Clean Kitchen Starter Combo',
    cat: 'gourmet',
    short: 'Oil + rice + jaggery: the big three swaps',
    desc: 'Our "Start With Three" combo: Cold-Pressed Groundnut Oil (1 L), Low GI Sonamasuri Rice (5 kg) and Palm Jaggery Powder (500 g). The easiest way to clean up your kitchen.',
    ingredients: 'Groundnut oil 1 L, Sonamasuri rice 5 kg, palm jaggery 500 g.',
    imgs: [Img.grocery, Img.gourmet],
    sizes: ['Standard', 'Family (2x)'],
    prices: [80.5, 155.5],
    rating: 4.9,
    reviewCount: 154,
    region: 'Pan-India',
    badge: 'Best Seller',
    bestseller: true,
    tags: ['Cold-Pressed', 'Zero Preservatives'],
    reviewTexts: [
      'Best way to start. Saved money vs buying separately.',
      'Great gift for my parents.',
    ],
  ),
  _p(
    id: 'festive-gift-box',
    name: 'Festive Organic Gift Hamper',
    cat: 'gourmet',
    short: 'Ghee, honey, coffee & makhana',
    desc: 'A handsome jute hamper with A2 Ghee (250 ml), Wild Forest Honey (250 g), Filter Coffee (250 g) and Roasted Makhana — with a handwritten note.',
    ingredients: 'A2 ghee, wild forest honey, filter coffee, roasted makhana.',
    imgs: [Img.gourmet, Img.honey],
    sizes: ['Classic', 'Premium'],
    prices: [83.5, 139],
    rating: 4.8,
    reviewCount: 62,
    region: 'Pan-India',
    badge: 'New Launch',
    tags: ['Zero Preservatives'],
    reviewTexts: [
      'Beautiful packaging, everyone loved it.',
      'Corporate gifting sorted.',
    ],
  ),
];

Product? productById(String id) {
  for (final p in products) {
    if (p.id == id) return p;
  }
  return null;
}

List<Product> get bestsellers => products.where((p) => p.isBestseller).toList();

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

OrderLine _line(String productId, int variant, int qty) {
  final p = productById(productId)!;
  return OrderLine(
    productId: p.id,
    name: p.name,
    variant: p.variants[variant].label,
    quantity: qty,
    unitPrice: p.variants[variant].price,
    imageUrl: p.images.first,
  );
}

Order _sampleOrder(
  String id,
  DateTime placed,
  OrderStatus status,
  List<OrderLine> lines,
  String payment,
) {
  final subtotal = lines.fold<double>(0, (s, l) => s + l.total);
  return Order(
    id: id,
    placedOn: placed,
    lines: lines,
    subtotal: subtotal,
    shipping: 0,
    total: subtotal,
    status: status,
    address: demoAddress,
    deliveryMethod: 'Standard Free Delivery',
    paymentMethod: payment,
    estimatedDelivery: placed.add(const Duration(days: 3)),
  );
}

List<Order> buildSampleOrders() => [
  _sampleOrder(
    'AFLAH-84920',
    DateTime(2026, 12, 3, 10, 24),
    OrderStatus.packed,
    [
      _line('groundnut-oil', 2, 1),
      _line('toor-dal', 1, 2),
      _line('lakadong-turmeric', 1, 1),
    ],
    'Apple Pay / Google Pay',
  ),
  _sampleOrder(
    'AFLAH-71356',
    DateTime(2026, 11, 14, 18, 5),
    OrderStatus.delivered,
    [
      _line('a2-ghee', 1, 1),
      _line('forest-honey', 0, 1),
      _line('filter-coffee', 1, 1),
    ],
    'Credit / Debit Card',
  ),
];

// ---------------------------------------------------------------------------
// Misc copy
// ---------------------------------------------------------------------------

const announcements = [
  'Free delivery across Qatar on orders above QAR 150',
  'Fresh stock every week • Easy 7-day returns',
  '100% Certified Organic • Direct from Partner Farms • Lab Tested',
];

const double freeShippingThreshold = 150;
const double standardShippingFee = 15;
const double expressShippingFee = 25;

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
