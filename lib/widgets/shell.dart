import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'announcement_bar.dart';
import 'cart_drawer.dart';
import 'navbar.dart';
import 'support_fab.dart';

final GlobalKey<ScaffoldState> shellScaffoldKey = GlobalKey<ScaffoldState>();

/// Opens the slide-over cart from anywhere in the app.
/// Any visible snackbar is dismissed so it can't cover the checkout button.
void openCart() {
  final ctx = shellScaffoldKey.currentContext;
  if (ctx != null) ScaffoldMessenger.maybeOf(ctx)?.hideCurrentSnackBar();
  shellScaffoldKey.currentState?.openEndDrawer();
}

/// Persistent layout: announcement bar, header, drawers & support button.
class AppShell extends StatelessWidget {
  final Widget child;
  final String currentPath;

  const AppShell({super.key, required this.child, required this.currentPath});

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Scaffold(
      key: shellScaffoldKey,
      drawer: desktop ? null : const AppDrawer(),
      endDrawer: const CartDrawer(),
      body: Stack(
        children: [
          Column(
            children: [
              const AnnouncementBar(),
              AppNavBar(currentPath: currentPath),
              Expanded(child: child),
            ],
          ),
          const SupportFab(),
        ],
      ),
    );
  }
}
