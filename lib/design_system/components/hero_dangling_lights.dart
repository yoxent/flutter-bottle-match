import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Fairy-light strands for the home hero.
///
/// Strands hang from the top of the screen in an arc: short in the center so
/// they clear the hero icon, longer toward the sides. Ornaments are the PNGs
/// scaled per-strand ([_StrandAnchor.scale] of intrinsic size). A diagonal
/// rainbow tint with an independent breathing glow is an explicit product
/// effect on the ornament layer only.
class HeroDanglingLights extends StatefulWidget {
  const HeroDanglingLights({required this.reducedMotion, super.key});

  final bool reducedMotion;

  static const lineAsset = 'assets/images/UI/screen/Line.png';
  static const lightsAsset = 'assets/images/UI/screen/LineLights.png';
  static const glowAsset = 'assets/images/UI/screen/LineLightsGlow.png';
  static const starAsset = 'assets/images/UI/screen/Star.png';
  static const ballAsset = 'assets/images/UI/screen/ChristmasBall.png';

  /// Intrinsic sizes of the screen décor PNGs (1.0-scale assets).
  static const lightWidth = 8.0;
  static const lightHeight = 24.0;
  static const glowSize = 64.0;
  static const starWidth = 279.0;
  static const starHeight = 266.0;
  static const ballWidth = 100.0;
  static const ballHeight = 118.0;

  /// Cord drawn thinner than the PNG’s intrinsic 2px width.
  static const lineWidth = 1.0;

  /// Soft bloom behind each bulb.
  static const glowOpacity = 0.2;

  /// LineLights at half intrinsic size; glow stays full size.
  static double get bulbDisplayWidth => lightWidth * 0.5;
  static double get bulbDisplayHeight => lightHeight * 0.5;
  static double get glowDisplaySize => glowSize;

  /// Layout box that fits the glow (larger than the bulb).
  static double get lightStackSize => glowDisplaySize;

  /// Shared vertical pitch for every strand (larger than the glow so long
  /// cords hold about two or three lights).
  static const lightStep = 112.0;

  /// Hard cap so a long cord cannot pack more than three bulbs.
  static const maxLightsPerStrand = 3;

  /// Eight strands. The 1st and 8th hang with 1/3 of the ornament off-screen.
  /// [scale] is a fraction of each ornament PNG’s intrinsic size.
  static const _anchors = <_StrandAnchor>[
    _StrandAnchor.leftEdge(star: true, scale: 0.14),
    _StrandAnchor(x: 0.16, star: false, scale: 0.48),
    _StrandAnchor(x: 0.30, star: true, scale: 0.11),
    _StrandAnchor(x: 0.44, star: false, scale: 0.40),
    _StrandAnchor(x: 0.56, star: true, scale: 0.20),
    _StrandAnchor(x: 0.70, star: false, scale: 0.34),
    _StrandAnchor(x: 0.84, star: true, scale: 0.16),
    _StrandAnchor.rightEdge(star: false, scale: 0.52),
  ];

  /// Edge length as a fraction of screen height. Center is shorter.
  static const _edgeLength = 0.42;
  static const _centerLength = 0.12;

  /// Requested ornament tint.
  static const rainbow = <Color>[
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFFFDD835),
    Color(0xFF43A047),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFFE53935),
  ];

  static double _arcLength(double x) {
    final edge = (x - 0.5).abs() * 2;
    return _centerLength + (_edgeLength - _centerLength) * edge * edge;
  }

  @override
  State<HeroDanglingLights> createState() => _HeroDanglingLightsState();
}

class _BreatheParams {
  const _BreatheParams({required this.phase, required this.hz});

  /// Radians; independent start offset.
  final double phase;

  /// Breath cycles per second; independent of other strands.
  final double hz;

  /// 0 = dimmest, 1 = brightest.
  double amount(double seconds) {
    return 0.5 + 0.5 * math.sin(2 * math.pi * hz * seconds + phase);
  }
}

