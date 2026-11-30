import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/audio/button_press.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import 'press_motion.dart';

/// Circular chrome button: base plate, glossy top, then the glyph.
///
/// Provide either [icon] or [iconAsset] for the glyph. Chrome and asset
/// glyphs use each PNG’s intrinsic size. The hit area is at least
/// [AppTouch.minimum]. Press motion comes from [PressMotion].
class CircleIconButton extends ConsumerWidget {
  const CircleIconButton({
    required this.onPressed,
    required this.tooltip,
    this.icon,
    this.iconAsset,
    this.iconColor = AppColors.cream,
    this.size = AppTouch.minimum,
    super.key,
  }) : assert(
         icon != null || iconAsset != null,
         'CircleIconButton needs icon or iconAsset',
       );

  static const baseAsset = 'assets/images/UI/buttons/circle-button-base.png';
  static const topAsset = 'assets/images/UI/buttons/circle-button-top.png';
  static const settingsAsset = 'assets/images/UI/icons/settings.png';
  static const backAsset = 'assets/images/UI/icons/back.png';

  /// Native pixel size of [baseAsset] / [topAsset].
  static const chromeSize = 48.0;

  /// Native size of [backAsset].
  static const backWidth = 27.0;
  static const backHeight = 27.0;

  final IconData? icon;
  final String? iconAsset;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color iconColor;

  /// Minimum hit-area side. Art stays at its intrinsic size inside.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = onPressed != null;
    final hit = math.max(size, CircleIconButton.chromeSize);
    final Widget glyph;
    if (iconAsset != null) {
      // Draw the glyph as-is: original pixels, no resampling filter.
      final isBack = iconAsset == CircleIconButton.backAsset;
      glyph = Image.asset(
        iconAsset!,
        width: isBack ? CircleIconButton.backWidth : null,
        height: isBack ? CircleIconButton.backHeight : null,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        excludeFromSemantics: true,
      );
    } else {
      glyph = Icon(
        icon,
        color: enabled ? iconColor : iconColor.withValues(alpha: 0.4),
        size: CircleIconButton.chromeSize * 0.5,
      );
    }

    final face = SizedBox(
      width: hit,
      height: hit,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Image.asset(
              CircleIconButton.baseAsset,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          IgnorePointer(
            child: Image.asset(
              CircleIconButton.topAsset,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          IgnorePointer(child: glyph),
        ],
      ),
    );

    return buttonTap(
      ref,
      onPressed: onPressed,
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          enabled: enabled,
          label: tooltip,
          child: PressMotion(onPressed: onPressed, extent: hit, child: face),
        ),
      ),
    );
  }
}
