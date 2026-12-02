import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/panel_small.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/rules/match_constraints.dart';
import 'setup_draft.dart';

/// Phase 2 rules: round wins, bottles, and turn timer.
class MatchSetupScreen extends ConsumerStatefulWidget {
  const MatchSetupScreen({
    required this.initial,
    this.replaceMatchId,
    this.returnToSummary = false,
    super.key,
  });

  final SetupDraft initial;
  final String? replaceMatchId;
  final bool returnToSummary;

  @override
  ConsumerState<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends ConsumerState<MatchSetupScreen>
    with SingleTickerProviderStateMixin {
  static const _panelTimerAsset = 'assets/images/figma/panel-timer.png';
  static const _panelWidth = PanelSmall.faceWidth;

  /// `panel-timer.png` is 378×147 with blur bleed around a 342×116 face.
  static const _panelTimerImageWidth = 378.0;
  static const _panelTimerImageHeight = 147.0;
  static const _panelTimerBleedX = (_panelTimerImageWidth - _panelWidth) / 2;
  static const _panelTimerBleedTop = 4.0;
  static const _panelTimerBleedBottom =
      _panelTimerImageHeight - 116.0 - _panelTimerBleedTop;
  static const _timerPillNarrowDefault =
      'assets/images/figma/timer-pill-narrow-default.png';
  static const _timerPillNarrowSelected =
      'assets/images/figma/timer-pill-narrow-selected.png';
  static const _timerPillWideDefault =
      'assets/images/figma/timer-pill-wide-default.png';
  static const _timerPillWideSelected =
      'assets/images/figma/timer-pill-wide-selected.png';
  static const _timerPillNarrowWidth = 59.0;
  static const _timerPillWideWidth = 68.0;
  static const _timerPillHeight = 44.0;
  static const _timerPillMinTapHeight = 48.0;

  late var _target = widget.initial.settings.targetRoundWins;
  late var _bottles = widget.initial.settings.bottleCount;
  late var _timer = widget.initial.settings.timer;

  late final AnimationController _entrance;
  late final Animation<double> _row0;
  late final Animation<double> _row1;
  late final Animation<double> _row2;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _row0 = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
    );
    _row1 = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.125, 0.875, curve: Curves.easeOutCubic),
    );
    _row2 = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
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
      title: 'Match Setup',
      showBack: true,
      footer: Align(
        child: PrimaryButton(
          key: const Key('continue-match-setup'),
          label: 'Continue',
          onPressed: _continue,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _StaggeredEntrance(
              animation: _row0,
              translateBegin: 40,
              child: _FigmaRuleStepper(
                title: 'Round wins',
                helper:
                    'Choose ${MatchConstraints.minTarget}–${MatchConstraints.maxTarget} wins',
                value: _target,
                fewerKey: const Key('fewer-round-wins'),
                moreKey: const Key('more-round-wins'),
                fewerTooltip: 'Fewer round wins',
                moreTooltip: 'More round wins',
                onFewer: _target <= MatchConstraints.minTarget
                    ? null
                    : () => setState(() => _target -= 1),
                onMore: _target >= MatchConstraints.maxTarget
                    ? null
                    : () => setState(() => _target += 1),
              ),
            ),
            const SizedBox(height: 12),
            _StaggeredEntrance(
              animation: _row1,
              translateBegin: 36,
              child: _FigmaRuleStepper(
                title: 'Bottles',
                helper:
                    'Choose ${MatchConstraints.minBottles}–${MatchConstraints.maxBottles} bottles',
                value: _bottles,
                fewerKey: const Key('fewer-bottles'),
                moreKey: const Key('more-bottles'),
                fewerTooltip: 'Fewer bottles',
                moreTooltip: 'More bottles',
                onFewer: _bottles <= MatchConstraints.minBottles
                    ? null
                    : () => setState(() => _bottles -= 1),
                onMore: _bottles >= MatchConstraints.maxBottles
                    ? null
                    : () => setState(() => _bottles += 1),
              ),
            ),
            const SizedBox(height: 12),
            _StaggeredEntrance(
              animation: _row2,
              translateBegin: 32,
              child: _FigmaTimerPanel(
                timer: _timer,
                onSelect: (next) => setState(() => _timer = next),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SetupDraft _draft() {
    final previous = widget.initial.settings;
    return widget.initial.copyWith(
      settings: MatchSettings(
        winRule: previous.winRule,
        targetRoundWins: _target,
        selectedPlayerId: previous.selectedPlayerId,
        bottleCount: _bottles,
        timer: _timer,
        turnOrder: previous.turnOrder,
        rejectPreviousCombinations: previous.rejectPreviousCombinations,
        physicalEquipmentConfirmed: true,
      ),
    );
  }

  void _continue() {
    final draft = _draft();
    if (widget.returnToSummary) {
      Navigator.of(context).pop(draft);
      return;
    }
    final replace = widget.replaceMatchId;
    final location = replace == null
        ? '/match/summary'
        : Uri(
            path: '/match/summary',
            queryParameters: {'replace': replace},
          ).toString();
    context.push(location, extra: draft);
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

class _FigmaRuleStepper extends StatelessWidget {
  const _FigmaRuleStepper({
    required this.title,
    required this.helper,
    required this.value,
    required this.fewerKey,
    required this.moreKey,
    required this.fewerTooltip,
    required this.moreTooltip,
    required this.onFewer,
    required this.onMore,
  });

  final String title;
  final String helper;
  final int value;
  final Key fewerKey;
  final Key moreKey;
  final String fewerTooltip;
  final String moreTooltip;
  final VoidCallback? onFewer;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: '$value',
        child: PanelSmallShell(
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.crewPlayerName,
                    ),
                    Text(
                      helper,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.crewPlayerSeat.copyWith(
                        color: AppColors.figmaCaption,
                      ),
                    ),
                  ],
                ),
              ),
              CircleIconButton(
                key: fewerKey,
                tooltip: fewerTooltip,
                iconAsset: CircleIconButton.subtractAsset,
                scale: 0.75,
                onPressed: onFewer,
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: AppTypography.headline.copyWith(
                    fontFamily: AppFontFamily.display,
                    color: AppColors.figmaCount,
                  ),
                ),
              ),
              CircleIconButton(
                key: moreKey,
                tooltip: moreTooltip,
                iconAsset: CircleIconButton.addAsset,
                scale: 0.75,
                onPressed: onMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FigmaTimerPanel extends StatelessWidget {
  const _FigmaTimerPanel({required this.timer, required this.onSelect});

  final TurnTimerDuration timer;
  final ValueChanged<TurnTimerDuration> onSelect;

  @override
  Widget build(BuildContext context) {
    // Layout footprint stays 342 (matches sibling panels / GamePage pad).
    // Blur bleed paints outside via OverflowBox into the page gutters.
    return Center(
      child: SizedBox(
        width: _MatchSetupScreenState._panelWidth,
        height: _MatchSetupScreenState._panelTimerImageHeight,
        child: OverflowBox(
          alignment: Alignment.center,
          minWidth: _MatchSetupScreenState._panelTimerImageWidth,
          maxWidth: _MatchSetupScreenState._panelTimerImageWidth,
          child: SizedBox(
            width: _MatchSetupScreenState._panelTimerImageWidth,
            height: _MatchSetupScreenState._panelTimerImageHeight,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                IgnorePointer(
                  child: Image.asset(
                    _MatchSetupScreenState._panelTimerAsset,
                    width: _MatchSetupScreenState._panelTimerImageWidth,
                    height: _MatchSetupScreenState._panelTimerImageHeight,
                    filterQuality: FilterQuality.high,
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _MatchSetupScreenState._panelTimerBleedX + AppSpacing.lg,
                    _MatchSetupScreenState._panelTimerBleedTop,
                    _MatchSetupScreenState._panelTimerBleedX + AppSpacing.lg,
                    _MatchSetupScreenState._panelTimerBleedBottom,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Turn timer',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.crewPlayerName,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final entry
                              in TurnTimerDuration.values.indexed) ...[
                            if (entry.$1 > 0)
                              const SizedBox(width: AppSpacing.xs),
                            _FigmaTimerPill(
                              key: Key('timer-pill-${entry.$2.name}'),
                              duration: entry.$2,
                              label: _timerPillLabel(entry.$2),
                              selected: timer == entry.$2,
                              onTap: () => onSelect(entry.$2),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FigmaTimerPill extends StatelessWidget {
  const _FigmaTimerPill({
    required this.duration,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final TurnTimerDuration duration;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final narrow = duration == TurnTimerDuration.off;
    final width = narrow
        ? _MatchSetupScreenState._timerPillNarrowWidth
        : _MatchSetupScreenState._timerPillWideWidth;
    final asset = switch ((narrow, selected)) {
      (true, true) => _MatchSetupScreenState._timerPillNarrowSelected,
      (true, false) => _MatchSetupScreenState._timerPillNarrowDefault,
      (false, true) => _MatchSetupScreenState._timerPillWideSelected,
      (false, false) => _MatchSetupScreenState._timerPillWideDefault,
    };

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: SizedBox(
            width: width,
            height: _MatchSetupScreenState._timerPillMinTapHeight,
            child: Center(
              child: SizedBox(
                width: width,
                height: _MatchSetupScreenState._timerPillHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      asset,
                      width: width,
                      height: _MatchSetupScreenState._timerPillHeight,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.crewPlayerSeat.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _timerPillLabel(TurnTimerDuration timer) {
  return switch (timer) {
    TurnTimerDuration.off => 'Off',
    TurnTimerDuration.seconds10 => '10s',
    TurnTimerDuration.seconds20 => '20s',
    TurnTimerDuration.seconds30 => '30s',
  };
}