class _HeroDanglingLightsState extends State<HeroDanglingLights>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  var _seconds = 0.0;
  late final List<_BreatheParams> _breathes;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(91);
    _breathes = [
      for (var i = 0; i < HeroDanglingLights._anchors.length; i++)
        _BreatheParams(
          phase: rng.nextDouble() * math.pi * 2,
          hz: 0.18 + rng.nextDouble() * 0.5,
        ),
    ];
    _ticker = createTicker((elapsed) {
      setState(() {
        _seconds = elapsed.inMicroseconds / 1e6;
      });
    });
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant HeroDanglingLights oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  void _syncTicker() {
    final ticker = _ticker;
    if (ticker == null) {
      return;
    }
    if (widget.reducedMotion || _widgetTests) {
      ticker.stop();
      _seconds = 0;
      return;
    }
    if (!ticker.isActive) {
      ticker.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final animate = !widget.reducedMotion && !_widgetTests;
    return IgnorePointer(
      ignoring: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          if (width <= 0 || height <= 0) {
            return const SizedBox.expand();
          }
          return Stack(
            key: const Key('hero-dangling-lights'),
            clipBehavior: Clip.none,
            children: [
              for (final entry in HeroDanglingLights._anchors.asMap().entries)
                Positioned(
                  left: entry.value.strandLeft(width),
                  top: 0,
                  child: _Strand(
                    length:
                        height *
                        HeroDanglingLights._arcLength(entry.value.arcX),
                    star: entry.value.star,
                    scale: entry.value.scale,
                    lightSeed: 17 + entry.key * 31,
                    breathe: animate
                        ? _breathes[entry.key].amount(_seconds)
                        : 0.7,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

enum _StrandEdge { none, left, right }

class _StrandAnchor {
  const _StrandAnchor({
    required this.x,
    required this.star,
    required this.scale,
  }) : edge = _StrandEdge.none;

  const _StrandAnchor.leftEdge({required this.star, required this.scale})
    : x = 0,
      edge = _StrandEdge.left;

  const _StrandAnchor.rightEdge({required this.star, required this.scale})
    : x = 1,
      edge = _StrandEdge.right;

  /// Fraction across the screen for interior strands; unused for edges.
  final double x;
  final _StrandEdge edge;
  final bool star;

  /// Fraction of the ornament PNG’s intrinsic size.
  final double scale;

  /// Horizontal sample used for the hang-length arc (edges stay longest).
  double get arcX => x;

  /// Strand [Positioned.left] so the ornament is centered on [x], or so that
  /// one third of the ornament sits outside the screen on an edge strand.
  double strandLeft(double screenWidth) {
    final ornamentW = _Strand.ornamentWidth(star, scale);
    final strandW = _Strand.strandWidth(star, scale);
    final ornamentInset = (strandW - ornamentW) / 2;
    return switch (edge) {
      _StrandEdge.left => -ornamentW / 3 - ornamentInset,
      _StrandEdge.right => screenWidth - (2 * ornamentW / 3) - ornamentInset,
      _StrandEdge.none => screenWidth * x - strandW / 2,
    };
  }
}

class _Strand extends StatelessWidget {
  const _Strand({
    required this.length,
    required this.star,
    required this.scale,
    required this.lightSeed,
    required this.breathe,
  });

  final double length;
  final bool star;
  final double scale;

  /// Stable per-strand seed for the first-bulb offset only.
  final int lightSeed;

  /// Ornament breath amount, 0..1.
  final double breathe;

  static double ornamentWidth(bool star, double scale) =>
      (star ? HeroDanglingLights.starWidth : HeroDanglingLights.ballWidth) *
      scale;

  static double ornamentHeight(bool star, double scale) =>
      (star ? HeroDanglingLights.starHeight : HeroDanglingLights.ballHeight) *
      scale;

  static double strandWidth(bool star, double scale) =>
      math.max(HeroDanglingLights.lightStackSize, ornamentWidth(star, scale));

  /// Shared [lightStep] for every column; only the start offset varies by seed.
  /// Every strand gets at least one bulb; a later start fits fewer on long cords.
  static List<double> lightTops(double cordHeight, int seed) {
    const step = HeroDanglingLights.lightStep;
    final size = HeroDanglingLights.lightStackSize;
    final random = math.Random(seed);
    if (cordHeight < size) {
      // Short cord: still one bulb, may overhang the ornament slightly.
      return [0.0];
    }
    final tops = <double>[];
    final maxStart = math.min(step, cordHeight - size);
    var y = maxStart <= 0 ? 0.0 : random.nextDouble() * maxStart;
    while (y + size <= cordHeight &&
        tops.length < HeroDanglingLights.maxLightsPerStrand) {
      tops.add(y);
      y += step;
    }
    if (tops.isEmpty) {
      tops.add(0.0);
    }
    return tops;
  }

  @override
  Widget build(BuildContext context) {
    final ornamentH = ornamentHeight(star, scale);
    final ornamentW = ornamentWidth(star, scale);
    final width = strandWidth(star, scale);
    final stackSize = HeroDanglingLights.lightStackSize;
    final glowSize = HeroDanglingLights.glowDisplaySize;
    final bulbW = HeroDanglingLights.bulbDisplayWidth;
    final bulbH = HeroDanglingLights.bulbDisplayHeight;
    // Cord ends at the ornament's top pivot; the ornament hangs below.
    final cordHeight = math.max(0.0, length - ornamentH);
    final lights = lightTops(cordHeight, lightSeed);
    final totalHeight = cordHeight + ornamentH;

    return SizedBox(
      width: width,
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          if (cordHeight > 0)
            Positioned(
              top: 0,
              height: cordHeight,
              child: Opacity(
                // Requested cord opacity.
                opacity: 0.2,
                child: Image.asset(
                  HeroDanglingLights.lineAsset,
                  width: HeroDanglingLights.lineWidth,
                  height: cordHeight,
                  fit: BoxFit.none,
                  alignment: Alignment.topCenter,
                  repeat: ImageRepeat.repeatY,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          for (final top in lights)
            Positioned(
              top: top,
              left: (width - stackSize) / 2,
              width: stackSize,
              height: stackSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: HeroDanglingLights.glowOpacity,
                    child: Image.asset(
                      HeroDanglingLights.glowAsset,
                      width: glowSize,
                      height: glowSize,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Image.asset(
                    HeroDanglingLights.lightsAsset,
                    width: bulbW,
                    height: bulbH,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ],
              ),
            ),
          Positioned(
            top: cordHeight,
            left: (width - ornamentW) / 2,
            width: ornamentW,
            height: ornamentH,
            child: _RainbowOrnament(
              star: star,
              width: ornamentW,
              height: ornamentH,
              breathe: breathe,
            ),
          ),
        ],
      ),
    );
  }
}

class _RainbowOrnament extends StatelessWidget {
  const _RainbowOrnament({
    required this.star,
    required this.width,
    required this.height,
    required this.breathe,
  });

  final bool star;
  final double width;
  final double height;

  /// Independent breath amount, 0..1.
  final double breathe;

  @override
  Widget build(BuildContext context) {
    const gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: HeroDanglingLights.rainbow,
      tileMode: TileMode.clamp,
    );

    // Static rainbow tint; brightness breathes per strand.
    return Opacity(
      opacity: 0.45 + 0.55 * breathe,
      child: ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => gradient.createShader(bounds),
        child: Image.asset(
          star ? HeroDanglingLights.starAsset : HeroDanglingLights.ballAsset,
          width: width,
          height: height,
          alignment: Alignment.topCenter,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Continuous breath never settles, so widget tests keep ornaments still.
bool get _widgetTests {
  return WidgetsBinding.instance.runtimeType.toString().contains(
    'TestWidgetsFlutterBinding',
  );
}
