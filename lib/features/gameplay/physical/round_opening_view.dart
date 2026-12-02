import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../application/audio/button_press.dart';
import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/panel_small.dart';
import '../../../design_system/layout/game_viewport.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/match_snapshot.dart';
import 'match_copy.dart';
import 'player_faces.dart';

/// Shown between turns so the phone can be handed to the player about to play.
class PassPhoneView extends ConsumerWidget {
  const PassPhoneView({
    required this.snapshot,
    required this.onReady,
    required this.onPause,
    this.error,
    super.key,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onReady;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref
        .watch(settingsControllerProvider)
        .maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        );
    if (theme == BackgroundTheme.christmas) {
      return _FigmaPassPhone(
        snapshot: snapshot,
        error: error,
        onReady: onReady,
        onPause: onPause,
      );
    }
    return _BubblePassPhone(
      snapshot: snapshot,
      error: error,
      onReady: onReady,
      onPause: onPause,
    );
  }
}

/// Pre-Christmas handoff chrome (Bubble). Figma restyle is Christmas-only.
class _BubblePassPhone extends StatelessWidget {
  const _BubblePassPhone({
    required this.snapshot,
    required this.onReady,
    required this.onPause,
    this.error,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onReady;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final current = currentPlayerName(snapshot);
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
                _StageHeader(
                  label: roundOpeningLabel(snapshot.roundNumber),
                  score: roundOpeningScoreLine(snapshot),
                  onPause: onPause,
                ),
                const Spacer(flex: 1),
                const _NewRoundAnnouncement(headline: 'PASS THE PHONE!'),
                const Spacer(flex: 1),
                Expanded(
                  flex: 6,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      children: [
                        _PassTurn(snapshot: snapshot),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Hand the phone to $current.',
                          textAlign: TextAlign.center,
                          style: AppTypography.stageNote,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'The board is shared between turns.',
                          textAlign: TextAlign.center,
                          style: AppTypography.stageNote,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 1),
                if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: AppTypography.stageNote.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _BeginRoundButton(
                  label: "I'M READY",
                  buttonKey: const Key('player-ready'),
                  onPressed: onReady,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 513:13509 Player Handoff (Christmas).
class _FigmaPassPhone extends ConsumerStatefulWidget {
  const _FigmaPassPhone({
    required this.snapshot,
    required this.onReady,
    required this.onPause,
    this.error,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onReady;
  final VoidCallback onPause;

  @override
  ConsumerState<_FigmaPassPhone> createState() => _FigmaPassPhoneState();
}

class _FigmaPassPhoneState extends ConsumerState<_FigmaPassPhone>
    with SingleTickerProviderStateMixin {
  static const _headlines = <String>[
    'Your turn!',
    'Ready?',
    'Are you ready?',
    "It's your turn!",
  ];
  static const _platformAsset = 'assets/images/figma/handoff-platform.png';
  static const _spotlightSize = _HandoffSpotlight.size;
  static const _mascotWidth = 246.0;
  static const _mascotHeight = 269.0;
  static const _platformWidth = 220.0;
  static const _platformHeight = 58.0;
  static const _stageHeight = 410.0;

  static const _headlineStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
    shadows: [
      Shadow(color: Color(0xCC14052E), offset: Offset(0, 3), blurRadius: 0),
    ],
  );

  static const _titleStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const _bottlesStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const _nameStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );

  late final AnimationController _entrance;
  late final Animation<double> _fade;
  late final String _headline;

  @override
  void initState() {
    super.initState();
    _headline = _headlines[math.Random().nextInt(_headlines.length)];
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fade = CurvedAnimation(
      parent: _entrance,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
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

  String _mascotAsset() {
    final snapshot = widget.snapshot;
    if (snapshot.roundOrder.isEmpty || snapshot.roster.isEmpty) {
      return 'assets/images/mascots/Orange Paw.png';
    }
    final id = currentPlayerId(snapshot);
    final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    return 'assets/images/mascots/${playerFaceFor(player.avatarIndex).label}.png';
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final bottles = snapshot.settings.bottleCount;
    final name = currentPlayerName(snapshot);
    final reducedMotion = ref
        .watch(settingsControllerProvider)
        .maybeWhen(data: (value) => value.reducedMotion, orElse: () => true);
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
            child: FadeTransition(
              opacity: _fade,
              child: Column(
                children: [
                  _FigmaOpeningHeader(
                    title: roundOpeningLabel(snapshot.roundNumber),
                    subtitle: '$bottles bottles',
                    titleStyle: _titleStyle,
                    subtitleStyle: _bottlesStyle,
                    trailing: CircleIconButton(
                      key: const Key('pass-phone-pause'),
                      tooltip: 'Pause',
                      icon: FLucideIcons.pause,
                      onPressed: widget.onPause,
                    ),
                  ),
                  const Spacer(flex: 1),
                  Text(
                    _headline,
                    textAlign: TextAlign.center,
                    style: _headlineStyle,
                  ),
                  const Spacer(flex: 1),
                  Expanded(
                    flex: 8,
                    child: Center(
                      child: SizedBox(
                        width: _spotlightSize,
                        height: _stageHeight,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: 0,
                              child: IgnorePointer(
                                child: _HandoffSpotlight(
                                  reducedMotion: reducedMotion,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 20,
                              child: IgnorePointer(
                                child: Image.asset(
                                  _mascotAsset(),
                                  width: _mascotWidth,
                                  height: _mascotHeight,
                                  filterQuality: FilterQuality.high,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                            const Positioned(
                              top: 270,
                              child: IgnorePointer(
                                child: Image(
                                  image: AssetImage(_platformAsset),
                                  width: _platformWidth,
                                  height: _platformHeight,
                                  filterQuality: FilterQuality.high,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 318,
                              child: PanelSmallShell(
                                child: Center(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: _nameStyle,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (widget.error != null) ...[
                    Text(
                      widget.error!,
                      textAlign: TextAlign.center,
                      style: AppTypography.stageNote.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  PrimaryButton(
                    key: const Key('player-ready'),
                    label: "I'm ready",
                    semanticsLabel: "I'm ready",
                    onPressed: widget.onReady,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Handoff spotlight: static when reduced motion; looping phase frames otherwise.
class _HandoffSpotlight extends StatefulWidget {
  const _HandoffSpotlight({required this.reducedMotion});

  static const size = 320.0;
  static const shownAsset = 'assets/images/figma/spotlight-shown.png';
  static const frames = <String>[
    'assets/images/figma/spotlight-animated/Light-Phase-1.png',
    'assets/images/figma/spotlight-animated/Light-Phase-2.png',
    'assets/images/figma/spotlight-animated/Light-Phase-3.png',
    'assets/images/figma/spotlight-animated/Light-Phase-4.png',
    'assets/images/figma/spotlight-animated/Light-Phase-5.png',
    'assets/images/figma/spotlight-animated/Light-Phase-6.png',
    'assets/images/figma/spotlight-animated/Light-Phase-7.png',
    'assets/images/figma/spotlight-animated/Light-Phase-8.png',
  ];

  /// One full pulse cycle (8 phases).
  static const cycle = Duration(milliseconds: 800);

  final bool reducedMotion;

  @override
  State<_HandoffSpotlight> createState() => _HandoffSpotlightState();
}

class _HandoffSpotlightState extends State<_HandoffSpotlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: _HandoffSpotlight.cycle,
    );
  }

  @override
  void didUpdateWidget(covariant _HandoffSpotlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      _syncPulse(animate: _shouldAnimate(context));
    }
  }

  void _syncPulse({required bool animate}) {
    if (!animate) {
      _pulse.stop();
      _pulse.value = 0;
      return;
    }
    if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse(animate: _shouldAnimate(context));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  bool _shouldAnimate(BuildContext context) {
    return !widget.reducedMotion &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final animate = _shouldAnimate(context);
    if (!animate) {
      return Image.asset(
        _HandoffSpotlight.shownAsset,
        width: _HandoffSpotlight.size,
        height: _HandoffSpotlight.size,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      );
    }
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final frames = _HandoffSpotlight.frames;
        final index = (_pulse.value * frames.length).floor() % frames.length;
        return Image.asset(
          frames[index],
          width: _HandoffSpotlight.size,
          height: _HandoffSpotlight.size,
          gaplessPlayback: true,
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
        );
      },
    );
  }
}

/// Party-game introduction shown before a round begins.
class RoundOpeningView extends ConsumerWidget {
  const RoundOpeningView({
    required this.snapshot,
    required this.onBegin,
    required this.onBack,
    required this.onPause,
    required this.onSettings,
    this.error,
    super.key,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onBegin;
  final VoidCallback onBack;
  final VoidCallback onPause;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref
        .watch(settingsControllerProvider)
        .maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        );
    if (theme == BackgroundTheme.christmas) {
      return _FigmaRoundOpening(
        key: const Key('turn-order-preview'),
        snapshot: snapshot,
        error: error,
        onBegin: onBegin,
        onSettings: onSettings,
      );
    }
    return _StagePanel(
      key: const Key('turn-order-preview'),
      snapshot: snapshot,
      error: error,
      onBegin: onBegin,
      onBack: onBack,
      onPause: onPause,
    );
  }
}

/// Figma 513:13469 Round Order (Christmas).
class _FigmaRoundOpening extends StatelessWidget {
  const _FigmaRoundOpening({
    required this.snapshot,
    required this.error,
    required this.onBegin,
    required this.onSettings,
    super.key,
  });

  static const _mascotWidth = 136.0;
  static const _mascotHeight = 149.0;
  static const _fallbackMascot = 'assets/images/mascots/Orange Paw.png';

  static String _mascotAssetFor(MatchSnapshot snapshot) {
    if (snapshot.roundOrder.isEmpty || snapshot.roster.isEmpty) {
      return _fallbackMascot;
    }
    final id = snapshot.roundOrder.first;
    final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    return 'assets/images/mascots/${playerFaceFor(player.avatarIndex).label}.png';
  }

  static const _headlineColor = Color(0xFFFFE45D);
  static const _rowGap = 8.0;
  static const _rowPadH = 24.0;
  static const _avatarSize = 44.0;

  static const _headlineStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: _headlineColor,
    shadows: [
      Shadow(color: Color(0xCC14092E), offset: Offset(0, 3), blurRadius: 0),
    ],
  );

  static const _subStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const _titleStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const _bottlesStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 20 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const _nameStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const _winsStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  static const _footnoteStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: AppColors.figmaCaption,
  );

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onBegin;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final bottles = snapshot.settings.bottleCount;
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
                _FigmaOpeningHeader(
                  title: roundOpeningLabel(snapshot.roundNumber),
                  subtitle: '$bottles bottles',
                  titleStyle: _titleStyle,
                  subtitleStyle: _bottlesStyle,
                  trailing: CircleIconButton(
                    key: const Key('round-opening-settings'),
                    tooltip: 'Settings',
                    iconAsset: CircleIconButton.settingsAsset,
                    onPressed: onSettings,
                  ),
                ),
                const Spacer(flex: 1),
                Text(
                  'A fresh mix!',
                  textAlign: TextAlign.center,
                  style: _headlineStyle,
                ),
                const SizedBox(height: 6),
                const Text(
                  "Here's this round's player order.",
                  textAlign: TextAlign.center,
                  style: _subStyle,
                ),
                const Spacer(flex: 1),
                IgnorePointer(
                  child: Image.asset(
                    _mascotAssetFor(snapshot),
                    width: _mascotWidth,
                    height: _mascotHeight,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
                const Spacer(flex: 1),
                Expanded(
                  flex: 6,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      itemCount: snapshot.roundOrder.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: _rowGap),
                      itemBuilder: (context, index) {
                        return Center(
                          child: _FigmaOrderRow(
                            snapshot: snapshot,
                            index: index,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const Spacer(flex: 1),
                if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: AppTypography.stageNote.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                PrimaryButton(
                  key: const Key('begin-round'),
                  label: 'Begin round',
                  semanticsLabel: 'Begin round',
                  onPressed: onBegin,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This order repeats until someone solves the puzzle.',
                  textAlign: TextAlign.center,
                  style: _footnoteStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FigmaOpeningHeader extends StatelessWidget {
  const _FigmaOpeningHeader({
    required this.title,
    required this.subtitle,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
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
                  style: titleStyle,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: subtitleStyle,
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _FigmaOrderRow extends StatelessWidget {
  const _FigmaOrderRow({required this.snapshot, required this.index});

  final MatchSnapshot snapshot;
  final int index;

  @override
  Widget build(BuildContext context) {
    final id = snapshot.roundOrder[index];
    final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    final name = visibleName(snapshot.roster, id);
    final wins = snapshot.scores[id] ?? 0;
    final place = index + 1;
    return Semantics(
      label: '$place, $name, $wins round wins',
      child: PanelSmallShell(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: _FigmaRoundOpening._rowPadH,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '$place',
                textAlign: TextAlign.center,
                style: _FigmaRoundOpening._nameStyle,
              ),
            ),
            const SizedBox(width: 12),
            ClipOval(
              child: PlayerFaceImage(
                face: playerFaceFor(player.avatarIndex),
                size: _FigmaRoundOpening._avatarSize,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _FigmaRoundOpening._nameStyle,
                  ),
                  Text(
                    '$wins round wins',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _FigmaRoundOpening._winsStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StagePanel extends StatelessWidget {
  const _StagePanel({
    required this.snapshot,
    required this.error,
    required this.onBegin,
    required this.onBack,
    required this.onPause,
    super.key,
  });

  final MatchSnapshot snapshot;
  final String? error;
  final VoidCallback onBegin;
  final VoidCallback onBack;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final order = snapshot.settings.turnOrder;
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
                _StageHeader(
                  label: roundOpeningLabel(snapshot.roundNumber),
                  score: roundOpeningScoreLine(snapshot),
                  onBack: onBack,
                  onPause: onPause,
                ),
                const Spacer(flex: 1),
                _NewRoundAnnouncement(
                  headline: 'NEW ROUND!',
                  title: roundOpeningOrderTitle(order),
                ),
                const Spacer(flex: 1),
                Expanded(
                  flex: 6,
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      physics: const ClampingScrollPhysics(),
                      children: [_PlayerOrder(snapshot: snapshot)],
                    ),
                  ),
                ),
                const Spacer(flex: 1),
                Text(
                  roundOpeningOrderNote(order),
                  textAlign: TextAlign.center,
                  style: AppTypography.stageNote,
                ),
                const SizedBox(height: AppSpacing.sm),
                if (error != null) ...[
                  Text(
                    error!,
                    textAlign: TextAlign.center,
                    style: AppTypography.stageNote.copyWith(
                      color: AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _BeginRoundButton(
                  label: 'BEGIN ROUND',
                  buttonKey: const Key('begin-round'),
                  onPressed: onBegin,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StageHeader extends StatelessWidget {
  const _StageHeader({
    required this.label,
    required this.score,
    required this.onPause,
    this.onBack,
  });

  final String label;
  final String score;
  final VoidCallback? onBack;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (onBack == null)
              const SizedBox(
                width: CircleIconButton.chromeSize,
                height: CircleIconButton.chromeSize,
              )
            else
              CircleIconButton(
                tooltip: 'Back',
                iconAsset: CircleIconButton.backAsset,
                onPressed: onBack,
              ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _RoundPill(label: label),
                ),
              ),
            ),
            _HeaderIcon(
              tooltip: 'Pause',
              icon: FLucideIcons.pause,
              onPressed: onPause,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          score,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.stageScore,
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          height: 1,
          color: AppColors.creamMuted.withValues(alpha: 0.45),
        ),
      ],
    );
  }
}

class _HeaderIcon extends ConsumerWidget {
  const _HeaderIcon({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return buttonTap(
      ref,
      onPressed: onPressed,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon),
        color: AppColors.cream,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: AppTouch.minimum,
          minHeight: AppTouch.minimum,
        ),
      ),
    );
  }
}

class _RoundPill extends StatelessWidget {
  const _RoundPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.stagePill,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.creamMuted, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Text(label, style: AppTypography.stageKicker),
      ),
    );
  }
}

class _NewRoundAnnouncement extends StatelessWidget {
  const _NewRoundAnnouncement({required this.headline, this.title});

  final String headline;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _Sparkle(color: AppColors.stageYellow, size: 18),
              const SizedBox(width: AppSpacing.md),
              Text(headline, style: AppTypography.stageAnnouncement),
              const SizedBox(width: AppSpacing.md),
              const _Sparkle(color: AppColors.cyan, size: 14),
            ],
          ),
        ),
        if (title != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: AppTypography.stageOrder,
          ),
        ],
      ],
    );
  }
}

class _PassTurn extends StatelessWidget {
  const _PassTurn({required this.snapshot});

  final MatchSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final index = snapshot.currentPlayerIndex;
    final orderIndex =
        index == null || index < 0 || index >= snapshot.roundOrder.length
        ? 0
        : index;
    final id = snapshot.roundOrder[orderIndex];
    final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    final name = visibleName(snapshot.roster, id);
    final piece = playerColorFor(rosterIndex < 0 ? 0 : rosterIndex);
    final onPiece =
        ThemeData.estimateBrightnessForColor(piece) == Brightness.dark
        ? AppColors.cream
        : AppColors.ink;
    return Column(
      children: [
        Center(
          child: _PlayerAvatar(
            face: playerFaceFor(player.avatarIndex),
            size: 72,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            color: piece,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: AppColors.cream.withValues(alpha: 0.55),
              width: 1.5,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Center(
                child: Text(
                  "${name.toUpperCase()}'S TURN",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.stageName.copyWith(color: onPiece),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlayerOrder extends StatelessWidget {
  const _PlayerOrder({required this.snapshot});

  final MatchSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < snapshot.roundOrder.length; index++)
          _PlayerCard(snapshot: snapshot, index: index),
      ],
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({required this.snapshot, required this.index});

  final MatchSnapshot snapshot;
  final int index;

  @override
  Widget build(BuildContext context) {
    final id = snapshot.roundOrder[index];
    final rosterIndex = snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    final name = visibleName(snapshot.roster, id);
    final face = playerFaceFor(player.avatarIndex);
    final piece = playerColorFor(rosterIndex < 0 ? 0 : rosterIndex);
    final onPiece =
        ThemeData.estimateBrightnessForColor(piece) == Brightness.dark
        ? AppColors.cream
        : AppColors.ink;
    final place = index + 1;
    final last = index == snapshot.roundOrder.length - 1;
    return Semantics(
      label: '$place, $name',
      child: Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.md),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: piece,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: AppColors.cream.withValues(alpha: 0.55),
              width: 1.5,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  _SeatBadge(place: place),
                  const SizedBox(width: AppSpacing.sm),
                  _PlayerAvatar(face: face),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.stageName.copyWith(color: onPiece),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeatBadge extends StatelessWidget {
  const _SeatBadge({required this.place});

  final int place;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.cream,
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: FittedBox(child: Text('$place', style: AppTypography.stageSeat)),
      ),
    );
  }
}

class _PlayerAvatar extends StatelessWidget {
  const _PlayerAvatar({required this.face, this.size = 46});

  final PlayerFace face;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.55),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: ClipOval(
        child: PlayerFaceImage(face: face, size: size),
      ),
    );
  }
}

class _BeginRoundButton extends ConsumerWidget {
  const _BeginRoundButton({
    required this.label,
    required this.buttonKey,
    required this.onPressed,
  });

  final String label;
  final Key buttonKey;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            boxShadow: const [
              BoxShadow(
                color: PieceColors.tangerine,
                offset: Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: buttonTap(
            ref,
            onPressed: onPressed,
            child: FilledButton(
              key: buttonKey,
              style: FilledButton.styleFrom(
                elevation: 0,
                minimumSize: const Size.fromHeight(52),
                backgroundColor: AppColors.stageYellow,
                foregroundColor: AppColors.stagePanelTop,
                shape: const StadiumBorder(),
                textStyle: AppTypography.stageButton,
              ),
              onPressed: onPressed,
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.square(size),
        painter: _SparklePainter(color),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.38;
    final path = Path();
    const points = 4;
    for (var index = 0; index < points * 2; index++) {
      final radius = index.isEven ? outer : inner;
      final angle = -math.pi / 2 + index * math.pi / points;
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
