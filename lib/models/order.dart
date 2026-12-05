enum OrderStatus {
  placed('Order Placed', 'We have received your order.'),
  qualityCheck('Quality & Lab Check', 'Batch verified against lab reports.'),
  packed(
    'Packed at Facility',
    'Packed in food-grade, plastic-light packaging.',
  ),
  outForDelivery('Out for Delivery', 'Your delivery partner is on the way.'),
  delivered('Delivered', 'Enjoy your clean pantry!');

  final String label;
  final String description;
  const OrderStatus(this.label, this.description);
}

class OrderLine {
  final String productId;
  final String name;
  final String variant;
  final int quantity;
  final double unitPrice;
  final String imageUrl;

  const OrderLine({
    required this.productId,
    required this.name,
    required this.variant,
    required this.quantity,
    required this.unitPrice,
    required this.imageUrl,
  });

  double get total => unitPrice * quantity;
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

  const Address({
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
}

class Order {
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
  });

  int get itemCount => lines.fold(0, (s, l) => s + l.quantity);
}
