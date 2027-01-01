import 'package:flutter/material.dart';

import '../../tokens/spacing.dart';

/// Asset toggle: purple track off, green track on, white thumb.
///
/// Layout size matches the track PNG. Hit area expands to at least
/// [AppTouch.minimum] without growing the parent.
class FigmaToggle extends StatelessWidget {
  const FigmaToggle({
    required this.value,
    required this.onChanged,
    this.semanticsLabel,
    super.key,
  });

  static const trackOffAsset = 'assets/images/figma/toggle-track-off.png';
  static const trackOnAsset = 'assets/images/figma/toggle-track-on.png';
  static const thumbAsset = 'assets/images/figma/toggle-thumb.png';

  static const trackWidth = 58.0;
  static const trackHeight = 32.0;
  static const thumbSize = 27.0;
  static const thumbInset = 2.0;

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final thumbLeft = value ? trackWidth - thumbInset - thumbSize : thumbInset;
    final hitExtraX = (AppTouch.minimum - trackWidth).clamp(
      0.0,
      double.infinity,
    );
    final hitExtraY = (AppTouch.minimum - trackHeight).clamp(
      0.0,
      double.infinity,
    );

    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticsLabel,
      button: true,
      child: SizedBox(
        width: trackWidth,
        height: trackHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Image.asset(
              value ? trackOnAsset : trackOffAsset,
              width: trackWidth,
              height: trackHeight,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOut,
              left: thumbLeft,
              top: thumbInset,
              child: Image.asset(
                thumbAsset,
                width: thumbSize,
                height: thumbSize,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: -hitExtraX / 2,
              top: -hitExtraY / 2,
              width: trackWidth + hitExtraX,
              height: trackHeight + hitExtraY,
              child: GestureDetector(
                onTap: enabled ? () => onChanged!(!value) : null,
                behavior: HitTestBehavior.opaque,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
