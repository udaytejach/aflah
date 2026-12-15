import 'dart:convert';
import 'dart:io';

import 'package:aflah/data/mock_data.dart';
import 'package:aflah/main.dart';
import 'package:aflah/providers/cart_provider.dart';
import 'package:aflah/providers/saved_state_sync.dart';
import 'package:provider/provider.dart';
import 'package:aflah/services/local_store.dart';
import 'package:aflah/services/catalog_service.dart';
import 'package:aflah/services/account_service.dart';
import 'package:aflah/models/order.dart';
import 'package:aflah/services/order_service.dart';
import 'package:aflah/screens/checkout_screen.dart';
import 'package:aflah/theme/app_theme.dart';
import 'package:aflah/services/store_settings.dart';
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

/// The real product list (copied from the admin repo's
/// tool/catalog_seed.json), with saffron out of stock.
Future<void> loadTestCatalog() async {
  final json = jsonDecode(
    File('test/fixtures/catalog.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final products = [
    for (final p in json['products'] as List) Map<String, dynamic>.from(p),
  ];
  final saffron = products.firstWhere(
    (p) => p['id'] == 'pure-and-sure-saffron-kashmiri',
  );
  saffron['variants'] = [
    {...(saffron['variants'] as List).first as Map, 'stock': 0},
  ];
  await StoreSettings.instance.start(MemorySettingsSource());
  await Catalog.instance.start(
    MemoryCatalogSource(
      categoryDocs: [
        for (final c in json['categories'] as List)
          Map<String, dynamic>.from(c),
      ],
      productDocs: products,
    ),
  );
}

Future<void> pumpApp(WidgetTester tester, Size size) async {
  await loadTestCatalog();
  // Each test starts with an empty browser storage.
  writeLocal('aflah.stockAlerts', null);
  writeLocal(SavedStateSync.guestKey, null);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AflahApp(accounts: MemoryAccountService(), orders: MemoryOrderService()),
  );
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

/// Logs in on the login form with the test customer.
Future<void> logIn(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextField, 'Email'), demoEmail);
  await tester.enterText(
    find.widgetWithText(TextField, 'Password'),
    demoPassword,
  );
  await tapVisible(tester, find.text('Log In'));
}

