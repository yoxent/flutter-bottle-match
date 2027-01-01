import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../board/bottle_faces.dart';
import 'setup_draft.dart';
import 'start_match_flow.dart';

/// Opt-out tutorial shown once unless the player chooses don't show again.
///
/// Christmas layout follows Figma `624:5940` (How to play / During match).
class HowToPlayScreen extends ConsumerStatefulWidget {
  const HowToPlayScreen({
    required this.initial,
    this.replaceMatchId,
    this.viewOnly = false,
    super.key,
  });

  final SetupDraft initial;
  final String? replaceMatchId;

  /// When true (pause → howto), Got it only pops — does not start a match.
  final bool viewOnly;

  @override
  ConsumerState<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends ConsumerState<HowToPlayScreen>
    with SingleTickerProviderStateMixin {
  var _dontShowAgain = false;
  var _starting = false;
  String? _error;

  late final AnimationController _entrance;
  late final Animation<double> _illustration;
  late final Animation<double> _ruleEarly;
  late final Animation<double> _ruleLate;

  static const _steps = <(String, String)>[
    (
      'Arrange the bottles',
      'Drag and drop, or tap two bottles, to swap their positions.',
    ),
    (
      'Check your arrangement',
      'One valid Check uses your turn. See how many positions match, then pass the phone.',
    ),
    (
      'Win the round',
      'Match the whole hidden order to earn 1 round win. The round ends immediately.',
    ),
    (
      'Win the match',
      'First to the chosen round-win target wins. Turn order is shuffled every round.',
    ),
  ];

  /// Figma Motion cubic on `624:5940` entrance tracks.
  static const _entranceCurve = Cubic(0.28, 0, 0.18, 1);

  @override
  void initState() {
    super.initState();
    // Figma timeline is 2s; active entrance ends ~0.385s — compress to 400ms.
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _illustration = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.78, curve: _entranceCurve),
    );
    _ruleEarly = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.13, 0.87, curve: _entranceCurve),
    );
    _ruleLate = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.26, 1.0, curve: _entranceCurve),
    );
    _applyMotionPreference();
  }

  bool get _reducedMotion {
    return ref
        .read(settingsControllerProvider)
        .maybeWhen(data: (value) => value.reducedMotion, orElse: () => true);
  }

  void _applyMotionPreference() {
    if (_reducedMotion) {
      _entrance.value = 1;
      return;
    }
    if (_entrance.value == 0 && !_entrance.isAnimating) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsControllerProvider, (previous, next) {
      final prevReduced = previous?.maybeWhen(
        data: (value) => value.reducedMotion,
        orElse: () => true,
      );
      final nextReduced = next.maybeWhen(
        data: (value) => value.reducedMotion,
        orElse: () => true,
      );
      if (prevReduced != nextReduced) {
        _applyMotionPreference();
      }
    });

    return GamePage(
      title: 'How to play',
      showBack: true,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null) ...[
            Text(_error!, style: AppTypography.body),
            const SizedBox(height: AppSpacing.sm),
          ],
          Align(
            child: PrimaryButton(
              key: const Key('got-it'),
              label: _starting ? 'Starting' : 'Got it',
              onPressed: _starting ? null : _gotIt,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _DontShowAgain(
            value: _dontShowAgain,
            onChanged: (value) => setState(() => _dontShowAgain = value),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StaggeredEntrance(
              animation: _illustration,
              translateBegin: 36,
              child: const _HeroShelf(),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (var index = 0; index < _steps.length; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.lg),
              _StaggeredEntrance(
                animation: index < 2 ? _ruleEarly : _ruleLate,
                translateBegin: 20,
                child: _StepRow(
                  number: index + 1,
                  title: _steps[index].$1,
                  body: _steps[index].$2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _gotIt() async {
    if (_dontShowAgain) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setHideHowToPlay(true);
    }
    if (!mounted) {
      return;
    }
    if (widget.viewOnly) {
      context.pop();
      return;
    }
    await startMatchFromDraft(
      context: context,
      ref: ref,
      draft: widget.initial,
      replaceMatchId: widget.replaceMatchId,
      onStarting: (starting) {
        if (mounted) {
          setState(() => _starting = starting);
        }
      },
      onError: (message) {
        if (mounted) {
          setState(() => _error = message);
        }
      },
    );
  }
}

/// Figma Illustration / Bottle arrangement (`624:5950`).
///
/// Rack artwork is [Rack_01_v2] at intrinsic 360×118; bottles sit on top at
/// the Figma 68×102 slot size with the design overlap.
class _HeroShelf extends StatelessWidget {
  const _HeroShelf();

  static const _rackAsset = 'assets/images/racks/Rack_01_v2.png';
  static const _rackWidth = 360.0;
  static const _rackHeight = 118.0;
  static const _frameWidth = 342.0;
  static const _frameHeight = 112.0;
  static const _bottleWidth = 68.0;
  static const _bottleHeight = 102.0;
  static const _bottleOverlap = 14.623656272888184;
  static const _firstBottleLeft = 30.247312545776367;

  /// Figma bottle order: Yellow Star → Cyan Cat → Green Leaf → Purple Moon →
  /// Pink Heart.
  static const _bottleIndexes = <int>[1, 2, 3, 4, 0];

  @override
  Widget build(BuildContext context) {
    final step = _bottleWidth - _bottleOverlap;
    return Center(
      child: SizedBox(
        width: _frameWidth,
        height: _frameHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (_frameWidth - _rackWidth) / 2,
              top: 0,
              width: _rackWidth,
              height: _rackHeight,
              child: IgnorePointer(
                child: Image.asset(
                  _rackAsset,
                  width: _rackWidth,
                  height: _rackHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            for (var i = 0; i < _bottleIndexes.length; i++)
              Positioned(
                left: _firstBottleLeft + step * i,
                top: 0,
                width: _bottleWidth,
                height: _bottleHeight,
                child: IgnorePointer(
                  child: Image.asset(
                    bottleFaceFor(_bottleIndexes[i]).asset,
                    width: _bottleWidth,
                    height: _bottleHeight,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.body,
  });

  static const _badgeAsset = 'assets/images/figma/number-badge.png';
  static const _badgeSize = 32.0;
  static const _numberStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: Colors.white,
  );

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _badgeSize,
          height: _badgeSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Image.asset(
                  _badgeAsset,
                  width: _badgeSize,
                  height: _badgeSize,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Text(
                '$number',
                textAlign: TextAlign.center,
                style: _numberStyle,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.crewPlayerName),
              Text(
                body,
                style: AppTypography.crewPlayerSeat.copyWith(
                  color: AppColors.figmaCaption,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Figma Don’t show again row (`624:5977`).
class _DontShowAgain extends StatelessWidget {
  const _DontShowAgain({required this.value, required this.onChanged});

  static const _boxSize = 22.0;
  static const _radius = 6.0;
  static const _uncheckedFill = Color(0xFF2B144D);
  static const _uncheckedStroke = Color(0xFFCFABFC);
  static const _checkedFill = Color(0xFFFFD750);
  static const _checkedStroke = Color(0xFFFFF0A1);
  static const _checkStroke = Color(0xFF3A1856);
  static const _labelColor = Color(0xFFF2E8FF);
  static const _labelStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 1.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: _labelColor,
  );

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('dont-show-again'),
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(_radius),
      child: SizedBox(
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              checked: value,
              label: "Don't show again",
              child: CustomPaint(
                size: const Size(_boxSize, _boxSize),
                painter: _CheckboxPainter(checked: value),
              ),
            ),
            const SizedBox(width: 10),
            Text("Don't show again", style: _labelStyle),
          ],
        ),
      ),
    );
  }
}

class _CheckboxPainter extends CustomPainter {
  const _CheckboxPainter({required this.checked});

  final bool checked;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(_DontShowAgain._radius),
    );
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = checked
          ? _DontShowAgain._checkedFill
          : _DontShowAgain._uncheckedFill;
    canvas.drawRRect(rect, fill);

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = checked
          ? _DontShowAgain._checkedStroke
          : _DontShowAgain._uncheckedStroke;
    canvas.drawRRect(rect.deflate(0.75), stroke);

    if (!checked) {
      return;
    }
    final check = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _DontShowAgain._checkStroke;
    final path = Path()
      ..moveTo(size.width * 0.26, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.68)
      ..lineTo(size.width * 0.74, size.height * 0.34);
    canvas.drawPath(path, check);
  }

  @override
  bool shouldRepaint(covariant _CheckboxPainter oldDelegate) {
    return oldDelegate.checked != checked;
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.animation,
    required this.translateBegin,
    required this.child,
  });

  final Animation<double> animation;
  final double translateBegin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, translateBegin * (1 - t)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
