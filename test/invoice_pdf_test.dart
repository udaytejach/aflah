import 'package:aflah/models/order.dart';
import 'package:aflah/theme/app_theme.dart' show formatDateTime;
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:aflah/services/invoice_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Order order(String status) => Order.fromMap('POU_000007', {
    'status': status,
    'paymentStatus': 'paid',
    'customer': {'name': 'Mariam', 'email': 'm@example.com', 'phone': '5555'},
    'address': {
      'name': 'Mariam',
      'line1': 'Villa 3',
      'area': 'Al Sadd',
      'zone': '38',
      'city': 'Doha',
    },
    'lines': [
      {
        'productId': 'p1',
        'name': 'Toor Dal – 1 kg',
        'variant': '1 kg',
        'sku': '890',
        'quantity': 2,
        'unitPrice': 14.5,
      },
    ],
    'subtotal': 29,
    'shipping': 10,
    'total': 39,
    'paymentMethod': 'Cash on Delivery',
  });

  test('the invoice is offered only once the order is delivered', () {
    expect(order('outForDelivery').hasInvoice, isFalse);
    expect(order('delivered').hasInvoice, isTrue);
    expect(order('delivered').customerName, 'Mariam');
    expect(order('delivered').paymentStatus, 'paid');
  });

  test('builds a PDF for a delivered order', () async {
    final bytes = await InvoicePdf.build(order('delivered'));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(
      InvoicePdf.fileName(order('delivered')),
      'AFLAH-Invoice-POU_000007.pdf',
    );
  });

  test('reads when each status was reached from the history', () {
    final placed = DateTime(2026, 12, 8, 9, 5);
    final packed = DateTime(2026, 12, 8, 15, 40);
    final o = Order.fromMap('POU_000008', {
      'status': 'packed',
      'createdAt': Timestamp.fromDate(placed),
      'history': [
        {'status': 'placed', 'at': Timestamp.fromDate(placed)},
        {'status': 'packed', 'at': Timestamp.fromDate(packed)},
      ],
    });
    expect(o.status.isOpen, isTrue);
    expect(o.timeOf(OrderStatus.packed), packed);
    expect(o.timeOf(OrderStatus.outForDelivery), isNull);
    expect(formatDateTime(packed), 'Tue, 8 Dec, 3:40 PM');
    expect(order('delivered').status.isOpen, isFalse);
    expect(order('cancelled').status.isOpen, isFalse);
  });
}
