import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../application/audio/button_press.dart';
import '../../../application/providers.dart';
import '../../../application/controllers/match_session_controller.dart';
import '../../../application/controllers/saved_match_controller.dart';
import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/action_footer.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/game_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../settings/settings_panel.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/ads/match_ads.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/models/match_phase.dart';
import '../../../domain/models/match_snapshot.dart';
import '../../../domain/models/player.dart';
import '../../../domain/rules/bottle_round.dart';
import '../../../domain/rules/goal_evaluation.dart';
import '../../../domain/rules/phase_transition.dart';
import 'digital_play_view.dart';
import 'figma_celebration_card_view.dart';
import 'figma_champion_view.dart';
import 'figma_pause_view.dart';
import 'figma_recap_view.dart';
import 'figma_round_win_view.dart';
import 'match_copy.dart';
import 'setup_draft.dart';
import 'player_faces.dart';
import 'round_opening_view.dart';
import 'round_win_view.dart';

/// Flip to true to show the unfinished-match standings body.
const kShowUnfinishedMatchBody = false;

class PhysicalSessionScreen extends ConsumerStatefulWidget {
  const PhysicalSessionScreen({super.key});

  @override
  ConsumerState<PhysicalSessionScreen> createState() =>
      _PhysicalSessionScreenState();
}

