import 'package:flutter/material.dart';

/// Shared press squash: scale down and dip while the pointer is held.
///
/// Use [pressMotion] when you already track [pressed]. Use [PressMotion] when
/// the control should own the down / up / cancel gestures.
abstract final class PressMotionStyle {
  static const duration = Duration(milliseconds: 90);
  static const scale = 0.9;
  static const dip = 3.0;
}

/// Applies the product press squash to [child].
///
/// [extent] is the control’s layout side (or hit box). It converts [PressMotionStyle.dip]
/// into an [AnimatedSlide] fraction.
Widget pressMotion({
  required Widget child,
  required bool pressed,
  required double extent,
  Duration duration = PressMotionStyle.duration,
  Curve curve = Curves.easeOut,
}) {
  final safeExtent = extent <= 0 ? 1.0 : extent;
  return AnimatedScale(
    scale: pressed ? PressMotionStyle.scale : 1,
    duration: duration,
    curve: curve,
    child: AnimatedSlide(
      offset: Offset(0, pressed ? PressMotionStyle.dip / safeExtent : 0),
      duration: duration,
      curve: curve,
      child: child,
    ),
  );
}

/// Owns press gestures and wraps [child] with [pressMotion].
///
/// A null [onPressed] disables the motion and ignores taps.
class PressMotion extends StatefulWidget {
  const PressMotion({
    required this.child,
    this.onPressed,
    this.extent = 48,
    this.behavior = HitTestBehavior.opaque,
    super.key,
  });

  final Widget child;
  final VoidCallback? onPressed;

  /// Layout side used to turn [PressMotionStyle.dip] into a slide fraction.
  final double extent;

  final HitTestBehavior behavior;

  @override
  State<PressMotion> createState() => _PressMotionState();
}

class _PressMotionState extends State<PressMotion> {
  var _pressed = false;

  bool get _enabled => widget.onPressed != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) {
      return;
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: _enabled ? (_) => _setPressed(true) : null,
      onTapUp: _enabled ? (_) => _setPressed(false) : null,
      onTapCancel: _enabled ? () => _setPressed(false) : null,
      onTap: widget.onPressed,
      child: pressMotion(
        pressed: _pressed,
        extent: widget.extent,
        child: widget.child,
      ),
    );
  }
}
