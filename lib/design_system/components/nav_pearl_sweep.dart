import 'package:flutter/material.dart';

/// Full-bleed pearl string over the bottom edge of the nav header.
///
/// Ignores the padded game column: spans the screen width. Always three
/// copies side by side — A | B | C — with B centered. A and C may clip.
/// Painted above [NavHeaderBackdrop] so the header does not cover it.
class NavPearlSweep extends StatelessWidget {
  const NavPearlSweep({super.key});

  static const asset = 'assets/images/UI/screen/Pearl sweep.png';

  /// Native size of [asset] (landscape, drawn at 0°).
  static const tileWidth = 390.0;
  static const tileHeight = 41.0;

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

            final bLeft = (width - tileWidth) / 2;
            final aLeft = bLeft - tileWidth;
            final cLeft = bLeft + tileWidth;

            return SizedBox(
              key: const Key('nav-pearl-sweep'),
              width: width,
              height: tileHeight,
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  _tile(left: aLeft),
                  _tile(left: bLeft),
                  _tile(left: cLeft),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _tile({required double left}) {
    return Positioned(
      left: left,
      top: 0,
      width: tileWidth,
      height: tileHeight,
      child: Image.asset(
        asset,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}
