import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/models/player.dart';
import '../../../domain/rules/match_constraints.dart';
import '../../../domain/rules/player_names.dart';
import 'edit_player_screen.dart';
import 'player_faces.dart';
import 'setup_draft.dart';
import 'setup_stepper.dart';

/// Phase 1 player count and roster before match setup.
class GatherCrewScreen extends ConsumerStatefulWidget {
  const GatherCrewScreen({
    this.initial,
    this.replaceMatchId,
    this.returnToSummary = false,
    super.key,
  });

  final SetupDraft? initial;
  final String? replaceMatchId;
  final bool returnToSummary;

  @override
  ConsumerState<GatherCrewScreen> createState() => _GatherCrewScreenState();
}

class _GatherCrewScreenState extends ConsumerState<GatherCrewScreen> {
  late final List<_CrewSeat> _seats;
  late MatchSettings _settings;

  static const _figmaPanelAsset = 'assets/images/figma/panel.png';
  static const _figmaNextAsset = 'assets/images/figma/next.png';
  static const _figmaPanelWidth = 342.0;
  static const _figmaPanelHeight = 84.0;
  static const _figmaNextSize = 24.0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) {
      _seats = [
        for (var index = 0; index < MatchConstraints.minPlayers; index++)
          _CrewSeat(name: 'Player ${index + 1}', avatarIndex: index),
      ];
      _settings = const MatchSettings();
      return;
    }
    _seats = [
      for (final player in initial.roster)
        _CrewSeat(name: player.name, avatarIndex: player.avatarIndex),
    ];
    _settings = initial.settings;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref
        .watch(settingsControllerProvider)
        .maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        );
    final holidayChrome = theme == BackgroundTheme.christmas;

    return GamePage(
      title: 'Gather your crew',
      showBack: true,
      footer: Align(
        child: PrimaryButton(
          key: const Key('continue-crew'),
          label: 'Continue',
          semanticsLabel: 'Continue',
          onPressed: _continue,
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (holidayChrome)
              _FigmaPlayersPanel(
                count: _seats.length,
                onFewer: _seats.length <= MatchConstraints.minPlayers
                    ? null
                    : () => _setCount(_seats.length - 1),
                onMore: _seats.length >= MatchConstraints.maxPlayers
                    ? null
                    : () => _setCount(_seats.length + 1),
              )
            else
              Center(
                child: SetupStepper(
                  value: _seats.length,
                  fewerLabel: 'Fewer players',
                  moreLabel: 'More players',
                  fewerKey: const Key('fewer-players'),
                  moreKey: const Key('more-players'),
                  onFewer: _seats.length <= MatchConstraints.minPlayers
                      ? null
                      : () => _setCount(_seats.length - 1),
                  onMore: _seats.length >= MatchConstraints.maxPlayers
                      ? null
                      : () => _setCount(_seats.length + 1),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  for (var index = 0; index < _seats.length; index++) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: _RosterRow(
                        index: index,
                        name: _seats[index].name,
                        face: playerFaceFor(_seats[index].avatarIndex),
                        figma: holidayChrome,
                        onTap: () => _editPlayer(index),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setCount(int count) {
    final next = count.clamp(
      MatchConstraints.minPlayers,
      MatchConstraints.maxPlayers,
    );
    if (next == _seats.length) {
      return;
    }
    setState(() {
      while (_seats.length < next) {
        final number = _seats.length + 1;
        _seats.add(
          _CrewSeat(name: 'Player $number', avatarIndex: _nextAvatar()),
        );
      }
      while (_seats.length > next) {
        _seats.removeLast();
      }
    });
  }

  int _nextAvatar() {
    final used = {for (final seat in _seats) seat.avatarIndex};
    for (var index = 0; index < playerFaces.length; index++) {
      if (!used.contains(index)) {
        return index;
      }
    }
    return _seats.length % playerFaces.length;
  }

  Future<void> _editPlayer(int index) async {
    final seat = _seats[index];
    final used = <int>{
      for (var other = 0; other < _seats.length; other++)
        if (other != index) _seats[other].avatarIndex,
    };
    final result = await Navigator.of(context).push<EditPlayerResult>(
      PageRouteBuilder<EditPlayerResult>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) {
          return EditPlayerScreen(
            index: index,
            name: seat.name,
            avatarIndex: seat.avatarIndex,
            usedAvatars: used,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      _seats[index] = _CrewSeat(
        name: result.name,
        avatarIndex: result.avatarIndex,
      );
    });
  }

  void _continue() {
    final draft = SetupDraft(roster: _roster(), settings: _settings);
    if (widget.returnToSummary) {
      Navigator.of(context).pop(draft);
      return;
    }
    final replace = widget.replaceMatchId;
    final location = replace == null
        ? '/match/setup'
        : Uri(
            path: '/match/setup',
            queryParameters: {'replace': replace},
          ).toString();
    context.push(location, extra: draft);
  }

  List<Player> _roster() {
    return [
      for (var index = 0; index < _seats.length; index++)
        Player(
          id: 'player-${index + 1}',
          name: normalizePlayerName(_seats[index].name, index + 1),
          avatarIndex: _seats[index].avatarIndex,
        ),
    ];
  }
}

class _CrewSeat {
  const _CrewSeat({required this.name, required this.avatarIndex});

  final String name;
  final int avatarIndex;
}

/// Figma players cartridge: label left, − / count / + right.
class _FigmaPlayersPanel extends StatelessWidget {
  const _FigmaPlayersPanel({
    required this.count,
    required this.onFewer,
    required this.onMore,
  });

  final int count;
  final VoidCallback? onFewer;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: '$count',
        child: SizedBox(
          width: _GatherCrewScreenState._figmaPanelWidth,
          height: _GatherCrewScreenState._figmaPanelHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Image.asset(
                  _GatherCrewScreenState._figmaPanelAsset,
                  width: _GatherCrewScreenState._figmaPanelWidth,
                  height: _GatherCrewScreenState._figmaPanelHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Players',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.crewPlayerName,
                          ),
                          Text(
                            '2–10 on one phone',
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
                      key: const Key('fewer-players'),
                      tooltip: 'Fewer players',
                      iconAsset: CircleIconButton.subtractAsset,
                      scale: 0.75,
                      onPressed: onFewer,
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.center,
                        style: AppTypography.headline.copyWith(
                          fontFamily: AppFontFamily.display,
                          color: AppColors.figmaCount,
                        ),
                      ),
                    ),
                    CircleIconButton(
                      key: const Key('more-players'),
                      tooltip: 'More players',
                      iconAsset: CircleIconButton.addAsset,
                      scale: 0.75,
                      onPressed: onMore,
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

class _RosterRow extends StatelessWidget {
  const _RosterRow({
    required this.index,
    required this.name,
    required this.face,
    required this.figma,
    required this.onTap,
  });

  final int index;
  final String name;
  final PlayerFace face;
  final bool figma;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final seat = (index + 1).toString().padLeft(2, '0');
    final display = name.trim().isEmpty ? 'Player ${index + 1}' : name.trim();
    final panelAsset = figma
        ? _GatherCrewScreenState._figmaPanelAsset
        : SetupStepper.defaultPanelAsset;
    final panelWidth = figma
        ? _GatherCrewScreenState._figmaPanelWidth
        : SetupStepper.defaultPanelWidth;
    final panelHeight = figma
        ? _GatherCrewScreenState._figmaPanelHeight
        : SetupStepper.defaultPanelHeight;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: Key('crew-player-$index'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: SizedBox(
          width: panelWidth,
          height: panelHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Image.asset(
                  panelAsset,
                  width: panelWidth,
                  height: panelHeight,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  children: [
                    Hero(
                      tag: 'player-avatar-$index',
                      child: ClipOval(
                        child: PlayerFaceImage(face: face, size: 48),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            display,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.crewPlayerName,
                          ),
                          Text(
                            'PLAYER $seat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.crewPlayerSeat.copyWith(
                              color: figma
                                  ? AppColors.figmaCaption
                                  : AppTypography.crewPlayerSeat.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (figma)
                      IgnorePointer(
                        child: Image.asset(
                          _GatherCrewScreenState._figmaNextAsset,
                          width: _GatherCrewScreenState._figmaNextSize,
                          height: _GatherCrewScreenState._figmaNextSize,
                          filterQuality: FilterQuality.high,
                          excludeFromSemantics: true,
                        ),
                      )
                    else
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.cream.withValues(alpha: 0.7),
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
