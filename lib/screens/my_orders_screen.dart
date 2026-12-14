import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/invoice_buttons.dart';

/// The signed-in person's orders. Orders still in progress show the full
/// tracker with the time of each step; delivered and cancelled orders are
/// listed compactly below, with the invoice once delivered.
class MyOrdersScreen extends StatelessWidget {
  /// Order to bring to the top (and open, if it is a past order).
  final String? highlightId;
  const MyOrdersScreen({super.key, this.highlightId});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final mobile = Breakpoints.isMobile(context);
    final id = highlightId?.trim().toUpperCase();
    bool first(Order o) => o.id.toUpperCase() == id;
    final open = [
      ...user.orders.where((o) => o.status.isOpen && first(o)),
      ...user.orders.where((o) => o.status.isOpen && !first(o)),
    ];
    final past = user.orders.where((o) => !o.status.isOpen).toList();

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(text, style: AppText.serif(24)),
    );

    return PageScroll(
      children: [
        Container(
          color: const Color(0xFFF3EFE7),
          padding: EdgeInsets.symmetric(vertical: mobile ? 36 : 56),
          child: const ContentWidth(
            maxWidth: 900,
            child: SectionHeader(
              eyebrow: 'Your account',
              title: 'My Orders',
              subtitle:
                  'Follow orders on their way, and find the invoice for '
                  'every delivered order.',
              center: true,
            ),
          ),
        ),
        const SizedBox(height: 40),
        ContentWidth(
          maxWidth: 1000,
          child: !user.isLoggedIn
              ? const _LoginPrompt()
              : !user.ordersLoaded
              ? const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              : user.orders.isEmpty
              ? const _NoOrders()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (open.isNotEmpty) ...[
                      heading('In progress (${open.length})'),
                      for (final o in open) ...[
                        _OrderTracking(order: o),
                        const SizedBox(height: 28),
                      ],
                    ],
                    if (past.isNotEmpty) ...[
                      if (open.isNotEmpty) const SizedBox(height: 12),
                      heading('Past orders'),
                      for (final o in past)
                        _PastOrderCard(
                          key: ValueKey(o.id),
                          order: o,
                          expanded: first(o),
                        ),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  const _LoginPrompt();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          const Icon(LucideIcons.lock, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Log in to see your orders.',
              style: AppText.sans(14.5, weight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () => context.go('/account?next=/my-orders'),
            child: const Text('Log In'),
          ),
        ],
      ),
    );
  }
}

class _NoOrders extends StatelessWidget {
  const _NoOrders();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        children: [
          const Icon(
            LucideIcons.shoppingBag,
            size: 36,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text('No orders yet', style: AppText.serif(22)),
          const SizedBox(height: 6),
          Text(
            'Your orders will appear here once you place one.',
            style: AppText.sans(14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.go('/shop'),
            child: const Text('Start Shopping'),
          ),
        ],
      ),
    );
  }
}

/// A delivered or cancelled order: summary, with items and the invoice
/// when opened.
class _PastOrderCard extends StatelessWidget {
  final Order order;
  final bool expanded;
  const _PastOrderCard({super.key, required this.order, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status.isVoid;
    final ended = order.timeOf(order.status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          initiallyExpanded: expanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            '#${order.id}',
            style: AppText.sans(15.5, weight: FontWeight.w800),
          ),
          subtitle: Text(
            [
              ended == null
                  ? 'Ordered ${formatDate(order.placedOn)}'
                  : '${order.status == OrderStatus.delivered ? 'Delivered' : order.status.label} ${formatDate(ended)}',
              '${order.itemCount} items',
              if (order.partlyReturned) '${order.returnedUnits} returned',
              qar(order.netTotal),
            ].join(' • '),
            style: AppText.sans(13, color: AppColors.textSecondary),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: cancelled ? AppColors.errorSoft : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              order.partlyReturned ? 'Partly returned' : order.status.label,
              style: AppText.sans(
                12,
                weight: FontWeight.w700,
                color: cancelled ? AppColors.error : AppColors.primary,
              ),
            ),
          ),
          children: [
            for (final (i, l) in order.lines.indexed)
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l.name} (${l.variant}) × ${l.quantityText}',
                            style: AppText.sans(13.5),
                          ),
                          if (order.returnedQty(i) > 0)
                            Text(
                              '${l.unit.count(order.returnedQty(i))} returned',
                              style: AppText.sans(
                                12.5,
                                weight: FontWeight.w600,
                                color: AppColors.error,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      qar(order.lineNet(i)),
                      style: AppText.sans(13.5, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            InvoiceButtons(order: order),
          ],
        ),
      ),
    );
  }
}

