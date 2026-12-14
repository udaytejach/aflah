import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/user_provider.dart';
import 'services/promotion_service.dart';
import 'services/account_service.dart';
import 'services/address_service.dart';
import 'services/review_service.dart';
import 'services/saved_state_service.dart';
import 'services/stock_alert_service.dart';
import 'providers/saved_state_sync.dart';
import 'services/catalog_service.dart';
import 'services/order_service.dart';
import 'services/store_settings.dart';
import 'screens/account_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/legal_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/my_orders_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/catalog_refresh.dart';
import 'widgets/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Wait for a saved session to load, so a refresh keeps you logged in.
  await FirebaseAuth.instance.authStateChanges().first;
  // Products and categories come from Firestore, kept live.
  await Catalog.instance.start(FirestoreCatalogSource());
  // Delivery charges set in the admin panel, kept live.
  await StoreSettings.instance.start(FirestoreSettingsSource());
  runApp(
    AflahApp(
      accounts: FirebaseAccountService(),
      orders: FirestoreOrderService(),
      addresses: FirestoreAddressService(),
      savedState: FirestoreSavedStateService(),
      reviews: FirestoreReviewService(),
      stockAlerts: FirestoreStockAlertService(),
      promotions: FirestorePromotionService(),
    ),
  );
}

NoTransitionPage<void> _page(GoRouterState state, Widget child) =>
    NoTransitionPage(key: state.pageKey, child: child);

final GoRouter _router = GoRouter(
  initialLocation: '/',
  // Unknown URLs go to a not-found page inside the normal shell (a second
  // AppShell would duplicate the global scaffold key).
  onException: (context, state, router) => router.go('/not-found'),
  routes: [
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(currentPath: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', pageBuilder: (c, s) => _page(s, const HomeScreen())),
        GoRoute(
          path: '/shop',
          pageBuilder: (c, s) => _page(
            s,
            ShopScreen(
              query: s.uri.queryParameters['q'],
              subcategory: s.uri.queryParameters['sub'],
            ),
          ),
          routes: [
            GoRoute(
              path: ':category',
              pageBuilder: (c, s) => _page(
                s,
                ShopScreen(
                  categoryId: s.pathParameters['category'],
                  query: s.uri.queryParameters['q'],
                  subcategory: s.uri.queryParameters['sub'],
                ),
              ),
            ),
          ],
        ),
        GoRoute(
          path: '/product/:id',
          pageBuilder: (c, s) =>
              _page(s, ProductDetailScreen(productId: s.pathParameters['id']!)),
        ),
        GoRoute(
          path: '/checkout',
          pageBuilder: (c, s) => _page(s, const CheckoutScreen()),
        ),
        GoRoute(
          path: '/my-orders',
          pageBuilder: (c, s) => _page(
            s,
            MyOrdersScreen(highlightId: s.uri.queryParameters['id']),
          ),
        ),
        // Old links (emails, bookmarks) land on My Orders.
        GoRoute(
          path: '/track-order',
          redirect: (c, s) => Uri(
            path: '/my-orders',
            queryParameters: s.uri.queryParameters.isEmpty
                ? null
                : s.uri.queryParameters,
          ).toString(),
        ),
        GoRoute(
          path: '/account',
          pageBuilder: (c, s) =>
              _page(s, AccountScreen(initialTab: s.uri.queryParameters['tab'])),
        ),
        GoRoute(path: '/cart', redirect: (c, s) => '/checkout'),
        GoRoute(
          path: '/privacy',
          pageBuilder: (c, s) =>
              _page(s, const LegalScreen(page: LegalPage.privacy)),
        ),
        GoRoute(
          path: '/terms',
          pageBuilder: (c, s) =>
              _page(s, const LegalScreen(page: LegalPage.terms)),
        ),
        GoRoute(
          path: '/not-found',
          pageBuilder: (c, s) => _page(s, const NotFoundScreen()),
        ),
      ],
    ),
  ],
);

class AflahApp extends StatelessWidget {
  const AflahApp({
    super.key,
    required this.accounts,
    required this.orders,
    this.addresses,
    this.savedState,
    this.reviews,
    this.stockAlerts,
    this.promotions,
  });

  final AccountService accounts;
  final OrderService orders;

  /// The rest are kept in memory when not given (tests).
  final AddressService? addresses;
  final SavedStateService? savedState;
  final ReviewService? reviews;
  final StockAlertService? stockAlerts;
  final PromotionService? promotions;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: Catalog.instance),
        ChangeNotifierProvider.value(value: StoreSettings.instance),
        ChangeNotifierProvider(
          create: (_) => UserProvider(accounts, orders, addresses),
        ),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(
          create: (c) => CartProvider()..follow(c.read<UserProvider>()),
        ),
        Provider<ReviewService>.value(value: reviews ?? MemoryReviewService()),
        Provider<PromotionService>.value(
          value: promotions ?? MemoryPromotionService(),
        ),
        Provider<StockAlertService>.value(
          value: stockAlerts ?? MemoryStockAlertService(),
        ),
        Provider<SavedStateSync>(
          lazy: false,
          create: (c) => SavedStateSync(
            user: c.read<UserProvider>(),
            cart: c.read<CartProvider>(),
            shop: c.read<ShopProvider>(),
            service: savedState ?? MemorySavedStateService(),
          )..start(),
          dispose: (_, s) => s.dispose(),
        ),
      ],
      child: MaterialApp.router(
        title: 'AFLAH — Pure, Traceable, Everyday Pantry',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
        builder: (context, child) =>
            CatalogRefresh(child: child ?? const SizedBox()),
      ),
    );
  }
}
