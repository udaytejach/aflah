import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../services/promotion_service.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// The promotions slider at the top of the home page; nothing when there
/// are no active promotions. Slides move on by themselves every few
/// seconds, and can be swiped or picked with the dots and arrows.
class PromotionSlider extends StatefulWidget {
  const PromotionSlider({super.key});

  @override
  State<PromotionSlider> createState() => _PromotionSliderState();
}

class _PromotionSliderState extends State<PromotionSlider> {
  final _pages = PageController();
  StreamSubscription<List<Promotion>>? _sub;
  List<Promotion> _items = [];
  Timer? _timer;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub ??= context.read<PromotionService>().watch().listen((list) {
      if (!mounted) return;
      setState(() {
        _items = list;
        if (_index >= list.length) _index = 0;
      });
      _restart();
    });
  }

  void _restart() {
    _timer?.cancel();
    if (_items.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (_pages.hasClients) _go((_index + 1) % _items.length);
    });
  }

  void _go(int i) => _pages.animateToPage(
    i,
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeInOut,
  );

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    final height = Breakpoints.value(
      context,
      mobile: 220.0,
      tablet: 320.0,
      desktop: 420.0,
    );
    final mobile = Breakpoints.isMobile(context);
    Widget arrow(IconData icon, int to, String tip) => Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tip,
        onPressed: () {
          _go(to);
          _restart();
        },
        icon: Icon(icon, size: 20),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ContentWidth(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(mobile ? 16 : 24),
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: _items.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) =>
                      _Slide(promotion: _items[i], compact: mobile),
                ),
                if (_items.length > 1) ...[
                  if (!mobile) ...[
                    Positioned(
                      left: 14,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: arrow(
                          LucideIcons.chevronLeft,
                          (_index - 1 + _items.length) % _items.length,
                          'Previous',
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: arrow(
                          LucideIcons.chevronRight,
                          (_index + 1) % _items.length,
                          'Next',
                        ),
                      ),
                    ),
                  ],
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < _items.length; i++)
                          GestureDetector(
                            onTap: () {
                              _go(i);
                              _restart();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _index ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.promotion, required this.compact});
  final Promotion promotion;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = promotion;
    final hasText = p.title.isNotEmpty || p.subtitle.isNotEmpty;
    return GestureDetector(
      // The whole banner opens the shop.
      onTap: () => context.go('/shop'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NetImage(p.imageUrl),
          if (hasText)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xB3000000), Color(0x00000000)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 20 : 72,
              20,
              compact ? 20 : 72,
              32,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.title.isNotEmpty)
                      Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.serif(
                          compact ? 24 : 42,
                          color: Colors.white,
                        ),
                      ),
                    if (p.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        p.subtitle,
                        maxLines: compact ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(
                          compact ? 13.5 : 17,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
