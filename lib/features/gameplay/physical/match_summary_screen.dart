import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/circle_icon_button.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/section_card.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/rules/player_names.dart';
import '../board/bottle_count_picker.dart';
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

class _MatchSummaryScreenState extends ConsumerState<MatchSummaryScreen> {
  late SetupDraft _draft = widget.initial;
  var _starting = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final names = visiblePlayerNames(_draft.roster);
    final settings = _draft.settings;
    return GamePage(
      title: 'Match Setup',
      showBack: true,
      footer: Column(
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
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _CardHeader(
                    title: 'Players',
                    onEdit: _editPlayers,
                    editKey: const Key('edit-players-summary'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      0,
                      AppSpacing.sm,
                      AppSpacing.md,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceEvenly,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (
                          var index = 0;
                          index < _draft.roster.length;
                          index++
                        )
                          _PlayerChip(
                            index: index,
                            name: names[index],
                            face: playerFaceFor(
                              _draft.roster[index].avatarIndex,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardHeader(
                    title: 'Match Rules',
                    onEdit: _editRules,
                    editKey: const Key('edit-rules-summary'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _Fact(
                                label: 'WIN CONDITION',
                                value: winConditionSummary(
                                  _draft.roster,
                                  settings,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _Fact(
                                label: 'TURN TIMER',
                                value: timerSummary(settings.timer),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AspectRatio(
                          aspectRatio: 1.3,
                          child: BottleCountPicker(count: settings.bottleCount),
                        ),
                      ],
                    ),
                  ),
                ],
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

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.onEdit,
    required this.editKey,
  });

  final String title;
  final VoidCallback onEdit;
  final Key editKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(child: Text(title, style: AppTypography.emphasis)),
          CircleIconButton(
            key: editKey,
            tooltip: 'Edit $title',
            icon: Icons.edit,
            scale: 0.75,
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xxs),
        Text(value, style: AppTypography.emphasis),
      ],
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
      width: 88,
      child: Column(
        children: [
          ClipOval(child: PlayerFaceImage(face: face, size: 48)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.emphasis.copyWith(fontSize: 14),
          ),
          Text('PLAYER $seat', style: AppTypography.label),
        ],
      ),
    );
  }
}
