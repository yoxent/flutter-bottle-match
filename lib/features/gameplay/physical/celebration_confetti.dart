import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design_system/tokens/colors.dart';

/// Speck confetti used on round-win / champion celebrations.
///
/// When [rainThrough] is true, flakes fall from above the top edge down through
/// most of the height (champion). Otherwise they settle in the upper band
/// (legacy round-win burst).
class CelebrationConfetti extends StatefulWidget {
  const CelebrationConfetti({
    required this.seed,
    required this.reducedMotion,
    this.rainThrough = false,
    super.key,
  });

  final int seed;
  final bool reducedMotion;
  final bool rainThrough;

  @override
  State<CelebrationConfetti> createState() => _CelebrationConfettiState();
}

class _CelebrationConfettiState extends State<CelebrationConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Speck> _specks;

  @override
  void initState() {
    super.initState();
    _specks = _specksFor(widget.seed, rainThrough: widget.rainThrough);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.rainThrough ? 2200 : 1400),
    );
    if (widget.reducedMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CelebrationConfetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion) {
      _controller.value = 1;
    } else if (oldWidget.reducedMotion) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              specks: _specks,
              progress: _controller.value,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _Speck {
  const _Speck({
    required this.x,
    required this.y,
    required this.size,
    required this.turn,
    required this.color,
    required this.delay,
    required this.wide,
  });

  final double x;
  final double y;
  final double size;
  final double turn;
  final Color color;
  final double delay;
  final bool wide;
}

List<_Speck> _specksFor(int seed, {required bool rainThrough}) {
  final random = math.Random(seed);
  const colors = <Color>[
    AppColors.yellow,
    AppColors.hotPink,
    AppColors.cyan,
    AppColors.lime,
    AppColors.cream,
    AppColors.electricBlue,
  ];
  final count = rainThrough ? 36 : 26;
  return [
    for (var index = 0; index < count; index++)
      _Speck(
        x: 0.06 + random.nextDouble() * 0.88,
        y: rainThrough
            ? 0.35 + random.nextDouble() * 0.6
            : 0.04 + random.nextDouble() * 0.4,
        size: 6 + random.nextDouble() * 8,
        turn: random.nextDouble() * math.pi,
        color: colors[random.nextInt(colors.length)],
        delay: random.nextDouble() * (rainThrough ? 0.45 : 0.3),
        wide: random.nextBool(),
      ),
  ];
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.specks, required this.progress});

  final List<_Speck> specks;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const hold = 0.68;
    final fade = progress <= hold
        ? 1.0
        : ((1 - progress) / (1 - hold)).clamp(0.0, 1.0);
    if (fade == 0) {
      return;
    }
    final motion = (progress / hold).clamp(0.0, 1.0);
    for (final speck in specks) {
      final span = (1 - speck.delay).clamp(0.01, 1.0);
      final raw = ((motion - speck.delay) / span).clamp(0.0, 1.0);
      final t = Curves.easeOut.transform(raw);
      canvas.save();
      canvas.translate(
        speck.x * size.width,
        _lerp(-36, speck.y * size.height, t),
      );
      canvas.rotate(speck.turn + (1 - t) * 1.4);
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: speck.wide ? speck.size * 1.7 : speck.size * 0.65,
        height: speck.size,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        Paint()..color = speck.color.withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;
