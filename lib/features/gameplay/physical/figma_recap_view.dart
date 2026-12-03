import 'package:flutter/material.dart';

import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/models/match_snapshot.dart';
import '../../../domain/models/round_win.dart';
import 'match_copy.dart';
import 'player_faces.dart';

/// Christmas session recap (Figma `592:18401`), opened from champion View recap.
class FigmaRecapView extends StatelessWidget {
  const FigmaRecapView({
    required this.snapshot,
    required this.onClose,
    required this.onPlayAgain,
    required this.onChangeSettings,
    required this.onMainMenu,
    this.error,
    super.key,
  });

  final MatchSnapshot snapshot;
  final VoidCallback onClose;
  final VoidCallback onPlayAgain;
  final VoidCallback onChangeSettings;
  final VoidCallback onMainMenu;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final championId = championPlayerId(snapshot);
    final standings = _standingIds(snapshot);
    final roundWins = [
      for (final win in snapshot.wins.reversed)
        if (!win.reversed) win,
    ];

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
                  title: 'What a match!',
                  subtitle: _headerSubtitle(snapshot),
                  onClose: onClose,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      children: [
                        _MatchWinnerCard(
                          snapshot: snapshot,
                          championId: championId,
                        ),
                        const SizedBox(height: 22),
                        _FinalStandings(snapshot: snapshot, order: standings),
                        const SizedBox(height: 18),
                        _RoundWinners(snapshot: snapshot, wins: roundWins),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: _RecapText.note.copyWith(color: AppColors.danger),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                PrimaryButton(
                  key: const Key('play-again'),
                  label: 'Play again',
                  onPressed: onPlayAgain,
                ),
                const SizedBox(height: 8),
                _ResultLinks(
                  onChangeSettings: onChangeSettings,
                  onMainMenu: onMainMenu,
                ),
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
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  static const _closeAsset = 'assets/images/figma/icon-close-lilac.png';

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
                  style: _RecapText.headerTitle,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _RecapText.headerSubtitle,
                ),
              ],
            ),
          ),
          CircleIconButton(
            key: const Key('recap-close'),
            tooltip: 'Close',
            iconAsset: _closeAsset,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _MatchWinnerCard extends StatelessWidget {
  const _MatchWinnerCard({required this.snapshot, required this.championId});

  final MatchSnapshot snapshot;
  final String? championId;

  static const _asset = 'assets/images/figma/panel-timer.png';
  static const _faceWidth = 342.0;
  static const _faceHeight = 102.0;
  static const _imageWidth = 378.0;
  static const _imageHeight = 147.0;
  static const _bleedX = (_imageWidth - _faceWidth) / 2;
  static const _bleedTop = 4.0;

  @override
  Widget build(BuildContext context) {
    final name = visibleName(snapshot.roster, championId);
    final wins = championId == null ? 0 : (snapshot.scores[championId] ?? 0);
    final rounds = snapshot.roundNumber;
    final bottles = snapshot.settings.bottleCount;
    final roundUnit = rounds == 1 ? 'round' : 'rounds';
    final bottleUnit = bottles == 1 ? 'bottle' : 'bottles';
    final winUnit = wins == 1 ? 'win' : 'wins';

    return SizedBox(
      width: _faceWidth,
      height: _faceHeight,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: _imageWidth,
        maxWidth: _imageWidth,
        minHeight: _imageHeight,
        maxHeight: _imageHeight,
        child: SizedBox(
          width: _imageWidth,
          height: _imageHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 0,
                left: 0,
                child: IgnorePointer(
                  child: Image(
                    image: AssetImage(_asset),
                    width: _imageWidth,
                    height: _imageHeight,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Positioned(
                left: _bleedX,
                top: _bleedTop,
                width: _faceWidth,
                height: _faceHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 19),
                  child: Row(
                    children: [
                      const Image(
                        image: AssetImage('assets/images/figma/Trophy.png'),
                        width: 57,
                        height: 51,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$name reached $wins $winUnit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _RecapText.winnerTitle,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$rounds $roundUnit · $bottles $bottleUnit · No hints',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _RecapText.winnerMeta,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinalStandings extends StatelessWidget {
  const _FinalStandings({required this.snapshot, required this.order});

  final MatchSnapshot snapshot;
  final List<String> order;

  @override
  Widget build(BuildContext context) {
    final topScore = order.isEmpty
        ? 0
        : order
              .map((id) => snapshot.scores[id] ?? 0)
              .fold<int>(0, (a, b) => a > b ? a : b);

    return Column(
      children: [
        for (var index = 0; index < order.length; index++) ...[
          if (index > 0) const SizedBox(height: 10),
          _StandingRow(
            snapshot: snapshot,
            playerId: order[index],
            nameColor: _standingNameColor(index),
            caption:
                (snapshot.scores[order[index]] ?? 0) == topScore && topScore > 0
                ? 'Most round wins'
                : 'Round wins',
          ),
        ],
      ],
    );
  }
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({
    required this.snapshot,
    required this.playerId,
    required this.nameColor,
    required this.caption,
  });

  final MatchSnapshot snapshot;
  final String playerId;
  final Color nameColor;
  final String caption;

  static const _asset = 'assets/images/UI/screen/panels/panel-players-turn.png';
  static const _faceWidth = 342.0;
  static const _faceHeight = 68.0;
  static const _imageWidth = 346.0;
  static const _imageHeight = 89.0;
  static const _bleedX = (_imageWidth - _faceWidth) / 2;
  static const _bleedTop = 4.0;

  @override
  Widget build(BuildContext context) {
    final index = snapshot.roster.indexWhere((p) => p.id == playerId);
    final face = playerFaceFor(
      index < 0 ? 0 : snapshot.roster[index].avatarIndex,
    );
    final name = visibleName(snapshot.roster, playerId);
    final score = snapshot.scores[playerId] ?? 0;

    return SizedBox(
      width: _faceWidth,
      height: _faceHeight,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: _imageWidth,
        maxWidth: _imageWidth,
        minHeight: _imageHeight,
        maxHeight: _imageHeight,
        child: SizedBox(
          width: _imageWidth,
          height: _imageHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 0,
                left: 0,
                child: IgnorePointer(
                  child: Image(
                    image: AssetImage(_asset),
                    width: _imageWidth,
                    height: _imageHeight,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Positioned(
                left: _bleedX,
                top: _bleedTop,
                width: _faceWidth,
                height: _faceHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 15),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: ClipOval(
                          child: PlayerFaceImage(face: face, size: 40),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _RecapText.standingName.copyWith(
                                color: nameColor,
                              ),
                            ),
                            Text(caption, style: _RecapText.standingCaption),
                          ],
                        ),
                      ),
                      Text('$score', style: _RecapText.standingScore),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundWinners extends StatelessWidget {
  const _RoundWinners({required this.snapshot, required this.wins});

  final MatchSnapshot snapshot;
  final List<RoundWin> wins;

  static const _asset = 'assets/images/UI/screen/panels/panel-recap.png';
  static const _faceWidth = 342.0;
  static const _faceHeight = 190.0;
  static const _imageWidth = 378.0;
  static const _imageHeight = 221.0;
  static const _bleedX = (_imageWidth - _faceWidth) / 2;
  static const _bleedTop = 4.0;

  @override
  Widget build(BuildContext context) {
    final limited = wins.length > 6 ? wins.sublist(0, 6) : wins;
    final cells = <(String label, String name)>[
      for (var i = 0; i < limited.length; i++)
        (
          i == 0 ? 'Latest' : '$i earlier',
          visibleName(snapshot.roster, limited[i].winnerId),
        ),
    ];

    return SizedBox(
      width: _faceWidth,
      height: _faceHeight,
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: _imageWidth,
        maxWidth: _imageWidth,
        minHeight: _imageHeight,
        maxHeight: _imageHeight,
        child: SizedBox(
          width: _imageWidth,
          height: _imageHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                top: 0,
                left: 0,
                child: IgnorePointer(
                  child: Image(
                    image: AssetImage(_asset),
                    width: _imageWidth,
                    height: _imageHeight,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Positioned(
                left: _bleedX,
                top: _bleedTop,
                width: _faceWidth,
                height: _faceHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 18.5, 28, 18.5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'ROUND WINNERS',
                        textAlign: TextAlign.center,
                        style: _RecapText.roundWinnersLabel,
                      ),
                      const SizedBox(height: 10),
                      if (cells.isEmpty)
                        const Expanded(
                          child: Center(
                            child: Text(
                              'No completed rounds yet',
                              style: _RecapText.winnerMeta,
                            ),
                          ),
                        )
                      else
                        Expanded(child: _RoundWinnerGrid(cells: cells)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundWinnerGrid extends StatelessWidget {
  const _RoundWinnerGrid({required this.cells});

  final List<(String label, String name)> cells;

  @override
  Widget build(BuildContext context) {
    final rows = <List<(String, String)>>[];
    for (var i = 0; i < cells.length; i += 3) {
      rows.add(cells.sublist(i, i + 3 > cells.length ? cells.length : i + 3));
    }

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 10),
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: 8),
                Expanded(
                  child: _RoundWinnerCell(
                    label: rows[r][c].$1,
                    name: rows[r][c].$2,
                  ),
                ),
              ],
              for (var c = rows[r].length; c < 3; c++) ...[
                const SizedBox(width: 8),
                const Expanded(child: SizedBox.shrink()),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _RoundWinnerCell extends StatelessWidget {
  const _RoundWinnerCell({required this.label, required this.name});

  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF4D2E70),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: _RecapText.roundCellLabel),
            const SizedBox(height: 2),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: _RecapText.roundCellName,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultLinks extends StatelessWidget {
  const _ResultLinks({
    required this.onChangeSettings,
    required this.onMainMenu,
  });

  final VoidCallback onChangeSettings;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(
            key: const Key('recap-change-settings'),
            onPressed: onChangeSettings,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.figmaCaption,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: _RecapText.link,
            ),
            child: const Text('Change settings'),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text('·', style: _RecapText.link),
          ),
          TextButton(
            key: const Key('recap-main-menu'),
            onPressed: onMainMenu,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.figmaCaption,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: _RecapText.link,
            ),
            child: const Text('Main menu'),
          ),
        ],
      ),
    );
  }
}

abstract final class _RecapText {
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

  static const winnerTitle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    color: Color(0xFFFFE45D),
  );

  static const winnerMeta = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const standingName = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
  );

  static const standingCaption = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const standingScore = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static const roundWinnersLabel = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: AppColors.figmaCaption,
  );

  static const roundCellLabel = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: FontWeight.w700,
    color: AppColors.figmaCaption,
  );

  static const roundCellName = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    color: Colors.white,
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

String _headerSubtitle(MatchSnapshot snapshot) {
  return switch (snapshot.settings.winRule) {
    WinRule.firstToTarget => 'Match goal completed',
    WinRule.selectedPlayerReachesTarget => 'Selected-player goal completed',
  };
}

List<String> _standingIds(MatchSnapshot snapshot) {
  final turn = snapshot.roundOrder.isEmpty
      ? [for (final player in snapshot.roster) player.id]
      : snapshot.roundOrder;
  final turnRank = <String, int>{
    for (var i = 0; i < turn.length; i++) turn[i]: i,
  };
  final ids = [for (final player in snapshot.roster) player.id];
  ids.sort((a, b) {
    final scoreCmp = (snapshot.scores[b] ?? 0).compareTo(
      snapshot.scores[a] ?? 0,
    );
    if (scoreCmp != 0) {
      return scoreCmp;
    }
    return (turnRank[a] ?? 0).compareTo(turnRank[b] ?? 0);
  });
  return ids;
}

Color _standingNameColor(int index) {
  const colors = <Color>[
    Color(0xFF58EAFF),
    Color(0xFFFF9FEA),
    Color(0xFFFFE45D),
  ];
  if (index < 0 || index >= colors.length) {
    return colors.first;
  }
  return colors[index];
}
