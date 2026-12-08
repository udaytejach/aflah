import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../data/mock_data.dart';
import '../models/category.dart' show subcategorySlug;
import '../providers/shop_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

/// Every sub-category used in the visible catalog, in category order.
List<String> get allSubcategories => {
  for (final c in categories) ...c.subcategories,
  for (final p in products)
    if (p.subcategory.isNotEmpty) p.subcategory,
}.toList();

/// Link to the shop for a category and sub-category (both optional).
String shopLink(String? categoryId, String? subSlug) {
  final path = categoryId == null ? '/shop' : '/shop/$categoryId';
  return subSlug == null ? path : '$path?sub=$subSlug';
}

class ShopScreen extends StatelessWidget {
  final String? categoryId;
  final String? query;

  /// Slug from `?sub=`, e.g. `general-grocery`.
  final String? subcategory;

  const ShopScreen({super.key, this.categoryId, this.query, this.subcategory});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final category = categoryById(categoryId);
    final subs = category?.subcategories ?? allSubcategories;
    final sub = [
      for (final s in subs)
        if (subcategorySlug(s) == subcategory) s,
    ].firstOrNull;
    final results = shop.filtered(
      categoryId: category?.id,
      subcategory: sub == null ? null : subcategorySlug(sub),
      query: query,
    );
    final desktop = Breakpoints.isDesktop(context);
    final hasQuery = query != null && query!.trim().isNotEmpty;

