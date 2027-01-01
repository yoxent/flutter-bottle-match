import 'package:flutter/material.dart';

import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/panel_small.dart';
import '../../../design_system/tokens/typography.dart';

/// Small panel with − / value / + using circle chrome at [scale].
class SetupStepper extends StatelessWidget {
  const SetupStepper({
    required this.value,
    required this.fewerLabel,
    required this.moreLabel,
    required this.onFewer,
    required this.onMore,
    this.scale = 0.6,
    this.fewerKey,
    this.moreKey,
    super.key,
  });

  static const defaultPanelAsset = PanelSmall.asset;
  static const defaultPanelWidth = PanelSmall.faceWidth;
  static const defaultPanelHeight = PanelSmall.faceHeight;

  final int value;
  final String fewerLabel;
  final String moreLabel;
  final VoidCallback? onFewer;
  final VoidCallback? onMore;
  final double scale;
  final Key? fewerKey;
  final Key? moreKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$value',
      child: PanelSmallShell(
        child: Row(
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
      ),
    );
  }
}
