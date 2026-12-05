import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/user_provider.dart';
import 'screens/account_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/not_found_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/track_order_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/shell.dart';

void main() {
  usePathUrlStrategy();
  runApp(const AflahApp());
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
          pageBuilder: (c, s) =>
              _page(s, ShopScreen(query: s.uri.queryParameters['q'])),
          routes: [
            GoRoute(
              path: ':category',
              pageBuilder: (c, s) => _page(
                s,
                ShopScreen(
                  categoryId: s.pathParameters['category'],
                  query: s.uri.queryParameters['q'],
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
          path: '/track-order',
          pageBuilder: (c, s) => _page(
            s,
            TrackOrderScreen(initialOrderId: s.uri.queryParameters['id']),
          ),
        ),
        GoRoute(
          path: '/account',
          pageBuilder: (c, s) =>
              _page(s, AccountScreen(initialTab: s.uri.queryParameters['tab'])),
        ),
        GoRoute(path: '/cart', redirect: (c, s) => '/checkout'),
        GoRoute(
          path: '/not-found',
          pageBuilder: (c, s) => _page(s, const NotFoundScreen()),
        ),
      ],
    ),
  ],
);

class AflahApp extends StatelessWidget {
  const AflahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp.router(
        title: 'AFLAH — Pure, Traceable, Everyday Pantry',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}