/// Types a delivery address into the checkout form.
Future<void> fillAddress(WidgetTester tester) async {
  const a = demoAddress;
  for (final (label, text) in [
    ('Full name *', a.name),
    ('Mobile number *', a.phone),
    ('Building / Villa no., Street no., Flat *', a.line1),
    ('Landmark', a.line2),
    ('Area *', a.area),
    ('City *', a.city),
    ('Zone no. *', a.zone),
  ]) {
    final f = find.widgetWithText(TextFormField, label);
    await tester.ensureVisible(f);
    await tester.enterText(f, text);
  }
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

    testWidgets('${entry.key}: home page images come from the catalog', (
      tester,
    ) async {
      await pumpApp(tester, size);
      // The router outlives a test, so start from the home page.
      await go(tester, '/');

      // The hero shows a catalog product, not a fixed photo, and links to it.
      expect(find.text('Batch B-2741 • Groundnut Oil'), findsNothing);
      final shown = Catalog.instance.products.where(
        (p) => find.text(p.name).evaluate().isNotEmpty,
      );
      expect(shown, isNotEmpty);
      final first = shown.first;
      expect(first.isOutOfStock, isFalse);

      // It moves on to another product by itself.
      await tester.pump(const Duration(milliseconds: 3600));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(first.name), findsNothing);

      // The category circles are still there, with the admin's images.
      expect(find.text('Shop The Pantry'), findsOneWidget);
      expect(find.byType(ClipOval), findsWidgets);

      // Start With Three shows each category's own image, set in the admin.
      await tester.ensureVisible(
        find.text('Shop Heritage Rice', skipOffstage: false),
      );
      await tester.pumpAndSettle();
      final urls = find
          .byType(Image, skipOffstage: false)
          .evaluate()
          .map((e) => (e.widget as Image).image)
          .whereType<NetworkImage>()
          .map((i) => i.url)
          .toList();
      for (final id in ['cold-pressed-oils', 'rice', 'ghee']) {
        final cat = Catalog.instance.categories.firstWhere((c) => c.id == id);
        expect(urls, contains(cat.imageUrl), reason: id);
      }

      await tapVisible(tester, find.text('Shop Heritage Rice'));
      expect(
        GoRouter.of(tester.element(find.byType(AppShell))).state.uri.path,
        '/shop/rice',
      );
    });

    testWidgets('${entry.key}: privacy policy and terms pages', (tester) async {
      await pumpApp(tester, size);

      // Linked from the footer.
      await tapVisible(tester, find.text('Privacy Policy'));
      expect(find.text('Privacy Policy'), findsWidgets);
      expect(find.textContaining('Law No. 13 of 2016'), findsWidgets);
      expect(find.text('10. Your rights'), findsOneWidget);

      await tapVisible(tester, find.text('Terms & Conditions').first);
      expect(find.text('Terms & Conditions'), findsWidgets);
      // Delivery charges come from the live settings.
      expect(
        find.textContaining(
          'Delivery costs QAR 20 per order, and is free '
          'for orders of QAR 100 or more',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('courts of the State of Qatar'),
        findsOneWidget,
      );

      // Sign-up shows what you agree to.
      await go(tester, '/account');
      await tapVisible(tester, find.text('New to AFLAH? Create an account'));
      expect(
        find.text('By creating an account you agree to our '),
        findsOneWidget,
      );
    });

    testWidgets('${entry.key}: shop → cart → checkout → track', (tester) async {
      await pumpApp(tester, size);
      await go(tester, '/');
      expect(
        find.text('Clean food you don\'t have to second-guess.'),
        findsOneWidget,
      );

      // No bestseller or testimonial sections on the home page.
      expect(find.text('ADD TO CART'), findsNothing);
      expect(find.text('Why They\'ve Stayed'), findsNothing);

      // Shop page: add a card, then switch its variant and add that too.
      await go(tester, '/shop/cold-pressed-oils');
      expect(find.text('Cold Pressed Oils'), findsWidgets);
      await tapVisible(tester, find.text('ADD TO CART').first);
      expect(find.text('1'), findsWidgets); // stepper visible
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

      // Checkout needs a login, then comes back here.
      expect(find.text('Log in to place your order'), findsOneWidget);
      await tapVisible(tester, find.text('Log In or Sign Up'));
      await logIn(tester);
      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Home Delivery'), findsOneWidget);
      expect(find.text('Express Same-Day'), findsNothing);
      expect(find.text('Credit / Debit Card'), findsNothing);
      await fillAddress(tester);
      await tapVisible(tester, find.text('Cash on Delivery'));
      await tapVisible(tester, find.textContaining('Place Order'));
      expect(find.text('Thank you! Your order is placed.'), findsOneWidget);
      expect(find.text('#POU_000001'), findsOneWidget);

      // It is in progress on My Orders, with the time it was placed
      await tapVisible(tester, find.text('View My Orders'));
      expect(find.text('My Orders'), findsWidgets);
      expect(find.text('In progress (1)'), findsOneWidget);
      expect(find.text('Order Placed'), findsWidgets);
      expect(find.textContaining(RegExp(r'\d:\d\d [AP]M')), findsWidgets);
      expect(find.text('Past orders'), findsNothing);

      // The address used was saved to the account
      await go(tester, '/account?tab=addresses');
      expect(find.textContaining('Building 24, Street 850'), findsOneWidget);
    });

    testWidgets('${entry.key}: product detail, reviews, notify me, wishlist', (
      tester,
    ) async {
      await pumpApp(tester, size);
      await go(tester, '/product/pure-and-sure-organic-coconut-oil');
      expect(find.text('Pure & Sure Organic Coconut Oil'), findsWidgets);
      await tapVisible(tester, find.text('500 ml').first);
      expect(find.text('Barcode: 8906047001227'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Wishlist').last);
      await tapVisible(tester, find.text('Add to Cart'));
      // close the cart drawer that opens
      Navigator.of(tester.element(find.text('Your Cart'))).pop();
      await tester.pumpAndSettle();

      // Reviews: logging in is needed; a new review waits for approval
      await tapVisible(tester, find.textContaining('Customer Reviews'));
      expect(find.text('Write a review'), findsNothing);
      await tapVisible(tester, find.text('Log in to write a review'));
      await logIn(tester);
      await go(tester, '/product/pure-and-sure-organic-coconut-oil');
      await tapVisible(tester, find.textContaining('Customer Reviews'));
      await tapVisible(tester, find.text('Write a review'));
      await tapVisible(tester, find.byTooltip('4 stars'));
      await tester.enterText(
        find.widgetWithText(TextField, 'What did you think?'),
        'Lovely oil',
      );
      await tapVisible(tester, find.text('Submit review'));
      expect(find.text('Lovely oil'), findsWidgets);
      expect(find.text('Your review — waiting for approval'), findsOneWidget);
      expect(find.text('Write a review'), findsNothing);

      // The wishlist and cart survive logging in
      await go(tester, '/account?tab=wishlist');
      expect(find.text('Pure & Sure Organic Coconut Oil'), findsWidgets);

      // Out of stock → notify me
      await go(tester, '/product/pure-and-sure-saffron-kashmiri');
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
      // Only real accounts: there is no demo login.
      expect(find.text('Continue as Demo User'), findsNothing);
      await logIn(tester);
      // Logging in lands on the home page.
      expect(
        GoRouter.of(tester.element(find.byType(AppShell))).state.uri.path,
        '/',
      );
      await go(tester, '/account');
      for (final tab in ['Saved Addresses', 'Order History', 'Wishlist']) {
        await tapVisible(tester, find.text(tab).first);
      }

      // Saved addresses: none at first; add, edit, remove
      await go(tester, '/account?tab=addresses');
      expect(find.textContaining('No saved addresses yet'), findsOneWidget);
      await tapVisible(tester, find.text('Add new'));
      await tapVisible(tester, find.text('Save address'));
      expect(find.text('Required'), findsWidgets); // empty form refused
      Future<void> type(String label, String text) async {
        await tester.enterText(find.widgetWithText(TextFormField, label), text);
      }

      await type('Label (Home, Office…)', 'Office');
      await type('Mobile number', '+974 5555 1234');
      await type('Building / Villa no., Street no., Flat', 'Tower 7, Floor 3');
      await type('Area', 'West Bay');
      await type('Zone no.', '61');
      await tapVisible(tester, find.text('Save address'));
      expect(find.text('Address saved'), findsOneWidget);
      expect(find.text('Office'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Edit'));
      await type('Label (Home, Office…)', 'Work');
      await tapVisible(tester, find.text('Save address'));
      expect(find.text('Work'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Remove'));
      await tapVisible(tester, find.text('Remove'));
      expect(find.textContaining('No saved addresses yet'), findsOneWidget);
      await go(tester, '/account?tab=orders');

      // Removed modules are gone
      for (final removed in ['/membership', '/farmers', '/story']) {
        await go(tester, removed);
        expect(find.text('Page not found'), findsOneWidget);
      }

      // Old Track Order links open My Orders (no orders yet here)
      await go(tester, '/track-order');
      expect(find.text('No orders yet'), findsOneWidget);
      expect(find.text('Shop Combo'), findsNothing);
      // The footer has no newsletter or social buttons
      expect(find.text('Stay in the loop'), findsNothing);
      expect(find.text('Subscribe'), findsNothing);
      expect(find.byIcon(LucideIcons.thumbsUp), findsNothing);

      // Navigation: drawer (compact) or mega menu (desktop)
      await go(tester, '/my-orders');
      if (desktop) {
        await tester.tap(find.text('Shop Now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Super Food').first);
        await tester.pumpAndSettle();
      } else {
        shellScaffoldKey.currentState!.openDrawer();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Shop Now'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Super Food').last);
        await tester.pumpAndSettle();
      }
      expect(find.text('Pure & Sure Organic Moringa Powder'), findsOneWidget);

      // Search
      showSearchDialog(tester.element(find.byType(AppShell)));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'ghee');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pure & Sure Desi Ghee').last);
      await tester.pumpAndSettle();
      expect(find.text('Pure & Sure Desi Ghee'), findsWidgets);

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

      // The support chat is switched off for now.
      expect(find.byTooltip('Chat with AFLAH Care'), findsNothing);
    });
  }

  testWidgets('credit order with a proposed pay-by date', (tester) async {
    await pumpApp(tester, const Size(1440, 900));
    await go(tester, '/shop/cold-pressed-oils');
    await tapVisible(tester, find.text('ADD TO CART').first);
    openCart();
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('Proceed to Checkout'));
    await tapVisible(tester, find.text('Log In or Sign Up'));
    await logIn(tester);
    await fillAddress(tester);

    await tapVisible(tester, find.text('Credit'));
    expect(find.textContaining('up to $maxCreditDays days'), findsOneWidget);
    // A credit order needs a date.
    await tapVisible(tester, find.textContaining('Place Order'));
    expect(find.text('Choose the date you will pay by'), findsOneWidget);
    expect(find.text('Thank you! Your order is placed.'), findsNothing);

    await tapVisible(tester, find.text('Choose pay-by date'));
    await tapVisible(tester, find.text('OK'));
    final now = DateTime.now();
    final due = DateTime(now.year, now.month, now.day + 30);
    expect(find.text('Pay by ${formatDate(due)}'), findsOneWidget);
    await tapVisible(tester, find.textContaining('Place Order'));
    expect(find.text('Thank you! Your order is placed.'), findsOneWidget);
    expect(
      find.text('Credit · until ${formatDate(due)}'),
      findsOneWidget,
    );
  });

  testWidgets('register, log out, business login, wrong password', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await loadTestCatalog();
    await tester.pumpWidget(
      AflahApp(
        accounts: MemoryAccountService(
          accounts: [
            (
              const Account(
                uid: 'b1',
                type: AccountType.business,
                name: 'Khalid Saeed',
                email: 'khalid@pearl.qa',
                businessName: 'Pearl Bakery',
              ),
              'secret123',
            ),
          ],
        ),
        orders: MemoryOrderService(),
      ),
    );
    await tester.pumpAndSettle();
    await go(tester, '/account');

    Finder field(String label) => find.widgetWithText(TextField, label);

    // Sign up as a customer
    await tapVisible(tester, find.text('New to AFLAH? Create an account'));
    await tester.enterText(field('Full name'), 'Aisha Rahman');
    await tester.enterText(field('Email'), 'Aisha@Example.com');
    await tester.enterText(field('Password'), 'abc'); // too short
    await tapVisible(tester, find.text('Create Account'));
    expect(
      find.text('Choose a password with at least 6 characters'),
      findsOneWidget,
    );
    await tester.enterText(field('Password'), 'abcdef');
    await tapVisible(tester, find.text('Create Account'));
    expect(
      GoRouter.of(tester.element(find.byType(AppShell))).state.uri.path,
      '/',
    );
    await go(tester, '/account');
    expect(find.text('Hello, Aisha'), findsOneWidget);
    expect(find.text('aisha@example.com'), findsWidgets);
    expect(find.textContaining('Business ·'), findsNothing);

    await tapVisible(tester, find.text('Log out'));
    expect(find.text('Welcome back'), findsOneWidget);

    // Wrong password
    await tester.enterText(field('Email'), 'khalid@pearl.qa');
    await tester.enterText(field('Password'), 'nope');
    await tapVisible(tester, find.text('Log In'));
    expect(find.text('Incorrect email or password.'), findsOneWidget);

    // Business owner logs in on the same form
    await tester.enterText(field('Password'), 'secret123');
    await tapVisible(tester, find.text('Log In'));
    expect(
      GoRouter.of(tester.element(find.byType(AppShell))).state.uri.path,
      '/',
    );
    await go(tester, '/account');
    expect(find.text('Hello, Khalid'), findsOneWidget);
    expect(find.text('Business · Pearl Bakery'), findsOneWidget);

    // Business accounts never pay delivery
    await go(tester, '/product/aflah-toor-dal');
    expect(find.text('Free delivery for business accounts'), findsOneWidget);
    final cart = Provider.of<CartProvider>(
      tester.element(find.byType(AppShell)),
      listen: false,
    );
    expect(cart.businessDelivery, isTrue);
  });

  testWidgets('sub-categories filter the shop', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, const Size(1440, 900));

    await go(tester, '/shop/pulses');
    expect(find.text('All Pulses'), findsOneWidget);
    expect(find.text('9 products'), findsOneWidget);
    await tester.tap(find.text('General Grocery').first);
    await tester.pumpAndSettle();
    expect(find.text('Pulses · General Grocery'), findsOneWidget);
    expect(find.text('3 products'), findsOneWidget);
    expect(find.text('Aflah Toor Dal'), findsOneWidget);
    expect(find.text('Pure & Sure Organic Toor Dal'), findsNothing);

    await go(tester, '/shop/pulses?sub=organic');
    expect(find.text('Pulses · Organic'), findsOneWidget);
    expect(find.text('Aflah Toor Dal'), findsNothing);
    expect(find.text('Pure & Sure Organic Toor Dal'), findsOneWidget);

    // Shop Now menu: Organic and General Grocery side by side; Pulses under
    // General Grocery opens straight to General Grocery pulses.
    await tester.tap(find.text('Shop Now'));
    await tester.pumpAndSettle();
    expect(find.text('Organic'), findsWidgets);
    expect(find.text('General Grocery'), findsWidgets);
    final inMenu = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_RangeColumn',
      ),
      matching: find.text('Pulses'),
    );
    expect(inMenu, findsNWidgets(2));
    await tester.tap(inMenu.last);
    await tester.pumpAndSettle();
    expect(find.text('Pulses · General Grocery'), findsOneWidget);
    expect(find.text('Aflah Toor Dal'), findsOneWidget);

    // Categories with one sub-category show no sub-category row
    await go(tester, '/shop/spices');
    expect(find.text('All Spices'), findsNothing);

    // Product photos carry only the sub-category chip
    await go(tester, '/product/aflah-toor-dal');
    expect(find.text('General Grocery'), findsWidgets);
    for (final claim in [
      'USDA Organic',
      'India Organic',
      'Lab Tested',
      'Batch lab report included',
    ]) {
      expect(find.text(claim), findsNothing);
    }
    await go(tester, '/product/pure-and-sure-organic-toor-dal');
    expect(find.text('Organic'), findsWidgets);
  });

  group('orders', () {
    const customer = Account(
      uid: 'u1',
      type: AccountType.customer,
      name: 'Demo User',
      email: 'demo@user.com',
    );
    const business = Account(
      uid: 'b1',
      type: AccountType.business,
      name: 'Khalid',
      email: 'demo@business.com',
      businessName: 'Pearl Bakery',
    );
    const address = Address(
      label: 'Home',
      name: 'Demo',
      phone: '55555555',
      line1: 'Villa 1',
      line2: '',
      city: 'Doha',
      area: 'West Bay',
      zone: '61',
    );
    NewOrder order(Account a, double price, {int qty = 1}) => NewOrder(
      account: a,
      lines: [
        OrderLine(
          productId: 'p',
          name: 'Rice',
          variant: '1 kg',
          quantity: qty,
          unitPrice: price,
          imageUrl: '',
        ),
      ],
      address: address,
      paymentMethod: 'Cash on Delivery',
    );

    test('numbered per series, delivery from settings, no tax', () async {
      final service = MemoryOrderService();
      final a = await service.place(order(customer, 45, qty: 2)); // 90
      expect(a.id, 'POU_000001');
      expect(a.shipping, 20);
      expect(a.total, 110);

      final b = await service.place(order(customer, 100)); // exactly 100
      expect(b.id, 'POU_000002');
      expect(b.shipping, 0);
      expect(b.total, 100);

      // Business accounts never pay delivery
      final c = await service.place(order(business, 30));
      expect(c.id, 'POB_000001');
      expect(c.shipping, 0);
      expect(c.total, 30);
      expect(c.deliveryMethod, 'Free Delivery');

      // The admin changes the charges; the next order uses them.
      service.settings = const DeliverySettings(fee: 15, freeAbove: 200);
      final d = await service.place(order(customer, 150));
      expect(d.id, 'POU_000003');
      expect(d.shipping, 15);
      expect(d.total, 165);
      final e = await service.place(order(business, 150));
      expect(e.id, 'POB_000002');
      expect(e.shipping, 0);
      expect(e.total, 150);
    });

    test('order numbers are zero-padded to six digits', () {
      expect(orderNumber('POU', 1), 'POU_000001');
      expect(orderNumber('POB', 123456), 'POB_123456');
      expect(seriesFor(AccountType.business), 'POB');
      expect(seriesFor(AccountType.customer), 'POU');
    });
  });
}
