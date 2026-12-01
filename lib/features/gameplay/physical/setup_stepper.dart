import 'package:flutter/material.dart';

import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/tokens/typography.dart';

/// Small panel with − / value / + using circle chrome at [scale].
class SetupStepper extends StatelessWidget {
  const SetupStepper({
    required this.value,
    required this.fewerLabel,
    required this.moreLabel,
    required this.onFewer,
    required this.onMore,
    this.panelAsset = defaultPanelAsset,
    this.panelWidth = defaultPanelWidth,
    this.panelHeight = defaultPanelHeight,
    this.scale = 0.6,
    this.fewerKey,
    this.moreKey,
    super.key,
  });

  static const defaultPanelAsset =
      'assets/images/UI/screen/panels/panel-small.png';
  static const defaultPanelWidth = 342.0;
  static const defaultPanelHeight = 84.0;

  final int value;
  final String fewerLabel;
  final String moreLabel;
  final VoidCallback? onFewer;
  final VoidCallback? onMore;
  final String panelAsset;
  final double panelWidth;
  final double panelHeight;
  final double scale;
  final Key? fewerKey;
  final Key? moreKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$value',
      child: SizedBox(
        width: panelWidth,
        height: panelHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              child: Image.asset(
                panelAsset,
                width: panelWidth,
                height: panelHeight,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleIconButton(
                  key: fewerKey,
                  tooltip: fewerLabel,
                  iconAsset: CircleIconButton.subtractAsset,
                  scale: scale,
                  onPressed: onFewer,
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: AppTypography.headline,
                  ),
                ),
                CircleIconButton(
                  key: moreKey,
                  tooltip: moreLabel,
                  iconAsset: CircleIconButton.addAsset,
                  scale: scale,
                  onPressed: onMore,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
