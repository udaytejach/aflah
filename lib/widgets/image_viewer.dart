import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'common.dart';

/// Full-screen photos: swipe or use the arrows to move between them, and
/// pinch (or the + and − buttons, or a double tap) to zoom in and out.
Future<void> showImageViewer(
  BuildContext context,
  List<String> images, {
  int initial = 0,
  String title = '',
}) => showDialog<void>(
  context: context,
  barrierColor: Colors.black,
  useSafeArea: false,
  builder: (_) => ImageViewer(images: images, initial: initial, title: title),
);

class ImageViewer extends StatefulWidget {
  const ImageViewer({
    super.key,
    required this.images,
    this.initial = 0,
    this.title = '',
  });

  final List<String> images;
  final int initial;
  final String title;

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  late final _zoom = [
    for (final _ in widget.images) TransformationController(),
  ];
  bool _zoomed = false;

  static const _max = 5.0;

  @override
  void dispose() {
    _pages.dispose();
    for (final z in _zoom) {
      z.dispose();
    }
    super.dispose();
  }

  double get _scale => _zoom[_index].value.getMaxScaleOnAxis();

  void _onZoom() {
    final zoomed = _scale > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  /// Zooms the current photo to [scale] around its centre.
  void _zoomTo(double scale) {
    final size = MediaQuery.sizeOf(context);
    final s = scale.clamp(1.0, _max);
    final c = Offset(size.width / 2, size.height / 2);
    _zoom[_index].value = Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(s, s, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
    _onZoom();
  }

  void _go(int i) {
    if (i < 0 || i >= widget.images.length) return;
    _pages.animateToPage(
      i,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.images.length;
    Widget round(IconData icon, String tip, VoidCallback? onTap) => Material(
      color: Colors.white.withValues(alpha: 0.14),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tip,
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 20),
      ),
    );
    return Material(
      color: Colors.black,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            // While zoomed in, dragging moves the photo, not the page.
            physics: _zoomed
                ? const NeverScrollableScrollPhysics()
                : const PageScrollPhysics(),
            itemCount: n,
            onPageChanged: (i) => setState(() {
              _zoom[_index].value = Matrix4.identity();
              _index = i;
              _zoomed = false;
            }),
            itemBuilder: (context, i) => GestureDetector(
              onDoubleTap: () => _zoomTo(_scale > 1.01 ? 1 : 2.5),
              child: InteractiveViewer(
                transformationController: _zoom[i],
                minScale: 1,
                maxScale: _max,
                onInteractionEnd: (_) => _onZoom(),
                child: Center(
                  child: NetImage(widget.images[i], fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 12,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (widget.title.isNotEmpty) widget.title,
                        if (n > 1) '${_index + 1} / $n',
                      ].join('  ·  '),
                      overflow: TextOverflow.ellipsis,
                      style: AppText.sans(
                        14,
                        weight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  round(
                    LucideIcons.zoomOut,
                    'Zoom out',
                    () => _zoomTo(_scale / 1.5),
                  ),
                  const SizedBox(width: 8),
                  round(
                    LucideIcons.zoomIn,
                    'Zoom in',
                    () => _zoomTo(_scale * 1.5),
                  ),
                  const SizedBox(width: 8),
                  round(LucideIcons.x, 'Close', () => Navigator.pop(context)),
                ],
              ),
            ),
          ),
          if (n > 1) ...[
            Positioned(
              left: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: round(
                  LucideIcons.chevronLeft,
                  'Previous photo',
                  _index == 0 ? null : () => _go(_index - 1),
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: 0,
              bottom: 0,
              child: Center(
                child: round(
                  LucideIcons.chevronRight,
                  'Next photo',
                  _index == n - 1 ? null : () => _go(_index + 1),
                ),
              ),
            ),
          ],
          Positioned(
            left: 0,
            right: 0,
            bottom: 20,
            child: SafeArea(
              child: Text(
                'Pinch or double-tap to zoom',
                textAlign: TextAlign.center,
                style: AppText.sans(12.5, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
