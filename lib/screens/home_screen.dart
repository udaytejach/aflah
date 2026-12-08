import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = Breakpoints.value(
      context,
      mobile: 56.0,
      tablet: 72.0,
      desktop: 96.0,
    );
    return PageScroll(
      children: [
        const _Hero(),
        SizedBox(height: gap),
        const _TrustMatrix(),
        SizedBox(height: gap),
        const _StartWithThree(),
        SizedBox(height: gap),
        const _CategoryGrid(),
        SizedBox(height: gap),
        const _Bestsellers(),
        SizedBox(height: gap),
        const _Testimonials(),
        SizedBox(height: gap),
      ],
    );
  }
}

// 1. HERO ---------------------------------------------------------------------

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final desktop = Breakpoints.isDesktop(context);
    final mobile = Breakpoints.isMobile(context);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.badgeCheck,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Certified organic • Lab-tested every batch',
                style: AppText.sans(
                  12.5,
                  weight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Clean food you don\'t have to second-guess.',
          style: AppText.serif(
            Breakpoints.value(
              context,
              mobile: 36.0,
              tablet: 48.0,
              desktop: 60.0,
            ),
            weight: FontWeight.w600,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Cold-pressed oils, heritage grains and unrefined sweeteners — certified organic, tested in our own lab, and delivered to your kitchen.',
          style: AppText.sans(
            mobile ? 15.5 : 17.5,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => context.go('/shop'),
              icon: const Icon(LucideIcons.shoppingBag, size: 18),
              label: const Text('Shop Pantry Staples'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/my-orders'),
              icon: const Icon(LucideIcons.package, size: 18),
              label: const Text('My Orders'),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 28,
          runSpacing: 14,
          children: [
            _stat('25,000+', 'happy kitchens'),
            _stat('${products.length}', 'pantry essentials'),
            if (storeRating case (:final average, :final count) when count > 0)
              _stat('${average.toStringAsFixed(1)} ★', 'avg. rating'),
          ],
        ),
      ],
    );

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: desktop ? 0.95 : 1.4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetImage(unsplash(Img.grocery, w: 1200)),
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primarySoft,
                      child: Icon(
                        LucideIcons.flaskConical,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Batch B-2741 • Groundnut Oil',
                          style: AppText.sans(12.5, weight: FontWeight.w700),
                        ),
                        Text(
                          '0 of 250 pesticides detected',
                          style: AppText.sans(12, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      color: const Color(0xFFF3EFE7),
      padding: EdgeInsets.symmetric(vertical: mobile ? 32 : 64),
      child: ContentWidth(
        child: desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 11, child: text),
                  const SizedBox(width: 56),
                  Expanded(flex: 10, child: image),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, const SizedBox(height: 32), image],
              ),
      ),
    );
  }

  Widget _stat(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: AppText.serif(24, color: AppColors.primary)),
      Text(label, style: AppText.sans(13, color: AppColors.textSecondary)),
    ],
  );
}

// 2. TRUST MATRIX -------------------------------------------------------------

class _TrustMatrix extends StatelessWidget {
  const _TrustMatrix();

  static const _worries = [
    'Pesticide residue',
    'Fake organic labels',
    'Hidden ingredients',
    'Blended oils',
    'Anonymous sourcing',
  ];
  static const _promises = [
    'Every batch lab-tested',
    'Certified & farm-traceable',
    'Nothing hidden on the label',
    'Cold-pressed & never blended',
    'Sourced from certified farms',
  ];

