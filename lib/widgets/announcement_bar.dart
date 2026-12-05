import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../data/mock_data.dart';
import '../theme/app_theme.dart';

class AnnouncementBar extends StatefulWidget {
  const AnnouncementBar({super.key});

  @override
  State<AnnouncementBar> createState() => _AnnouncementBarState();
}

class _AnnouncementBarState extends State<AnnouncementBar> {
  int _index = 0;
  bool _dismissed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _index = (_index + 1) % announcements.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step(int d) => setState(
    () => _index = (_index + d + announcements.length) % announcements.length,
  );

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: _dismissed
          ? const SizedBox(width: double.infinity)
          : Container(
              height: 38,
              color: AppColors.primary,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  _iconBtn(LucideIcons.chevronLeft, () => _step(-1)),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: Text(
                        announcements[_index],
                        key: ValueKey(_index),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.sans(
                          12.5,
                          weight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                  _iconBtn(LucideIcons.chevronRight, () => _step(1)),
                  _iconBtn(
                    LucideIcons.x,
                    () => setState(() => _dismissed = true),
                    tooltip: 'Dismiss',
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {String? tooltip}) =>
      IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        visualDensity: VisualDensity.compact,
        iconSize: 14,
        color: Colors.white.withValues(alpha: 0.85),
        icon: Icon(icon),
      );
}
