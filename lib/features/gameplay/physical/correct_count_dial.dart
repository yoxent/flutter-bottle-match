import 'package:flutter/material.dart';

/// Shows how many bottles were guessed correctly on the digital play dial.
class CorrectCountDial extends StatefulWidget {
  const CorrectCountDial({
    required this.targetCount,
    required this.animate,
    required this.reducedMotion,
    this.onRevealComplete,
    this.initialCount = 0,
    super.key,
  });

  final int initialCount;
  final int targetCount;
  final bool animate;
  final bool reducedMotion;
  final VoidCallback? onRevealComplete;

  @override
  State<CorrectCountDial> createState() => _CorrectCountDialState();
}

class _CorrectCountDialState extends State<CorrectCountDial> {
  static const _baseAsset = 'assets/images/figma/segments/segment-base.png';
  static const _shineAsset = 'assets/images/figma/segments/segment-shine.png';
  static const _baseWidth = 134.0;
  static const _baseHeight = 138.0;
  static const _overlaySize = 128.0;
  static const _fadeDuration = Duration(milliseconds: 160);
  static const _stepDelay = Duration(milliseconds: 100);

  static String _glintAsset(int index) =>
      'assets/images/figma/segments/segment-glint-${index.toString().padLeft(2, '0')}.png';

  int _displayed = 0;
  final List<double> _glintOpacity = List<double>.filled(10, 0);
  bool _revealing = false;
  int _revealGeneration = 0;

  bool get isRevealing => _revealing;

  @override
  void initState() {
    super.initState();
    _displayed = widget.initialCount;
    _syncGlintsToCount(widget.initialCount);
    WidgetsBinding.instance.addPostFrameCallback((_) => _runReveal());
  }

  @override
  void didUpdateWidget(CorrectCountDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetCount != widget.targetCount ||
        oldWidget.initialCount != widget.initialCount ||
        oldWidget.animate != widget.animate ||
        oldWidget.reducedMotion != widget.reducedMotion) {
      _revealGeneration++;
      _displayed = widget.initialCount;
      _syncGlintsToCount(widget.initialCount);
      WidgetsBinding.instance.addPostFrameCallback((_) => _runReveal());
    }
  }

  @override
  void dispose() {
    _revealGeneration++;
    super.dispose();
  }

  void _syncGlintsToCount(int count) {
    for (var i = 0; i < 10; i++) {
      _glintOpacity[i] = i < count ? 1 : 0;
    }
  }

  Future<void> _runReveal() async {
    final generation = _revealGeneration;
    final target = widget.targetCount.clamp(0, 10);
    final initial = widget.initialCount.clamp(0, 10);

    if (!widget.animate || widget.reducedMotion) {
      if (!mounted || generation != _revealGeneration) {
        return;
      }
      setState(() {
        _displayed = target;
        _syncGlintsToCount(target);
        _revealing = false;
      });
      widget.onRevealComplete?.call();
      return;
    }

    _revealing = true;

    if (target > initial) {
      for (var d = initial + 1; d <= target; d++) {
        if (!mounted || generation != _revealGeneration) {
          return;
        }
        setState(() => _glintOpacity[d - 1] = 1);
        await Future<void>.delayed(_fadeDuration);
        if (!mounted || generation != _revealGeneration) {
          return;
        }
        setState(() => _displayed = d);
        if (d < target) {
          await Future<void>.delayed(_stepDelay);
        }
      }
    } else if (target < initial) {
      for (var d = initial; d > target; d--) {
        if (!mounted || generation != _revealGeneration) {
          return;
        }
        setState(() => _glintOpacity[d - 1] = 0);
        await Future<void>.delayed(_fadeDuration);
        if (!mounted || generation != _revealGeneration) {
          return;
        }
        setState(() => _displayed = d - 1);
        if (d - 1 > target) {
          await Future<void>.delayed(_stepDelay);
        }
      }
    } else {
      if (mounted && generation == _revealGeneration) {
        setState(() => _displayed = target);
      }
    }

    if (!mounted || generation != _revealGeneration) {
      return;
    }
    setState(() => _revealing = false);
    widget.onRevealComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _baseWidth,
      height: _baseHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            _baseAsset,
            width: _baseWidth,
            height: _baseHeight,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
          Text(
            '$_displayed',
            key: const Key('correct-count-value'),
            style: const TextStyle(
              fontFamily: 'Baloo2',
              fontWeight: FontWeight.w800,
              fontSize: 32,
              height: 1,
              color: Color(0xFF2B1F1F),
            ),
          ),
          Image.asset(
            _shineAsset,
            width: _overlaySize,
            height: _overlaySize,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
          for (var i = 1; i <= 10; i++)
            AnimatedOpacity(
              key: Key('segment-glint-$i'),
              opacity: _glintOpacity[i - 1],
              duration: _fadeDuration,
              child: Image.asset(
                _glintAsset(i),
                width: _overlaySize,
                height: _overlaySize,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    );
  }
}
