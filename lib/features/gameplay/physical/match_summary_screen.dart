import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/models/player.dart';
import '../../../domain/rules/player_names.dart';
import '../board/bottle_count_picker.dart';
import '../board/bottle_faces.dart';
import '../board/milk_bottle.dart';
import 'gather_crew_screen.dart';
import 'match_copy.dart';
import 'match_setup_screen.dart';
import 'player_faces.dart';
import 'setup_draft.dart';
import 'start_match_flow.dart';

/// Confirmation overview before how-to-play or match start.
class MatchSummaryScreen extends ConsumerStatefulWidget {
  const MatchSummaryScreen({
    required this.initial,
    this.replaceMatchId,
    super.key,
  });

  final SetupDraft initial;
  final String? replaceMatchId;

  @override
  ConsumerState<MatchSummaryScreen> createState() => _MatchSummaryScreenState();
}

class _MatchSummaryScreenState extends ConsumerState<MatchSummaryScreen>
    with SingleTickerProviderStateMixin {
  static const showBottleCountPicker = false;

  static const _playersTicketAsset =
      'assets/images/figma/review-ticket-players.png';
  static const _rulesTicketAsset =
      'assets/images/figma/review-ticket-rules.png';
  static const _ticketWidth = 342.0;
  static const _playersTicketHeight = 160.0;
  static const _rulesTicketHeight = 374.0;
  static const _ticketPadding = EdgeInsets.fromLTRB(19, 7, 19, 15);
  static const _ticketHeadingHeight = 48.0;
  static const _ticketSectionGap = 10.0;

  late SetupDraft _draft = widget.initial;
  var _starting = false;
  String? _error;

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
      curve: const Interval(0.1375, 0.875, curve: Curves.easeOutCubic),
    );
    _row2 = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.275, 1.0, curve: Curves.easeOutCubic),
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

    final names = visiblePlayerNames(_draft.roster);
    final settings = _draft.settings;
    return GamePage(
      title: 'Match Setup',
      showBack: true,
      footer: _StaggeredEntrance(
        animation: _row2,
        translateBegin: 28,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Text(_error!, style: AppTypography.body),
              const SizedBox(height: AppSpacing.sm),
            ],
            Align(
              child: PrimaryButton(
                key: const Key('continue-summary'),
                label: _starting ? 'Starting' : 'Continue',
                onPressed: _starting ? null : _continue,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _StaggeredEntrance(
              animation: _row0,
              translateBegin: 40,
              child: Center(
                child: _ReviewPlayersTicket(
                  names: names,
                  roster: _draft.roster,
                  onEdit: _editPlayers,
                ),
              ),
            ),
            const SizedBox(height: 13),
            _StaggeredEntrance(
              animation: _row1,
              translateBegin: 36,
              child: Center(
                child: _ReviewRulesTicket(
                  roster: _draft.roster,
                  settings: settings,
                  onEdit: _editRules,
                  showBottleCountPicker: showBottleCountPicker,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editPlayers() async {
    final updated = await Navigator.of(context).push<SetupDraft>(
      PageRouteBuilder<SetupDraft>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) {
          return GatherCrewScreen(
            initial: _draft,
            replaceMatchId: widget.replaceMatchId,
            returnToSummary: true,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    setState(() => _draft = updated);
  }

  Future<void> _editRules() async {
    final updated = await Navigator.of(context).push<SetupDraft>(
      PageRouteBuilder<SetupDraft>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) {
          return MatchSetupScreen(
            initial: _draft,
            replaceMatchId: widget.replaceMatchId,
            returnToSummary: true,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
    if (updated == null || !mounted) {
      return;
    }
    setState(() => _draft = updated);
  }

  Future<void> _continue() async {
    setState(() => _error = null);
    final hideHowToPlay = ref
        .read(settingsControllerProvider)
        .maybeWhen(data: (value) => value.hideHowToPlay, orElse: () => false);
    if (hideHowToPlay) {
      await startMatchFromDraft(
        context: context,
        ref: ref,
        draft: _draft,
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
      return;
    }
    final replace = widget.replaceMatchId;
    final location = replace == null
        ? '/match/howto'
        : Uri(
            path: '/match/howto',
            queryParameters: {'replace': replace},
          ).toString();
    await context.push(location, extra: _draft);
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

class _ReviewPlayersTicket extends StatelessWidget {
  const _ReviewPlayersTicket({
    required this.names,
    required this.roster,
    required this.onEdit,
  });

  final List<String> names;
  final List<Player> roster;
  final VoidCallback onEdit;

  static const _ticketTitle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: AppColors.figmaTicketTitle,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _MatchSummaryScreenState._ticketWidth,
      height: _MatchSummaryScreenState._playersTicketHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              _MatchSummaryScreenState._playersTicketAsset,
              width: _MatchSummaryScreenState._ticketWidth,
              height: _MatchSummaryScreenState._playersTicketHeight,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: _MatchSummaryScreenState._ticketPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _MatchSummaryScreenState._ticketHeadingHeight,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Players', style: _ticketTitle),
                      ),
                      CircleIconButton(
                        key: const Key('edit-players-summary'),
                        tooltip: 'Edit Players',
                        icon: Icons.edit,
                        scale: 0.75,
                        onPressed: onEdit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: _MatchSummaryScreenState._ticketSectionGap,
                ),
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: roster.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return _PlayerChip(
                        index: index,
                        name: names[index],
                        face: playerFaceFor(roster[index].avatarIndex),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRulesTicket extends StatelessWidget {
  const _ReviewRulesTicket({
    required this.roster,
    required this.settings,
    required this.onEdit,
    required this.showBottleCountPicker,
  });

  final List<Player> roster;
  final MatchSettings settings;
  final VoidCallback onEdit;
  final bool showBottleCountPicker;

  static const _ticketTitle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: AppColors.figmaTicketTitle,
  );

  static const _factLabel = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 11 * 0.05,
    color: AppColors.figmaTicketFactLabel,
  );

  static const _factValue = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w700,
    color: AppColors.figmaTicketFactValue,
  );

  static const _timerValue = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 18,
    height: 26 / 18,
    fontWeight: FontWeight.w700,
    color: AppColors.figmaTicketTimerValue,
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _MatchSummaryScreenState._ticketWidth,
      height: _MatchSummaryScreenState._rulesTicketHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              _MatchSummaryScreenState._rulesTicketAsset,
              width: _MatchSummaryScreenState._ticketWidth,
              height: _MatchSummaryScreenState._rulesTicketHeight,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            padding: _MatchSummaryScreenState._ticketPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _MatchSummaryScreenState._ticketHeadingHeight,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Match Rules', style: _ticketTitle),
                      ),
                      CircleIconButton(
                        key: const Key('edit-rules-summary'),
                        tooltip: 'Edit Match Rules',
                        icon: Icons.edit,
                        scale: 0.75,
                        onPressed: onEdit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: _MatchSummaryScreenState._ticketSectionGap,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _Fact(
                              label: 'WIN CONDITION',
                              value: winConditionSummary(roster, settings),
                              labelStyle: _factLabel,
                              valueStyle: _factValue,
                            ),
                          ),
                          const SizedBox(width: 12),
                          _Fact(
                            label: 'TURN TIMER',
                            value: timerCardLabel(settings.timer),
                            labelStyle: _factLabel,
                            valueStyle: _timerValue,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: _ReviewBottleRack(count: settings.bottleCount),
                      ),
                      if (showBottleCountPicker) ...[
                        const SizedBox(height: AppSpacing.md),
                        AspectRatio(
                          aspectRatio: 1.3,
                          child: BottleCountPicker(count: settings.bottleCount),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
  });

  final String label;
  final String value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 1),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _ReviewBottleRack extends StatelessWidget {
  const _ReviewBottleRack({required this.count});

  final int count;

  static const _frameWidth = 304.0;
  static const _horizontalPadding = 33.0;
  static const _bottleOverlap = 28.36 * BottleArt.width / 45.0;

  @override
  Widget build(BuildContext context) {
    final stride = BottleArt.width - _bottleOverlap;
    final rowWidth = BottleArt.width + (count > 1 ? (count - 1) * stride : 0);
    const innerWidth = _frameWidth - _horizontalPadding * 2;
    final bottleRow = SizedBox(
      width: rowWidth,
      height: BottleArt.height,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          for (var i = 0; i < count; i++)
            Positioned(
              left: i * stride,
              child: SizedBox(
                width: BottleArt.width,
                height: BottleArt.height,
                child: MilkBottle(
                  asset: bottleFaceFor(i).asset,
                  selected: false,
                ),
              ),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final frameHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : null;
        return SizedBox(
          width: _frameWidth,
          height: frameHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.figmaRackBorder),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.figmaRackGradientTop,
                  AppColors.figmaRackGradientBottom,
                ],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _horizontalPadding,
                  ),
                  child: ClipRect(
                    child: SizedBox(
                      width: innerWidth,
                      height: BottleArt.height,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: rowWidth > innerWidth
                            ? const ClampingScrollPhysics()
                            : const NeverScrollableScrollPhysics(),
                        children: [bottleRow],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({
    required this.index,
    required this.name,
    required this.face,
  });

  final int index;
  final String name;
  final PlayerFace face;

  @override
  Widget build(BuildContext context) {
    final seat = (index + 1).toString().padLeft(2, '0');
    return SizedBox(
      width: 70,
      height: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(child: PlayerFaceImage(face: face, size: 48)),
          const SizedBox(height: 1),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.crewPlayerName.copyWith(
              fontSize: 12,
              height: 14 / 12,
            ),
          ),
          Text(
            'PLAYER $seat',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.crewPlayerSeat.copyWith(
              fontSize: 10,
              height: 12 / 10,
              color: AppColors.figmaCaption,
            ),
          ),
        ],
      ),
    );
  }
}
