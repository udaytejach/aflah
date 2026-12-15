import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

const _payments = [
  (
    LucideIcons.creditCard,
    'Card on Delivery',
    'Pay by card or NAPS when it arrives',
  ),
  (
    LucideIcons.banknote,
    'Cash on Delivery',
    'Pay in QAR when your order arrives',
  ),
  (
    LucideIcons.calendarClock,
    'Credit',
    'Pay later, by a date you choose',
  ),
];

/// Index of 'Credit' in [_payments].
const _creditPayment = 2;

/// The latest pay-by date a customer may propose (the rules allow 91 days).
const maxCreditDays = 90;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _city = TextEditingController();
  final _area = TextEditingController();
  final _zone = TextEditingController();
  int _payment = 0;
  bool _placing = false;

  /// The pay-by date proposed for a credit order.
  DateTime? _creditUntil;

  /// Save the delivery address to the account after the order is placed.
  bool _saveAddress = true;
  Order? _placed;

  @override
  void dispose() {
    for (final c in [_name, _phone, _line1, _line2, _city, _area, _zone]) {
      c.dispose();
    }
    super.dispose();
  }

  Address _address() => Address(
    label: 'Delivery',
    name: _name.text.trim(),
    phone: _phone.text.trim(),
    line1: _line1.text.trim(),
    line2: _line2.text.trim(),
    city: _city.text.trim(),
    area: _area.text.trim(),
    zone: _zone.text.trim(),
  );

  /// Ticked "save", and not already one of the saved addresses.
  bool _isNewAddress(UserProvider user) =>
      _saveAddress && !user.addresses.any(_address().sameAs);

  void _fill(Address a) {
    setState(() {
      _name.text = a.name;
      _phone.text = a.phone;
      _line1.text = a.line1;
      _line2.text = a.line2;
      _city.text = a.city;
      _area.text = a.area;
      _zone.text = a.zone;
    });
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      showToast(
        context,
        'Please complete your delivery address',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    final credit = _payment == _creditPayment;
    if (credit && _creditUntil == null) {
      showToast(
        context,
        'Choose the date you will pay by',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    final cart = context.read<CartProvider>();
    final user = context.read<UserProvider>();
    setState(() => _placing = true);
    try {
      final order = await user.placeOrder(
        lines: [
          for (final i in cart.items)
            OrderLine(
              productId: i.product.id,
              name: i.product.name,
              variant: i.variant.label,
              sku: i.variant.sku,
              quantity: i.quantity,
              unitPrice: i.variant.price,
              imageUrl: i.product.images.first,
              unit: i.product.unit,
            ),
        ],
        address: _address(),
        paymentMethod: _payments[_payment].$2,
        creditUntil: credit ? _creditUntil : null,
      );
      // The order stands even if saving the address fails.
      if (_isNewAddress(user)) {
        final saved = user.addresses.isEmpty ? 'Home' : 'Other';
        unawaited(user.addAddress(_address().copyWith(label: saved)));
      }
      if (!mounted) return;
      cart.clear();
      setState(() {
        _placing = false;
        _placed = order;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      showToast(
        context,
        e is OrderFailure
            ? e.message
            : 'Your order could not be placed. Please try again.',
        icon: LucideIcons.circleAlert,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_placed != null) return _Confirmation(order: _placed!);

    final cart = context.watch<CartProvider>();
    if (cart.isEmpty) return const _EmptyCheckout();
    if (!context.watch<UserProvider>().isLoggedIn) {
      return const _LoginToCheckout();
    }

    final desktop = Breakpoints.isDesktop(context);
    final form = _form(context);
    final summary = _summary(context, cart);

    if (desktop) {
      // Form scrolls; summary stays fixed (sticky) on the right.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(48, 36, 40, 80),
              child: Align(
                alignment: Alignment.topRight,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: form,
                ),
              ),
            ),
          ),
          Container(
            width: 430,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(left: BorderSide(color: AppColors.border)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: summary,
            ),
          ),
        ],
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Breakpoints.hPadding(context),
        24,
        Breakpoints.hPadding(context),
        96,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          form,
          const SizedBox(height: 24),
          SurfaceCard(child: summary),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Form ----

  Widget _form(BuildContext context) {
    final user = context.watch<UserProvider>();
    final cart = context.watch<CartProvider>();
    final mobile = Breakpoints.isMobile(context);

    Widget field(
      TextEditingController c,
      String label, {
      bool required = true,
      TextInputType? type,
      String? Function(String)? extra,
    }) {
      return TextFormField(
        controller: c,
        keyboardType: type,
        decoration: InputDecoration(labelText: required ? '$label *' : label),
        validator: (v) {
          final t = (v ?? '').trim();
          if (required && t.isEmpty) return 'Required';
          return extra?.call(t);
        },
      );
    }

    Widget pair(Widget a, Widget b) => mobile
        ? Column(children: [a, const SizedBox(height: 12), b])
        : Row(
            children: [
              Expanded(child: a),
              const SizedBox(width: 12),
              Expanded(child: b),
            ],
          );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => context.go('/shop'),
                icon: const Icon(LucideIcons.arrowLeft),
              ),
              const SizedBox(width: 4),
              Text('Checkout', style: AppText.serif(mobile ? 28 : 36)),
              const Spacer(),
              const Icon(
                LucideIcons.lock,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                'Secure',
                style: AppText.sans(13, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // STEP 1
          _StepCard(
            step: 1,
            title: 'Delivery Address',
            child: Column(
              children: [
                if (user.isLoggedIn && user.addresses.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final a in user.addresses)
                          ActionChip(
                            avatar: const Icon(LucideIcons.mapPin, size: 15),
                            label: Text('Saved: ${a.label}'),
                            onPressed: () => _fill(a),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                pair(
                  field(_name, 'Full name'),
                  field(
                    _phone,
                    'Mobile number',
                    type: TextInputType.phone,
                    extra: (t) => t.replaceAll(RegExp(r'\D'), '').length < 8
                        ? 'Enter a valid mobile number'
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                field(_line1, 'Building / Villa no., Street no., Flat'),
                const SizedBox(height: 12),
                field(_line2, 'Landmark', required: false),
                const SizedBox(height: 12),
                pair(field(_area, 'Area'), field(_city, 'City')),
                const SizedBox(height: 12),
                pair(
                  field(
                    _zone,
                    'Zone no.',
                    type: TextInputType.number,
                    extra: (t) => RegExp(r'^\d{1,3}$').hasMatch(t)
                        ? null
                        : 'Enter a valid zone number',
                  ),
                  const SizedBox.shrink(),
                ),
                if (!user.addresses.any(_address().sameAs))
                  CheckboxListTile(
                    value: _saveAddress,
                    onChanged: (v) => setState(() => _saveAddress = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      'Save this address to my account',
                      style: AppText.sans(13.5),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // STEP 2
          _StepCard(
            step: 2,
            title: 'Delivery Method',
            child: _OptionTile(
              selected: true,
              icon: LucideIcons.truck,
              title: 'Home Delivery',
              subtitle: cart.businessDelivery
                  ? '2–4 business days • Always free for business accounts'
                  : cart.hasFreeShipping
                  ? '2–4 business days • FREE on this order'
                  : '2–4 business days • ${qar(cart.deliveryFee, decimals: false)} '
                        '(free on orders of ${qar(cart.freeShippingThreshold, decimals: false)} or more)',
              trailing: cart.hasFreeShipping ? 'FREE' : qar(cart.deliveryFee),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 18),
          // STEP 3
          _StepCard(
            step: 3,
            title: 'Payment Method',
            child: Column(
              children: [
                for (var i = 0; i < _payments.length; i++) ...[
                  _OptionTile(
                    selected: _payment == i,
                    icon: _payments[i].$1,
                    title: _payments[i].$2,
                    subtitle: _payments[i].$3,
                    onTap: () => setState(() => _payment = i),
                  ),
                  if (_payment == i) _paymentDetail(i),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCreditDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final first = today.add(const Duration(days: 1));
    final last = today.add(const Duration(days: maxCreditDays));
    final picked = await showDatePicker(
      context: context,
      helpText: 'Pay by',
      firstDate: first,
      lastDate: last,
      initialDate: _creditUntil ?? today.add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _creditUntil = picked);
  }

  Widget _paymentDetail(int i) {
    Widget box(Widget child) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
    if (i == _creditPayment) {
      final until = _creditUntil;
      return box(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tell us the date you will pay by, up to $maxCreditDays days '
              'from today. AFLAH may adjust it; the agreed date shows in '
              'My Orders.',
              style: AppText.sans(
                13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickCreditDate,
              icon: const Icon(LucideIcons.calendar, size: 17),
              label: Text(
                until == null
                    ? 'Choose pay-by date'
                    : 'Pay by ${formatDate(until)}',
              ),
            ),
          ],
        ),
      );
    }
    return box(
      Text(
        i == 0
            ? 'Our driver carries a card machine — Visa, Mastercard and NAPS debit cards accepted.'
            : 'Please keep exact change in QAR handy. Card on delivery is also available.',
        style: AppText.sans(13, color: AppColors.textSecondary, height: 1.5),
      ),
    );
  }

  // ------------------------------------------------------------- Summary ----

  Widget _summary(BuildContext context, CartProvider cart) {
    final total = cart.total;
    final shipping = cart.shipping;

    Widget row(String l, String v, {Color? color, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l,
                  style: AppText.sans(
                    bold ? 16 : 14,
                    weight: bold ? FontWeight.w800 : FontWeight.w500,
                    color:
                        color ??
                        (bold
                            ? AppColors.textPrimary
                            : AppColors.textSecondary),
                  ),
                ),
              ),
              Text(
                v,
                style: AppText.sans(
                  bold ? 20 : 14,
                  weight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: color ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Summary', style: AppText.serif(24)),
        const SizedBox(height: 16),
        for (final i in cart.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    NetImage(
                      i.product.images.first,
                      width: 56,
                      height: 56,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    Positioned(
                      right: -6,
                      top: -6,
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: AppColors.textPrimary,
                        child: Text(
                          '${i.quantity}',
                          style: AppText.sans(
                            10.5,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        i.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(13.5, weight: FontWeight.w700),
                      ),
                      Text(
                        i.variant.label,
                        style: AppText.sans(
                          12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  qar(i.regularTotal),
                  style: AppText.sans(13.5, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        const Divider(height: 24),
        const SizedBox(height: 12),
        row('Subtotal (${cart.count} items)', qar(cart.subtotal)),
        row('Delivery', shipping == 0 ? 'FREE' : qar(shipping)),
        const Divider(height: 24),
        row('Total', qar(total), bold: true),
        const SizedBox(height: 4),
        Text(
          'All prices in Qatari Riyals. No taxes or hidden charges.',
          style: AppText.sans(12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _placing ? null : _placeOrder,
            child: _placing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text('Place Order • ${qar(total)}'),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.shieldCheck,
              size: 15,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              'You pay when your order is delivered',
              style: AppText.sans(12, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const LegalNotice(action: 'placing your order'),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final int step;
  final String title;
  final Widget child;

  const _StepCard({
    required this.step,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.all(Breakpoints.isMobile(context) ? 16 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      '$step',
                      style: AppText.sans(
                        13,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(title, style: AppText.serif(21)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback onTap;

  const _OptionTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? LucideIcons.circleDot : LucideIcons.circle,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.sans(14.5, weight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: AppText.sans(12.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              Text(trailing!, style: AppText.sans(14, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _EmptyCheckout extends StatelessWidget {
  const _EmptyCheckout();

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      children: [
        const SizedBox(height: 80),
        ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              const Icon(
                LucideIcons.shoppingBag,
                size: 56,
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              Text('Your cart is empty', style: AppText.serif(30)),
              const SizedBox(height: 8),
              Text(
                'Add a few pantry staples to check out.',
                style: AppText.sans(15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/shop'),
                child: const Text('Shop Pantry Staples'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

class _LoginToCheckout extends StatelessWidget {
  const _LoginToCheckout();

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      children: [
        const SizedBox(height: 80),
        ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              const Icon(LucideIcons.lock, size: 52, color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'Log in to place your order',
                textAlign: TextAlign.center,
                style: AppText.serif(30),
              ),
              const SizedBox(height: 8),
              Text(
                'Your cart is saved. Log in or create an account, and we will '
                'bring you back here.',
                textAlign: TextAlign.center,
                style: AppText.sans(15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/account?next=/checkout'),
                child: const Text('Log In or Sign Up'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }
}

class _Confirmation extends StatelessWidget {
  final Order order;
  const _Confirmation({required this.order});

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      children: [
        const SizedBox(height: 56),
        ContentWidth(
          maxWidth: 680,
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (context, v, _) => Transform.scale(
                  scale: v,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: CustomPaint(
                      painter: _CheckPainter(progress: v.clamp(0.0, 1.0)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Thank you! Your order is placed.',
                textAlign: TextAlign.center,
                style: AppText.serif(32),
              ),
              const SizedBox(height: 10),
              SelectableText(
                '#${order.id}',
                style: AppText.sans(
                  18,
                  weight: FontWeight.w800,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Estimated delivery: ${formatDate(order.estimatedDelivery)} • ${order.deliveryMethod}',
                textAlign: TextAlign.center,
                style: AppText.sans(14.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),
              SurfaceCard(
                child: Column(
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
                                '${l.name} (${l.variant}) × ${l.quantityText}',
                                style: AppText.sans(13.5),
                              ),
                            ),
                            Text(
                              qar(l.total),
                              style: AppText.sans(
                                13.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    _row('Subtotal', qar(order.subtotal), null),
                    _row(
                      'Delivery',
                      order.shipping == 0 ? 'FREE' : qar(order.shipping),
                      null,
                    ),
                    _row(
                      'Payment',
                      order.isCredit
                          ? 'Credit · ${order.creditTerms(formatDate)}'
                          : order.paymentMethod,
                      null,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Total',
                          style: AppText.sans(16, weight: FontWeight.w800),
                        ),
                        const Spacer(),
                        Text(
                          qar(order.total),
                          style: AppText.sans(18, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => context.go('/my-orders?id=${order.id}'),
                    icon: const Icon(LucideIcons.package, size: 18),
                    label: const Text('View My Orders'),
                  ),
                  OutlinedButton(
                    onPressed: () => context.go('/shop'),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _row(String l, String v, Color? c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Text(l, style: AppText.sans(13.5, color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          v,
          style: AppText.sans(
            13.5,
            weight: FontWeight.w600,
            color: c ?? AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );
}

/// Draws a check mark that "writes" itself as progress goes 0 → 1.
class _CheckPainter extends CustomPainter {
  final double progress;
  _CheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Offset(size.width * 0.28, size.height * 0.52);
    final p2 = Offset(size.width * 0.44, size.height * 0.67);
    final p3 = Offset(size.width * 0.73, size.height * 0.36);
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(p1.dx, p1.dy);
    if (progress < 0.5) {
      final t = progress / 0.5;
      path.lineTo(p1.dx + (p2.dx - p1.dx) * t, p1.dy + (p2.dy - p1.dy) * t);
    } else {
      final t = (progress - 0.5) / 0.5;
      path
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p2.dx + (p3.dx - p2.dx) * t, p2.dy + (p3.dy - p2.dy) * t);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) => old.progress != progress;
}
