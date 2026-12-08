import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/category.dart' show subcategorySlug;
import '../providers/cart_provider.dart';
import '../providers/shop_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'search_dialog.dart';
import 'shell.dart';
import 'contact_dialog.dart';

class AppNavBar extends StatelessWidget {
  final String currentPath;
  const AppNavBar({super.key, required this.currentPath});

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    return Container(
      height: desktop ? 76 : 64,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ContentWidth(
        maxWidth: 1400,
        child: desktop
            ? _DesktopBar(currentPath: currentPath)
            : const _CompactBar(),
      ),
    );
  }
}

class _DesktopBar extends StatelessWidget {
  final String currentPath;
  const _DesktopBar({required this.currentPath});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => context.go('/'),
          child: const AflahLogo(height: 62),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  _MegaMenuButton(active: currentPath.startsWith('/shop')),
                  _NavLink(
                    'All Products',
                    active: currentPath == '/shop',
                    onTap: () => context.go('/shop'),
                  ),
                  _NavLink(
                    'My Orders',
                    active: currentPath == '/my-orders',
                    onTap: () => context.go('/my-orders'),
                  ),
                  _NavLink(
                    'Contact Us',
                    onTap: () => showContactDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        const _HeaderActions(showSubtotal: true),
      ],
    );
  }
}

