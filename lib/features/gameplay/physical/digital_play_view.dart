import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/layout/game_viewport.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/bottle_board.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/models/match_snapshot.dart';
import '../board/bottle_rack.dart';
import 'correct_count_dial.dart';
import 'match_copy.dart';
import 'player_faces.dart';

/// Active digital turn (`08`) and inline check result (`08b`).
class DigitalPlayView extends ConsumerWidget {
  const DigitalPlayView({
    required this.snapshot,
    required this.feedback,
    required this.solvedReveal,
    required this.reducedMotion,
    required this.error,
    required this.onSwap,
    required this.onUndo,
    required this.onCheck,
    required this.onDismiss,
    required this.onPause,
    super.key,
  });

  final MatchSnapshot snapshot;
  final bool feedback;
  final bool solvedReveal;
  final bool reducedMotion;
  final String? error;
  final void Function(int from, int to) onSwap;
  final VoidCallback onUndo;
  final VoidCallback onCheck;
  final VoidCallback onDismiss;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref
        .watch(settingsControllerProvider)
        .maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        );
    final shared = _DigitalPlayLayout(
      snapshot: snapshot,
      feedback: feedback,
      solvedReveal: solvedReveal,
      reducedMotion: reducedMotion,
      error: error,
      onSwap: onSwap,
      onUndo: onUndo,
      onCheck: onCheck,
      onDismiss: onDismiss,
      onPause: onPause,
      holidayChrome: theme == BackgroundTheme.christmas,
    );
    return shared;
  }
}

class _DigitalPlayLayout extends StatefulWidget {
  const _DigitalPlayLayout({
    required this.snapshot,
    required this.feedback,
    required this.solvedReveal,
    required this.reducedMotion,
    required this.error,
    required this.onSwap,
    required this.onUndo,
    required this.onCheck,
    required this.onDismiss,
    required this.onPause,
    required this.holidayChrome,
  });

  final MatchSnapshot snapshot;
  final bool feedback;
  final bool solvedReveal;
  final bool reducedMotion;
  final String? error;
  final void Function(int from, int to) onSwap;
  final VoidCallback onUndo;
  final VoidCallback onCheck;
  final VoidCallback onDismiss;
  final VoidCallback onPause;
  final bool holidayChrome;

  @override
  State<_DigitalPlayLayout> createState() => _DigitalPlayLayoutState();
}

class _DigitalPlayLayoutState extends State<_DigitalPlayLayout> {
  var _revealDone = false;

