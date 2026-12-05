import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/shop_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

const _tabs = [
  ('profile', 'My Profile', LucideIcons.user),
  ('addresses', 'Saved Addresses', LucideIcons.mapPin),
  ('orders', 'Order History', LucideIcons.receipt),
  ('wishlist', 'Wishlist', LucideIcons.heart),
];

class AccountScreen extends StatefulWidget {
  final String? initialTab;
  const AccountScreen({super.key, this.initialTab});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = _indexFor(widget.initialTab);
  }

  // The same page is reused when only the ?tab= query changes.
  @override
  void didUpdateWidget(covariant AccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = _indexFor(widget.initialTab);
    }
  }

  int _indexFor(String? key) {
    final i = _tabs.indexWhere((t) => t.$1 == key);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    if (!user.isLoggedIn) {
      return PageScroll(
        children: [
          if (widget.initialTab == 'wishlist') const _GuestWishlist(),
          const _AuthCard(),
        ],
      );
    }

    final desktop = Breakpoints.isDesktop(context);
    final content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: SizedBox(
        key: ValueKey(_tab),
        width: double.infinity,
        child: switch (_tabs[_tab].$1) {
          'profile' => const _ProfileTab(),
          'addresses' => const _AddressesTab(),
          'orders' => const _OrdersTab(),
          _ => const _WishlistTab(),
        },
      ),
    );

    final header = Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary,
          child: Text(
            user.name.characters.first.toUpperCase(),
            style: AppText.serif(24, color: Colors.white),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, ${user.name.split(' ').first}',
                style: AppText.serif(desktop ? 32 : 26),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      user.email,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(13, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return PageScroll(
      children: [
        const SizedBox(height: 36),
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              header,
              const SizedBox(height: 28),
              if (desktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 250,
                      child: SurfaceCard(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            for (var i = 0; i < _tabs.length; i++) _sideTab(i),
                            const Divider(height: 16),
                            ListTile(
                              leading: const Icon(
                                LucideIcons.logOut,
                                color: AppColors.error,
                              ),
                              title: Text(
                                'Log out',
                                style: AppText.sans(
                                  14,
                                  weight: FontWeight.w600,
                                  color: AppColors.error,
                                ),
                              ),
                              onTap: () => _logout(user),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 28),
                    Expanded(child: content),
                  ],
                )
              else ...[
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _tabs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ChoiceChip(
                      avatar: Icon(
                        _tabs[i].$3,
                        size: 16,
                        color: i == _tab ? Colors.white : AppColors.textPrimary,
                      ),
                      label: Text(_tabs[i].$2),
                      selected: i == _tab,
                      showCheckmark: false,
                      labelStyle: AppText.sans(
                        13,
                        weight: FontWeight.w600,
                        color: i == _tab ? Colors.white : AppColors.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _tab = i),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                content,
                const SizedBox(height: 20),
                TextButton.icon(
                  onPressed: () => _logout(user),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  icon: const Icon(LucideIcons.logOut),
                  label: const Text('Log out'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  void _logout(UserProvider user) {
    user.logout();
    showToast(context, 'You\'ve been logged out');
  }

  Widget _sideTab(int i) {
    final sel = i == _tab;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        selected: sel,
        selectedTileColor: AppColors.primarySoft,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        leading: Icon(
          _tabs[i].$3,
          color: sel ? AppColors.primary : AppColors.textSecondary,
        ),
        title: Text(
          _tabs[i].$2,
          style: AppText.sans(
            14,
            weight: sel ? FontWeight.w700 : FontWeight.w500,
            color: sel ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
        onTap: () => setState(() => _tab = i),
      ),
    );
  }
}

// ------------------------------------------------------------------ Auth ----

class _AuthCard extends StatefulWidget {
  const _AuthCard();

  @override
  State<_AuthCard> createState() => _AuthCardState();
}

class _AuthCardState extends State<_AuthCard> {
  bool _register = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    if (!email.contains('@') || _password.text.length < 4) {
      showToast(
        context,
        'Enter a valid email and a password (4+ characters)',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    context.read<UserProvider>().login(email: email, name: _name.text);
    showToast(
      context,
      _register ? 'Account created. Welcome to AFLAH!' : 'Welcome back!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: mobile ? 32 : 64),
      child: ContentWidth(
        maxWidth: 480,
        child: SurfaceCard(
          padding: EdgeInsets.all(mobile ? 22 : 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: AflahLogo(height: 96)),
              const SizedBox(height: 20),
              Text(
                _register ? 'Create your account' : 'Welcome back',
                textAlign: TextAlign.center,
                style: AppText.serif(28),
              ),
              const SizedBox(height: 6),
              Text(
                _register
                    ? 'Track orders, save addresses and build your wishlist.'
                    : 'Log in to see your orders, wishlist and saved addresses.',
                textAlign: TextAlign.center,
                style: AppText.sans(14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                onPressed: () {
                  context.read<UserProvider>().loginDemo();
                  showToast(context, 'Logged in as Demo User');
                },
                icon: const Icon(LucideIcons.zap, size: 18),
                label: const Text('Continue as Demo User'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or',
                      style: AppText.sans(13, color: AppColors.textSecondary),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 20),
              if (_register) ...[
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _submit,
                child: Text(_register ? 'Create Account' : 'Log In'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => setState(() => _register = !_register),
                child: Text(
                  _register
                      ? 'Already have an account? Log in'
                      : 'New to AFLAH? Create an account',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestWishlist extends StatelessWidget {
  const _GuestWishlist();

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ShopProvider>().wishlistProducts;
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Your Wishlist',
              subtitle: items.isEmpty
                  ? 'Nothing saved yet — tap the heart on any product.'
                  : 'Log in below to keep your wishlist across devices.',
            ),
            const SizedBox(height: 20),
            if (items.isNotEmpty) ProductGrid(products: items),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Tabs ----

class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  late final UserProvider _user = context.read<UserProvider>();
  late final _name = TextEditingController(text: _user.name);
  late final _email = TextEditingController(text: _user.email);
  late final _phone = TextEditingController(text: _user.phone);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    return SurfaceCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My Profile', style: AppText.serif(24)),
          const SizedBox(height: 20),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            decoration: const InputDecoration(labelText: 'Mobile number'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              user.updateProfile(
                name: _name.text.trim().isEmpty ? user.name : _name.text.trim(),
                email: _email.text.trim(),
                phone: _phone.text.trim(),
              );
              showToast(context, 'Profile updated');
            },
            child: const Text('Save changes'),
          ),
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 16),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              _stat('${user.orders.length}', 'orders placed'),
              _stat(
                '${context.watch<ShopProvider>().wishlistCount}',
                'wishlist items',
              ),
              _stat('${user.addresses.length}', 'saved addresses'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String v, String l) => Container(
    width: 150,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v, style: AppText.serif(24, color: AppColors.primary)),
        Text(l, style: AppText.sans(12.5, color: AppColors.textSecondary)),
      ],
    ),
  );
}

class _AddressesTab extends StatelessWidget {
  const _AddressesTab();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Saved Addresses', style: AppText.serif(24))),
            ElevatedButton.icon(
              onPressed: () => _addAddress(context),
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add new'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ResponsiveWrap(
          mobile: 1,
          tablet: 2,
          desktop: 2,
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final a in user.addresses)
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          a.label == 'Office'
                              ? LucideIcons.store
                              : LucideIcons.house,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          a.label,
                          style: AppText.sans(15, weight: FontWeight.w800),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Remove',
                          onPressed: () => user.removeAddress(a),
                          icon: const Icon(
                            LucideIcons.trash2,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      a.name,
                      style: AppText.sans(14, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      a.oneLine,
                      style: AppText.sans(
                        13.5,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      a.phone,
                      style: AppText.sans(13.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _addAddress(BuildContext context) async {
    final label = TextEditingController(text: 'Home');
    final line1 = TextEditingController();
    final city = TextEditingController();
    final area = TextEditingController();
    final zone = TextEditingController();
    final user = context.read<UserProvider>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add address', style: AppText.serif(24)),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: label,
                decoration: const InputDecoration(
                  labelText: 'Label (Home, Office…)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: line1,
                decoration: const InputDecoration(
                  labelText: 'Building / Villa no., Street no.',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: area,
                decoration: const InputDecoration(labelText: 'Area'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: zone,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Zone no.'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: city,
                decoration: const InputDecoration(labelText: 'City'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true && line1.text.trim().isNotEmpty) {
      user.addAddress(
        Address(
          label: label.text.trim().isEmpty ? 'Other' : label.text.trim(),
          name: user.name,
          phone: user.phone,
          line1: line1.text.trim(),
          city: city.text.trim(),
          area: area.text.trim(),
          zone: zone.text.trim(),
        ),
      );
    }
    for (final c in [label, line1, city, area, zone]) {
      c.dispose();
    }
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<UserProvider>().orders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order History', style: AppText.serif(24)),
        const SizedBox(height: 16),
        for (final o in orders) _OrderCard(order: o),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final delivered = order.status == OrderStatus.delivered;
    final cart = context.read<CartProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          title: Text(
            '#${order.id}',
            style: AppText.sans(15.5, weight: FontWeight.w800),
          ),
          subtitle: Text(
            '${formatDate(order.placedOn)} • ${order.itemCount} items • ${qar(order.total)}',
            style: AppText.sans(13, color: AppColors.textSecondary),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: delivered ? AppColors.primarySoft : AppColors.accentSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              order.status.label,
              style: AppText.sans(
                12,
                weight: FontWeight.w700,
                color: delivered ? AppColors.primary : AppColors.accent,
              ),
            ),
          ),
          children: [
            for (final l in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    NetImage(
                      l.imageUrl,
                      width: 44,
                      height: 44,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${l.name} (${l.variant}) × ${l.quantity}',
                        style: AppText.sans(13.5),
                      ),
                    ),
                    Text(
                      qar(l.total),
                      style: AppText.sans(13.5, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton.icon(
                  onPressed: () => context.go('/track-order?id=${order.id}'),
                  icon: const Icon(LucideIcons.truck, size: 16),
                  label: const Text('Track Order'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    for (final l in order.lines) {
                      final p = productById(l.productId);
                      if (p == null || p.isOutOfStock) continue;
                      final vi = p.variants.indexWhere(
                        (v) => v.label == l.variant,
                      );
                      cart.add(p, vi < 0 ? 0 : vi, quantity: l.quantity);
                    }
                    showToast(context, 'Items from #${order.id} added to cart');
                  },
                  icon: const Icon(LucideIcons.rotateCcw, size: 16),
                  label: const Text('Reorder'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistTab extends StatelessWidget {
  const _WishlistTab();

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ShopProvider>().wishlistProducts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Wishlist (${items.length})', style: AppText.serif(24)),
        const SizedBox(height: 16),
        if (items.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.heart,
                    size: 40,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 12),
                  Text('No saved items yet', style: AppText.serif(20)),
                  const SizedBox(height: 6),
                  Text(
                    'Tap the heart on any product to save it here.',
                    style: AppText.sans(14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => context.go('/shop'),
                    child: const Text('Browse products'),
                  ),
                ],
              ),
            ),
          )
        else
          ProductGrid(products: items),
      ],
    );
  }
}
