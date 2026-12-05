import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';

/// Floating WhatsApp-style support concierge with a simulated chat.
class SupportFab extends StatefulWidget {
  const SupportFab({super.key});

  @override
  State<SupportFab> createState() => _SupportFabState();
}

class _SupportFabState extends State<SupportFab> {
  bool _open = false;
  final List<(bool, String)> _messages = [
    (
      false,
      'Namaste! 🌿 I\'m Aarav from AFLAH Care. How can I help you today?',
    ),
  ];
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  static final _quickReplies = {
    'Where is my order?': 'You can track any order live on the Track Order page. Try AFLAH-84920 — it\'s packed and leaving our facility today!',
    'Is everything certified organic?': 'Yes! Every product is India Organic / USDA certified, and every batch is lab-tested for 250+ pesticides. Reports are on each product page.',
    'How can I contact you?':
        'Email ${ContactInfo.email}, call ${ContactInfo.phone} or mobile ${ContactInfo.mobile}. We\'re happy to help!',
    'Bulk / corporate gifting': 'Lovely! Our gifting team will reach out within 24 hours. Meanwhile, check our Gourmet & Combos range.',
  };

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    setState(() => _messages.add((true, text.trim())));
    _ctrl.clear();
    final reply =
        _quickReplies[text] ??
        'Thanks for writing in! Our team will get back to you shortly. You can also reach us on ${ContactInfo.mobile}.';
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _messages.add((false, reply)));
      _toBottom();
    });
    _toBottom();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final panelWidth = (size.width - 32).clamp(260.0, 360.0);
    final panelHeight = (size.height - 180).clamp(280.0, 480.0);
    return Positioned(
      right: 16,
      bottom: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween(begin: 0.9, end: 1.0).animate(a),
                alignment: Alignment.bottomRight,
                child: c,
              ),
            ),
            child: !_open
                ? const SizedBox.shrink()
                : Container(
                    key: const ValueKey('panel'),
                    width: panelWidth,
                    height: panelHeight,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Material(
                      color: AppColors.surface,
                      child: Column(
                        children: [
                          Container(
                            color: AppColors.primary,
                            padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Color(0xFF25D366),
                                  child: Icon(
                                    LucideIcons.messageCircle,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'AFLAH Care',
                                        style: AppText.sans(
                                          14.5,
                                          weight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        '● Typically replies in 10 min',
                                        style: AppText.sans(
                                          11.5,
                                          color: Colors.white.withValues(
                                            alpha: 0.8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      setState(() => _open = false),
                                  icon: const Icon(
                                    LucideIcons.x,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Container(
                              color: const Color(0xFFF3EFE6),
                              child: ListView(
                                controller: _scroll,
                                padding: const EdgeInsets.all(12),
                                children: [
                                  for (final (mine, text) in _messages)
                                    Align(
                                      alignment: mine
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        constraints: BoxConstraints(
                                          maxWidth: panelWidth * 0.8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: mine
                                              ? const Color(0xFFDCF8C6)
                                              : AppColors.surface,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          text,
                                          style: AppText.sans(13, height: 1.4),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final q in _quickReplies.keys)
                                        ActionChip(
                                          visualDensity: VisualDensity.compact,
                                          label: Text(
                                            q,
                                            style: AppText.sans(
                                              12,
                                              weight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                          onPressed: () => _send(q),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _ctrl,
                                    onSubmitted: _send,
                                    decoration: const InputDecoration(
                                      hintText: 'Type a message…',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                IconButton.filled(
                                  style: IconButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                  ),
                                  onPressed: () => _send(_ctrl.text),
                                  icon: const Icon(LucideIcons.send, size: 18),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          FloatingActionButton(
            heroTag: 'support',
            tooltip: 'Chat with AFLAH Care',
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            onPressed: () => setState(() => _open = !_open),
            child: Icon(
              _open ? LucideIcons.x : LucideIcons.messageCircle,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
