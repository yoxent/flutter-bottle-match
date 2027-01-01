import 'package:flutter/material.dart';

import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/match_snapshot.dart';
import 'celebration_confetti.dart';
import 'match_copy.dart';

/// Christmas celebration / share card (Figma `592:18466`).
///
/// Opened from champion **Save celebration card**. Screenshot instruction only
/// — no system share sheet.
class FigmaCelebrationCardView extends StatelessWidget {
  const FigmaCelebrationCardView({
    required this.snapshot,
    required this.reducedMotion,
    super.key,
  });

  final MatchSnapshot snapshot;
  final bool reducedMotion;

  static const cardWidth = 390.0;
  static const cardHeight = 640.0;

  @override
  Widget build(BuildContext context) {
    final winnerId = championPlayerId(snapshot);
    final winnerName = visibleName(snapshot.roster, winnerId);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          GamePage.bleedContentTop,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: _Card(
                    snapshot: snapshot,
                    winnerName: winnerName,
                    reducedMotion: reducedMotion,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Take a screenshot to save this card.',
              textAlign: TextAlign.center,
              style: _CardText.instruction,
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.snapshot,
    required this.winnerName,
    required this.reducedMotion,
  });

  final MatchSnapshot snapshot;
  final String winnerName;
  final bool reducedMotion;

  static const _radius = 32.0;
  static const _stroke = Color(0x999773BE);

  @override
  Widget build(BuildContext context) {
    final winsLine = championWinsLine(snapshot);
    final progress = championProgressLine(snapshot);
    final finalWins = championFinalWinsLine(snapshot);
    final bottlesRounds = championBottlesRoundsLine(snapshot);
    final mascotAsset = championMascotAsset(snapshot);
    final starCount = snapshot.settings.targetRoundWins;

    return SizedBox(
      width: FigmaCelebrationCardView.cardWidth,
      height: FigmaCelebrationCardView.cardHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: _stroke, width: 1),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF461789), Color(0xFF26104E), Color(0xFF14092E)],
            stops: [0, 0.55, 1],
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: CelebrationConfetti(
                  seed: snapshot.roundNumber + 21,
                  reducedMotion: reducedMotion,
                  rainThrough: true,
                ),
              ),
              const Positioned(
                left: 24,
                top: 42,
                width: 342,
                child: Text(
                  'Champion!',
                  textAlign: TextAlign.center,
                  style: _CardText.headline,
                ),
              ),
              Positioned(
                left: 24,
                top: 90,
                width: 342,
                child: Text(
                  winsLine,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _CardText.winsHeadline,
                ),
              ),
              const Positioned(
                left: 35,
                top: 105,
                child: Opacity(
                  opacity: 0.25,
                  child: Image(
                    image: AssetImage(
                      'assets/images/figma/spotlight-enter.png',
                    ),
                    width: 320,
                    height: 320,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              const Positioned(
                left: 163,
                top: 120,
                child: Image(
                  image: AssetImage('assets/images/figma/gold-crown.png'),
                  width: 64,
                  height: 64,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: 82,
                top: 134,
                child: Image.asset(
                  mascotAsset,
                  width: 226,
                  height: 247.3,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              const Positioned(
                left: 46,
                top: 226,
                child: Image(
                  image: AssetImage('assets/images/figma/laurel-left.png'),
                  width: 54,
                  height: 86.4,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              const Positioned(
                left: 290,
                top: 226,
                child: Image(
                  image: AssetImage('assets/images/figma/laurel-right.png'),
                  width: 54,
                  height: 86.4,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              const Positioned(
                left: 88,
                top: 348,
                child: Image(
                  image: AssetImage('assets/images/figma/gold-pedestal.png'),
                  width: 214,
                  height: 114.13,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              const Positioned(
                left: 266,
                top: 309,
                child: Image(
                  image: AssetImage('assets/images/figma/Trophy.png'),
                  width: 66,
                  height: 66,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Positioned(
                left: 46,
                top: 360,
                child: SizedBox(
                  width: 298,
                  height: 130.375,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Image(
                        image: AssetImage(
                          'assets/images/figma/pink-ribbon.png',
                        ),
                        width: 298,
                        height: 130.375,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          winnerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: _CardText.winnerName,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 466,
                child: _StarRow(count: starCount),
              ),
              Positioned(
                left: 24,
                top: 505,
                width: 342,
                child: Text(
                  progress,
                  textAlign: TextAlign.center,
                  style: _CardText.progress,
                ),
              ),
              Positioned(
                left: 24,
                top: 538,
                width: 342,
                child: Column(
                  children: [
                    Text(
                      finalWins,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _CardText.finalWins,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bottlesRounds,
                      textAlign: TextAlign.center,
                      style: _CardText.bottlesRounds,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
    );
  }
}

abstract final class _CardText {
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

  static const instruction = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );
}
