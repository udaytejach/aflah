import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class TrackOrderScreen extends StatefulWidget {
  final String? initialOrderId;
  const TrackOrderScreen({super.key, this.initialOrderId});

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.initialOrderId ?? 'AFLAH-84920',
  );
  String? _searched;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _track());
  }

  // The same page is reused when only the ?id= query changes.
  @override
  void didUpdateWidget(covariant TrackOrderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialOrderId != null &&
        widget.initialOrderId != oldWidget.initialOrderId) {
      _ctrl.text = widget.initialOrderId!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _track());
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _track() {
    final order = context.read<UserProvider>().findOrder(_ctrl.text);
    setState(() {
      _searched = order?.id;
      _notFound = order == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final order = _searched == null ? null : user.findOrder(_searched!);
    final mobile = Breakpoints.isMobile(context);

    return PageScroll(
      children: [
        Container(
          color: const Color(0xFFF3EFE7),
          padding: EdgeInsets.symmetric(vertical: mobile ? 36 : 56),
          child: ContentWidth(
            maxWidth: 900,
            child: Column(
              children: [
                const SectionHeader(
                  eyebrow: 'Order tracking',
                  title: 'Track Your Order',
                  subtitle: 'Enter your AFLAH order ID — you\'ll find it in your confirmation email or Order History.',
                  center: true,
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        onSubmitted: (_) => _track(),
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(LucideIcons.package),
                          hintText: 'e.g. AFLAH-84920',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _track,
                      child: const Text('Track'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      'Your orders:',
                      style: AppText.sans(13, color: AppColors.textSecondary),
                    ),
                    for (final o in user.orders.take(4))
                      ActionChip(
                        label: Text(o.id),
                        onPressed: () {
                          _ctrl.text = o.id;
                          _track();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 40),
        ContentWidth(
          maxWidth: 1000,
          child: _notFound
              ? SurfaceCard(
                  color: AppColors.errorSoft,
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.circleAlert,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'We couldn\'t find order "${_ctrl.text}". Please check the ID and try again.',
                          style: AppText.sans(14.5, weight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )
              : order == null
              ? const SizedBox(height: 120)
              : _OrderTracking(order: order),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _OrderTracking extends StatelessWidget {
  final Order order;
  const _OrderTracking({required this.order});

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final mobile = Breakpoints.isMobile(context);
    final current = order.status.index;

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
                        'Placed on ${formatDate(order.placedOn)}',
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
                      color: order.status == OrderStatus.delivered
                          ? AppColors.primarySoft
                          : AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      order.status == OrderStatus.delivered
                          ? 'Delivered'
                          : 'Arriving by ${formatDate(order.estimatedDelivery)}',
                      style: AppText.sans(
                        13.5,
                        weight: FontWeight.w700,
                        color: order.status == OrderStatus.delivered
                            ? AppColors.primary
                            : AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              desktop
                  ? _HorizontalStepper(current: current)
                  : _VerticalStepper(current: current),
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
                    for (final l in order.lines)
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
                                    '${l.variant} × ${l.quantity}',
                                    style: AppText.sans(
                                      12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              qar(l.total),
                              style: AppText.sans(14, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Text(
                          'Order total',
                          style: AppText.sans(15, weight: FontWeight.w800),
                        ),
                        const Spacer(),
                        Text(
                          qar(order.total),
                          style: AppText.sans(17, weight: FontWeight.w800),
                        ),
                      ],
                    ),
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
  final int current;
  const _HorizontalStepper({required this.current});

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.values;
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
  final int current;
  const _VerticalStepper({required this.current});

  @override
  Widget build(BuildContext context) {
    final steps = OrderStatus.values;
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
