import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;

import 'product.dart' show SaleUnit;

enum OrderStatus {
  placed('Order Placed', 'We have received your order.'),
  packed(
    'Packed at Facility',
    'Packed in food-grade, plastic-light packaging.',
  ),
  outForDelivery('Out for Delivery', 'Your delivery partner is on the way.'),
  delivered('Delivered', 'Enjoy your clean pantry!'),
  cancelled('Cancelled', 'This order was cancelled.'),
  returned('Returned', 'This order was returned to us.');

  final String label;
  final String description;
  const OrderStatus(this.label, this.description);

  /// Still on its way: neither delivered, cancelled nor returned.
  bool get isOpen => this != delivered && !isVoid;

  /// Cancelled or returned: nothing is owed on it.
  bool get isVoid => this == cancelled || this == returned;

  /// Tracker steps, in order ([cancelled] is not a step).
  static const pipeline = [placed, packed, outForDelivery, delivered];

  /// Unknown names read as [placed], including the old 'qualityCheck'
  /// step, which is no longer used.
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
    this.unit = SaleUnit.piece,
  });

  /// Pieces or boxes.
  final SaleUnit unit;

  double get total => unitPrice * quantity;

  /// e.g. "2 boxes".
  String get quantityText => unit.count(quantity);

  Map<String, Object?> toMap() => {
    'productId': productId,
    'name': name,
    'variant': variant,
    'sku': sku,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'imageUrl': imageUrl,
    'unit': unit.name,
  };

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
    productId: (m['productId'] as String?) ?? '',
    name: (m['name'] as String?) ?? '',
    variant: (m['variant'] as String?) ?? '',
    sku: (m['sku'] as String?) ?? '',
    quantity: ((m['quantity'] as num?) ?? 0).toInt(),
    unitPrice: ((m['unitPrice'] as num?) ?? 0).toDouble(),
    imageUrl: (m['imageUrl'] as String?) ?? '',
    unit: SaleUnit.parse(m['unit']),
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
      m['type'] == 'amount'
          ? 'QAR ${value.toStringAsFixed(2)}'
                '${m['perUnit'] == true ? ' each' : ''}'
          : '$plain%',
      amount,
    );
  }
}

/// A payment the store received against a credit order.
class Settlement {
  final double amount;

  /// 'Cash' or 'Bank Transfer'.
  final String mode;
  final DateTime at;
  final String reference;

  /// When this is one part of a single payment spread over several orders:
  /// the whole amount paid. 0 otherwise.
  final double lumpSum;

  const Settlement(
    this.amount,
    this.mode,
    this.at, [
    this.reference = '',
    this.lumpSum = 0,
    this.atDelivery = false,
  ]);

  /// Paid when the order was handed over, with the rest on credit.
  final bool atDelivery;

  /// e.g. "Paid at delivery (Cash)" or "Paid 20 Dec 2026 (Cash)".
  String label(String Function(DateTime) date) =>
      atDelivery ? 'Paid at delivery ($mode)' : 'Paid ${date(at)} ($mode)';

  factory Settlement.fromMap(Map<String, dynamic> m) => Settlement(
    ((m['amount'] as num?) ?? 0).toDouble(),
    m['mode'] == 'bankTransfer' ? 'Bank Transfer' : 'Cash',
    (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    '${m['reference'] ?? ''}',
    '${m['batchId'] ?? ''}'.isEmpty
        ? 0
        : ((m['batchTotal'] as num?) ?? 0).toDouble(),
    m['atDelivery'] == true,
  );
}

double _round(double v) => (v * 100).round() / 100;

/// Items the store took back after delivery: some or all of the order.
class OrderReturn {
  final DateTime at;
  final String reason;

  /// Units returned, by line index.
  final Map<int, int> items;

  /// Taken off the order's total.
  final double value;

  /// Paid back to the customer.
  final double refund;

  const OrderReturn({
    required this.at,
    required this.reason,
    required this.items,
    required this.value,
    required this.refund,
  });

