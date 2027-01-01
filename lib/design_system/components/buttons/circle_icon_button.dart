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
/// glyphs use each PNG’s intrinsic size unless [scale] is set. The hit
/// area is at least [AppTouch.minimum]. Press motion comes from
/// [PressMotion].
class CircleIconButton extends ConsumerWidget {
  const CircleIconButton({
    required this.onPressed,
    required this.tooltip,
    this.icon,
    this.iconAsset,
    this.iconColor = AppColors.cream,
    this.size = AppTouch.minimum,
    this.scale = 1,
    this.enforceMinHit = true,
    super.key,
  }) : assert(
         icon != null || iconAsset != null,
         'CircleIconButton needs icon or iconAsset',
       ),
       assert(scale > 0);

  static const baseAsset = 'assets/images/UI/buttons/circle-button-base.png';
  static const topAsset = 'assets/images/UI/buttons/circle-button-top.png';
  static const settingsAsset = 'assets/images/UI/icons/settings.png';
  static const backAsset = 'assets/images/UI/icons/back.png';
  static const addAsset = 'assets/images/UI/icons/add.png';
  static const subtractAsset = 'assets/images/UI/icons/subtract.png';
  static const editAsset = 'assets/images/UI/icons/edit.png';

  /// Native pixel size of [baseAsset] / [topAsset].
  static const chromeSize = 48.0;

  /// Native size of [backAsset].
  static const backWidth = 27.0;
  static const backHeight = 27.0;

  /// Native size of [addAsset] / [subtractAsset].
  static const stepIconSize = 25.0;

  /// Native size of [editAsset].
  static const editIconSize = 28.0;

  static const undoAsset = 'assets/images/UI/icons/undo.png';
  static const checkAsset = 'assets/images/UI/icons/check.png';

  /// Native size of [undoAsset].
  static const undoIconWidth = 32.0;
  static const undoIconHeight = 32.0;

  /// Native size of [checkAsset].
  static const checkIconWidth = 29.0;
  static const checkIconHeight = 29.0;

  final IconData? icon;
  final String? iconAsset;
  final VoidCallback? onPressed;
  final String tooltip;
  final Color iconColor;

  /// Minimum hit-area side. Art stays at its intrinsic size inside unless
  /// [scale] is not 1.
  final double size;

  /// Multiplier for chrome and known glyph pixel sizes. Hit area still
  /// respects [size] and [AppTouch.minimum] unless [enforceMinHit] is false.
  final double scale;

  /// When false, hit area follows [size] and scaled chrome only.
  final bool enforceMinHit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = onPressed != null;
    final chrome = CircleIconButton.chromeSize * scale;
    final hit = enforceMinHit
        ? math.max(size, math.max(chrome, AppTouch.minimum))
        : math.max(size, chrome);
    final Widget glyph;
    if (iconAsset != null) {
      final sized = _glyphSize(iconAsset!);
      // Draw the glyph as-is: original pixels, no resampling filter.
      glyph = Image.asset(
        iconAsset!,
        width: sized?.width,
        height: sized?.height,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        excludeFromSemantics: true,
      );
    } else {
      glyph = Icon(
        icon,
        color: enabled ? iconColor : iconColor.withValues(alpha: 0.4),
        size: chrome * 0.5,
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
              width: chrome,
              height: chrome,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          IgnorePointer(
            child: Image.asset(
              CircleIconButton.topAsset,
              width: chrome,
              height: chrome,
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

  Size? _glyphSize(String asset) {
    if (asset == CircleIconButton.backAsset) {
      return Size(
        CircleIconButton.backWidth * scale,
        CircleIconButton.backHeight * scale,
      );
    }
    if (asset == CircleIconButton.addAsset ||
        asset == CircleIconButton.subtractAsset) {
      final side = CircleIconButton.stepIconSize * scale;
      return Size(side, side);
    }
    if (asset == CircleIconButton.editAsset) {
      final side = CircleIconButton.editIconSize * scale;
      return Size(side, side);
    }
    if (asset == CircleIconButton.undoAsset) {
      return Size(
        CircleIconButton.undoIconWidth * scale,
        CircleIconButton.undoIconHeight * scale,
      );
    }
    if (asset == CircleIconButton.checkAsset) {
      return Size(
        CircleIconButton.checkIconWidth * scale,
        CircleIconButton.checkIconHeight * scale,
      );
    }
    return null;
  }
}
