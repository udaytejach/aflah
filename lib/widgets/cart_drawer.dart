import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import 'common.dart';

class CartDrawer extends StatelessWidget {
  const CartDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final width = MediaQuery.sizeOf(context).width;
    return Drawer(
      width: width < 460 ? width : 440,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              child: Row(
                children: [
                  Text('Your Cart', style: AppText.serif(24)),
                  const SizedBox(width: 10),
                  if (cart.count > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${cart.count} items',
                        style: AppText.sans(
                          12,
                          weight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x),
                  ),
                ],
              ),
            ),
            const Divider(),
            if (cart.isEmpty)
              Expanded(child: _EmptyCart())
            else ...[
              _FreeShippingBar(cart: cart),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    for (final item in cart.items)
                      _CartLine(item: item, cart: cart),
                  ],
                ),
              ),
              _CartFooter(cart: cart),
            ],
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.shoppingBag,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text('Your pantry bag is empty', style: AppText.serif(22)),
            const SizedBox(height: 8),
            Text(
              'Start with three easy swaps: oil, rice and sweetener.',
              textAlign: TextAlign.center,
              style: AppText.sans(14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/shop');
              },
              child: const Text('Shop Pantry Staples'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreeShippingBar extends StatelessWidget {
  final CartProvider cart;
  const _FreeShippingBar({required this.cart});

  @override
  Widget build(BuildContext context) {
    final unlocked = cart.hasFreeShipping;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      color: unlocked ? AppColors.primarySoft : AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                unlocked ? LucideIcons.circleCheck : LucideIcons.truck,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text.rich(
                  unlocked
                      ? TextSpan(
                          text: cart.businessDelivery
                              ? 'FREE delivery on every business order'
                              : 'You\'ve unlocked FREE delivery!',
                          style: AppText.sans(
                            13.5,
                            weight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        )
                      : TextSpan(
                          children: [
                            TextSpan(text: 'Add ', style: AppText.sans(13.5)),
                            TextSpan(
                              text: qar(
                                cart.remainingForFreeShipping,
                                decimals: false,
                              ),
                              style: AppText.sans(
                                13.5,
                                weight: FontWeight.w800,
                                color: AppColors.accent,
                              ),
                            ),
                            TextSpan(
                              text: ' more for FREE delivery!',
                              style: AppText.sans(13.5),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: cart.freeShippingProgress),
              duration: const Duration(milliseconds: 400),
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 7,
                backgroundColor: AppColors.border,
                color: unlocked ? AppColors.primary : AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  final CartItem item;
  final CartProvider cart;
  const _CartLine({required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              context.go('/product/${p.id}');
            },
            child: NetImage(
              p.images.first,
              width: 72,
              height: 72,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(13.5, weight: FontWeight.w700),
                      ),
                    ),
                    InkWell(
                      onTap: () => cart.remove(p.id, item.variantIndex),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          LucideIcons.trash2,
                          size: 17,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    item.variant.label,
                    style: AppText.sans(11.5, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      width: 110,
                      child: QtyStepper(
                        height: 32,
                        filled: false,
                        quantity: item.quantity,
                        onMinus: () => cart.decrement(p.id, item.variantIndex),
                        onPlus: () => cart.increment(p.id, item.variantIndex),
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          qar(item.regularTotal),
                          style: AppText.sans(14.5, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartFooter extends StatelessWidget {
  final CartProvider cart;
  const _CartFooter({required this.cart});

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value, {Color? color, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Text(
                label,
                style: AppText.sans(
                  13.5,
                  color: color ?? AppColors.textSecondary,
                  weight: bold ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: AppText.sans(
                  bold ? 17 : 13.5,
                  color: color ?? AppColors.textPrimary,
                  weight: bold ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          row('Subtotal', qar(cart.subtotal)),
          row('Delivery', cart.shipping == 0 ? 'FREE' : qar(cart.shipping)),
          const Divider(height: 18),
          row(
            'Total',
            qar(cart.total),
            bold: true,
            color: AppColors.textPrimary,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/checkout');
              },
              icon: const Icon(LucideIcons.lock, size: 18),
              label: const Text('Proceed to Checkout'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
  }
}
