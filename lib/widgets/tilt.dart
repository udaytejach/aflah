import 'package:flutter/material.dart';

/// Tilts [child] in 3D towards the mouse pointer while it hovers, and
/// eases back flat when it leaves. Touch screens have no hover, so cards
/// stay flat there.
class TiltCard extends StatefulWidget {
  final Widget child;

  /// Largest tilt in radians at the card's edge (0.1 ≈ 6°).
  final double maxTilt;

  const TiltCard({super.key, required this.child, this.maxTilt = 0.1});

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<TiltCard> {
  /// Pointer position from the card's centre, -1..1 on each axis.
  Offset _pointer = Offset.zero;
  bool _hover = false;

  void _track(Offset local) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() {
      _hover = true;
      _pointer = Offset(
        (local.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
        (local.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Respect "reduce motion" on the device.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final target = still || !_hover ? Offset.zero : _pointer;
    return MouseRegion(
      onEnter: (e) => _track(e.localPosition),
      onHover: (e) => _track(e.localPosition),
      onExit: (_) => setState(() {
        _hover = false;
        _pointer = Offset.zero;
      }),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: target),
        duration: Duration(milliseconds: _hover ? 120 : 450),
        curve: Curves.easeOutCubic,
        child: widget.child,
        builder: (context, p, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012) // perspective
            ..rotateX(-p.dy * widget.maxTilt)
            ..rotateY(p.dx * widget.maxTilt),
          child: child,
        ),
      ),
    );
  }
}