    return PageScroll(
      children: [
        // Header
        Container(
          color: const Color(0xFFF3EFE7),
          padding: const EdgeInsets.symmetric(vertical: 36),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Breadcrumbs(category: category?.name),
                const SizedBox(height: 12),
                Text(
                  [category?.name ?? 'All Products', ?sub].join(' · '),
                  style: AppText.serif(
                    Breakpoints.value(
                      context,
                      mobile: 30.0,
                      tablet: 38.0,
                      desktop: 44.0,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category?.description ?? 'Organic and everyday pantry staples, delivered across Qatar.',
                  style: AppText.sans(15, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        // Category pills
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SizedBox(
            height: 62,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                horizontal: Breakpoints.hPadding(context),
                vertical: 13,
              ),
              children: [
                _CategoryPill(
                  label: 'All Products',
                  selected: category == null,
                  onTap: () => context.go('/shop'),
                ),
                for (final c in categories)
                  _CategoryPill(
                    label: c.shortName,
                    icon: c.icon,
                    selected: category?.id == c.id,
                    onTap: () => context.go('/shop/${c.id}'),
                  ),
              ],
            ),
          ),
        ),
        // Sub-category pills, when there is a choice
        if (subs.length > 1)
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: Breakpoints.hPadding(context),
                  vertical: 10,
                ),
                children: [
                  _CategoryPill(
                    label: 'All ${category?.shortName ?? 'ranges'}',
                    selected: sub == null,
                    onTap: () => context.go(shopLink(category?.id, null)),
                  ),
                  for (final s in subs)
                    _CategoryPill(
                      label: s,
                      icon: s == 'Organic'
                          ? LucideIcons.leaf
                          : LucideIcons.shoppingBasket,
                      selected: sub == s,
                      onTap: () => context.go(
                        shopLink(category?.id, subcategorySlug(s)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 28),
        ContentWidth(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (desktop) ...[
                SizedBox(
                  width: 260,
                  child: SurfaceCard(
                    child: FilterPanel(currentCategory: category?.id),
                  ),
                ),
                const SizedBox(width: 28),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Toolbar(
                      count: results.length,
                      showFilterButton: !desktop,
                      currentCategory: category?.id,
                    ),
                    if (hasQuery) ...[
                      const SizedBox(height: 12),
                      InputChip(
                        label: Text('Results for "$query"'),
                        onDeleted: () => context.go(
                          category == null ? '/shop' : '/shop/${category.id}',
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (results.isEmpty)
                      _EmptyResults(onReset: shop.resetFilters)
                    else
                      ProductGrid(products: results),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 72),
      ],
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  final String? category;
  const _Breadcrumbs({this.category});

  @override
  Widget build(BuildContext context) {
    final style = AppText.sans(13, color: AppColors.textSecondary);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        InkWell(
          onTap: () => context.go('/'),
          child: Text('Home', style: style),
        ),
        Text('  /  ', style: style),
        InkWell(
          onTap: () => context.go('/shop'),
          child: Text('Shop', style: style),
        ),
        if (category != null) ...[
          Text('  /  ', style: style),
          Text(
            category!,
            style: AppText.sans(
              13,
              weight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppText.sans(
                  13,
                  weight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  final int count;
  final bool showFilterButton;
  final String? currentCategory;

  const _Toolbar({
    required this.count,
    required this.showFilterButton,
    required this.currentCategory,
  });

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final mobile = Breakpoints.isMobile(context);
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$count ',
                  style: AppText.sans(15, weight: FontWeight.w800),
                ),
                TextSpan(
                  text: count == 1 ? 'product' : 'products',
                  style: AppText.sans(15, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
        if (showFilterButton) ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            onPressed: () => _openFilterSheet(context, currentCategory),
            icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
            label: Text(
              shop.activeFilterCount > 0
                  ? 'Filters (${shop.activeFilterCount})'
                  : 'Filters',
            ),
          ),
          const SizedBox(width: 8),
        ],
        PopupMenuButton<SortOption>(
          tooltip: 'Sort',
          initialValue: shop.sort,
          onSelected: shop.setSort,
          itemBuilder: (_) => [
            for (final s in SortOption.values)
              PopupMenuItem(value: s, child: Text(s.label)),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.arrowUpDown, size: 16),
                const SizedBox(width: 8),
                Text(
                  mobile ? 'Sort' : 'Sort: ${shop.sort.label}',
                  style: AppText.sans(13.5, weight: FontWeight.w600),
                ),
                const SizedBox(width: 4),
                const Icon(LucideIcons.chevronDown, size: 13),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _openFilterSheet(BuildContext context, String? currentCategory) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              FilterPanel(
                currentCategory: currentCategory,
                onNavigate: () => Navigator.of(ctx).pop(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Show results'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Category, price, availability & dietary filters. Used in sidebar & sheet.
class FilterPanel extends StatelessWidget {
  final String? currentCategory;
  final VoidCallback? onNavigate;

  const FilterPanel({super.key, this.currentCategory, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();

    // Read from the router so this also works inside the filter sheet.
    final currentSub = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .uri
        .queryParameters['sub'];
    final subs =
        categoryById(currentCategory)?.subcategories ?? allSubcategories;

    void goCategory(String? id) {
      onNavigate?.call();
      context.go(id == null ? '/shop' : '/shop/$id');
    }

    void goSub(String? slug) {
      onNavigate?.call();
      context.go(shopLink(currentCategory, slug));
    }

    Widget title(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        t.toUpperCase(),
        style: AppText.eyebrow(color: AppColors.primary),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Filters', style: AppText.serif(22)),
            const Spacer(),
            if (shop.activeFilterCount > 0)
              TextButton(
                onPressed: shop.resetFilters,
                child: const Text('Clear all'),
              ),
          ],
        ),
        title('Category'),
        _radioRow(
          'All Products',
          currentCategory == null,
          () => goCategory(null),
        ),
        for (final c in categories)
          _radioRow(c.name, currentCategory == c.id, () => goCategory(c.id)),
        if (subs.length > 1) ...[
          title('Range'),
          _radioRow('All ranges', currentSub == null, () => goSub(null)),
          for (final s in subs)
            _radioRow(
              s,
              currentSub == subcategorySlug(s),
              () => goSub(subcategorySlug(s)),
            ),
        ],
        title('Price range'),
        RangeSlider(
          values: shop.priceRange,
          min: 0,
          max: maxPriceFilter,
          divisions: 40,
          labels: RangeLabels(
            qar(shop.priceRange.start, decimals: false),
            qar(shop.priceRange.end, decimals: false),
          ),
          onChanged: shop.setPriceRange,
        ),
        Row(
          children: [
            Text(
              qar(shop.priceRange.start, decimals: false),
              style: AppText.sans(13, weight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              qar(shop.priceRange.end, decimals: false),
              style: AppText.sans(13, weight: FontWeight.w600),
            ),
          ],
        ),
        title('Availability'),
        _checkRow(
          'In Stock Only',
          shop.inStockOnly,
          () => shop.setInStockOnly(!shop.inStockOnly),
        ),
        title('Dietary'),
        for (final t in dietaryTags)
          _checkRow(t, shop.selectedTags.contains(t), () => shop.toggleTag(t)),
      ],
    );
  }

  Widget _radioRow(String label, bool selected, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            selected ? LucideIcons.circleDot : LucideIcons.circle,
            size: 18,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: AppText.sans(
                13.5,
                weight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _checkRow(String label, bool checked, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            checked ? LucideIcons.squareCheck : LucideIcons.square,
            size: 20,
            color: checked ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: AppText.sans(
              13.5,
              weight: checked ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyResults extends StatelessWidget {
  final VoidCallback onReset;
  const _EmptyResults({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            const Icon(
              LucideIcons.funnel,
              size: 40,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 14),
            Text('No products match these filters', style: AppText.serif(22)),
            const SizedBox(height: 8),
            Text(
              'Try widening the price range or clearing dietary filters.',
              textAlign: TextAlign.center,
              style: AppText.sans(14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onReset,
              child: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}