/// An order on its way: tracker with step times, items and delivery details.
class _OrderTracking extends StatelessWidget {
  final Order order;
  const _OrderTracking({required this.order});

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final mobile = Breakpoints.isMobile(context);
    final current = OrderStatus.pipeline.indexOf(order.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          padding: EdgeInsets.all(mobile ? 20 : 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('#${order.id}', style: AppText.serif(26)),
                      Text(
                        'Placed ${formatDateTime(order.placedOn)}',
                        style: AppText.sans(
                          13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      'Arriving by ${formatDate(order.estimatedDelivery)}',
                      style: AppText.sans(
                        13.5,
                        weight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              desktop
                  ? _HorizontalStepper(order: order, current: current)
                  : _VerticalStepper(order: order, current: current),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Flex(
          direction: desktop ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: desktop
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            _wrap(
              desktop,
              3,
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Items (${order.itemCount})',
                      style: AppText.sans(16, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    for (final (i, l) in order.lines.indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () =>
                                  context.go('/product/${l.productId}'),
                              child: NetImage(
                                l.imageUrl,
                                width: 54,
                                height: 54,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.name,
                                    style: AppText.sans(
                                      14,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${l.variant} × ${l.quantityText}',
                                    style: AppText.sans(
                                      12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (order.lineDiscounts[i] case final d?)
                                    Text(
                                      'Discount ${d.label}: -${qar(d.amount)}',
                                      style: AppText.sans(
                                        12.5,
                                        weight: FontWeight.w600,
                                        color: savingsGreen,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (order.lineDiscounts.containsKey(i))
                                  Text(
                                    qar(l.total),
                                    style: AppText.sans(
                                      12.5,
                                      color: AppColors.textSecondary,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                Text(
                                  qar(order.lineNet(i)),
                                  style: AppText.sans(
                                    14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    OrderTotalsSummary(order: order),
                  ],
                ),
              ),
            ),
            SizedBox(width: desktop ? 20 : 0, height: desktop ? 0 : 20),
            _wrap(
              desktop,
              2,
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _info(
                      LucideIcons.mapPin,
                      'Delivering to',
                      '${order.address.name}\n${order.address.oneLine}',
                    ),
                    _info(
                      LucideIcons.truck,
                      'Delivery method',
                      order.deliveryMethod,
                    ),
                    _info(
                      LucideIcons.creditCard,
                      'Payment',
                      order.paymentMethod,
                    ),
                    const SizedBox(height: 4),
                    OutlinedButton.icon(
                      onPressed: () => showToast(
                        context,
                        'A care specialist will WhatsApp you shortly (demo)',
                      ),
                      icon: const Icon(LucideIcons.messageCircleMore, size: 18),
                      label: const Text('Need help with this order?'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _wrap(bool desktop, int flex, Widget child) =>
      desktop ? Expanded(flex: flex, child: child) : child;

  Widget _info(IconData icon, String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.sans(13.5, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                body,
                style: AppText.sans(
                  13.5,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// When a reached step happened, e.g. "Mon, 8 Dec, 3:05 PM"; empty for
/// steps still ahead.
String _stepTime(Order order, int i, int current) {
  if (i > current) return '';
  final t = order.timeOf(OrderStatus.pipeline[i]);
  return t == null ? '' : formatDateTime(t);
}

const _stepIcons = [
  LucideIcons.receipt,
  LucideIcons.flaskConical,
  LucideIcons.package,
  LucideIcons.truck,
  LucideIcons.house,
];

class _StepDot extends StatelessWidget {
  final int index;
  final int current;
  const _StepDot({required this.index, required this.current});

  @override
  Widget build(BuildContext context) {
    final done = index < current;
    final active = index == current;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: Duration(milliseconds: 300 + index * 120),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done || active ? AppColors.primary : AppColors.surface,
          border: Border.all(
            color: done || active ? AppColors.primary : AppColors.border,
            width: 2,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 0,
                    spreadRadius: 6,
                  ),
                ]
              : null,
        ),
        child: Icon(
          done ? LucideIcons.check : _stepIcons[index],
          size: 20,
          color: done || active ? Colors.white : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _HorizontalStepper extends StatelessWidget {
  final Order order;
  final int current;
  const _HorizontalStepper({required this.order, required this.current});

  @override
  Widget build(BuildContext context) {
    const steps = OrderStatus.pipeline;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= current
                                  ? AppColors.primary
                                  : AppColors.border),
                      ),
                    ),
                    _StepDot(index: i, current: current),
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == steps.length - 1
                            ? Colors.transparent
                            : (i < current
                                  ? AppColors.primary
                                  : AppColors.border),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  steps[i].label,
                  textAlign: TextAlign.center,
                  style: AppText.sans(
                    13.5,
                    weight: FontWeight.w700,
                    color: i <= current
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                if (_stepTime(order, i, current) case final t
                    when t.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    t,
                    textAlign: TextAlign.center,
                    style: AppText.sans(
                      12,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    steps[i].description,
                    textAlign: TextAlign.center,
                    style: AppText.sans(12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _VerticalStepper extends StatelessWidget {
  final Order order;
  final int current;
  const _VerticalStepper({required this.order, required this.current});

  @override
  Widget build(BuildContext context) {
    const steps = OrderStatus.pipeline;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    _StepDot(index: i, current: current),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          width: 3,
                          constraints: const BoxConstraints(minHeight: 24),
                          color: i < current
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label,
                          style: AppText.sans(
                            15,
                            weight: FontWeight.w700,
                            color: i <= current
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                        if (_stepTime(order, i, current) case final t
                            when t.isNotEmpty)
                          Text(
                            t,
                            style: AppText.sans(
                              12.5,
                              weight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          i == current
                              ? 'Current status — ${steps[i].description}'
                              : steps[i].description,
                          style: AppText.sans(
                            13,
                            color: i == current
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

const savingsGreen = Color(0xFF15803D);

/// Subtotal, discounts, delivery and total, then what the customer saved.
class OrderTotalsSummary extends StatelessWidget {
  const OrderTotalsSummary({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    Widget row(String l, String v, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l,
              style: AppText.sans(13.5, color: AppColors.textSecondary),
            ),
          ),
          Text(
            v,
            style: AppText.sans(
              13.5,
              weight: FontWeight.w600,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row('Subtotal (${o.itemCount} items)', qar(o.subtotal)),
        if (o.lineDiscountTotal > 0)
          row(
            'Item discounts',
            '-${qar(o.lineDiscountTotal)}',
            color: savingsGreen,
          ),
        if (o.orderDiscount case final d?)
          row(
            'Order discount (${d.label})',
            '-${qar(d.amount)}',
            color: savingsGreen,
          ),
        row(o.deliveryMethod, o.shipping == 0 ? 'FREE' : qar(o.shipping)),
        const Divider(height: 18),
        Row(
          children: [
            Text(
              'Order total',
              style: AppText.sans(15, weight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              qar(o.total),
              style: AppText.sans(17, weight: FontWeight.w800),
            ),
          ],
        ),
        if (o.hasReturns) ...[
          const SizedBox(height: 6),
          row(
            'Returned items (${o.returnedUnits})',
            '-${qar(o.returnedValue)}',
            color: AppColors.error,
          ),
          row('Total after returns', qar(o.netTotal)),
          if (o.refunded > 0)
            row('Refunded to you', qar(o.refunded), color: savingsGreen),
        ],
        if (o.isCredit) ...[
          const SizedBox(height: 8),
          row('Payment', 'Credit · ${o.creditTerms(formatDate)}'),
          for (final s in o.settlements)
            row(s.label(formatDate), '-${qar(s.amount)}'),
          row(
            o.balance > 0 ? 'Balance on credit' : 'Balance',
            qar(o.balance),
            color: o.balance == 0 ? savingsGreen : null,
          ),
          if (o.balance > 0)
            if (o.creditDue case final due?) row('Due by', formatDate(due)),
        ],
        if (o.hasDiscount) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: savingsGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.tag, size: 16, color: savingsGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'You saved',
                    style: AppText.sans(
                      13.5,
                      weight: FontWeight.w700,
                      color: savingsGreen,
                    ),
                  ),
                ),
                Text(
                  qar(o.discountTotal),
                  style: AppText.sans(
                    14,
                    weight: FontWeight.w800,
                    color: savingsGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