class _PhysicalSessionScreenState extends ConsumerState<PhysicalSessionScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  Timer? _ticker;
  String? _error;
  String? _winnerId;
  DateTime? _expiredFor;
  var _leaving = false;
  var _allowPop = false;
  var _guessFeedback = false;
  var _solvedReveal = false;
  late final AnimationController _settingsMotion;
  var _settingsOpen = false;
  var _showRecap = false;
  var _showCelebrationCard = false;
  Timer? _championshipAdTimer;
  var _championshipAdPending = false;
  static const _championshipAdDelay = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settingsMotion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _cancelChampionshipAd();
    _settingsMotion.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _scheduleChampionshipAdAfterPanel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_championshipAdPending) {
        return;
      }
      final phase = ref.read(matchSessionProvider).asData?.value?.phase;
      if (phase != MatchPhase.championship) {
        _cancelChampionshipAd();
        return;
      }
      if (_guessFeedback || _championshipAdTimer != null) {
        return;
      }
      _championshipAdTimer = Timer(_championshipAdDelay, () {
        _championshipAdTimer = null;
        if (!mounted || !_championshipAdPending) {
          return;
        }
        final still = ref.read(matchSessionProvider).asData?.value?.phase;
        _championshipAdPending = false;
        if (still != MatchPhase.championship) {
          return;
        }
        unawaited(ref.read(matchAdsProvider).showMatchCompletedAd());
      });
    });
  }

  void _cancelChampionshipAd() {
    _championshipAdPending = false;
    _championshipAdTimer?.cancel();
    _championshipAdTimer = null;
  }

  bool get _reduceMotion {
    return ref
        .read(settingsControllerProvider)
        .maybeWhen(data: (value) => value.reducedMotion, orElse: () => true);
  }

  Future<void> _openSettings() async {
    if (_settingsOpen) {
      return;
    }
    setState(() => _settingsOpen = true);
    if (_reduceMotion) {
      _settingsMotion.value = 1;
      return;
    }
    await _settingsMotion.forward();
  }

  Future<void> _closeSettings() async {
    if (!_settingsOpen) {
      return;
    }
    if (_reduceMotion) {
      _settingsMotion.value = 0;
      if (mounted) {
        setState(() => _settingsOpen = false);
      }
      return;
    }
    await _settingsMotion.reverse();
    if (mounted) {
      setState(() => _settingsOpen = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      unawaited(ref.read(matchSessionProvider.notifier).pauseForInterruption());
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(matchSessionProvider);
    ref.listen(matchSessionProvider, (previous, next) {
      _syncTicker(next.value);
      if (isMatchJustCompleted(previous?.value?.phase, next.value?.phase)) {
        _championshipAdPending = true;
        _scheduleChampionshipAdAfterPanel();
      }
      if (next.value?.phase != MatchPhase.championship) {
        _cancelChampionshipAd();
        if (_showRecap || _showCelebrationCard) {
          setState(() {
            _showRecap = false;
            _showCelebrationCard = false;
          });
        }
      }
    });
    _scheduleTicker(session.value);

    final snapshot = session.asData?.value;
    final swapping = _isSwapping(snapshot);
    final gating = _isTurnGate(snapshot);
    final opening = snapshot?.phase == MatchPhase.roundIntroduction;
    final digitalPlay = swapping || _guessFeedback;
    final passStage = gating && !_guessFeedback;
    final theme = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        ),
      ),
    );
    final figmaRoundWin = showsFigmaRoundWin(snapshot, theme);
    final figmaChampion = showsFigmaChampion(snapshot, theme);
    final figmaPause = showsFigmaPause(snapshot, theme);
    final figmaEarlyRecap = showsFigmaEarlyRecap(snapshot, theme);
    final stage =
        opening ||
        digitalPlay ||
        passStage ||
        figmaRoundWin ||
        figmaChampion ||
        figmaPause ||
        figmaEarlyRecap;
    final locked = _playLocked(snapshot);
    final headerChrome = _SessionHeaderChrome.forStage(
      snapshot: snapshot,
      opening: opening,
      digitalPlay: digitalPlay,
      passStage: passStage,
      figmaRoundWin: figmaRoundWin,
      figmaChampion: figmaChampion,
      figmaPause: figmaPause,
      figmaEarlyRecap: figmaEarlyRecap,
      showRecap: _showRecap,
      showCelebrationCard: _showCelebrationCard,
      theme: theme,
      onOpenSettings: () => unawaited(_openSettings()),
      onDigitalPlayPause: () => unawaited(_pauseFromDigitalPlay()),
      onStagePause: () => unawaited(
        _run(() async {
          await ref.read(matchSessionProvider.notifier).pauseForInterruption();
          return null;
        }),
      ),
      onCloseRecap: () => setState(() => _showRecap = false),
      onCloseEarlyRecap: () {
        ref.invalidate(savedMatchProvider);
        context.go('/');
      },
      onCloseCelebrationCard: () =>
          setState(() => _showCelebrationCard = false),
      onResumePause: () => unawaited(
        _run(() async {
          await ref.read(matchSessionProvider.notifier).resume();
          return null;
        }),
      ),
    );
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _leaving || _playLocked(snapshot)) {
          return;
        }
        unawaited(_leave());
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          GamePage(
            title: stage ? headerChrome?.title : _pageTitle(snapshot),
            subtitle: stage ? headerChrome?.subtitle : null,
            showBack: !stage && !locked,
            bleed: stage,
            onBack: () => unawaited(_leave()),
            actions: headerChrome?.actions ?? const [],
            body: session.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text('$error'),
              data: (snapshot) {
                if (snapshot == null) {
                  return const Text('There is no saved match to play.');
                }
                _rememberWinner(snapshot);
                return _SessionBody(
                  snapshot: snapshot,
                  error: _error,
                  winnerId: _winnerId,
                  onWinner: (id) => setState(() => _winnerId = id),
                  onRun: _run,
                  onHome: () {
                    ref.invalidate(savedMatchProvider);
                    context.go('/');
                  },
                  onChangeSettings: () {
                    ref.invalidate(savedMatchProvider);
                    context.go(
                      '/match',
                      extra: SetupDraft(
                        roster: snapshot.roster,
                        settings: snapshot.settings,
                      ),
                    );
                  },
                  onOpenSettings: () => unawaited(_openSettings()),
                  showRecap: _showRecap,
                  onOpenRecap: () => setState(() {
                    _showRecap = true;
                    _showCelebrationCard = false;
                  }),
                  showCelebrationCard: _showCelebrationCard,
                  onOpenCelebrationCard: () => setState(() {
                    _showCelebrationCard = true;
                    _showRecap = false;
                  }),
                  guessFeedback: _guessFeedback,
                  solvedReveal: _solvedReveal,
                  onCheck: _checkArrangement,
                  onDismissDigitalFeedback: _dismissDigitalFeedback,
                );
              },
            ),
          ),
          if (_settingsOpen)
            SettingsPanel(
              animation: _settingsMotion,
              onClose: () => unawaited(_closeSettings()),
            ),
        ],
      ),
    );
  }

  void _rememberWinner(MatchSnapshot snapshot) {
    if (snapshot.phase != MatchPhase.physicalResultConfirmation) {
      _winnerId = null;
      return;
    }
    _winnerId ??= currentPlayerId(snapshot);
  }

  void _scheduleTicker(MatchSnapshot? snapshot) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _syncTicker(snapshot);
      }
    });
  }

  void _syncTicker(MatchSnapshot? snapshot) {
    final running =
        snapshot != null &&
        snapshot.phase == MatchPhase.activeTurn &&
        snapshot.timer.isRunning;
    if (running && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() {});
        }
      });
      return;
    }
    if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
    _scheduleExpiry(snapshot);
  }

  void _scheduleExpiry(MatchSnapshot? snapshot) {
    if (snapshot == null || !snapshot.judgesGuesses) {
      return;
    }
    if (snapshot.phase != MatchPhase.activeTurn ||
        snapshot.settings.timer == TurnTimerDuration.off ||
        snapshot.timer.remainingAt(DateTime.now()) > Duration.zero ||
        _expiredFor == snapshot.updatedAt) {
      return;
    }
    _expiredFor = snapshot.updatedAt;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(
        _run(() => ref.read(matchSessionProvider.notifier).expireTurn()),
      );
    });
  }

  Future<void> _run(Future<String?> Function() action) async {
    final error = await action();
    if (!mounted) {
      return;
    }
    setState(() => _error = error);
  }

  Future<void> _checkArrangement() async {
    final before = ref.read(matchSessionProvider).asData?.value;
    final error = await ref
        .read(matchSessionProvider.notifier)
        .submitArrangement();
    if (!mounted) {
      return;
    }
    final after = ref.read(matchSessionProvider).asData?.value;
    final guessed =
        error == null &&
        before?.phase == MatchPhase.activeTurn &&
        (after?.board?.guesses.length ?? 0) >
            (before?.board?.guesses.length ?? 0);
    final failHandoff = guessed && after?.phase == MatchPhase.playerHandoff;
    final winReveal =
        guessed &&
        (after?.phase == MatchPhase.roundResult ||
            after?.phase == MatchPhase.championship);
    setState(() {
      _error = error;
      _guessFeedback = failHandoff || winReveal;
      _solvedReveal = winReveal;
    });
    if (_championshipAdPending) {
      _scheduleChampionshipAdAfterPanel();
    }
  }

  void _dismissDigitalFeedback() {
    setState(() {
      _guessFeedback = false;
      _solvedReveal = false;
    });
    if (_championshipAdPending) {
      _scheduleChampionshipAdAfterPanel();
    }
  }

  Future<void> _pauseFromDigitalPlay() async {
    if (_guessFeedback) {
      setState(() {
        _guessFeedback = false;
        _solvedReveal = false;
      });
      if (_championshipAdPending) {
        _scheduleChampionshipAdAfterPanel();
      }
    }
    await _run(() async {
      await ref.read(matchSessionProvider.notifier).pauseForInterruption();
      return null;
    });
  }

  bool _playLocked(MatchSnapshot? snapshot) {
    final phase = snapshot?.phase;
    return phase == MatchPhase.activeTurn ||
        phase == MatchPhase.playerHandoff ||
        phase == MatchPhase.roundResult ||
        phase == MatchPhase.championship;
  }

  Future<void> _leave() async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    final phase = ref.read(matchSessionProvider).asData?.value?.phase;
    if (phase == MatchPhase.championship) {
      if (!mounted) {
        return;
      }
      ref.invalidate(savedMatchProvider);
      context.go('/');
      return;
    }
    await ref.read(matchSessionProvider.notifier).pauseForInterruption();
    ref.invalidate(savedMatchProvider);
    if (!mounted) {
      return;
    }
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.pop();
      }
    });
  }
}

