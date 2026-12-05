import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

const _payments = [
  (
    LucideIcons.creditCard,
    'Credit / Debit Card',
    'Visa, Mastercard, American Express',
  ),
  (
    LucideIcons.smartphone,
    'Apple Pay / Google Pay',
    'Fast, contactless checkout',
  ),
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
];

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
  bool _express = false;
  int _payment = 0;
  bool _placing = false;
  Order? _placed;

  @override
  void dispose() {
    for (final c in [_name, _phone, _line1, _line2, _city, _area, _zone]) {
      c.dispose();
    }
    super.dispose();
  }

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
    final cart = context.read<CartProvider>();
    final user = context.read<UserProvider>();
    setState(() => _placing = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final now = DateTime.now();
    final order = Order(
      id: 'AFLAH-${10000 + Random().nextInt(89999)}',
      placedOn: now,
      lines: [
        for (final i in cart.items)
          OrderLine(
            productId: i.product.id,
            name: i.product.name,
            variant: i.variant.label,
            quantity: i.quantity,
            unitPrice: i.variant.price,
            imageUrl: i.product.images.first,
          ),
      ],
      subtotal: cart.subtotal,
      shipping: cart.shippingFor(express: _express),
      total: cart.totalFor(express: _express),
      status: OrderStatus.placed,
      address: Address(
        label: 'Delivery',
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        line1: _line1.text.trim(),
        line2: _line2.text.trim(),
        city: _city.text.trim(),
        area: _area.text.trim(),
        zone: _zone.text.trim(),
      ),
      deliveryMethod: _express ? 'Express Same-Day' : 'Standard Free Delivery',
      paymentMethod: _payments[_payment].$2,
      estimatedDelivery: now.add(Duration(days: _express ? 0 : 3)),
    );

    user.addOrder(order);
    cart.clear();
    setState(() {
      _placing = false;
      _placed = order;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_placed != null) return _Confirmation(order: _placed!);

    final cart = context.watch<CartProvider>();
    if (cart.isEmpty) return const _EmptyCheckout();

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
            trailing: TextButton.icon(
              onPressed: () => _fill(demoAddress),
              icon: const Icon(LucideIcons.zap, size: 16),
              label: const Text('Use Demo Address'),
            ),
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
              ],
            ),
          ),
          const SizedBox(height: 18),
          // STEP 2
          _StepCard(
            step: 2,
            title: 'Delivery Method',
            child: Column(
              children: [
                _OptionTile(
                  selected: !_express,
                  icon: LucideIcons.truck,
                  title: 'Standard Free Delivery',
                  subtitle: cart.hasFreeShipping
                      ? '2–4 business days • FREE on this order'
                      : '2–4 business days • ${qar(standardShippingFee, decimals: false)} (free above ${qar(freeShippingThreshold, decimals: false)})',
                  trailing: cart.hasFreeShipping
                      ? 'FREE'
                      : qar(standardShippingFee),
                  onTap: () => setState(() => _express = false),
                ),
                const SizedBox(height: 10),
                _OptionTile(
                  selected: _express,
                  icon: LucideIcons.zap,
                  title: 'Express Same-Day',
                  subtitle:
                      'Order before 2 PM • Doha, Lusail, Al Wakrah, Al Rayyan',
                  trailing: qar(expressShippingFee),
                  onTap: () => setState(() => _express = true),
                ),
              ],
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
    switch (i) {
      case 0:
        return box(
          Column(
            children: [
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Card number',
                  hintText: '4111 1111 1111 1111',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: const [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: 'MM / YY'),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(labelText: 'CVV'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Demo only — card details are never stored or charged.',
                style: AppText.sans(12, color: AppColors.textSecondary),
              ),
            ],
          ),
        );
      case 1:
        return box(
          Text(
            'You\'ll confirm with Apple Pay or Google Pay after placing the order. (Simulated — no real payment is taken.)',
            style: AppText.sans(
              13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        );
      case 2:
        return box(
          Text(
            'Our driver carries a card machine — Visa, Mastercard and NAPS debit cards accepted.',
            style: AppText.sans(
              13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        );
      default:
        return box(
          Text(
            'Please keep exact change in QAR handy. Card on delivery is also available.',
            style: AppText.sans(13, color: AppColors.textSecondary),
          ),
        );
    }
  }

  // ------------------------------------------------------------- Summary ----

  Widget _summary(BuildContext context, CartProvider cart) {
    final total = cart.totalFor(express: _express);
    final shipping = cart.shippingFor(express: _express);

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
        row(
          _express ? 'Express Same-Day delivery' : 'Standard delivery',
          shipping == 0 ? 'FREE' : qar(shipping),
        ),
        const Divider(height: 24),
        row('Total', qar(total), bold: true),
        const SizedBox(height: 4),
        Text(
          'All prices in Qatari Riyals. No hidden charges.',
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
              'Prototype checkout — no real payment',
              style: AppText.sans(12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  final int step;
  final String title;
  final Widget child;
  final Widget? trailing;

  const _StepCard({
    required this.step,
    required this.title,
    required this.child,
    this.trailing,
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
              ?trailing,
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
                                '${l.name} (${l.variant}) × ${l.quantity}',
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
                    _row(
                      'Shipping',
                      order.shipping == 0 ? 'FREE' : qar(order.shipping),
                      null,
                    ),
                    _row('Paid via', order.paymentMethod, null),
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
                    onPressed: () => context.go('/track-order?id=${order.id}'),
                    icon: const Icon(LucideIcons.truck, size: 18),
                    label: const Text('Track This Order'),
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
