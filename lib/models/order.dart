import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

enum OrderStatus {
  placed('Order Placed', 'We have received your order.'),
  qualityCheck('Quality & Lab Check', 'Batch verified against lab reports.'),
  packed(
    'Packed at Facility',
    'Packed in food-grade, plastic-light packaging.',
  ),
  outForDelivery('Out for Delivery', 'Your delivery partner is on the way.'),
  delivered('Delivered', 'Enjoy your clean pantry!'),
  cancelled('Cancelled', 'This order was cancelled.');

  final String label;
  final String description;
  const OrderStatus(this.label, this.description);

  /// Still on its way: neither delivered nor cancelled.
  bool get isOpen => this != delivered && this != cancelled;

  /// Tracker steps, in order ([cancelled] is not a step).
  static const pipeline = [
    placed,
    qualityCheck,
    packed,
    outForDelivery,
    delivered,
  ];

  static OrderStatus parse(Object? v) =>
      values.firstWhere((s) => s.name == v, orElse: () => placed);
}

class OrderLine {
  final String productId;
  final String name;
  final String variant;
  final String sku;
  final int quantity;
  final double unitPrice;
  final String imageUrl;

  const OrderLine({
    required this.productId,
    required this.name,
    required this.variant,
    this.sku = '',
    required this.quantity,
    required this.unitPrice,
    required this.imageUrl,
  });

  double get total => unitPrice * quantity;

  Map<String, Object?> toMap() => {
    'productId': productId,
    'name': name,
    'variant': variant,
    'sku': sku,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'imageUrl': imageUrl,
  };

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
    productId: (m['productId'] as String?) ?? '',
    name: (m['name'] as String?) ?? '',
    variant: (m['variant'] as String?) ?? '',
    sku: (m['sku'] as String?) ?? '',
    quantity: ((m['quantity'] as num?) ?? 0).toInt(),
    unitPrice: ((m['unitPrice'] as num?) ?? 0).toDouble(),
    imageUrl: (m['imageUrl'] as String?) ?? '',
  );
}

class Address {
  final String label;
  final String name;
  final String phone;
  final String line1;
  final String line2;
  final String city;
  final String area;
  final String zone;

  /// Id in `users/{uid}/addresses`; empty for an address not saved there.
  final String id;

  const Address({
    this.id = '',
    required this.label,
    required this.name,
    required this.phone,
    required this.line1,
    this.line2 = '',
    required this.city,
    required this.area,
    required this.zone,
  });

  String get oneLine => [
    line1,
    if (line2.isNotEmpty) line2,
    'Zone $zone, $area',
    '$city, Qatar',
  ].join(', ');

  Map<String, Object?> toMap() => {
    'name': name,
    'phone': phone,
    'line1': line1,
    'line2': line2,
    'area': area,
    'zone': zone,
    'city': city,
  };

  factory Address.fromMap(Map<String, dynamic> m) => Address(
    label: 'Delivery',
    name: (m['name'] as String?) ?? '',
    phone: (m['phone'] as String?) ?? '',
    line1: (m['line1'] as String?) ?? '',
    line2: (m['line2'] as String?) ?? '',
    city: (m['city'] as String?) ?? '',
    area: (m['area'] as String?) ?? '',
    zone: (m['zone'] as String?) ?? '',
  );

  /// A saved address, as kept in `users/{uid}/addresses`.
  Map<String, Object?> toSavedMap() => {'label': label, ...toMap()};

  factory Address.fromSaved(String id, Map<String, dynamic> m) {
    final a = Address.fromMap(m);
    return a.copyWith(
      id: id,
      label: (m['label'] as String?)?.trim().isNotEmpty == true
          ? m['label'] as String
          : 'Other',
    );
  }

  Address copyWith({
    String? id,
    String? label,
    String? name,
    String? phone,
    String? line1,
    String? line2,
    String? city,
    String? area,
    String? zone,
  }) => Address(
    id: id ?? this.id,
    label: label ?? this.label,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    line1: line1 ?? this.line1,
    line2: line2 ?? this.line2,
    city: city ?? this.city,
    area: area ?? this.area,
    zone: zone ?? this.zone,
  );

  /// Same place, ignoring label and id.
  bool sameAs(Address o) =>
      [
        line1,
        line2,
        area,
        zone,
        city,
      ].map((s) => s.trim().toLowerCase()).join('|') ==
      [
        o.line1,
        o.line2,
        o.area,
        o.zone,
        o.city,
      ].map((s) => s.trim().toLowerCase()).join('|');
}

/// A discount the store gave on an order or one of its lines, as the
/// admin panel saved it.
class OrderDiscount {
  /// e.g. "10%" or "QAR 5.00".
  final String label;