  @override
  Widget build(BuildContext context) {
    final mobile = Breakpoints.isMobile(context);
    Widget column(bool good) => Container(
      padding: EdgeInsets.all(mobile ? 20 : 32),
      decoration: BoxDecoration(
        color: good ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: good ? null : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            good ? 'WITH AFLAH' : 'THE USUAL WORRIES',
            style: AppText.eyebrow(
              color: good ? AppColors.goldSoft : AppColors.error,
            ),
          ),
          const SizedBox(height: 18),
          for (final item in good ? _promises : _worries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: good
                          ? Colors.white.withValues(alpha: 0.15)
                          : AppColors.errorSoft,
                    ),
                    child: Icon(
                      good ? LucideIcons.check : LucideIcons.x,
                      size: 15,
                      color: good ? Colors.white : AppColors.error,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item,
                      style: AppText.sans(
                        mobile ? 15 : 17,
                        weight: FontWeight.w600,
                        color: good ? Colors.white : AppColors.textSecondary,
                        decoration: good ? null : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    return ContentWidth(
      child: Column(
        children: [
          const SectionHeader(
            eyebrow: 'Peace of mind',
            title: 'What you don\'t have to worry about anymore',
            subtitle: 'We built AFLAH because reading every label, every time, is exhausting. Here\'s what changes when you switch.',
            center: true,
          ),
          const SizedBox(height: 36),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: mobile
                ? Column(
                    children: [
                      column(false),
                      const SizedBox(height: 14),
                      column(true),
                    ],
                  )
                : IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: column(false)),
                        const SizedBox(width: 20),
                        Expanded(child: column(true)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// 3. START WITH THREE ---------------------------------------------------------

class _StartWithThree extends StatelessWidget {
  const _StartWithThree();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        '01',
        'Cold-Pressed Oils',
        'Refined oils are bleached, deodorised and extracted with hexane. Wood-pressed oils keep their nutrients — and you use them every single day.',
        unsplash(Img.oil, w: 700),
        '/shop/oils-ghee',
      ),
      (
        '02',
        'Heritage Rice',
        'Rice is half your plate. Aged, semi-polished, low-GI grains mean steadier energy and real flavour — no polishing chemicals.',
        unsplash(Img.rice, w: 700),
        '/shop/rice-millets',
      ),
      (
        '03',
        'Unrefined Sweeteners',
        'White sugar is stripped of every mineral. Jaggery, khandsari and raw honey sweeten your chai the way it was meant to be.',
        unsplash(Img.honey, w: 700),
        '/shop/sweeteners',
      ),
    ];
    return ContentWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'New to organic?',
            title: 'Start With Three',
            subtitle: 'You don\'t need to overhaul your kitchen overnight. These three swaps make the biggest difference to what your family eats every day.',
          ),
          const SizedBox(height: 32),
          ResponsiveWrap(
            mobile: 1,
            tablet: 3,
            desktop: 3,
            spacing: 20,
            children: [
              for (final (n, title, copy, img, route) in items)
                _HoverCard(
                  onTap: () => context.go(route),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(aspectRatio: 1.5, child: NetImage(img)),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n,
                              style: AppText.serif(
                                30,
                                color: AppColors.accent,
                                weight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(title, style: AppText.serif(22)),
                            const SizedBox(height: 10),
                            Text(
                              copy,
                              style: AppText.sans(
                                14,
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Shop $title',
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.sans(
                                      14,
                                      weight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  LucideIcons.arrowRight,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _HoverCard({required this.child, required this.onTap});

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: _hover
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ]
                : const [],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.child,
        ),
      ),
    );
  }
}

// 4. CATEGORY GRID ------------------------------------------------------------

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: Column(
        children: [
          SectionHeader(
            eyebrow: '11 aisles, one promise',
            title: 'Shop The Pantry',
            center: true,
            subtitle: 'From cold-pressed oils to sun-cured pickles — everything for an honest, wholesome kitchen.',
            trailing: null,
          ),
          const SizedBox(height: 36),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth < 600 ? 3 : (c.maxWidth < 1000 ? 4 : 6);
              final itemW = (c.maxWidth - 16 * (cols - 1)) / cols;
              return Wrap(
                spacing: 16,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  for (final cat in categories)
                    SizedBox(
                      width: itemW,
                      child: _CategoryTile(
                        name: cat.name,
                        image: cat.imageUrl,
                        onTap: () => context.go('/shop/${cat.id}'),
                      ),
                    ),
                  SizedBox(
                    width: itemW,
                    child: _CategoryTile(
                      name: 'View All Products',
                      image: null,
                      onTap: () => context.go('/shop'),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  final String name;
  final String? image;
  final VoidCallback onTap;
  const _CategoryTile({
    required this.name,
    required this.image,
    required this.onTap,
  });

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: EdgeInsets.all(_hover ? 0 : 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _hover ? AppColors.accent : AppColors.border,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: widget.image == null
                      ? Container(
                          color: AppColors.primary,
                          child: const Icon(
                            LucideIcons.arrowRight,
                            color: Colors.white,
                            size: 32,
                          ),
                        )
                      : NetImage(widget.image!),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.sans(
                13,
                weight: FontWeight.w700,
                color: _hover ? AppColors.primary : AppColors.textPrimary,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 5. BESTSELLERS --------------------------------------------------------------

class _Bestsellers extends StatelessWidget {
  const _Bestsellers();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF3EFE7),
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              eyebrow: 'Bestsellers',
              title: 'What Our Regulars Keep Coming Back For',
              trailing: Breakpoints.isMobile(context)
                  ? null
                  : TextButton(
                      onPressed: () => context.go('/shop'),
                      child: const Text('Shop all →'),
                    ),
            ),
            const SizedBox(height: 12),
            ProductCarousel(products: bestsellers),
          ],
        ),
      ),
    );
  }
}

// 6. TESTIMONIALS -------------------------------------------------------------

class _Testimonials extends StatelessWidget {
  const _Testimonials();

  @override
  Widget build(BuildContext context) {
    return ContentWidth(
      child: Column(
        children: [
          const SectionHeader(
            eyebrow: 'Customer longevity',
            title: 'Why They\'ve Stayed',
            subtitle: 'Our best reviews aren\'t five stars — they\'re customers who are still with us years later.',
            center: true,
          ),
          const SizedBox(height: 36),
          ResponsiveWrap(
            mobile: 1,
            tablet: 2,
            desktop: 4,
            children: [
              for (final t in testimonials)
                SurfaceCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (var i = 0; i < 5; i++)
                            const Icon(
                              Icons.star_rounded,
                              size: 15,
                              color: AppColors.accent,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 120,
                        child: Text(
                          '“${t.quote}”',
                          style: AppText.serif(
                            16,
                            weight: FontWeight.w400,
                            height: 1.5,
                            style: FontStyle.italic,
                          ),
                        ),
                      ),
                      const Divider(height: 28),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primarySoft,
                            child: Text(
                              t.name[0],
                              style: AppText.serif(
                                18,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${t.name} • ${t.city}',
                                  style: AppText.sans(
                                    14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  t.product,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.sans(
                                    12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.clock,
                              size: 13,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Customer for ${t.duration}',
                              style: AppText.sans(
                                12,
                                weight: FontWeight.w700,
                                color: AppColors.gold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