  @override
  void didUpdateWidget(covariant _DigitalPlayLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedback != widget.feedback) {
      _syncRevealFlags();
    }
  }

  @override
  void initState() {
    super.initState();
    _syncRevealFlags();
  }

  void _syncRevealFlags() {
    _revealDone = !widget.feedback;
  }

  void _onRevealComplete() {
    if (!mounted) {
      return;
    }
    setState(() => _revealDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final board = snapshot.board!;
    final guesses = board.guesses;
    final initialCount = _dialInitialCount(guesses, widget.feedback);
    final targetCount = _dialTargetCount(guesses);
    final undoEmpty = board.undoStack.isEmpty;
    final turnName = widget.feedback
        ? _guesserName(snapshot, solvedReveal: widget.solvedReveal)
        : currentPlayerName(snapshot);
    final mascot = widget.feedback
        ? _guesserMascotAsset(snapshot, solvedReveal: widget.solvedReveal)
        : _currentMascotAsset(snapshot);
    final prompt = _promptText(
      feedback: widget.feedback,
      solvedReveal: widget.solvedReveal,
      revealing: widget.feedback && !_revealDone && !widget.reducedMotion,
    );
    final showDismiss = widget.feedback && _revealDone;
    final dismissLabel = widget.solvedReveal ? 'CONTINUE' : 'NEXT PLAYER';
    final dismissKey = widget.solvedReveal
        ? const Key('continue-after-reveal')
        : const Key('next-player-feedback');

    final titleStyle = widget.holidayChrome
        ? _DigitalPlayChrome.titleStyle
        : AppTypography.stageScore;
    final subtitleStyle = widget.holidayChrome
        ? _DigitalPlayChrome.subtitleStyle
        : AppTypography.stageNote;
    final promptStyle = widget.holidayChrome
        ? _DigitalPlayChrome.promptStyle
        : AppTypography.emphasis;
    final turnStyle = widget.holidayChrome
        ? _DigitalPlayChrome.turnBannerStyle
        : AppTypography.stageName;

    final timerOn = snapshot.settings.timer != TurnTimerDuration.off;
    final remaining = snapshot.timer.remainingAt(DateTime.now());
    final showTimer = !widget.feedback && timerOn && remaining > Duration.zero;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GameViewport.maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              children: [
                _DigitalHeader(
                  title: roundOpeningLabel(snapshot.roundNumber),
                  subtitle: '${snapshot.settings.bottleCount} bottles',
                  titleStyle: titleStyle,
                  subtitleStyle: subtitleStyle,
                  onPause: widget.onPause,
                  timerLine: showTimer ? formatRemaining(remaining) : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Image.asset(
                  mascot,
                  width: _DigitalPlayChrome.mascotWidth,
                  height: _DigitalPlayChrome.mascotHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "$turnName's turn",
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: turnStyle,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(prompt, textAlign: TextAlign.center, style: promptStyle),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: widget.feedback
                      ? IgnorePointer(
                          child: BottleRack(
                            arrangement: board.pending,
                            opening: board.labelOrder,
                            onSwap: (_, _) {},
                            showPositionLabels: true,
                          ),
                        )
                      : BottleRack(
                          arrangement: board.pending,
                          opening: board.labelOrder,
                          onSwap: widget.onSwap,
                          showPositionLabels: true,
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleIconButton(
                      key: const Key('undo-move'),
                      tooltip: 'Undo move',
                      iconAsset: CircleIconButton.undoAsset,
                      onPressed: widget.feedback || undoEmpty
                          ? null
                          : widget.onUndo,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CorrectCountDial(
                      initialCount: initialCount,
                      targetCount: targetCount,
                      animate: widget.feedback,
                      reducedMotion: widget.reducedMotion,
                      onRevealComplete: _onRevealComplete,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CircleIconButton(
                      key: const Key('check-arrangement'),
                      tooltip: 'Check arrangement',
                      iconAsset: CircleIconButton.checkAsset,
                      onPressed: widget.feedback ? null : widget.onCheck,
                    ),
                  ],
                ),
                if (showDismiss) ...[
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    key: dismissKey,
                    label: dismissLabel,
                    semanticsLabel: dismissLabel,
                    onPressed: widget.onDismiss,
                  ),
                ],
                if (widget.error != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.error!,
                    textAlign: TextAlign.center,
                    style: AppTypography.stageNote.copyWith(
                      color: AppColors.danger,
                    ),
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

class _DigitalHeader extends StatelessWidget {
  const _DigitalHeader({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.onPause,
    this.timerLine,
  });

  final String title;
  final String subtitle;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final VoidCallback onPause;
  final String? timerLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: CircleIconButton.chromeSize,
          child: Row(
            children: [
              const SizedBox(width: CircleIconButton.chromeSize),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: titleStyle,
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: subtitleStyle,
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                key: const Key('digital-play-pause'),
                tooltip: 'Pause',
                icon: FLucideIcons.pause,
                onPressed: onPause,
              ),
            ],
          ),
        ),
        if (timerLine != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(timerLine!, textAlign: TextAlign.center, style: subtitleStyle),
        ],
        const SizedBox(height: AppSpacing.xs),
        Container(
          height: 1,
          color: AppColors.creamMuted.withValues(alpha: 0.45),
        ),
      ],
    );
  }
}

class _DigitalPlayChrome {
  static const mascotWidth = 136.0;
  static const mascotHeight = 149.0;
  static const fallbackMascot = 'assets/images/mascots/Orange Paw.png';

  static const titleStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const subtitleStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const promptStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const turnBannerStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );
}

String _promptText({
  required bool feedback,
  required bool solvedReveal,
  required bool revealing,
}) {
  if (!feedback) {
    return 'Tap two bottles to swap their positions.';
  }
  if (revealing) {
    return 'Checking...';
  }
  if (solvedReveal) {
    return 'Check complete. You matched them all!';
  }
  return "Check complete. Next player's turn.";
}

int _dialInitialCount(List<BottleGuess> guesses, bool feedback) {
  if (!feedback) {
    return _dialTargetCount(guesses);
  }
  if (guesses.length >= 2) {
    return guesses[guesses.length - 2].correct;
  }
  return 0;
}

int _dialTargetCount(List<BottleGuess> guesses) {
  if (guesses.isEmpty) {
    return 0;
  }
  return guesses.last.correct;
}

String _guesserName(MatchSnapshot snapshot, {required bool solvedReveal}) {
  final id = _guesserPlayerId(snapshot, solvedReveal: solvedReveal);
  return visibleName(snapshot.roster, id);
}

String _guesserPlayerId(MatchSnapshot snapshot, {required bool solvedReveal}) {
  final length = snapshot.roundOrder.length;
  if (length == 0) {
    return snapshot.roster.first.id;
  }
  if (solvedReveal) {
    return currentPlayerId(snapshot);
  }
  final next = snapshot.currentPlayerIndex ?? 0;
  final index = (next - 1 + length) % length;
  return snapshot.roundOrder[index];
}

String _guesserMascotAsset(
  MatchSnapshot snapshot, {
  required bool solvedReveal,
}) {
  final id = _guesserPlayerId(snapshot, solvedReveal: solvedReveal);
  final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
  final player = rosterIndex < 0
      ? snapshot.roster.first
      : snapshot.roster[rosterIndex];
  return 'assets/images/mascots/${playerFaceFor(player.avatarIndex).label}.png';
}

String _currentMascotAsset(MatchSnapshot snapshot) {
  if (snapshot.roundOrder.isEmpty || snapshot.roster.isEmpty) {
    return _DigitalPlayChrome.fallbackMascot;
  }
  final id = currentPlayerId(snapshot);
  final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
  final player = rosterIndex < 0
      ? snapshot.roster.first
      : snapshot.roster[rosterIndex];
  return 'assets/images/mascots/${playerFaceFor(player.avatarIndex).label}.png';
}
