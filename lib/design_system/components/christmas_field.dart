import 'package:flutter/material.dart';

import '../tokens/colors.dart';

/// Christmas backdrop: full-window [bgAsset] over the deep purple fallthrough.
///
/// [AppBackground] mounts this under every route, edge to edge. Header chrome
/// and page content sit above it; they do not inset this layer.
class ChristmasField extends StatelessWidget {
  const ChristmasField({super.key});

  static const bgAsset = 'assets/images/UI/screen/bg.png';

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.christmasBackground,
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
