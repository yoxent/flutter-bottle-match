import 'package:flutter/material.dart';

/// `assets/images/UI/screen/panels/panel-small.png` face + blur bleed.
abstract final class PanelSmall {
  static const asset = 'assets/images/UI/screen/panels/panel-small.png';

  /// Face size (blur excluded).
  static const faceWidth = 342.0;
  static const faceHeight = 84.0;

  /// Intrinsic PNG including blur (378×112).
  static const imageWidth = 378.0;
  static const imageHeight = 112.0;
  static const bleedX = (imageWidth - faceWidth) / 2;
  static const bleedTop = 4.0;
  static const bleedBottom = imageHeight - faceHeight - bleedTop;
}

/// Settings volume cartridge: `panel-recap.png` face + blur bleed.
abstract final class PanelRecap {
  static const asset = 'assets/images/UI/screen/panels/panel-recap.png';

  /// Face size (blur excluded).
  static const faceWidth = 342.0;
  static const faceHeight = 190.0;

  /// Intrinsic PNG including blur (378×221).
  static const imageWidth = 378.0;
  static const imageHeight = 221.0;
  static const bleedX = (imageWidth - faceWidth) / 2;
  static const bleedTop = 4.0;
  static const bleedBottom = imageHeight - faceHeight - bleedTop;
}

/// Round-wins chip: `panel-score.png` face + side blur bleed (Figma 106×64).
abstract final class PanelScore {
  static const asset = 'assets/images/UI/screen/panels/panel-score.png';

  static const faceWidth = 106.0;
  static const faceHeight = 64.0;

  /// Intrinsic PNG including blur (142×64).
  static const imageWidth = 142.0;
  static const imageHeight = 64.0;
  static const bleedX = (imageWidth - faceWidth) / 2;
}

/// Layout footprint is the 342×84 face; blur paints via [OverflowBox].
class PanelSmallShell extends StatelessWidget {
  const PanelSmallShell({
    required this.child,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: PanelSmall.faceWidth,
      height: PanelSmall.faceHeight,
      child: OverflowBox(
        alignment: Alignment.center,
        minWidth: PanelSmall.imageWidth,
        maxWidth: PanelSmall.imageWidth,
        minHeight: PanelSmall.imageHeight,
        maxHeight: PanelSmall.imageHeight,
        child: SizedBox(
          width: PanelSmall.imageWidth,
          height: PanelSmall.imageHeight,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              IgnorePointer(
                child: Image.asset(
                  PanelSmall.asset,
                  width: PanelSmall.imageWidth,
                  height: PanelSmall.imageHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  PanelSmall.bleedX,
                  PanelSmall.bleedTop,
                  PanelSmall.bleedX,
                  PanelSmall.bleedBottom,
                ).add(contentPadding),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Layout footprint is the 106×64 face; side blur paints via [OverflowBox].
class PanelScoreShell extends StatelessWidget {
  const PanelScoreShell({
    required this.child,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: PanelScore.faceWidth,
      height: PanelScore.faceHeight,
      child: OverflowBox(
        alignment: Alignment.center,
        minWidth: PanelScore.imageWidth,
        maxWidth: PanelScore.imageWidth,
        minHeight: PanelScore.imageHeight,
        maxHeight: PanelScore.imageHeight,
        child: SizedBox(
          width: PanelScore.imageWidth,
          height: PanelScore.imageHeight,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              IgnorePointer(
                child: Image.asset(
                  PanelScore.asset,
                  width: PanelScore.imageWidth,
                  height: PanelScore.imageHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PanelScore.bleedX,
                ).add(contentPadding),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