bool _isSwapping(MatchSnapshot? snapshot) {
  return snapshot != null &&
      snapshot.phase == MatchPhase.activeTurn &&
      snapshot.judgesGuesses;
}

bool _isTurnGate(MatchSnapshot? snapshot) {
  return snapshot != null &&
      snapshot.phase == MatchPhase.playerHandoff &&
      snapshot.judgesGuesses;
}

String? _pageTitle(MatchSnapshot? snapshot) {
  if (_isSwapping(snapshot) || _isTurnGate(snapshot)) {
    return currentPlayerName(snapshot!);
  }
  if (_celebratesRound(snapshot)) {
    return null;
  }
  return 'Match';
}

bool _celebratesRound(MatchSnapshot? snapshot) {
  if (snapshot == null) {
    return false;
  }
  if (snapshot.phase == MatchPhase.championship) {
    return true;
  }
  return snapshot.phase == MatchPhase.roundResult &&
      snapshot.board?.practice != true;
}

class _SessionBody extends ConsumerWidget {
  const _SessionBody({
    required this.snapshot,
    required this.error,
    required this.winnerId,
    required this.onWinner,
    required this.onRun,
    required this.onHome,
    required this.onChangeSettings,
    required this.onOpenSettings,
    required this.showRecap,
    required this.onOpenRecap,
    required this.showCelebrationCard,
    required this.onOpenCelebrationCard,
    required this.guessFeedback,
    required this.solvedReveal,
    required this.onCheck,
    required this.onDismissDigitalFeedback,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final String? winnerId;
  final ValueChanged<String> onWinner;
  final Future<void> Function(Future<String?> Function() action) onRun;
  final VoidCallback onHome;
  final VoidCallback onChangeSettings;
  final VoidCallback onOpenSettings;
  final bool showRecap;
  final VoidCallback onOpenRecap;
  final bool showCelebrationCard;
  final VoidCallback onOpenCelebrationCard;
  final bool guessFeedback;
  final bool solvedReveal;
  final VoidCallback onCheck;
  final VoidCallback onDismissDigitalFeedback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(matchSessionProvider.notifier);
    if (snapshot.phase == MatchPhase.roundIntroduction) {
      return RoundOpeningView(
        snapshot: snapshot,
        error: error,
        onBegin: () => onRun(notifier.beginRound),
      );
    }
    final reducedMotion = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.reducedMotion,
          orElse: () => true,
        ),
      ),
    );
    final goal = evaluateMatchGoal(
      rule: snapshot.settings.winRule,
      target: snapshot.settings.targetRoundWins,
      selectedPlayerId: snapshot.settings.selectedPlayerId,
      scores: snapshot.scores,
    );

    final phase = _phase(
      context,
      notifier,
      reducedMotion: reducedMotion,
      goal: goal,
    );
    if ((guessFeedback || _isSwapping(snapshot)) &&
        snapshot.phase != MatchPhase.paused) {
      return DigitalPlayView(
        snapshot: snapshot,
        feedback: guessFeedback,
        solvedReveal: solvedReveal,
        reducedMotion: reducedMotion,
        error: error,
        onSwap: (from, to) =>
            onRun(() => notifier.moveBottle(from: from, to: to)),
        onUndo: () => onRun(notifier.undoBottleMove),
        onCheck: onCheck,
        onDismiss: onDismissDigitalFeedback,
      );
    }
    if (_isTurnGate(snapshot)) {
      return PassPhoneView(
        snapshot: snapshot,
        error: error,
        onReady: () => onRun(notifier.markReady),
      );
    }
    final theme = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        ),
      ),
    );
    if (showsFigmaRoundWin(snapshot, theme)) {
      return FigmaRoundWinView(
        snapshot: snapshot,
        reducedMotion: reducedMotion,
        error: error,
        note: goal.status == GoalStatus.ambiguous
            ? 'More than one player is at the target. '
                  'This match does not name a champion.'
            : null,
        onNextRound: goal.status == GoalStatus.inProgress
            ? () => onRun(notifier.startNextRound)
            : null,
        onEndUnfinished: goal.status == GoalStatus.ambiguous
            ? () => onRun(notifier.endEarly)
            : null,
      );
    }
    if (showsFigmaEarlyRecap(snapshot, theme)) {
      return FigmaRecapView(
        snapshot: snapshot,
        error: error,
        onPlayAgain: () => onRun(notifier.playAgain),
        onChangeSettings: onChangeSettings,
        onMainMenu: onHome,
      );
    }
    if (showsFigmaChampion(snapshot, theme)) {
      if (showRecap) {
        return FigmaRecapView(
          snapshot: snapshot,
          error: error,
          onPlayAgain: () => onRun(notifier.playAgain),
          onChangeSettings: onChangeSettings,
          onMainMenu: onHome,
        );
      }
      if (showCelebrationCard) {
        return FigmaCelebrationCardView(
          snapshot: snapshot,
          reducedMotion: reducedMotion,
        );
      }
      return FigmaChampionView(
        snapshot: snapshot,
        reducedMotion: reducedMotion,
        error: error,
        onPlayAgain: () => onRun(notifier.playAgain),
        onChangeSettings: onChangeSettings,
        onViewRecap: onOpenRecap,
        onSaveCelebrationCard: onOpenCelebrationCard,
      );
    }
    if (showsFigmaPause(snapshot, theme)) {
      return FigmaPauseView(
        snapshot: snapshot,
        error: error,
        canSkipTurn: _canSkip,
        onResume: () => onRun(notifier.resume),
        onEndMatch: () => onRun(notifier.endEarly),
        onSkipTurn: () => onRun(notifier.skipTurn),
      );
    }
    final celebrate = _celebratesRound(snapshot);
    final opening = snapshot.phase == MatchPhase.roundIntroduction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!celebrate && !opening) ...[
          _MatchHeader(
            snapshot: snapshot,
            showScores: _showsScores(snapshot.phase),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Expanded(
          child: celebrate
              ? phase.body.single
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: phase.body,
                  ),
                ),
        ),
        if (error != null || phase.actions.isNotEmpty)
          ActionFooter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) ...[
                  Text(error!, style: Theme.of(context).textTheme.bodyLarge),
                  if (phase.actions.isNotEmpty)
                    const SizedBox(height: AppSpacing.sm),
                ],
                for (var index = 0; index < phase.actions.length; index++) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.xs),
                  phase.actions[index],
                ],
              ],
            ),
          ),
      ],
    );
  }

  ({List<Widget> body, List<Widget> actions}) _phase(
    BuildContext context,
    MatchSessionController notifier, {
    required bool reducedMotion,
    required GoalEvaluation goal,
  }) {
    final text = Theme.of(context).textTheme;
    return switch (snapshot.phase) {
      MatchPhase.roundIntroduction => (body: const [], actions: const []),
      MatchPhase.playerHandoff => (
        body: [
          _playerHero(context, currentPlayerName(snapshot)),
          Text('Next: ${nextPlayerName(snapshot)}', style: text.bodyLarge),
          if (snapshot.settings.timer != TurnTimerDuration.off) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'The timer starts when the player is ready.',
              style: text.bodyLarge,
            ),
          ],
          ..._latestCount(context),
        ],
        actions: [
          _primary(
            key: const Key('player-ready'),
            label: "I'm ready",
            color: AppColors.yellow,
            onPressed: () => onRun(notifier.markReady),
          ),
          _pause(notifier),
        ],
      ),
      MatchPhase.activeTurn => (
        body: [
          if (!snapshot.judgesGuesses) ...[
            _playerHero(context, currentPlayerName(snapshot)),
            Text('Next: ${nextPlayerName(snapshot)}', style: text.bodyLarge),
            ..._timerCopy(context),
          ],
        ],
        actions: [
          if (!snapshot.judgesGuesses) ...[
            _primary(
              key: const Key('record-winner'),
              label: 'Record round winner',
              color: AppColors.hotPink,
              onPressed: () => onRun(notifier.requestWinner),
            ),
            _primary(
              key: const Key('next-player'),
              label: 'Next player',
              color: AppColors.cyan,
              onPressed: () => onRun(notifier.advancePlayer),
            ),
          ],
          if (!snapshot.judgesGuesses) _pause(notifier),
        ],
      ),
      MatchPhase.physicalResultConfirmation => (
        body: [
          Text('Who won this round?', style: text.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final player in snapshot.roster)
            _WinnerChoice(
              label: visibleName(snapshot.roster, player.id),
              selected: winnerId == player.id,
              onPressed: () => onWinner(player.id),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text('The table records this winner.', style: text.bodyLarge),
        ],
        actions: [
          _primary(
            key: const Key('confirm-winner'),
            label: 'Confirm winner',
            color: AppColors.hotPink,
            onPressed: winnerId == null
                ? null
                : () => onRun(() => notifier.confirmWinner(winnerId!)),
          ),
          _pause(notifier),
        ],
      ),
      MatchPhase.roundResult => (
        body: [
          if (snapshot.board?.practice == true) ...[
            Text(_practiceTitle(), style: text.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Practice does not score. The real round uses a new hidden order.',
              style: text.bodyLarge,
            ),
          ] else
            RoundWinView(
              snapshot: snapshot,
              reducedMotion: reducedMotion,
              note: goal.status == GoalStatus.ambiguous
                  ? 'More than one player is at the target. '
                        'This match does not name a champion.'
                  : null,
            ),
        ],
        actions: [
          if (snapshot.board?.practice == true)
            _primary(
              key: const Key('play-real-round'),
              label: 'Play the real round',
              color: AppColors.yellow,
              onPressed: () => onRun(notifier.finishPractice),
            )
          else if (goal.status == GoalStatus.inProgress)
            _primary(
              key: const Key('next-round'),
              label: 'Next round',
              color: AppColors.yellow,
              onPressed: () => onRun(notifier.startNextRound),
            ),
          if (goal.status == GoalStatus.ambiguous)
            _primary(
              key: const Key('end-unfinished'),
              label: 'End unfinished match',
              color: AppColors.cyan,
              onPressed: () => onRun(notifier.endEarly),
            ),
          if (_canCorrect) _correct(notifier),
          if (snapshot.board?.practice == true) _pause(notifier),
        ],
      ),
      MatchPhase.paused => (
        body: [
          Text('Paused', style: text.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(
            snapshot.judgesGuesses
                ? 'Resume returns to the same bottles and the same turn.'
                : 'Resume returns to ${_phaseName(snapshot.resumePhase)}. '
                      'The round order stays as it is.',
            style: text.bodyLarge,
          ),
          if (!snapshot.judgesGuesses) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(
              'The app tracks turns and scores. Someone at the table records '
              'each round winner.',
              style: text.bodyLarge,
            ),
          ],
          if (kEnableHints && snapshot.board?.hint != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Position ${snapshot.board!.hint!.position + 1} is '
              '${roundBottleLetter(snapshot.board!.labelOrder, snapshot.board!.hint!.bottle)}.',
              style: text.bodyLarge,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _PauseEditor(
            roster: snapshot.roster,
            onSave: (id, name) =>
                onRun(() => notifier.renamePlayer(playerId: id, rawName: name)),
            onAvatar: (id, index) => onRun(
              () => notifier.changeAvatar(playerId: id, avatarIndex: index),
            ),
          ),
        ],
        actions: [
          _primary(
            key: const Key('resume-match'),
            label: 'Resume',
            color: AppColors.yellow,
            onPressed: () => onRun(notifier.resume),
          ),
          if (_canSkip)
            _secondary(
              label: 'Skip turn',
              onPressed: () => onRun(notifier.skipTurn),
            ),
          if (_canHint)
            _secondary(
              key: const Key('show-hint'),
              label: 'Show a hint',
              onPressed: () => onRun(notifier.takeHint),
            ),
          if (_canAbandon)
            _secondary(
              label: 'Abandon round',
              onPressed: () => onRun(notifier.abandonRound),
            ),
          _secondary(
            label: 'End unfinished match',
            onPressed: () => onRun(notifier.endEarly),
          ),
        ],
      ),
      MatchPhase.championship => (
        body: [
          RoundWinView(
            snapshot: snapshot,
            reducedMotion: reducedMotion,
            champion: true,
          ),
        ],
        actions: [
          _primary(
            key: const Key('play-again'),
            label: 'Play again',
            color: AppColors.yellow,
            onPressed: () => onRun(notifier.playAgain),
          ),
          _primary(
            key: const Key('back-to-home'),
            label: 'Back to home',
            color: AppColors.electricBlue,
            onPressed: onHome,
          ),
        ],
      ),
      MatchPhase.unfinishedMatch => (
        body: kShowUnfinishedMatchBody
            ? [
                Text('Unfinished match', style: text.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'These are the current standings. This is not a championship.',
                  style: text.bodyLarge,
                ),
              ]
            : const [],
        actions: const [],
      ),
      MatchPhase.setup => (
        body: const [Text('This match has not opened a round yet.')],
        actions: const [],
      ),
    };
  }

  List<Widget> _timerCopy(BuildContext context) {
    if (snapshot.settings.timer == TurnTimerDuration.off) {
      return const [];
    }
    final remaining = snapshot.timer.remainingAt(DateTime.now());
    if (remaining == Duration.zero) {
      return [
        const SizedBox(height: AppSpacing.sm),
        Text(
          snapshot.judgesGuesses
              ? 'Time is up. This arrangement was not submitted.'
              : 'Time is up. Record the result or move to the next player.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ];
    }
    return [
      const SizedBox(height: AppSpacing.sm),
      Text(
        'Time left ${formatRemaining(remaining)}',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ];
  }

  Widget _playerHero(BuildContext context, String name) {
    final index = snapshot.currentPlayerIndex;
    final player = index == null
        ? snapshot.roster.first
        : snapshot.roster.firstWhere(
            (item) => item.id == snapshot.roundOrder[index],
            orElse: () => snapshot.roster.first,
          );
    final face = playerFaceFor(player.avatarIndex);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(child: PlayerFaceImage(face: face, size: 32)),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              name,
              style: Theme.of(context).textTheme.headlineSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pause(MatchSessionController notifier) {
    return _secondary(
      label: 'Pause',
      onPressed: () => onRun(() async {
        await notifier.pauseForInterruption();
        return null;
      }),
    );
  }

  Widget _correct(MatchSessionController notifier) {
    return _secondary(
      key: const Key('correct-last-result'),
      label: 'Correct last result',
      onPressed: () => onRun(notifier.correctLastResult),
    );
  }

  bool get _canCorrect {
    return !snapshot.judgesGuesses &&
        snapshot.wins.isNotEmpty &&
        !snapshot.wins.last.reversed &&
        canCorrectPhysicalResult(snapshot.phase);
  }

  bool get _canHint {
    if (!kEnableHints) {
      return false;
    }
    final board = snapshot.board;
    return board != null &&
        board.hint == null &&
        snapshot.turnCycle >= bottleHintCycle;
  }

  bool get _canSkip {
    const phases = {
      MatchPhase.playerHandoff,
      MatchPhase.activeTurn,
      MatchPhase.physicalResultConfirmation,
    };
    return snapshot.resumePhase != null &&
        phases.contains(snapshot.resumePhase);
  }

  bool get _canAbandon {
    const phases = {
      MatchPhase.roundIntroduction,
      MatchPhase.playerHandoff,
      MatchPhase.activeTurn,
      MatchPhase.physicalResultConfirmation,
    };
    return snapshot.resumePhase != null &&
        phases.contains(snapshot.resumePhase);
  }

  List<Widget> _latestCount(BuildContext context) {
    final guesses = snapshot.board?.guesses ?? const <BottleGuess>[];
    if (guesses.isEmpty) {
      return const [];
    }
    final latest = guesses.last;
    return [
      const SizedBox(height: AppSpacing.sm),
      Text(
        '${latest.correct} of ${snapshot.board!.target.length} correct.',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ];
  }

  String _practiceTitle() {
    final guesses = snapshot.board?.guesses ?? const <BottleGuess>[];
    if (guesses.isEmpty || snapshot.board == null) {
      return 'Practice';
    }
    final latest = guesses.last;
    return '${latest.correct} of ${snapshot.board!.target.length} correct';
  }
}

class _WinnerChoice extends StatelessWidget {
  const _WinnerChoice({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: GameButton(
        label: label,
        semanticsLabel: selected ? '$label, selected' : label,
        backgroundColor: selected ? AppColors.yellow : AppColors.card,
        foregroundColor: selected ? AppColors.ink : AppColors.cream,
        onPressed: onPressed,
      ),
    );
  }
}

class _PauseEditor extends ConsumerStatefulWidget {
  const _PauseEditor({
    required this.roster,
    required this.onSave,
    required this.onAvatar,
  });

  final List<Player> roster;
  final Future<void> Function(String id, String name) onSave;
  final void Function(String id, int avatarIndex) onAvatar;

  @override
  ConsumerState<_PauseEditor> createState() => _PauseEditorState();
}

class _PauseEditorState extends ConsumerState<_PauseEditor> {
  late final List<TextEditingController> _names;

  @override
  void initState() {
    super.initState();
    _names = [
      for (final player in widget.roster)
        TextEditingController(text: player.name),
    ];
  }

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.roster.length; index++) ...[
          Row(
            children: [
              buttonTap(
                ref,
                onPressed: () => widget.onAvatar(
                  widget.roster[index].id,
                  widget.roster[index].avatarIndex + 1,
                ),
                child: IconButton(
                  tooltip: 'Change icon',
                  onPressed: () => widget.onAvatar(
                    widget.roster[index].id,
                    widget.roster[index].avatarIndex + 1,
                  ),
                  icon: ClipOval(
                    child: PlayerFaceImage(
                      face: playerFaceFor(widget.roster[index].avatarIndex),
                      size: 28,
                    ),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: AppTouch.minimum,
                    minHeight: AppTouch.minimum,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextField(
                  controller: _names[index],
                  maxLength: 20,
                  decoration: InputDecoration(
                    labelText: 'Name ${index + 1}',
                    counterText: '',
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        GameButton(
          label: 'Save names',
          backgroundColor: AppColors.cyan,
          onPressed: () async {
            for (var index = 0; index < widget.roster.length; index++) {
              await widget.onSave(widget.roster[index].id, _names[index].text);
            }
          },
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

Widget _primary({
  required Key key,
  required String label,
  required Color color,
  required VoidCallback? onPressed,
}) {
  return GameButton(
    key: key,
    label: label,
    backgroundColor: color,
    onPressed: onPressed,
  );
}

Widget _secondary({
  Key? key,
  required String label,
  required VoidCallback? onPressed,
}) {
  return _QuietButton(key: key, label: label, onPressed: onPressed);
}

class _QuietButton extends ConsumerWidget {
  const _QuietButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return buttonTap(
      ref,
      onPressed: onPressed,
      child: SizedBox(
        width: double.infinity,
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.creamMuted,
            minimumSize: const Size.fromHeight(AppTouch.minimum),
            textStyle: AppTypography.button.copyWith(
              color: AppColors.creamMuted,
            ),
          ),
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }
}

class _MatchHeader extends StatelessWidget {
  const _MatchHeader({required this.snapshot, required this.showScores});

  final MatchSnapshot snapshot;
  final bool showScores;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Round ${snapshot.roundNumber} · '
          '${snapshot.settings.bottleCount} bottles',
          style: text.labelLarge,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(goalLabel(snapshot), style: text.titleMedium),
        if (showScores) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final id in standingPlayerIds(snapshot))
                _ScoreChip(
                  name: visibleName(snapshot.roster, id),
                  score: snapshot.scores[id] ?? 0,
                  color: playerColorFor(_headerRosterIndex(snapshot, id)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

int _headerRosterIndex(MatchSnapshot snapshot, String id) {
  final index = snapshot.roster.indexWhere((player) => player.id == id);
  return index < 0 ? 0 : index;
}

bool _showsScores(MatchPhase phase) {
  return phase == MatchPhase.roundIntroduction ||
      phase == MatchPhase.roundResult ||
      phase == MatchPhase.paused ||
      phase == MatchPhase.championship ||
      phase == MatchPhase.unfinishedMatch;
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({
    required this.name,
    required this.score,
    required this.color,
  });

  final String name;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox(width: 10, height: 10),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              '$name $score',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.cream),
            ),
          ],
        ),
      ),
    );
  }
}

/// Per-phase title, subtitle, and trailing controls for bleed match-flow stages.
class _SessionHeaderChrome {
  const _SessionHeaderChrome({
    required this.title,
    required this.subtitle,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;

  static const _recapCloseAsset = 'assets/images/figma/icon-close-lilac.png';

  static _SessionHeaderChrome? forStage({
    required MatchSnapshot? snapshot,
    required bool opening,
    required bool digitalPlay,
    required bool passStage,
    required bool figmaRoundWin,
    required bool figmaChampion,
    required bool figmaPause,
    required bool figmaEarlyRecap,
    required bool showRecap,
    required bool showCelebrationCard,
    required BackgroundTheme theme,
    required VoidCallback onOpenSettings,
    required VoidCallback onDigitalPlayPause,
    required VoidCallback onStagePause,
    required VoidCallback onCloseRecap,
    required VoidCallback onCloseEarlyRecap,
    required VoidCallback onCloseCelebrationCard,
    required VoidCallback onResumePause,
  }) {
    if (snapshot == null) {
      return null;
    }
    if (figmaPause) {
      final name = currentPlayerName(snapshot);
      return _SessionHeaderChrome(
        title: 'Match paused',
        subtitle: "$name's turn",
        actions: [
          CircleIconButton(
            key: const Key('pause-close'),
            tooltip: 'Resume',
            iconAsset: _recapCloseAsset,
            onPressed: onResumePause,
          ),
        ],
      );
    }
    if (showCelebrationCard && figmaChampion) {
      return _SessionHeaderChrome(
        title: 'Celebration card',
        subtitle: '',
        actions: [
          CircleIconButton(
            key: const Key('celebration-card-close'),
            tooltip: 'Close',
            iconAsset: _recapCloseAsset,
            onPressed: onCloseCelebrationCard,
          ),
        ],
      );
    }
    if (figmaEarlyRecap || (showRecap && figmaChampion)) {
      return _SessionHeaderChrome(
        title: 'What a match!',
        subtitle: recapHeaderSubtitle(snapshot),
        actions: [
          CircleIconButton(
            key: const Key('recap-close'),
            tooltip: 'Close',
            iconAsset: _recapCloseAsset,
            onPressed: figmaEarlyRecap ? onCloseEarlyRecap : onCloseRecap,
          ),
        ],
      );
    }
    if (figmaRoundWin) {
      return _SessionHeaderChrome(
        title: 'ROUND COMPLETE',
        subtitle: roundWinnerGoalLine(snapshot),
        actions: [
          CircleIconButton(
            key: const Key('round-win-settings'),
            tooltip: 'Settings',
            iconAsset: CircleIconButton.settingsAsset,
            onPressed: onOpenSettings,
          ),
        ],
      );
    }
    if (figmaChampion) {
      return _SessionHeaderChrome(
        title: 'MATCH COMPLETE',
        subtitle: championHeaderSubtitle(snapshot),
        actions: [
          CircleIconButton(
            key: const Key('champion-settings'),
            tooltip: 'Settings',
            iconAsset: CircleIconButton.settingsAsset,
            onPressed: onOpenSettings,
          ),
        ],
      );
    }
    if (!opening && !digitalPlay && !passStage && !figmaPause) {
      return null;
    }
    final title = roundOpeningLabel(snapshot.roundNumber);
    if (opening) {
      return _SessionHeaderChrome(
        title: title,
        subtitle: _roundOpeningSubtitle(snapshot, theme),
        actions: [
          CircleIconButton(
            key: const Key('round-opening-settings'),
            tooltip: 'Settings',
            iconAsset: CircleIconButton.settingsAsset,
            onPressed: onOpenSettings,
          ),
        ],
      );
    }
    if (digitalPlay) {
      return _SessionHeaderChrome(
        title: title,
        subtitle: '${snapshot.settings.bottleCount} bottles',
        actions: [
          CircleIconButton(
            key: const Key('digital-play-pause'),
            tooltip: 'Pause',
            icon: FLucideIcons.pause,
            onPressed: onDigitalPlayPause,
          ),
        ],
      );
    }
    return _SessionHeaderChrome(
      title: title,
      subtitle: _passPhoneSubtitle(snapshot, theme),
      actions: [
        CircleIconButton(
          key: const Key('pass-phone-pause'),
          tooltip: 'Pause',
          icon: FLucideIcons.pause,
          onPressed: onStagePause,
        ),
      ],
    );
  }

  static String _roundOpeningSubtitle(
    MatchSnapshot snapshot,
    BackgroundTheme theme,
  ) {
    if (theme == BackgroundTheme.christmas) {
      return '${snapshot.settings.bottleCount} bottles';
    }
    return roundOpeningScoreLine(snapshot);
  }

  static String _passPhoneSubtitle(
    MatchSnapshot snapshot,
    BackgroundTheme theme,
  ) {
    if (theme == BackgroundTheme.christmas) {
      return '${snapshot.settings.bottleCount} bottles';
    }
    return roundOpeningScoreLine(snapshot);
  }
}

String _phaseName(MatchPhase? phase) {
  return switch (phase) {
    MatchPhase.roundIntroduction => 'the round introduction',
    MatchPhase.playerHandoff => 'the player handoff',
    MatchPhase.activeTurn => 'the active turn',
    MatchPhase.physicalResultConfirmation => 'winner confirmation',
    MatchPhase.roundResult => 'the round result',
    _ => 'the saved phase',
  };
}
