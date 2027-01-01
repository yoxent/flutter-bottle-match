import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Full-bleed navigation backdrop. Ignores the padded game column.
///
/// Draws [asset] at its intrinsic size. When the bar is wider than one tile,
/// copies sit side by side (A | B | C) with B centered; A and C may clip.
class NavHeaderBackdrop extends StatelessWidget {
  const NavHeaderBackdrop({super.key});

  static const asset = 'assets/images/UI/screen/header.png';

  /// Native size of [asset].
  static const tileWidth = 390.0;
  static const tileHeight = 108.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        ignoring: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width <= 0) {
              return const SizedBox(height: tileHeight);
            }

            final count = math.max(1, (width / tileWidth).ceil());
            // Prefer odd count so a tile can sit on the center.
            final tiles = count.isEven ? count + 1 : count;
            final total = tiles * tileWidth;
            final origin = (width - total) / 2;

            return SizedBox(
              key: const Key('nav-header-backdrop'),
              width: width,
              height: tileHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (var index = 0; index < tiles; index++)
                    Positioned(
                      left: origin + index * tileWidth,
                      top: 0,
                      width: tileWidth,
                      height: tileHeight,
                      child: Image.asset(
                        asset,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
