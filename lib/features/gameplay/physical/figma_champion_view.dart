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
import 'celebration_confetti.dart';
import 'match_copy.dart';
import 'player_faces.dart';

/// Christmas champion (Figma `592:16876`).
bool showsFigmaChampion(MatchSnapshot? snapshot, BackgroundTheme theme) {
  return theme == BackgroundTheme.christmas &&
      snapshot != null &&
      snapshot.phase == MatchPhase.championship;
}

class FigmaChampionView extends StatefulWidget {
  const FigmaChampionView({
    required this.snapshot,
    required this.reducedMotion,
    required this.onSettings,
    required this.onPlayAgain,
    required this.onChangeSettings,
    required this.onViewRecap,
    this.error,
    super.key,
  });

  final MatchSnapshot snapshot;
  final bool reducedMotion;
  final String? error;
  final VoidCallback onSettings;
  final VoidCallback onPlayAgain;
  final VoidCallback onChangeSettings;
  final VoidCallback onViewRecap;

  @override
  State<FigmaChampionView> createState() => _FigmaChampionViewState();
}

class _FigmaChampionViewState extends State<FigmaChampionView>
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
  void didUpdateWidget(covariant FigmaChampionView oldWidget) {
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
    final winnerId = championPlayerId(snapshot);
    final winnerName = visibleName(snapshot.roster, winnerId);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: CelebrationConfetti(
            seed: snapshot.roundNumber,
            reducedMotion: widget.reducedMotion,
            rainThrough: true,
          ),
        ),
        SafeArea(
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
                constraints: const BoxConstraints(
                  maxWidth: PrimaryButton.width,
                ),
                child: Column(
                  children: [
                    _Header(
                      title: 'MATCH COMPLETE',
                      subtitle: championHeaderSubtitle(snapshot),
                      onSettings: widget.onSettings,
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: _Hero(
                                  motion: _motion,
                                  winnerName: winnerName,
                                  winsLine: championWinsLine(snapshot),
                                  mascotAsset: _championMascotAsset(snapshot),
                                  starCount: snapshot.settings.targetRoundWins,
                                  progress: championProgressLine(snapshot),
                                  finalWins: championFinalWinsLine(snapshot),
                                  bottlesRounds: championBottlesRoundsLine(
                                    snapshot,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (widget.error != null) ...[
                      Text(
                        widget.error!,
                        textAlign: TextAlign.center,
                        style: _ChampionText.note.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    PrimaryButton(
                      key: const Key('play-again'),
                      label: 'Play again',
                      onPressed: widget.onPlayAgain,
                    ),
                    const SizedBox(height: 8),
                    _ResultLinks(
                      onViewRecap: widget.onViewRecap,
                      onChangeSettings: widget.onChangeSettings,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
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
                  style: _ChampionText.headerTitle,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _ChampionText.headerSubtitle,
                ),
              ],
            ),
          ),
          CircleIconButton(
            key: const Key('champion-settings'),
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
    required this.winsLine,
    required this.mascotAsset,
    required this.starCount,
    required this.progress,
    required this.finalWins,
    required this.bottlesRounds,
  });

  final Animation<double> motion;
  final String winnerName;
  final String winsLine;
  final String mascotAsset;
  final int starCount;
  final String progress;
  final String finalWins;
  final String bottlesRounds;

  /// Title at Figma y=142 through bottles line (with room for 2-line finals).
  static const _height = 583.0;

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
              end: _FigmaChampionViewState._titleEnd,
              dy: 36,
              child: const Text(
                'Champion!',
                textAlign: TextAlign.center,
                style: _ChampionText.headline,
              ),
            ),
          ),
          Positioned(
            top: 48,
            left: 0,
            right: 0,
            child: _Rise(
              motion: motion,
              start: 0,
              end: _FigmaChampionViewState._titleEnd,
              dy: 36,
              child: Text(
                winsLine,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _ChampionText.winsHeadline,
              ),
            ),
          ),
          Positioned(
            top: 63,
            left: 0,
            right: 0,
            child: _Rise(
              motion: motion,
              start: _FigmaChampionViewState._heroStart,
              end: _FigmaChampionViewState._heroEnd,
              dy: 36,
              child: SizedBox(
                width: PrimaryButton.width,
                height: 520,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned(
                      top: 0,
                      left: 11,
                      child: _CelebrationHalo(),
                    ),
                    const Positioned(
                      top: 243,
                      left: 64,
                      child: _GoldPedestal(),
                    ),
                    Positioned(
                      top: 29,
                      left: 58,
                      child: Image.asset(
                        mascotAsset,
                        width: 226,
                        height: 247.3,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const Positioned(top: 15, left: 139, child: _GoldCrown()),
                    const Positioned(
                      top: 121,
                      left: 22,
                      child: _Laurel(left: true),
                    ),
                    const Positioned(
                      top: 121,
                      left: 266,
                      child: _Laurel(left: false),
                    ),
                    const Positioned(top: 204, left: 242, child: _Trophy()),
                    Positioned(
                      top: 255,
                      left: 22,
                      child: _WinnerRibbon(name: winnerName),
                    ),
                    // Stars overlap the ribbon lower edge (Figma y=566).
                    Positioned(
                      top: 361,
                      left: 0,
                      right: 0,
                      child: _Rise(
                        motion: motion,
                        start: _FigmaChampionViewState._copyStart,
                        end: 1,
                        dy: 18,
                        child: _Results(
                          starCount: starCount,
                          progress: progress,
                          finalWins: finalWins,
                          bottlesRounds: bottlesRounds,
                        ),
                      ),
                    ),
                  ],
                ),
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
        image: AssetImage('assets/images/figma/spotlight-enter.png'),
        width: 320,
        height: 320,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _GoldCrown extends StatelessWidget {
  const _GoldCrown();

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: AssetImage('assets/images/figma/gold-crown.png'),
      width: 64,
      height: 64,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}

class _Laurel extends StatelessWidget {
  const _Laurel({required this.left});

  final bool left;

  @override
  Widget build(BuildContext context) {
    return Image(
      image: AssetImage(
        left
            ? 'assets/images/figma/laurel-left.png'
            : 'assets/images/figma/laurel-right.png',
      ),
      width: 54,
      height: 87,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}

class _Trophy extends StatelessWidget {
  const _Trophy();

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: AssetImage('assets/images/figma/Trophy.png'),
      width: 57,
      height: 51,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}

class _GoldPedestal extends StatelessWidget {
  const _GoldPedestal();

  @override
  Widget build(BuildContext context) {
    return const Image(
      image: AssetImage('assets/images/figma/gold-pedestal.png'),
      width: 214,
      height: 115,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
  }
}

class _WinnerRibbon extends StatelessWidget {
  const _WinnerRibbon({required this.name});

  final String name;

  static const _width = 298.0;
  static const _height = 131.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Image(
            image: AssetImage('assets/images/figma/pink-ribbon.png'),
            width: _width,
            height: _height,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: _ChampionText.winnerName,
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.starCount,
    required this.progress,
    required this.finalWins,
    required this.bottlesRounds,
  });

  final int starCount;
  final String progress;
  final String finalWins;
  final String bottlesRounds;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StarRow(count: starCount),
        const SizedBox(height: 7),
        Text(
          progress,
          textAlign: TextAlign.center,
          style: _ChampionText.progress,
        ),
        const SizedBox(height: 9),
        Text(
          finalWins,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _ChampionText.finalWins,
        ),
        const SizedBox(height: 6),
        Text(
          bottlesRounds,
          textAlign: TextAlign.center,
          style: _ChampionText.bottlesRounds,
        ),
      ],
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final n = count < 1 ? 1 : count;
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 0; index < n; index++) ...[
              if (index > 0) const SizedBox(width: 8),
              const Image(
                image: AssetImage('assets/images/figma/gold-star.png'),
                width: 32,
                height: 32,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultLinks extends StatelessWidget {
  const _ResultLinks({
    required this.onViewRecap,
    required this.onChangeSettings,
  });

  final VoidCallback onViewRecap;
  final VoidCallback onChangeSettings;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            key: const Key('champion-view-recap'),
            onPressed: onViewRecap,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.figmaCaption,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: _ChampionText.link,
            ),
            child: const Text('View recap'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('·', style: _ChampionText.link),
          ),
          TextButton(
            key: const Key('champion-change-settings'),
            onPressed: onChangeSettings,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.figmaCaption,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: _ChampionText.link,
            ),
            child: const Text('Change settings'),
          ),
        ],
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

abstract final class _ChampionText {
  static const headline = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 40,
    height: 48 / 40,
    fontWeight: FontWeight.w800,
    color: Color(0xFFFFE45D),
    shadows: [
      Shadow(color: Color(0xCC14052E), offset: Offset(0, 3), blurRadius: 0),
    ],
  );

  static const winsHeadline = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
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

  static const winnerName = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 34,
    height: 42 / 34,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const progress = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: Color(0xFFFFE45D),
  );

  static const finalWins = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static const bottlesRounds = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const link = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const note = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );
}

const _championMascotFiles = <String, String>{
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

String _championMascotAsset(MatchSnapshot snapshot) {
  final id = championPlayerId(snapshot);
  final index = snapshot.roster.indexWhere((player) => player.id == id);
  final avatar = index < 0 ? 0 : snapshot.roster[index].avatarIndex;
  final file = _championMascotFiles[playerFaceFor(avatar).label] ?? 'paw.png';
  return 'assets/images/figma/round-winner/$file';
}
