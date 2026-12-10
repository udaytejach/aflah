import 'dart:io';

import 'package:aflah/models/order.dart';
import 'package:aflah/screens/my_orders_screen.dart';
import 'package:aflah/services/invoice_pdf.dart';
import 'package:aflah/theme/app_theme.dart' show qar;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// An order as the admin panel saves it after discounting: 2 × 45.50 with
/// 10% off the line (9.10), then QAR 5 off the order, delivered free.
Order discounted({String status = 'delivered'}) => Order.fromMap('POU_000009', {
  'status': status,
  'paymentStatus': 'paid',
  'customer': {'name': 'Mariam', 'email': 'm@example.com', 'phone': '5555'},
  'address': {'name': 'Mariam', 'line1': 'Villa 3', 'area': 'Al Sadd'},
  'lines': [
    {
      'productId': 'p1',
      'name': 'Desi Ghee',
      'variant': '500 g',
      'quantity': 2,
      'unitPrice': 45.5,
    },
    {
      'productId': 'p2',
      'name': 'Basmati Rice',
      'variant': '1 kg',
      'quantity': 1,
      'unitPrice': 30,
    },
  ],
  'subtotal': 121,
  'shipping': 0,
  'deliveryMethod': 'Free Delivery',
  'lineDiscounts': {
    '0': {'type': 'percent', 'value': 10, 'amount': 9.1},
  },
  'orderDiscount': {'type': 'amount', 'value': 5, 'amount': 5},
  'discountTotal': 14.1,
  'total': 121 - 14.1,
  'paymentMethod': 'Cash on Delivery',
});

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final (file, family) in [
      ('PlusJakartaSans.ttf', 'PlusJakartaSans'),
      ('Fraunces.ttf', 'Fraunces'),
    ]) {
      final bytes = File('test/fonts/$file').readAsBytesSync();
      for (final n in [
        family,
        for (var w = 100; w <= 900; w += 100) '${family}_$w',
        '${family}_regular',
      ]) {
        await (FontLoader(
          n,
        )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
      }
    }
  });

  test('reads the discounts the admin saved', () {
    final o = discounted();
    expect(o.lineDiscounts[0]!.label, '10%');
    expect(o.lineDiscounts[0]!.amount, 9.1);
    expect(o.lineDiscounts.containsKey(1), isFalse);
    expect(o.lineNet(0), closeTo(81.9, 1e-9));
    expect(o.lineNet(1), 30);
    expect(o.orderDiscount!.label, 'QAR 5.00');
    expect(o.lineDiscountTotal, closeTo(9.1, 1e-9));
    expect(o.discountTotal, 14.1);
    expect(o.hasDiscount, isTrue);
    expect(o.total, closeTo(106.9, 1e-9));
  });

  test('an order without discounts is unchanged', () {
    final o = Order.fromMap('POU_000001', {
      'lines': [
        {'name': 'Rice', 'quantity': 1, 'unitPrice': 30},
      ],
      'subtotal': 30,
      'shipping': 20,
      'total': 50,
    });
    expect(o.hasDiscount, isFalse);
    expect(o.lineNet(0), 30);
    expect(o.orderDiscount, isNull);
  });

  testWidgets('My Orders shows each discount and what was saved', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OrderTotalsSummary(order: discounted())),
      ),
    );
    expect(find.text('Subtotal (3 items)'), findsOneWidget);
    expect(find.text(qar(121)), findsOneWidget);
    expect(find.text('Item discounts'), findsOneWidget);
    expect(find.text('-${qar(9.1)}'), findsOneWidget);
    expect(find.text('Order discount (QAR 5.00)'), findsOneWidget);
    expect(find.text('-${qar(5)}'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text(qar(106.9)), findsOneWidget);
    expect(find.text('You saved'), findsOneWidget);
    expect(find.text(qar(14.1)), findsOneWidget);
  });

  test('the invoice PDF builds with discounts', () async {
    final bytes = await InvoicePdf.build(discounted());
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
