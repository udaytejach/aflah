import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'tilt.dart';

/// Fixed (non-image) height of a product card. Image height is added on top.
const double _cardInfoHeight = 212;
const double _imageRatio = 0.86;

double productCardHeight(double width) => width * _imageRatio + _cardInfoHeight;

/// AnimatedSwitcher layout that keeps children filling the available space.
Widget _expandLayout(Widget? current, List<Widget> previous) =>
    Stack(fit: StackFit.expand, children: [...previous, ?current]);

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int _variant = 0;
  bool _hover = false;

  Product get p => widget.product;

  void _toggleWishlist() {
    final saved = context.read<ShopProvider>().toggleWishlist(p.id);
    showToast(
      context,
      saved ? '${p.name} saved to wishlist' : 'Removed from wishlist',
      icon: saved ? Icons.favorite_rounded : LucideIcons.heart,
    );
  }

  @override
  Widget build(BuildContext context) => TiltCard(child: _card(context));

  Widget _card(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final wished = context.select<ShopProvider, bool>(
      (s) => s.isWishlisted(p.id),
    );
    final variant = p.variants[_variant];
    final qty = cart.quantityOf(p.id, _variant);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hover
                ? AppColors.primary.withValues(alpha: 0.35)
                : AppColors.border,
          ),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ]
              : const [],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- Image ----
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: () => context.go('/product/${p.id}'),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: ClipRect(
                        child: AnimatedScale(
                          scale: _hover ? 1.07 : 1.0,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                          child: Opacity(
                            opacity: p.isOutOfStock ? 0.6 : 1,
                            child: NetImage(p.images.first),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (p.displayBadge.isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: TagBadge(p.displayBadge),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: wished
                            ? 'Remove from wishlist'
                            : 'Save to wishlist',
                        visualDensity: VisualDensity.compact,
                        onPressed: _toggleWishlist,
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (c, a) =>
                              ScaleTransition(scale: a, child: c),
                          child: Icon(
                            wished ? Icons.favorite_rounded : LucideIcons.heart,
                            key: ValueKey(wished),
                            size: 19,
                            color: wished
                                ? AppColors.error
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ---- Info ----
            SizedBox(
              height: _cardInfoHeight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 40,
                      child: InkWell(
                        onTap: () => context.go('/product/${p.id}'),
                        child: Text(
                          p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.sans(
                            14,
                            weight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (p.hasReviews)
                      StarRating(
                        rating: p.rating,
                        count: p.reviewCount,
                        size: 12,
                      )
                    else
                      Text(
                        [
                          p.brand,
                          p.subcategory,
                        ].where((t) => t.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(12, color: AppColors.textSecondary),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 28,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: p.variants.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (context, i) => _VariantChip(
                          label: p.variants[i].label,
                          selected: i == _variant,
                          onTap: () => setState(() => _variant = i),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _PriceRow(variant: variant, unit: widget.product.unit),
                    const Spacer(),
                    SizedBox(
                      height: 40,
                      width: double.infinity,
                      child: p.isOutOfStock
                          ? OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                              ),
                              onPressed: () => context.go('/product/${p.id}'),
                              child: const Text('NOTIFY ME'),
                            )
                          : AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              layoutBuilder: _expandLayout,
                              child: qty == 0
                                  ? ElevatedButton(
                                      key: const ValueKey('add'),
                                      style: ElevatedButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                      ),
                                      onPressed: () {
                                        cart.add(p, _variant);
                                        showToast(
                                          context,
                                          'Added ${p.name} (${variant.label}) to cart',
                                          icon: LucideIcons.shoppingBag,
                                        );
                                      },
                                      child: Text(
                                        'ADD TO CART',
                                        style: AppText.sans(
                                          13,
                                          weight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    )
                                  : QtyStepper(
                                      key: const ValueKey('stepper'),
                                      quantity: qty,
                                      onMinus: () =>
                                          cart.decrement(p.id, _variant),
                                      onPlus: () =>
                                          cart.increment(p.id, _variant),
                                    ),
                            ),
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
}

class _VariantChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _VariantChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.sans(
            11.5,
            weight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final ProductVariant variant;
  final SaleUnit unit;
  const _PriceRow({required this.variant, this.unit = SaleUnit.piece});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          qar(variant.price),
          maxLines: 1,
          style: AppText.sans(16.5, weight: FontWeight.w800),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            unit == SaleUnit.box
                ? '/ box · ${variant.label}'
                : '/ ${variant.label}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.sans(12, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Responsive product grid: 2 / 3 / 4 columns depending on available width.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w < 560 ? 2 : (w < 860 ? 3 : 4);
        final spacing = w < 560 ? 12.0 : 20.0;
        final cellWidth = (w - spacing * (cols - 1)) / cols;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            mainAxisExtent: productCardHeight(cellWidth),
          ),
          itemBuilder: (context, i) =>
              ProductCard(key: ValueKey(products[i].id), product: products[i]),
        );
      },
    );
  }
}

/// Horizontal carousel with arrow controls on larger screens.
class ProductCarousel extends StatefulWidget {
  final List<Product> products;
  const ProductCarousel({super.key, required this.products});

  @override
  State<ProductCarousel> createState() => _ProductCarouselState();
}

class _ProductCarouselState extends State<ProductCarousel> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scroll(double delta) {
    final target = (_controller.offset + delta).clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    _controller.animateTo(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    final cardWidth = mobile ? 200.0 : 260.0;
    final spacing = mobile ? 12.0 : 20.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!mobile)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _arrow(
                  LucideIcons.chevronLeft,
                  () => _scroll(-(cardWidth + spacing) * 2),
                ),
                const SizedBox(width: 8),
                _arrow(
                  LucideIcons.chevronRight,
                  () => _scroll((cardWidth + spacing) * 2),
                ),
              ],
            ),
          ),
        SizedBox(
          height: productCardHeight(cardWidth) + 4,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemCount: widget.products.length,
            separatorBuilder: (_, _) => SizedBox(width: spacing),
            itemBuilder: (context, i) => SizedBox(
              width: cardWidth,
              child: ProductCard(
                key: ValueKey(widget.products[i].id),
                product: widget.products[i],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, VoidCallback onTap) => Material(
    color: AppColors.surface,
    shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
    child: IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      tooltip: 'Scroll',
    ),
  );
}
