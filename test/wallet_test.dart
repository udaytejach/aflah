import 'dart:io';

import 'package:aflah/models/order.dart';
import 'package:aflah/screens/my_orders_screen.dart';
import 'package:aflah/services/invoice_pdf.dart';
import 'package:aflah/theme/app_theme.dart' show qar;
import 'package:aflah/widgets/wallet_tab.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

final today = DateTime(2026, 12, 10, 9);

/// A credit order as the admin panel saves it.
Order creditOrder(
  String id, {
  required double total,
  String status = 'delivered',
  DateTime? deliveredOn,
  Map<String, Object?> credit = const {'days': 30},
  List<Map<String, Object?>> settlements = const [],
}) => Order.fromMap(id, {
  'status': status,
  'createdAt': Timestamp.fromDate(DateTime(2026, 10, 1)),
  'history': [
    {'status': 'placed', 'at': Timestamp.fromDate(DateTime(2026, 10, 1))},
    if (deliveredOn != null)
      {'status': 'delivered', 'at': Timestamp.fromDate(deliveredOn)},
  ],
  'lines': [
    {'name': 'Rice', 'variant': '5 kg', 'quantity': 1, 'unitPrice': total},
  ],
  'subtotal': total,
  'shipping': 0,
  'total': total,
  'paymentMethod': 'Credit',
  'credit': credit,
  'settlements': settlements,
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

  // Delivered 1 Nov on 30 days: due 1 Dec, 9 days overdue on 10 Dec.
  final overdue = creditOrder(
    'POB_000001',
    total: 500,
    deliveredOn: DateTime(2026, 11, 1, 15),
    settlements: [
      {
        'amount': 200,
        'mode': 'bankTransfer',
        'at': Timestamp.fromDate(DateTime(2026, 11, 20)),
      },
    ],
  );
  // A fixed date, not due yet
  final dueSoon = creditOrder(
    'POB_000002',
    total: 120.5,
    deliveredOn: DateTime(2026, 12, 5),
    credit: {'dueDate': Timestamp.fromDate(DateTime(2026, 12, 15))},
  );
  final paidUp = creditOrder(
    'POB_000003',
    total: 80,
    deliveredOn: DateTime(2026, 11, 2),
    settlements: [
      {
        'amount': 80,
        'mode': 'cash',
        'at': Timestamp.fromDate(DateTime(2026, 11, 30)),
      },
    ],
  );
  final notDelivered = creditOrder('POB_000004', total: 60, status: 'packed');

  test('credit date, payments and outstanding', () {
    expect(overdue.isCredit, isTrue);
    expect(overdue.creditDue, DateTime(2026, 12, 1));
    expect(overdue.paid, 200);
    expect(overdue.outstanding, 300);
    expect(overdue.daysOverdue(today), 9);
    expect(overdue.isOverdue(today), isTrue);
    expect(overdue.settlements.single.mode, 'Bank Transfer');

    expect(dueSoon.creditDue, DateTime(2026, 12, 15));
    expect(dueSoon.isOverdue(today), isFalse);
    expect(paidUp.outstanding, 0);
    // Not owed until delivered; the days count from delivery
    expect(notDelivered.outstanding, 0);
    expect(notDelivered.balance, 60);
    expect(notDelivered.creditDue, isNull);
  });

  test('a pay-now order is not credit', () {
    final o = Order.fromMap('POU_000001', {
      'lines': [
        {'name': 'Rice', 'quantity': 1, 'unitPrice': 30},
      ],
      'total': 30,
      'status': 'delivered',
    });
    expect(o.isCredit, isFalse);
    expect(o.outstanding, 0);
  });

  testWidgets('wallet shows what is owed, overdue first', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WalletTab(
              orders: [dueSoon, paidUp, notDelivered, overdue],
              now: today,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Outstanding amount'), findsOneWidget);
    expect(find.text(qar(420.5)), findsOneWidget); // 300 + 120.50
    expect(find.text('${qar(300)} is past its credit date'), findsOneWidget);
    expect(find.text('Overdue by 9 days'), findsOneWidget);
    expect(find.text('Due in 5 days'), findsOneWidget);
    expect(find.text('Paid'), findsWidgets);
    expect(find.text('On credit, not delivered yet'), findsOneWidget);
    // Overdue order listed before the one due later
    expect(
      tester.getTopLeft(find.text('#POB_000001')).dy,
      lessThan(tester.getTopLeft(find.text('#POB_000002')).dy),
    );
  });

  testWidgets('wallet without credit orders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: WalletTab(orders: [])),
      ),
    );
    expect(find.text(qar(0)), findsOneWidget);
    expect(find.textContaining('You have no credit orders'), findsOneWidget);
  });

  testWidgets('order summary shows the credit balance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OrderTotalsSummary(order: overdue)),
      ),
    );
    expect(find.text('Credit · 30 days after delivery'), findsOneWidget);
    expect(find.text('Credit date'), findsOneWidget);
    expect(find.text('Balance due'), findsOneWidget);
    expect(find.text(qar(300)), findsOneWidget);
  });

  test('invoice PDF builds for a credit order', () async {
    final bytes = await InvoicePdf.build(overdue);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
