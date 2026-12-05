import 'dart:io';

import 'package:aflah/main.dart';
import 'package:aflah/widgets/search_dialog.dart';
import 'package:aflah/widgets/shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// End-to-end prototype flows at mobile, tablet and desktop sizes.
/// Any layout overflow or exception fails the test.
const sizes = {
  'mobile': Size(390, 844),
  'tablet': Size(820, 1100),
  'desktop': Size(1440, 900),
};

Future<void> pumpApp(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const AflahApp());
  await tester.pumpAndSettle();
}

Future<void> go(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(AppShell))).go(location);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // Load real fonts so text measures like production (the default test font
    // renders every glyph as a full em-square and exaggerates overflows).
    Future<void> register(String file, String family) async {
      final bytes = File('test/fonts/$file').readAsBytesSync();
      final names = <String>[
        family,
        '${family}_regular',
        '${family}_italic',
        for (var w = 100; w <= 900; w += 100) ...[
          '${family}_$w',
          '${family}_${w}italic',
        ],
      ];
      for (final n in names) {
        final loader = FontLoader(n)
          ..addFont(Future.value(ByteData.view(bytes.buffer)));
        await loader.load();
      }
    }

    await register('PlusJakartaSans.ttf', 'PlusJakartaSans');
    await register('Fraunces.ttf', 'Fraunces');
  });

  for (final entry in sizes.entries) {
    final size = entry.value;
    final desktop = size.width > 1024;

    testWidgets('${entry.key}: shop → cart → checkout → track', (
      tester,
    ) async {
      await pumpApp(tester, size);
      await go(tester, '/');
      expect(
        find.text('Clean food you don\'t have to second-guess.'),
        findsOneWidget,
      );

      // Add a bestseller from the home carousel.
      await tapVisible(tester, find.text('ADD TO CART').first);
      expect(find.text('1'), findsWidgets); // stepper visible

      // Shop page: switch a card variant and add it.
      await go(tester, '/shop/oils-ghee');
      expect(find.text('Cold Pressed Oils & Ghee'), findsWidgets);
      await tapVisible(tester, find.text('1 L').first);
      await tapVisible(tester, find.text('ADD TO CART').first);

      // Filters
      if (desktop) {
        await tapVisible(tester, find.text('In Stock Only'));
      } else {
        await tapVisible(tester, find.textContaining('Filters'));
        await tapVisible(tester, find.text('In Stock Only'));
        await tapVisible(tester, find.text('Show results'));
      }
      expect(find.textContaining('Out of Stock'.toUpperCase()), findsNothing);

      // Cart drawer
      openCart();
      await tester.pumpAndSettle();
      expect(find.text('Your Cart'), findsOneWidget);
      expect(find.byType(Switch), findsNothing); // no club toggle any more
      await tapVisible(tester, find.text('Proceed to Checkout'));

      // Checkout
      expect(find.text('Checkout'), findsOneWidget);
      await tapVisible(tester, find.text('Use Demo Address'));
      await tapVisible(tester, find.text('Express Same-Day'));
      await tapVisible(tester, find.text('Credit / Debit Card'));
      await tapVisible(tester, find.textContaining('Place Order'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Thank you! Your order is placed.'), findsOneWidget);

      // Track it
      await tapVisible(tester, find.text('Track This Order'));
      expect(find.text('Track Your Order'), findsOneWidget);
      expect(find.text('Order Placed'), findsWidgets);
    });

    testWidgets('${entry.key}: product detail, reviews, notify me, wishlist', (
      tester,
    ) async {
      await pumpApp(tester, size);
      await go(tester, '/product/coconut-oil');
      expect(find.text('Organic Cold-Pressed Coconut Oil'), findsWidgets);
      await tapVisible(tester, find.text('1 L').first);
      expect(find.textContaining('AFL-COCONUTOIL-1L'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Wishlist').last);
      await tapVisible(tester, find.text('Add to Cart'));
      // close the cart drawer that opens
      Navigator.of(tester.element(find.text('Your Cart'))).pop();
      await tester.pumpAndSettle();

      // Reviews
      await tapVisible(tester, find.textContaining('Customer Reviews'));
      await tapVisible(tester, find.text('Write a review'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Your name'),
        'Tester',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'What did you think?'),
        'Lovely oil',
      );
      await tapVisible(tester, find.text('Submit review'));
      expect(find.text('Lovely oil'), findsWidgets);

      // Out of stock → notify me
      await go(tester, '/product/castor-oil');
      expect(find.text('Currently out of stock'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Your email'),
        'a@b.com',
      );
      await tapVisible(tester, find.text('Notify Me'));
      expect(find.textContaining('You\'re on the list'), findsOneWidget);
    });

    testWidgets('${entry.key}: account, navigation, contact, dialogs', (
      tester,
    ) async {
      await pumpApp(tester, size);

      // Account
      await go(tester, '/account');
      await tapVisible(tester, find.text('Continue as Demo User'));
      for (final tab in ['Saved Addresses', 'Order History', 'Wishlist']) {
        await tapVisible(tester, find.text(tab).first);
      }
      await go(tester, '/account?tab=orders');
      await tapVisible(tester, find.text('#AFLAH-84920'));
      expect(find.text('Reorder'), findsOneWidget);

      // Removed modules are gone
      for (final removed in ['/membership', '/farmers', '/story']) {
        await go(tester, removed);
        expect(find.text('Page not found'), findsOneWidget);
      }

      // Track order: unknown id
      await go(tester, '/track-order');
      expect(find.text('Packed at Facility'), findsWidgets);
      await tester.enterText(find.byType(TextField).first, 'AFLAH-00000');
      await tapVisible(tester, find.text('Track'));
      expect(find.textContaining('couldn\'t find order'), findsOneWidget);

      // Navigation: drawer (compact) or mega menu (desktop)
      await go(tester, '/track-order');
      if (desktop) {
        await tester.tap(find.text('Shop Now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Superfoods'));
        await tester.pumpAndSettle();
      } else {
        shellScaffoldKey.currentState!.openDrawer();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shop Now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Superfoods'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Moringa Leaf Powder'), findsOneWidget);

      // Search
      showSearchDialog(tester.element(find.byType(AppShell)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'ghee');
      await tester.pumpAndSettle();
      await tester.tap(find.text('A2 Gir Cow Desi Ghee').last);
      await tester.pumpAndSettle();
      expect(find.text('A2 Gir Cow Desi Ghee'), findsWidgets);

      // Contact Us (header link on desktop, drawer item on compact)
      if (desktop) {
        await tester.tap(find.text('Contact Us'));
      } else {
        shellScaffoldKey.currentState!.openDrawer();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Contact Us'));
      }
      await tester.pumpAndSettle();
      expect(find.text('info@aflah.qa'), findsWidgets);
      expect(find.text('(974) 5586 0572'), findsWidgets);
      await tester.tap(find.byIcon(LucideIcons.x).last);
      await tester.pumpAndSettle();

      // Support chat
      await tester.tap(find.byTooltip('Chat with AFLAH Care'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Where is my order?'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Track Order page'), findsOneWidget);
    });
  }
}
