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
