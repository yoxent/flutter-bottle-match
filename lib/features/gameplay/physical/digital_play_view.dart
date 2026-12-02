import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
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
    // A solve holds 08b only for the dial; then go straight to celebration.
    if (widget.feedback && widget.solvedReveal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.feedback || !widget.solvedReveal) {
          return;
        }
        widget.onDismiss();
      });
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
    final undoEnabled = !widget.feedback && !undoEmpty;
    final turnName = widget.feedback
        ? _guesserName(snapshot, solvedReveal: widget.solvedReveal)
        : currentPlayerName(snapshot);
    final turnFace = widget.feedback
        ? _guesserFace(snapshot, solvedReveal: widget.solvedReveal)
        : _currentFace(snapshot);
    final prompt = _promptText(
      feedback: widget.feedback,
      solvedReveal: widget.solvedReveal,
      revealing: widget.feedback && !_revealDone && !widget.reducedMotion,
    );
    // Fail: NEXT PLAYER after reveal. Win: auto-advances; no Continue.
    final showDismiss = widget.feedback && _revealDone && !widget.solvedReveal;
    const dismissLabel = 'NEXT PLAYER';
    const dismissKey = Key('next-player-feedback');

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
        ? _DigitalPlayChrome.turnNameplateStyle
        : AppTypography.stageName;

    final timerOn = snapshot.settings.timer != TurnTimerDuration.off;
    final remaining = snapshot.timer.remainingAt(DateTime.now());
    final showTimer = !widget.feedback && timerOn && remaining > Duration.zero;

    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GameViewport.maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              GamePage.bleedContentTop,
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
                const Spacer(flex: 1),
                _TurnNameplate(
                  name: turnName,
                  face: turnFace,
                  labelStyle: turnStyle,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(prompt, textAlign: TextAlign.center, style: promptStyle),
                const Spacer(flex: 1),
                Expanded(
                  flex: 6,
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
                const Spacer(flex: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: undoEnabled ? 1 : 0.4,
                      child: CircleIconButton(
                        key: const Key('undo-move'),
                        tooltip: 'Undo move',
                        iconAsset: CircleIconButton.undoAsset,
                        onPressed: undoEnabled ? widget.onUndo : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    CorrectCountDial(
                      initialCount: initialCount,
                      targetCount: targetCount,
                      bottleCount: snapshot.settings.bottleCount,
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

  /// Figma Turn nameplate label: Baloo ExtraBold 21 / 28.
  static const turnNameplateStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 21,
    height: 28 / 21,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );
}

/// Compact current-player plate from Figma `513:13569` / `513:13611`.
///
/// Layout matches the 342×64 compact instance: face 310×58 at (32, 3),
/// portrait at (0, −1), label at (82, 15.5). The PNG is 346×89 with blur —
/// drawn at intrinsic size with most bleed below so icon and label sit on the
/// solid face, not the blur.
class _TurnNameplate extends StatelessWidget {
  const _TurnNameplate({
    required this.name,
    required this.face,
    required this.labelStyle,
  });

  static const panelAsset =
      'assets/images/UI/screen/panels/panel-players-turn.png';

  /// Figma compact outer size.
  static const width = 342.0;
  static const height = 64.0;

  /// Design face (blur excluded).
  static const faceWidth = 310.0;
  static const faceHeight = 58.0;
  static const faceLeft = 32.0;
  static const faceTop = 3.0;

  /// Intrinsic PNG including blur.
  static const imageWidth = 346.0;
  static const imageHeight = 89.0;
  static const bleedX = (imageWidth - faceWidth) / 2;

  /// Soft top edge only; remaining vertical excess is bottom blur.
  static const bleedTop = 4.0;

  static const portraitSize = 66.0;
  static const portraitTop = -1.0;
  static const faceSize = 52.0;
  static const labelLeft = 82.0;
  static const labelRight = 28.0;
  static const labelTop = 15.5;
  static const labelHeight = 28.0;

  final String name;
  final PlayerFace face;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final label = "$name's turn";
    return Semantics(
      label: label,
      child: SizedBox(
        key: const Key('turn-nameplate'),
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: faceLeft,
              top: faceTop,
              width: faceWidth,
              height: faceHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -bleedX,
                    top: -bleedTop,
                    width: imageWidth,
                    height: imageHeight,
                    child: IgnorePointer(
                      child: Image.asset(
                        panelAsset,
                        width: imageWidth,
                        height: imageHeight,
                        filterQuality: FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: labelLeft,
              top: labelTop,
              right: labelRight,
              height: labelHeight,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: portraitTop,
              child: SizedBox(
                width: portraitSize,
                height: portraitSize,
                child: Center(
                  child: ClipOval(
                    child: PlayerFaceImage(face: face, size: faceSize),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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

PlayerFace _guesserFace(MatchSnapshot snapshot, {required bool solvedReveal}) {
  return _faceForPlayerId(
    snapshot,
    _guesserPlayerId(snapshot, solvedReveal: solvedReveal),
  );
}

PlayerFace _currentFace(MatchSnapshot snapshot) {
  if (snapshot.roundOrder.isEmpty || snapshot.roster.isEmpty) {
    return playerFaceFor(0);
  }
  return _faceForPlayerId(snapshot, currentPlayerId(snapshot));
}

PlayerFace _faceForPlayerId(MatchSnapshot snapshot, String id) {
  final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
  final player = rosterIndex < 0
      ? snapshot.roster.first
      : snapshot.roster[rosterIndex];
  return playerFaceFor(player.avatarIndex);
}