  int get units => items.values.fold(0, (s, q) => s + q);

  factory OrderReturn.fromMap(Map<String, dynamic> m) {
    final items = <int, int>{};
    for (final i in (m['items'] as List?) ?? const []) {
      final x = Map<String, dynamic>.from(i as Map);
      final line = ((x['line'] as num?) ?? 0).toInt();
      items[line] = (items[line] ?? 0) + ((x['qty'] as num?) ?? 0).toInt();
    }
    return OrderReturn(
      at: (m['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reason: '${m['reason'] ?? ''}',
      items: items,
      value: ((m['value'] as num?) ?? 0).toDouble(),
      refund: ((m['refund'] as num?) ?? 0).toDouble(),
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

  /// Credit terms set by the store: days after delivery, or a fixed date.
  /// Both null for a pay-now order.
  final int? creditDays;
  final DateTime? creditUntil;

  /// Payments received against a credit order.
  final List<Settlement> settlements;

  /// Items taken back after delivery, oldest first.
  final List<OrderReturn> returns;

  bool get hasReturns => returns.isNotEmpty;

  /// Some items returned, the rest kept.
  bool get partlyReturned => hasReturns && status != OrderStatus.returned;

  int returnedQty(int i) => returns.fold(0, (s, r) => s + (r.items[i] ?? 0));
  int get returnedUnits => returns.fold(0, (s, r) => s + r.units);
  double get returnedValue => _round(returns.fold(0.0, (s, r) => s + r.value));
  double get refunded => _round(returns.fold(0.0, (s, r) => s + r.refund));

  /// The total less what was returned.
  double get netTotal {
    final n = _round(total - returnedValue);
    return n < 0 ? 0 : n;
  }

  bool get isCredit => creditDays != null || creditUntil != null;

  DateTime? get deliveredAt => statusTimes[OrderStatus.delivered];

  /// When a credit order must be paid by; null until a days-based order is
  /// delivered.
  DateTime? get creditDue {
    if (creditUntil != null) return creditUntil;
    final d = deliveredAt;
    if (creditDays == null || d == null) return null;
    final due = d.add(Duration(days: creditDays!));
    return DateTime(due.year, due.month, due.day);
  }

  /// e.g. "30 days after delivery" or "until 15 Jan 2027" (date formatted
  /// by the caller).
  String creditTerms(String Function(DateTime) date) => creditUntil != null
      ? 'until ${date(creditUntil!)}'
      : '$creditDays days after delivery';

  double get paid => _round(settlements.fold(0.0, (s, x) => s + x.amount));

  /// Left to pay on what was kept; nothing on a cancelled or returned
  /// order.
  double get balance {
    if (status.isVoid) return 0;
    final b = _round(netTotal - (paid - refunded));
    return b < 0 ? 0 : b;
  }

  /// Owed now: a delivered credit order's balance.
  double get outstanding =>
      isCredit && status == OrderStatus.delivered ? balance : 0;

  /// Days past the credit date (0 or less when not due yet).
  int daysOverdue(DateTime now) {
    final due = creditDue;
    if (due == null) return 0;
    return DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(due.year, due.month, due.day)).inDays;
  }

  bool isOverdue(DateTime now) => outstanding > 0 && daysOverdue(now) > 0;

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
    this.creditDays,
    this.creditUntil,
    this.settlements = const [],
    this.returns = const [],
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
      creditDays: switch (m['credit']) {
        {'days': final num d} when d > 0 => d.toInt(),
        _ => null,
      },
      creditUntil: switch (m['credit']) {
        {'dueDate': final Timestamp t} => t.toDate(),
        _ => null,
      },
      settlements: [
        for (final x in (m['settlements'] as List?) ?? const [])
          Settlement.fromMap(Map<String, dynamic>.from(x as Map)),
      ],
      returns: [
        for (final r in (m['returns'] as List?) ?? const [])
          OrderReturn.fromMap(Map<String, dynamic>.from(r as Map)),
      ],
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