  /// QAR taken off.
  final double amount;

  const OrderDiscount(this.label, this.amount);

  static OrderDiscount? fromMap(Object? m) {
    if (m is! Map) return null;
    final amount = ((m['amount'] as num?) ?? 0).toDouble();
    if (amount <= 0) return null;
    final value = ((m['value'] as num?) ?? 0).toDouble();
    final plain = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
    return OrderDiscount(
      m['type'] == 'amount' ? 'QAR ${value.toStringAsFixed(2)}' : '$plain%',
      amount,
    );
  }
}

class Order {
  /// Order number, e.g. POU_000001 (customers) or POB_000001 (business).
  final String id;
  final DateTime placedOn;
  final List<OrderLine> lines;
  final double subtotal;
  final double shipping;
  final double total;
  final OrderStatus status;
  final Address address;
  final String deliveryMethod;
  final String paymentMethod;
  final DateTime estimatedDelivery;

  /// 'pending', 'paid' or 'refunded', as the admin panel sets it.
  final String paymentStatus;

  /// Who the invoice is billed to; empty for orders made in memory.
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String businessName;

  /// When the order reached each status, from the admin's status history.
  final Map<OrderStatus, DateTime> statusTimes;

  /// Discounts by line index, and on the whole order.
  final Map<int, OrderDiscount> lineDiscounts;
  final OrderDiscount? orderDiscount;

  /// Everything the discounts took off.
  final double discountTotal;

  bool get hasDiscount => discountTotal > 0;

  double get lineDiscountTotal =>
      lineDiscounts.values.fold(0.0, (s, d) => s + d.amount);

  /// Line [i] after its own discount.
  double lineNet(int i) => lines[i].total - (lineDiscounts[i]?.amount ?? 0);

  /// When it reached [s]; the order time for [OrderStatus.placed].
  DateTime? timeOf(OrderStatus s) =>
      statusTimes[s] ?? (s == OrderStatus.placed ? placedOn : null);

  /// The invoice is issued once the order is delivered.
  bool get hasInvoice => status == OrderStatus.delivered;

  const Order({
    required this.id,
    required this.placedOn,
    required this.lines,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.status,
    required this.address,
    required this.deliveryMethod,
    required this.paymentMethod,
    required this.estimatedDelivery,
    this.paymentStatus = 'pending',
    this.statusTimes = const {},
    this.customerName = '',
    this.customerEmail = '',
    this.customerPhone = '',
    this.businessName = '',
    this.lineDiscounts = const {},
    this.orderDiscount,
    this.discountTotal = 0,
  });

  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);

  factory Order.fromMap(String id, Map<String, dynamic> m) {
    final placed = (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final c = Map<String, dynamic>.from((m['customer'] as Map?) ?? const {});
    final times = <OrderStatus, DateTime>{};
    for (final e in (m['history'] as List?) ?? const []) {
      final h = Map<String, dynamic>.from(e as Map);
      final at = h['at'];
      // The latest entry wins if a status was set more than once.
      if (at is Timestamp) times[OrderStatus.parse(h['status'])] = at.toDate();
    }
    return Order(
      lineDiscounts: {
        for (final e in ((m['lineDiscounts'] as Map?) ?? const {}).entries)
          ?int.tryParse('${e.key}'): ?OrderDiscount.fromMap(e.value),
      },
      orderDiscount: OrderDiscount.fromMap(m['orderDiscount']),
      discountTotal: ((m['discountTotal'] as num?) ?? 0).toDouble(),
      statusTimes: times,
      paymentStatus: (m['paymentStatus'] as String?) ?? 'pending',
      customerName: '${c['name'] ?? ''}',
      customerEmail: '${c['email'] ?? ''}',
      customerPhone: '${c['phone'] ?? ''}',
      businessName: '${c['businessName'] ?? ''}',
      id: id,
      placedOn: placed,
      lines: [
        for (final l in (m['lines'] as List?) ?? const [])
          OrderLine.fromMap(Map<String, dynamic>.from(l as Map)),
      ],
      subtotal: ((m['subtotal'] as num?) ?? 0).toDouble(),
      shipping: ((m['shipping'] as num?) ?? 0).toDouble(),
      total: ((m['total'] as num?) ?? 0).toDouble(),
      status: OrderStatus.parse(m['status']),
      address: Address.fromMap(
        Map<String, dynamic>.from((m['address'] as Map?) ?? const {}),
      ),
      deliveryMethod: (m['deliveryMethod'] as String?) ?? 'Delivery',
      paymentMethod: (m['paymentMethod'] as String?) ?? '',
      estimatedDelivery: placed.add(const Duration(days: 3)),
    );
  }
}
