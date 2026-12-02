import 'package:flutter/material.dart';

import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/match_phase.dart';
import '../../../domain/models/match_snapshot.dart';
import 'match_copy.dart';
import 'player_faces.dart';

/// Christmas round winner (Figma `513:13717`).
///
/// Shown after a solving check once the inline reveal is dismissed, while the
/// match still has rounds left. Bubble and the champion screen stay on the
/// previous celebration.
bool showsFigmaRoundWin(MatchSnapshot? snapshot, BackgroundTheme theme) {
  return theme == BackgroundTheme.christmas &&
      snapshot != null &&
      snapshot.judgesGuesses &&
      snapshot.phase == MatchPhase.roundResult &&
      snapshot.board?.practice != true;
}

class FigmaRoundWinView extends StatefulWidget {
  const FigmaRoundWinView({
    required this.snapshot,
    required this.reducedMotion,
    required this.onSettings,
    this.error,
    this.note,
    this.onNextRound,
    this.onEndUnfinished,
    super.key,
  });

  final MatchSnapshot snapshot;
  final bool reducedMotion;
  final String? error;
  final String? note;
  final VoidCallback? onNextRound;
  final VoidCallback? onEndUnfinished;
  final VoidCallback onSettings;

  @override
  State<FigmaRoundWinView> createState() => _FigmaRoundWinViewState();
}

