import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'footer.dart';

/// Centers content with a max width and responsive horizontal padding.
class ContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 1280,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding:
              padding ??
              EdgeInsets.symmetric(horizontal: Breakpoints.hPadding(context)),
          child: child,
        ),
      ),
    );
  }
}

/// Standard scrolling page body with the footer appended.
class PageScroll extends StatelessWidget {
  final List<Widget> children;
  final bool showFooter;

  const PageScroll({super.key, required this.children, this.showFooter = true});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...children, if (showFooter) const AppFooter()],
      ),
    );
  }
}

/// Network image with a soft placeholder and graceful error fallback.
class NetImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const NetImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget img = Image.network(
      url,
      // Shown as a plain <img> when the host does not allow CORS.
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _Placeholder(width: width, height: height, loading: true);
      },
      errorBuilder: (context, error, stack) =>
          _Placeholder(width: width, height: height),
    );
    if (borderRadius != null) {
      img = ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

class _Placeholder extends StatefulWidget {
  final double? width;
  final double? height;
  final bool loading;
  const _Placeholder({this.width, this.height, this.loading = false});

  @override
  State<_Placeholder> createState() => _PlaceholderState();
}

class _PlaceholderState extends State<_Placeholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.loading) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        color: Color.lerp(
          AppColors.primarySoft,
          const Color(0xFFF1EEE6),
          _c.value,
        ),
        alignment: Alignment.center,
        child: Icon(
          LucideIcons.leaf,
          color: AppColors.primary.withValues(alpha: 0.35),
          size: 32,
        ),
      ),
    );
  }
}

/// The AFLAH brand logo (assets/images/aflah_logo*.png).
/// On dark backgrounds it sits on a white tile so the black wordmark stays legible.
class AflahLogo extends StatelessWidget {
  final double height;
  final bool onDark;

  const AflahLogo({super.key, this.height = 56, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      onDark
          ? 'assets/images/aflah_logo.png'
          : 'assets/images/aflah_logo_transparent.png',
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'AFLAH',
    );
    if (!onDark) return img;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: img,
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? subtitle;
  final bool center;
  final Color titleColor;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.subtitle,
    this.center = false,
    this.titleColor = AppColors.textPrimary,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final size = Breakpoints.value(
      context,
      mobile: 26.0,
      tablet: 32.0,
      desktop: 38.0,
    );
    final col = Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!.toUpperCase(), style: AppText.eyebrow()),
          const SizedBox(height: 10),
        ],
        Text(
          title,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: AppText.serif(size, color: titleColor),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              subtitle!,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: AppText.sans(
                15.5,
                color: titleColor == AppColors.textPrimary
                    ? AppColors.textSecondary
                    : titleColor.withValues(alpha: 0.8),
                height: 1.6,
              ),
            ),
          ),
        ],
      ],
    );
    if (trailing == null) return col;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: col),
        trailing!,
      ],
    );
  }
}

/// Small pill badge (Best Seller, New Launch, Low GI, Out of Stock).
class TagBadge extends StatelessWidget {
  final String label;
  const TagBadge(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (label) {
      case 'Out of Stock':
        bg = AppColors.error;
        fg = Colors.white;
      case 'New Launch':
        bg = AppColors.accent;
        fg = Colors.white;
      case 'Low GI':
        bg = AppColors.goldSoft;
        fg = AppColors.gold;
      default:
        bg = AppColors.primary;
        fg = Colors.white;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label.toUpperCase(),
        style: AppText.sans(
          10,
          weight: FontWeight.w800,
          color: fg,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class StarRating extends StatelessWidget {
  final double rating;
  final int? count;
  final double size;

  const StarRating({
    super.key,
    required this.rating,
    this.count,
    this.size = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 1, color: AppColors.accent),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: AppText.sans(size, weight: FontWeight.w700),
        ),
        if (count != null)
          Text(
            ' ($count)',
            style: AppText.sans(size, color: AppColors.textSecondary),
          ),
      ],
    );
  }
}

/// Quantity stepper: - qty +
class QtyStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final double height;
  final bool filled;

  const QtyStepper({
    super.key,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
    this.height = 40,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.primary;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(LucideIcons.minus, onMinus, fg),
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (c, a) =>
                    ScaleTransition(scale: a, child: c),
                child: Text(
                  '$quantity',
                  key: ValueKey(quantity),
                  style: AppText.sans(14, weight: FontWeight.w700, color: fg),
                ),
              ),
            ),
          ),
          _btn(LucideIcons.plus, onPlus, fg),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap, Color fg) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: SizedBox(
      width: height,
      height: height,
      child: Icon(icon, size: 15, color: fg),
    ),
  );
}

/// Lays children out in a responsive grid of equal widths using Wrap.
class ResponsiveWrap extends StatelessWidget {
  final List<Widget> children;
  final int mobile;
  final int tablet;
  final int desktop;
  final double spacing;
  final double runSpacing;

  const ResponsiveWrap({
    super.key,
    required this.children,
    this.mobile = 1,
    this.tablet = 2,
    this.desktop = 4,
    this.spacing = 20,
    this.runSpacing = 20,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w < Breakpoints.mobile
            ? mobile
            : (w <= Breakpoints.desktop - 40 ? tablet : desktop);
        final itemWidth = (w - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final c in children)
              SizedBox(width: itemWidth.floorToDouble(), child: c),
          ],
        );
      },
    );
  }
}

class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    // Material (not a decorated Container) so ListTiles/ink inside paint correctly.
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

void showToast(BuildContext context, String message, {IconData? icon}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        width: (MediaQuery.sizeOf(context).width - 32).clamp(200.0, 440.0),
        duration: const Duration(milliseconds: 2200),
        content: Row(
          children: [
            Icon(
              icon ?? LucideIcons.circleCheck,
              color: AppColors.goldSoft,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// "By [action] you agree to our Terms & Conditions and Privacy Policy."
/// with both titles linking to their pages.
class LegalNotice extends StatelessWidget {
  final String action;
  const LegalNotice({super.key, required this.action});

  @override
  Widget build(BuildContext context) {
    final style = AppText.sans(12, color: AppColors.textSecondary, height: 1.5);
    Widget link(String label, String route) => InkWell(
      onTap: () => context.go(route),
      child: Text(
        label,
        style: AppText.sans(
          12,
          weight: FontWeight.w600,
          color: AppColors.primary,
          height: 1.5,
          decoration: TextDecoration.underline,
        ),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('By $action you agree to our ', style: style),
        link('Terms & Conditions', '/terms'),
        Text(' and ', style: style),
        link('Privacy Policy', '/privacy'),
        Text('.', style: style),
      ],
    );
  }
}
