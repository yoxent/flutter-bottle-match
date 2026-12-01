import 'package:flutter/material.dart';

import '../tokens/colors.dart';

/// Figma-theme backdrop: full-window [bgAsset] over the deep purple fallthrough.
///
/// Same mount pattern as [ChristmasField].
class FigmaField extends StatelessWidget {
  const FigmaField({super.key});

  static const bgAsset = 'assets/images/figma/bg.png';

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.figmaBackground,
          image: DecorationImage(
            image: AssetImage(bgAsset),
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