class _FigmaRoundWinViewState extends State<FigmaRoundWinView>
    with SingleTickerProviderStateMixin {
  static const _entrance = Duration(milliseconds: 380);
  static const _titleEnd = 300 / 380;
  static const _heroStart = 50 / 380;
  static const _heroEnd = 355 / 380;
  static const _copyStart = 100 / 380;

  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: _entrance);
    if (widget.reducedMotion) {
      _motion.value = 1;
    } else {
      _motion.forward();
    }
  }

  @override
  void didUpdateWidget(covariant FigmaRoundWinView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion && _motion.value != 1) {
      _motion.value = 1;
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final winnerId = latestWinnerId(snapshot);
    final winnerName = visibleName(snapshot.roster, winnerId);
    final order = snapshot.roundOrder.isEmpty
        ? [for (final player in snapshot.roster) player.id]
        : snapshot.roundOrder;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            GamePage.bleedContentTop,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: PrimaryButton.width),
            child: Column(
              children: [
                _Header(
                  title: 'ROUND COMPLETE',
                  subtitle: roundWinnerGoalLine(snapshot),
                  onSettings: widget.onSettings,
                ),
                const Spacer(flex: 1),
                Expanded(
                  flex: 8,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            children: [
                              _Hero(
                                motion: _motion,
                                winnerName: winnerName,
                                mascotAsset: _winnerMascotAsset(snapshot),
                              ),
                              const SizedBox(height: 14),
                              _Rise(
                                motion: _motion,
                                start: _copyStart,
                                end: 1,
                                dy: 18,
                                child: _ScoreRow(
                                  snapshot: snapshot,
                                  order: order,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Spacer(flex: 1),
                if (widget.error != null) ...[
                  Text(
                    widget.error!,
                    textAlign: TextAlign.center,
                    style: _FigmaRoundWinText.note.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                if (widget.onNextRound != null)
                  PrimaryButton(
                    key: const Key('next-round'),
                    label: 'Next round',
                    onPressed: widget.onNextRound,
                  )
                else if (widget.onEndUnfinished != null)
                  PrimaryButton(
                    key: const Key('end-unfinished'),
                    label: 'End unfinished match',
                    onPressed: widget.onEndUnfinished,
                  ),
                if (widget.note != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    widget.note!,
                    textAlign: TextAlign.center,
                    style: _FigmaRoundWinText.note,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onSettings,
  });

  final String title;
  final String subtitle;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CircleIconButton.chromeSize,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _FigmaRoundWinText.headerTitle,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _FigmaRoundWinText.headerSubtitle,
                ),
              ],
            ),
          ),
          CircleIconButton(
            key: const Key('round-win-settings'),
            tooltip: 'Settings',
            iconAsset: CircleIconButton.settingsAsset,
            onPressed: onSettings,
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.motion,
    required this.winnerName,
    required this.mascotAsset,
  });

  final Animation<double> motion;
  final String winnerName;
  final String mascotAsset;

  static const _height = 447.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      width: PrimaryButton.width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _Rise(
              motion: motion,
              start: 0,
              end: _FigmaRoundWinViewState._titleEnd,
              dy: 36,
              child: const Text(
                'Round winner!',
                textAlign: TextAlign.center,
                style: _FigmaRoundWinText.headline,
              ),
            ),
          ),
          Positioned(
            top: 33,
            left: 0,
            right: 0,
            child: _Rise(
              motion: motion,
              start: _FigmaRoundWinViewState._heroStart,
              end: _FigmaRoundWinViewState._heroEnd,
              dy: 36,
              child: SizedBox(
                height: 405.375,
                child: Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned(top: 244, child: _GoldPedestal()),
                    const Positioned(top: 0, child: _CelebrationHalo()),
                    Positioned(
                      top: 30,
                      child: Image.asset(
                        mascotAsset,
                        width: 226,
                        height: 247.3,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned(
                      top: 275,
                      child: _WinnerRibbon(name: winnerName),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 423,
            left: 0,
            right: 0,
            child: _Rise(
              motion: motion,
              start: _FigmaRoundWinViewState._copyStart,
              end: 1,
              dy: 18,
              child: const Text(
                'Perfect match!  +1 round win',
                textAlign: TextAlign.center,
                style: _FigmaRoundWinText.perfect,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationHalo extends StatelessWidget {
  const _CelebrationHalo();

  @override
  Widget build(BuildContext context) {
    return const Opacity(
      opacity: 0.25,
      child: Image(
        image: AssetImage('assets/images/figma/spotlight-shown.png'),
        width: 320,
        height: 320,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _WinnerRibbon extends StatelessWidget {
  const _WinnerRibbon({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 298,
      height: 130.375,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const CustomPaint(
            size: Size(298, 130.375),
            painter: _RibbonPainter(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: _FigmaRoundWinText.winnerName,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldPedestal extends StatelessWidget {
  const _GoldPedestal();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(214, 114.133),
      painter: _PedestalPainter(),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.snapshot, required this.order});

  final MatchSnapshot snapshot;
  final List<String> order;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('round-win-standings'),
      children: [
        const Text(
          'ROUND WINS',
          textAlign: TextAlign.center,
          style: _FigmaRoundWinText.winsLabel,
        ),
        const SizedBox(height: AppSpacing.xs),
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Row(
              children: [
                for (var index = 0; index < order.length; index++) ...[
                  if (index > 0) const SizedBox(width: 12),
                  _ScoreChip(
                    name: visibleName(snapshot.roster, order[index]),
                    wins: snapshot.scores[order[index]] ?? 0,
                    nameColor: _scoreNameColor(index),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({
    required this.name,
    required this.wins,
    required this.nameColor,
  });

  final String name;
  final int wins;
  final Color nameColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 106,
      height: 64,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF664799), Color(0xFF503180), Color(0xFF2A1547)],
            stops: [0, 0.45, 1],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x6B080314),
              offset: Offset(0, 9),
              blurRadius: 15.3,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 11),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: _FigmaRoundWinText.chipName.copyWith(color: nameColor),
              ),
              Text(
                '$wins',
                textAlign: TextAlign.center,
                style: _FigmaRoundWinText.chipScore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rise extends StatelessWidget {
  const _Rise({
    required this.motion,
    required this.start,
    required this.end,
    required this.dy,
    required this.child,
  });

  final Animation<double> motion;
  final double start;
  final double end;
  final double dy;
  final Widget child;

  static const _curve = Cubic(0.28, 0, 0.18, 1);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        final t = motion.value;
        final span = end <= start ? 1.0 : (t - start) / (end - start);
        final progress = t <= start
            ? 0.0
            : t >= end
            ? 1.0
            : _curve.transform(span.clamp(0, 1));
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, (1 - progress) * dy),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Pink ribbon face from Figma `37:18` (radial Pink/Light → Pink/Base → Pink/Shadow).
class _RibbonPainter extends CustomPainter {
  const _RibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.16, h * 0.28)
      ..quadraticBezierTo(w * 0.5, h * 0.16, w * 0.84, h * 0.28)
      ..lineTo(w * 0.96, h * 0.46)
      ..lineTo(w, h * 0.62)
      ..lineTo(w * 0.84, h * 0.52)
      ..lineTo(w * 0.84, h * 0.7)
      ..quadraticBezierTo(w * 0.5, h * 0.86, w * 0.16, h * 0.7)
      ..lineTo(w * 0.16, h * 0.52)
      ..lineTo(0, h * 0.62)
      ..lineTo(w * 0.04, h * 0.46)
      ..close();
    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0, -0.1),
        radius: 0.9,
        colors: [
          Color(0xFFFF88E5),
          Color(0xFFF306BC),
          Color(0xFFF306BC),
          Color(0xFFB60090),
        ],
        stops: [0, 0.27, 0.78, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Gold pedestal top from Figma `37:104` (Yellow/Light).
class _PedestalPainter extends CustomPainter {
  const _PedestalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFF6A0), Color(0xFFFFF05E), Color(0xFFFFCF00)],
        stops: [0, 0.24, 1],
      ).createShader(Offset.zero & size);
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFFFFE654);
    final lower = Rect.fromLTWH(
      0,
      size.height * 0.34,
      size.width,
      size.height * 0.5,
    );
    final upper = Rect.fromLTWH(
      size.width * 0.12,
      size.height * 0.08,
      size.width * 0.76,
      size.height * 0.42,
    );
    canvas.drawOval(lower, gold);
    canvas.drawOval(upper, gold);
    canvas.drawOval(upper, rim);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

abstract final class _FigmaRoundWinText {
  static const headline = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 36,
    height: 48 / 36,
    fontWeight: FontWeight.w800,
    color: Color(0xFFFFE45D),
    shadows: [
      Shadow(color: Color(0xCC14052E), offset: Offset(0, 3), blurRadius: 0),
    ],
  );

  static const headerTitle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const headerSubtitle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const perfect = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: Color(0xFF58EAFF),
  );

  static const winnerName = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 34,
    height: 42 / 34,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const winsLabel = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const chipName = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: Color(0xFFFFE45D),
  );

  static const chipScore = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const note = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );
}

const _winnerMascotFiles = <String, String>{
  'Yellow Star': 'star.png',
  'Pink Heart': 'heart.png',
  'Blue Planet': 'galaxy.png',
  'Purple Moon': 'moon.png',
  'Orange Paw': 'paw.png',
  'Green Leaf': 'leaf.png',
  'Playful Cat-Tail': 'cyan-cat.png',
  'Petal Pop': 'petal-pop.png',
  'Ribbon Cheer': 'ribbon-cheer.png',
  'Bubble Pop': 'bubble-pop.png',
  'Royal Rascal': 'royal-rascal.png',
  'Prism Spark': 'prism-spark.png',
  'Neon Bolt': 'neon-bolt.png',
  'Goggle Racer': 'goggle-racer.png',
  'Galaxy Scout': 'galaxy-scout.png',
};

String _winnerMascotAsset(MatchSnapshot snapshot) {
  final id = latestWinnerId(snapshot);
  final index = snapshot.roster.indexWhere((player) => player.id == id);
  final avatar = index < 0 ? 0 : snapshot.roster[index].avatarIndex;
  final file = _winnerMascotFiles[playerFaceFor(avatar).label] ?? 'paw.png';
  return 'assets/images/figma/round-winner/$file';
}

/// Name colors on the three visible score cartridges, then the first color
/// for later seats (those slots are hidden and uncolored in the frame).
Color _scoreNameColor(int index) {
  const colors = <Color>[
    Color(0xFFFFE45D),
    Color(0xFFFF9FEA),
    Color(0xFF58EAFF),
  ];
  if (index < 0 || index >= colors.length) {
    return colors.first;
  }
  return colors[index];
}
