import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/shop_provider.dart';
import '../providers/user_provider.dart';
import '../services/review_service.dart';
import '../services/stock_alert_service.dart';
import '../services/store_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/image_viewer.dart';
import '../widgets/product_card.dart';
import '../widgets/shell.dart';
import 'not_found_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _variant = 0;
  int _image = 0;
  int _qty = 1;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = productById(widget.productId);
    if (p == null) {
      return const NotFoundScreen(message: 'We couldn\'t find that product.');
    }

    final desktop = Breakpoints.isDesktop(context);
    final related = [
      ...products.where((x) => x.categoryId == p.categoryId && x.id != p.id),
      ...products.where((x) => x.isBestseller && x.categoryId != p.categoryId),
    ].take(8).toList();

    final gallery = _Gallery(
      product: p,
      index: _image,
      onSelect: (i) => setState(() => _image = i),
    );
    final info = _buyBox(context, p);

    return PageScroll(
      children: [
        const SizedBox(height: 28),
        ContentWidth(
          child: desktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: gallery),
                    const SizedBox(width: 56),
                    Expanded(flex: 10, child: info),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [gallery, const SizedBox(height: 28), info],
                ),
        ),
        const SizedBox(height: 72),
        Container(
          color: const Color(0xFFF3EFE7),
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Complete your pantry',
                  title: 'Frequently Bought Together',
                ),
                const SizedBox(height: 12),
                ProductCarousel(products: related),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buyBox(BuildContext context, Product p) {
    final cart = context.watch<CartProvider>();
    final shop = context.watch<ShopProvider>();
    final variant = p.variants[_variant];
    final wished = shop.isWishlisted(p.id);
    final category = categoryById(p.categoryId);
    final mobile = Breakpoints.isMobile(context);
    final crumb = AppText.sans(13, color: AppColors.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Breadcrumbs
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => context.go('/'),
              child: Text('Home', style: crumb),
            ),
            Text('  /  ', style: crumb),
            InkWell(
              onTap: () => context.go('/shop/${p.categoryId}'),
              child: Text(category?.name ?? 'Shop', style: crumb),
            ),
            Text('  /  ', style: crumb),
            Text(
              p.name,
              style: AppText.sans(
                13,
                weight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (p.displayBadge.isNotEmpty) ...[
          TagBadge(p.displayBadge),
          const SizedBox(height: 12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                p.name,
                style: AppText.serif(mobile ? 28 : 36, height: 1.15),
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: wished ? AppColors.errorSoft : AppColors.surface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColors.border),
              ),
              child: IconButton(
                tooltip: 'Wishlist',
                onPressed: () {
                  final saved = shop.toggleWishlist(p.id);
                  showToast(
                    context,
                    saved ? 'Saved to wishlist' : 'Removed from wishlist',
                    icon: Icons.favorite_rounded,
                  );
                },
                icon: Icon(
                  wished ? Icons.favorite_rounded : LucideIcons.heart,
                  color: wished ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        if (p.hasReviews) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.accent, size: 17),
              const SizedBox(width: 4),
              Text(
                '${p.rating.toStringAsFixed(1)} ★ • ${p.reviewCount} reviews',
                style: AppText.sans(14, weight: FontWeight.w600),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Text(
          p.shortDescription,
          style: AppText.sans(
            15.5,
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        // Variant pills
        Text('SIZE', style: AppText.eyebrow(color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < p.variants.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _variant = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: i == _variant
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: i == _variant
                          ? AppColors.primary
                          : AppColors.border,
                      width: 1.4,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        p.variants[i].label,
                        style: AppText.sans(
                          14,
                          weight: FontWeight.w700,
                          color: i == _variant
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        qar(p.variants[i].price, decimals: false),
                        style: AppText.sans(
                          11.5,
                          color: i == _variant
                              ? Colors.white70
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (variant.sku.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Barcode: ${variant.sku}',
            style: AppText.sans(12, color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: 20),
        // Price box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price per ${p.unit.one}',
                      style: AppText.sans(13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      qar(variant.price),
                      style: AppText.sans(24, weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (p.isOutOfStock)
          _StockAlertForm(key: ValueKey('alert-${p.id}'), product: p)
        else
          _addToCart(context, p, cart),
        const SizedBox(height: 18),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            _perk(
              LucideIcons.truck,
              cart.businessDelivery
                  ? 'Free delivery for business accounts'
                  : 'Free delivery on orders of '
                        '${qar(StoreSettings.instance.delivery.freeAbove, decimals: false)} or more',
            ),
            _perk(LucideIcons.rotateCcw, '7-day easy returns'),
          ],
        ),
        const SizedBox(height: 24),
        _Accordions(product: p),
      ],
    );
  }

  Widget _perk(IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppColors.primary),
      const SizedBox(width: 6),
      Text(label, style: AppText.sans(12.5, color: AppColors.textSecondary)),
    ],
  );

  Widget _addToCart(BuildContext context, Product p, CartProvider cart) {
    final inCart = cart.quantityOf(p.id, _variant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SizedBox(
              width: 130,
              child: QtyStepper(
                height: 50,
                filled: false,
                quantity: _qty,
                onMinus: () => setState(() => _qty = _qty > 1 ? _qty - 1 : 1),
                onPlus: () => setState(() => _qty++),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    cart.add(p, _variant, quantity: _qty);
                    showToast(
                      context,
                      'Added $_qty × ${p.name} (${p.variants[_variant].label})',
                      icon: LucideIcons.shoppingBag,
                    );
                    openCart();
                  },
                  icon: const Icon(LucideIcons.shoppingBag, size: 18),
                  label: const Text('Add to Cart'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () {
              cart.add(p, _variant, quantity: _qty);
              context.go('/checkout');
            },
            child: const Text('Buy Now'),
          ),
        ),
        if (inCart > 0) ...[
          const SizedBox(height: 8),
          Text(
            '$inCart already in your cart',
            style: AppText.sans(
              12.5,
              color: AppColors.primary,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

/// The product's photos: swipe or tap a thumbnail to change, tap the
/// photo (or the zoom button) to open it full screen with pinch zoom.
class _Gallery extends StatefulWidget {
  final Product product;
  final int index;
  final ValueChanged<int> onSelect;

  const _Gallery({
    required this.product,
    required this.index,
    required this.onSelect,
  });

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  late final _pages = PageController(initialPage: widget.index);

  @override
  void didUpdateWidget(_Gallery old) {
    super.didUpdateWidget(old);
    if (_pages.hasClients && _pages.page?.round() != widget.index) {
      _pages.animateToPage(
        widget.index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _open() => showImageViewer(
    context,
    widget.product.images,
    initial: widget.index,
    title: widget.product.name,
  );

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final images = product.images;
    final index = widget.index.clamp(0, images.length - 1);
    Widget chip(Widget child) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(99),
      ),
      child: child,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 1.05,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: images.length,
                  onPageChanged: widget.onSelect,
                  itemBuilder: (context, i) => MouseRegion(
                    cursor: SystemMouseCursors.zoomIn,
                    child: GestureDetector(
                      onTap: _open,
                      child: NetImage(images[i]),
                    ),
                  ),
                ),
                if (product.subcategory.isNotEmpty)
                  Positioned(
                    left: 14,
                    bottom: 14,
                    child: _CertBadge(
                      product.subcategory == 'Organic'
                          ? LucideIcons.leaf
                          : LucideIcons.shoppingBasket,
                      product.subcategory,
                    ),
                  ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: _open,
                      child: chip(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(LucideIcons.zoomIn, size: 15),
                            const SizedBox(width: 6),
                            Text(
                              images.length > 1
                                  ? '${index + 1} / ${images.length}'
                                  : 'Zoom',
                              style: AppText.sans(
                                12.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (images.length > 1) ...[
                  for (final (left, step, icon) in [
                    (true, -1, LucideIcons.chevronLeft),
                    (false, 1, LucideIcons.chevronRight),
                  ])
                    if (index + step >= 0 && index + step < images.length)
                      Positioned(
                        left: left ? 10 : null,
                        right: left ? null : 10,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: left ? 'Previous photo' : 'Next photo',
                              onPressed: () => widget.onSelect(index + step),
                              icon: Icon(icon, size: 20),
                            ),
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < images.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => widget.onSelect(i),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 76,
                        height: 76,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: i == index
                                ? AppColors.primary
                                : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: NetImage(
                          images[i],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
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

/// The product's sub-category (Organic / General Grocery) on its photo.
class _CertBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _CertBadge(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppText.sans(
              11.5,
              weight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Accordions extends StatelessWidget {
  final Product product;
  const _Accordions({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    Widget section(
      IconData icon,
      String title,
      Widget body, {
      bool initiallyExpanded = false,
    }) => Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 4),
        childrenPadding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Icon(icon, color: AppColors.primary, size: 22),
        title: Text(title, style: AppText.sans(15, weight: FontWeight.w700)),
        children: [body],
      ),
    );

    final body = AppText.sans(14, color: AppColors.textSecondary, height: 1.65);

    return Column(
      children: [
        section(
          LucideIcons.info,
          'Product Details',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (p.description.isNotEmpty) ...[
                Text(p.description, style: body),
                const SizedBox(height: 14),
              ],
              if (p.brand.isNotEmpty) _kv('Brand', p.brand),
              if (p.subcategory.isNotEmpty) _kv('Range', p.subcategory),
              _kv('Pack size', p.variants.map((v) => v.label).join(' / ')),
              if (p.region.isNotEmpty) _kv('Origin', p.region),
            ],
          ),
          initiallyExpanded: true,
        ),
        if (p.ingredients.isNotEmpty || p.nutrition.isNotEmpty)
          section(
            LucideIcons.clipboardList,
            'Nutritional Info & Ingredients',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.ingredients.isNotEmpty) ...[
                  Text(
                    'Ingredients',
                    style: AppText.sans(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(p.ingredients, style: body),
                  const SizedBox(height: 14),
                ],
                if (p.nutrition.isNotEmpty) ...[
                  Text(
                    'Nutrition (per 100 g/ml)',
                    style: AppText.sans(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  for (final e in p.nutrition.entries) _kv(e.key, e.value),
                ],
              ],
            ),
          ),
        if (p.labTests.isNotEmpty)
          section(
            LucideIcons.flaskConical,
            'Lab Test Summary',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final t in p.labTests)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.circleCheck,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t, style: body)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        section(
          LucideIcons.messageCircleMore,
          'Customer Reviews (${p.reviewCount})',
          _Reviews(product: p),
        ),
        const Divider(),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            k,
            style: AppText.sans(13.5, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(v, style: AppText.sans(13.5, weight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

/// "Notify me when back in stock". The request is saved for the admin; this
/// browser remembers it so the page says so after a reload.
class _StockAlertForm extends StatefulWidget {
  final Product product;
  const _StockAlertForm({super.key, required this.product});

  @override
  State<_StockAlertForm> createState() => _StockAlertFormState();
}

class _StockAlertFormState extends State<_StockAlertForm> {
  late final TextEditingController _email;
  late bool _requested;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: context.read<UserProvider>().email);
    _requested = StockAlertMemory.products.contains(widget.product.id);
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showToast(
        context,
        'Please enter a valid email',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await context.read<StockAlertService>().request(
        productId: widget.product.id,
        productName: widget.product.name,
        email: email,
        uid: context.read<UserProvider>().uid,
      );
      StockAlertMemory.remember(widget.product.id);
      if (!mounted) return;
      setState(() => _requested = true);
      showToast(context, 'We\'ll notify $email when it\'s back');
    } catch (_) {
      if (!mounted) return;
      showToast(
        context,
        'Could not save your request. Please try again.',
        icon: LucideIcons.circleAlert,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    if (_requested) {
      return SurfaceCard(
        color: AppColors.primarySoft,
        child: Row(
          children: [
            const Icon(LucideIcons.bellRing, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'You\'re on the list! We\'ll email you the moment ${p.name} is back in stock.',
                style: AppText.sans(14, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }
    return SurfaceCard(
      color: AppColors.errorSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Currently out of stock',
            style: AppText.sans(
              15,
              weight: FontWeight.w800,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'The next batch is being pressed. Get notified when it\'s ready.',
            style: AppText.sans(13.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'Your email'),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _sending ? null : _send,
                icon: const Icon(LucideIcons.bell, size: 18),
                label: const Text('Notify Me'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Approved reviews, plus the signed-in person's own review (or the form to
/// write one). New reviews are shown to others once an admin approves them.
class _Reviews extends StatefulWidget {
  final Product product;
  const _Reviews({required this.product});

  @override
  State<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<_Reviews> {
  bool _writing = false;
  bool _sending = false;
  int _rating = 5;
  late final TextEditingController _name;
  final _text = TextEditingController();
  late final ReviewService _service;
  late final Stream<List<Review>> _approved;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: context.read<UserProvider>().name);
    _service = context.read<ReviewService>();
    _approved = _service.approved(widget.product.id).asBroadcastStream();
  }

  String? _mineUid;
  Stream<Review?>? _mine;

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  Stream<Review?>? _mineFor(String? uid) {
    if (uid != _mineUid) {
      _mineUid = uid;
      _mine = uid == null ? null : _service.mine(widget.product.id, uid);
    }
    return _mine;
  }

  Future<void> _submit(UserProvider user) async {
    final name = _name.text.trim();
    final text = _text.text.trim();
    if (name.isEmpty || text.isEmpty) {
      showToast(
        context,
        'Please add your name and review',
        icon: LucideIcons.circleAlert,
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await _service.submit(
        productId: widget.product.id,
        productName: widget.product.name,
        uid: user.uid!,
        name: name,
        rating: _rating,
        text: text,
      );
      if (!mounted) return;
      _text.clear();
      setState(() => _writing = false);
      showToast(
        context,
        'Thank you! Your review will appear once it\'s approved.',
      );
    } on ReviewFailure catch (f) {
      if (mounted) showToast(context, f.message, icon: LucideIcons.circleAlert);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _stars(double rating, {double size = 14}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          i <= rating ? Icons.star_rounded : LucideIcons.star,
          size: size,
          color: AppColors.accent,
        ),
    ],
  );

  Widget _reviewTile(Review r, {String? note}) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primarySoft,
              child: Text(
                r.name.isEmpty ? '?' : r.name[0].toUpperCase(),
                style: AppText.sans(
                  13,
                  weight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${r.name} • ${r.city}',
                style: AppText.sans(13.5, weight: FontWeight.w700),
              ),
            ),
            if (r.createdAt != null)
              Text(
                formatDate(r.createdAt!),
                style: AppText.sans(12, color: AppColors.textSecondary),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _stars(r.rating),
        const SizedBox(height: 6),
        Text(
          r.text,
          style: AppText.sans(14, color: AppColors.textSecondary, height: 1.55),
        ),
        if (note != null) ...[
          const SizedBox(height: 6),
          Text(
            note,
            style: AppText.sans(
              12.5,
              weight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _form(UserProvider user) => SurfaceCard(
    color: AppColors.background,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your rating', style: AppText.sans(13.5, weight: FontWeight.w700)),
        Row(
          children: [
            for (var i = 1; i <= 5; i++)
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: '$i star${i == 1 ? '' : 's'}',
                onPressed: () => setState(() => _rating = i),
                icon: Icon(
                  i <= _rating ? Icons.star_rounded : LucideIcons.star,
                  color: AppColors.accent,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Your name'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _text,
          maxLines: 3,
          maxLength: 1000,
          decoration: const InputDecoration(labelText: 'What did you think?'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            ElevatedButton(
              onPressed: _sending ? null : () => _submit(user),
              child: const Text('Submit review'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => setState(() => _writing = false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    return StreamBuilder<Review?>(
      stream: _mineFor(user.uid),
      builder: (context, mineSnap) {
        final mine = user.isLoggedIn ? mineSnap.data : null;
        return StreamBuilder<List<Review>>(
          stream: _approved,
          builder: (context, snap) {
            final approved = [
              for (final r in snap.data ?? const <Review>[])
                if (r.uid != mine?.uid) r,
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!user.isLoggedIn)
                  OutlinedButton.icon(
                    onPressed: () => context.go(
                      '/account?next=/product/${widget.product.id}',
                    ),
                    icon: const Icon(LucideIcons.logIn, size: 16),
                    label: const Text('Log in to write a review'),
                  )
                else if (mine != null)
                  _reviewTile(
                    mine,
                    note: switch (mine.status) {
                      ReviewStatus.pending =>
                        'Your review — waiting for approval',
                      ReviewStatus.rejected => 'Your review — not published',
                      ReviewStatus.approved => 'Your review',
                    },
                  )
                else if (!_writing)
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _writing = true),
                    icon: const Icon(LucideIcons.pencil, size: 16),
                    label: const Text('Write a review'),
                  )
                else
                  _form(user),
                const SizedBox(height: 16),
                if (approved.isEmpty && mine == null)
                  Text(
                    'No reviews yet. Be the first to share what you think.',
                    style: AppText.sans(14, color: AppColors.textSecondary),
                  ),
                for (final r in approved) _reviewTile(r),
              ],
            );
          },
        );
      },
    );
  }
}
