import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Figma Pearl Sweep header face from UI template `643:16425`.
///
/// Drawn from the template SVG path (not a phone-frame raster). Width stretches
/// like Figma `preserveAspectRatio="none"`; height stays [tileHeight].
class FigmaNavHeader extends StatelessWidget {
  const FigmaNavHeader({super.key});

  /// Native artboard height of the full-width header SVG.
  static const tileHeight = 108.0;

  /// Template surface visual height (header + pearl overlap region).
  static const surfaceHeight = 118.0;

  /// Pearl garland top within the 390×118 surface (template `y=86`).
  static const pearlTop = 86.0;

  /// Header controls row: `py=17` inside the template header frame.
  static const controlsPaddingTop = 17.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        ignoring: true,
        child: SizedBox(
          key: const Key('figma-nav-header'),
          width: double.infinity,
          height: tileHeight,
          child: const CustomPaint(painter: _FigmaHeaderFacePainter()),
        ),
      ),
    );
  }
}

/// Pearl strip from transparent template SVG (`pearl-garland.svg`).
class FigmaPearlSweep extends StatelessWidget {
  const FigmaPearlSweep({super.key});

  static const asset = 'assets/images/figma/pearl-garland.svg';

  /// Native size of [asset] viewBox.
  static const tileWidth = 390.14;
  static const tileHeight = 40.4192;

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
              key: const Key('figma-pearl-sweep'),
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

  Widget _tile({required double left}) {
    return Positioned(
      left: left,
      top: 0,
      width: tileWidth,
      height: tileHeight,
      child: SvgPicture.asset(
        asset,
        width: tileWidth,
        height: tileHeight,
        fit: BoxFit.fill,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Paths/gradients from `assets/images/figma/header-border.svg` (template).
class _FigmaHeaderFacePainter extends CustomPainter {
  const _FigmaHeaderFacePainter();

  static const _artWidth = 390.0;
  static const _artHeight = 108.0;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _artWidth;
    final sy = size.height / _artHeight;
    canvas
      ..save()
      ..scale(sx, sy);

    final border = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 89)
      ..cubicTo(270, 109, 120, 109, 0, 89)
      ..close();
    final face = Path()
      ..moveTo(0, 0)
      ..lineTo(390, 0)
      ..lineTo(390, 83.8654)
      ..cubicTo(270, 102.712, 120, 102.712, 0, 83.8654)
      ..close();

    // Soft drop under the lilac rim (SVG filter offset dy=4).
    canvas.drawPath(
      border.shift(const Offset(0, 4)),
      Paint()..color = const Color(0x99090512),
    );

    final borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB397E5), Color(0xFFEFDDFF), Color(0xFFB397E5)],
        stops: [0, 0.9, 1],
      ).createShader(const Rect.fromLTWH(0, 0, 390, 104));
    canvas.drawPath(border, borderPaint);

    final facePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2D0D67), Color(0xFF190A38)],
      ).createShader(const Rect.fromLTWH(0, 0, 390, 98));
    canvas.drawPath(face, facePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
