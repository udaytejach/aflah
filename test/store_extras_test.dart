import 'dart:io';

import 'package:aflah/models/order.dart';
import 'package:aflah/models/product.dart';
import 'package:aflah/services/promotion_service.dart';
import 'package:aflah/widgets/image_viewer.dart';
import 'package:aflah/widgets/promotion_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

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

  test('lines keep their unit; returned orders owe nothing', () {
    final l = OrderLine.fromMap({
      'name': 'Dates',
      'variant': '1 kg',
      'quantity': 2,
      'unitPrice': 9,
      'unit': 'box',
    });
    expect(l.unit, SaleUnit.box);
    expect(l.quantityText, '2 boxes');
    expect(l.toMap()['unit'], 'box');
    expect(SaleUnit.piece.count(1), '1 piece');

    expect(OrderStatus.parse('returned'), OrderStatus.returned);
    expect(OrderStatus.returned.isOpen, isFalse);
    expect(OrderStatus.returned.isVoid, isTrue);
  });

  test('a line discount by the item shows "each"', () {
    final d = OrderDiscount.fromMap({
      'type': 'amount',
      'value': 4,
      'perUnit': true,
      'amount': 8,
    })!;
    expect(d.label, 'QAR 4.00 each');
    expect(d.amount, 8);
  });

  test('only active promotions with an image, in order', () async {
    final docs = [
      ('b', {'imageUrl': 'https://x/b.jpg', 'title': 'B', 'sortOrder': 2}),
      ('a', {'imageUrl': 'https://x/a.jpg', 'title': 'A', 'sortOrder': 1}),
      ('h', {'imageUrl': 'https://x/h.jpg', 'active': false}),
      ('n', {'imageUrl': ''}),
    ];
    final list = await MemoryPromotionService([
      for (final (id, m) in docs) ?Promotion.fromMap(id, m),
    ]).watch().first;
    expect(list.map((p) => p.title), ['A', 'B']);
  });

  testWidgets('the slider shows each promotion with dots', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Provider<PromotionService>.value(
        value: MemoryPromotionService(const [
          Promotion(
            id: '1',
            imageUrl: 'https://x/1.jpg',
            title: 'Ramadan offers',
            buttonText: 'Shop now',
          ),
          Promotion(id: '2', imageUrl: 'https://x/2.jpg', title: 'Fresh dates'),
        ]),
        child: const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: PromotionSlider())),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Ramadan offers'), findsOneWidget);
    expect(find.text('Shop now'), findsNothing, reason: 'no buttons');
    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Fresh dates'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // stops the timer
  });

  testWidgets('no promotions, no slider', (tester) async {
    await tester.pumpWidget(
      Provider<PromotionService>.value(
        value: MemoryPromotionService(),
        child: const MaterialApp(home: Scaffold(body: PromotionSlider())),
      ),
    );
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('photo viewer: swipe between photos and zoom', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: ImageViewer(
          images: ['https://x/1.jpg', 'https://x/2.jpg', 'https://x/3.jpg'],
          title: 'Dates',
        ),
      ),
    );
    expect(find.text('Dates  ·  1 / 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Next photo'));
    await tester.pumpAndSettle();
    expect(find.text('Dates  ·  2 / 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1),
    );
    // Zoomed in, a swipe moves the photo instead of the page
    final page = tester.widget<PageView>(find.byType(PageView));
    expect(page.physics, isA<NeverScrollableScrollPhysics>());
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      closeTo(1, 0.01),
    );
  });
}