class _CompactBar extends StatelessWidget {
  const _CompactBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Menu',
          onPressed: () => shellScaffoldKey.currentState?.openDrawer(),
          icon: const Icon(LucideIcons.menu, size: 24),
        ),
        Expanded(
          child: Center(
            child: InkWell(
              onTap: () => context.go('/'),
              child: const AflahLogo(height: 52),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Search',
          onPressed: () => showSearchDialog(context),
          icon: const Icon(LucideIcons.search, size: 22),
        ),
        const _CartButton(showSubtotal: false),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? trailing;

  const _NavLink(
    this.label, {
    required this.onTap,
    this.active = false,
    this.trailing,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final highlight = widget.active || _hover;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.label,
                    style: AppText.sans(
                      14.5,
                      weight: FontWeight.w600,
                      color: highlight
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  if (widget.trailing != null) ...[
                    const SizedBox(width: 4),
                    Icon(widget.trailing, size: 13),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 2,
                width: highlight ? 24 : 0,
                color: AppColors.accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MegaMenuButton extends StatefulWidget {
  final bool active;
  const _MegaMenuButton({required this.active});

  @override
  State<_MegaMenuButton> createState() => _MegaMenuButtonState();
}

class _MegaMenuButtonState extends State<_MegaMenuButton> {
  final _controller = MenuController();

  void _select(String route) {
    _controller.close();
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _controller,
      alignmentOffset: const Offset(-40, 14),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(AppColors.surface),
        elevation: const WidgetStatePropertyAll(12),
        shadowColor: WidgetStatePropertyAll(
          Colors.black.withValues(alpha: 0.25),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ),
      menuChildren: [
        MouseRegion(
          onExit: (_) => _controller.close(),
          child: _MegaMenuPanel(onSelect: _select),
        ),
      ],
      builder: (context, controller, _) => MouseRegion(
        onEnter: (_) => controller.open(),
        child: _NavLink(
          'Shop Now',
          active: widget.active,
          trailing: LucideIcons.chevronDown,
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      ),
    );
  }
}

class _MegaMenuPanel extends StatelessWidget {
  final ValueChanged<String> onSelect;
  const _MegaMenuPanel({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 860,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('SHOP THE PANTRY', style: AppText.eyebrow()),
                      const Spacer(),
                      TextButton(
                        onPressed: () => onSelect('/shop'),
                        child: const Text('View all products →'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final c in categories)
                        SizedBox(
                          width: 270,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => onSelect('/shop/${c.id}'),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  NetImage(
                                    c.imageUrl,
                                    width: 40,
                                    height: 40,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          c.name,
                                          maxLines: 2,
                                          style: AppText.sans(
                                            13.5,
                                            weight: FontWeight.w600,
                                          ),
                                        ),
                                        if (c.subcategories.length > 1)
                                          Wrap(
                                            spacing: 10,
                                            children: [
                                              for (final sub in c.subcategories)
                                                InkWell(
                                                  onTap: () => onSelect(
                                                    '/shop/${c.id}?sub='
                                                    '${subcategorySlug(sub)}',
                                                  ),
                                                  child: Text(
                                                    sub,
                                                    style: AppText.sans(
                                                      12,
                                                      color: AppColors.primary,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderActions extends StatelessWidget {
  final bool showSubtotal;
  const _HeaderActions({required this.showSubtotal});

  @override
  Widget build(BuildContext context) {
    final wishCount = context.select<ShopProvider, int>((s) => s.wishlistCount);
    final user = context.watch<UserProvider>();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SearchTrigger(),
        const SizedBox(width: 4),
        IconButton(
          tooltip: 'Wishlist',
          onPressed: () => context.go('/account?tab=wishlist'),
          icon: Badge(
            isLabelVisible: wishCount > 0,
            backgroundColor: AppColors.accent,
            label: Text('$wishCount'),
            child: const Icon(LucideIcons.heart, size: 23),
          ),
        ),
        IconButton(
          tooltip: user.isLoggedIn ? 'My Account' : 'Login',
          onPressed: () => context.go('/account'),
          icon: user.isLoggedIn
              ? CircleAvatar(
                  radius: 13,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    user.name.characters.first.toUpperCase(),
                    style: AppText.sans(
                      12,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                )
              : const Icon(LucideIcons.user, size: 23),
        ),
        _CartButton(showSubtotal: showSubtotal),
      ],
    );
  }
}

class _SearchTrigger extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () => showSearchDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.search,
              size: 17,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              'Search pantry…',
              style: AppText.sans(13, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartButton extends StatelessWidget {
  final bool showSubtotal;
  const _CartButton({required this.showSubtotal});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final icon = Badge(
      isLabelVisible: cart.count > 0,
      backgroundColor: AppColors.accent,
      label: Text('${cart.count}'),
      child: const Icon(LucideIcons.shoppingBag, size: 23),
    );
    if (!showSubtotal) {
      return IconButton(tooltip: 'Cart', onPressed: openCart, icon: icon);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: InkWell(
        onTap: openCart,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 10),
              Text(
                qar(cart.subtotal, decimals: false),
                style: AppText.sans(
                  14,
                  weight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-height slide-out navigation drawer for mobile & tablet.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final wishCount = context.select<ShopProvider, int>((s) => s.wishlistCount);

    void go(String route) {
      Navigator.of(context).pop();
      context.go(route);
    }

    return Drawer(
      backgroundColor: AppColors.background,
      width: (MediaQuery.sizeOf(context).width * 0.86).clamp(260.0, 360.0),
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  const AflahLogo(height: 64),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ExpansionTile(
                    leading: const Icon(LucideIcons.store),
                    title: Text(
                      'Shop Now',
                      style: AppText.sans(15, weight: FontWeight.w700),
                    ),
                    childrenPadding: const EdgeInsets.only(left: 16),
                    children: [
                      _drawerTile(
                        'All Products',
                        () => go('/shop'),
                        dense: true,
                      ),
                      for (final c in categories) ...[
                        _drawerTile(
                          c.name,
                          () => go('/shop/${c.id}'),
                          dense: true,
                          icon: c.icon,
                        ),
                        if (c.subcategories.length > 1)
                          for (final sub in c.subcategories)
                            Padding(
                              padding: const EdgeInsets.only(left: 36),
                              child: _drawerTile(
                                sub,
                                () => go(
                                  '/shop/${c.id}?sub=${subcategorySlug(sub)}',
                                ),
                                dense: true,
                              ),
                            ),
                      ],
                    ],
                  ),
                  _drawerTile(
                    'My Orders',
                    () => go('/my-orders'),
                    icon: LucideIcons.package,
                  ),
                  _drawerTile('Contact Us', () {
                    Navigator.of(context).pop();
                    showContactDialog(context);
                  }, icon: LucideIcons.phone),
                  const Divider(height: 24),
                  _drawerTile(
                    'Wishlist ($wishCount)',
                    () => go('/account?tab=wishlist'),
                    icon: LucideIcons.heart,
                  ),
                  _drawerTile(
                    user.isLoggedIn ? 'My Account' : 'Login / Register',
                    () => go('/account'),
                    icon: LucideIcons.user,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Need help?',
                      style: AppText.sans(13.5, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${ContactInfo.mobile}  •  ${ContactInfo.email}',
                      style: AppText.sans(12.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(
    String label,
    VoidCallback onTap, {
    IconData? icon,
    bool dense = false,
  }) => ListTile(
    dense: dense,
    leading: icon == null ? null : Icon(icon, size: dense ? 18 : 22),
    title: Text(
      label,
      style: AppText.sans(
        dense ? 14 : 15,
        weight: dense ? FontWeight.w500 : FontWeight.w700,
      ),
    ),
    onTap: onTap,
  );
}
