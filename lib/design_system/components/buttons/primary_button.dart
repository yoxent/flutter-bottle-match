import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/audio/button_press.dart';
import '../../tokens/typography.dart';
import 'press_motion.dart';

/// Primary CTA on [asset] at the PNG’s intrinsic size.
///
/// Label uses [AppTypography.primaryButton]. Press motion comes from
/// [PressMotion].
class PrimaryButton extends ConsumerWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.semanticsLabel,
    super.key,
  });

  static const asset = 'assets/images/UI/buttons/primary-button.png';

  /// Native size of [asset].
  static const width = 342.0;
  static const height = 65.0;

  final String label;
  final VoidCallback? onPressed;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = onPressed != null;
    final face = SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Image.asset(
              asset,
              width: width,
              height: height,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          IgnorePointer(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.primaryButton.copyWith(
                color: enabled
                    ? AppTypography.primaryButton.color
                    : AppTypography.primaryButton.color?.withValues(alpha: 0.4),
              ),
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel ?? label,
      excludeSemantics: true,
      child: buttonTap(
        ref,
        onPressed: onPressed,
        child: PressMotion(onPressed: onPressed, extent: height, child: face),
      ),
    );
  }
}
