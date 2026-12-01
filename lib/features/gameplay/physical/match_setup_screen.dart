import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/section_card.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/configuration.dart';
import '../../../domain/rules/match_constraints.dart';
import 'setup_draft.dart';
import 'setup_stepper.dart';

/// Phase 2 rules: round wins, bottles, and turn timer.
class MatchSetupScreen extends StatefulWidget {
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
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  late var _target = widget.initial.settings.targetRoundWins;
  late var _bottles = widget.initial.settings.bottleCount;
  late var _timer = widget.initial.settings.timer;

  @override
  Widget build(BuildContext context) {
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RuleHeader(
              title: 'Round wins',
              subtitle:
                  'Choose ${MatchConstraints.minTarget}–${MatchConstraints.maxTarget} wins',
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: SetupStepper(
                value: _target,
                fewerLabel: 'Fewer round wins',
                moreLabel: 'More round wins',
                fewerKey: const Key('fewer-round-wins'),
                moreKey: const Key('more-round-wins'),
                onFewer: _target <= MatchConstraints.minTarget
                    ? null
                    : () => setState(() => _target -= 1),
                onMore: _target >= MatchConstraints.maxTarget
                    ? null
                    : () => setState(() => _target += 1),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _RuleHeader(
              title: 'Bottles',
              subtitle:
                  'Choose ${MatchConstraints.minBottles}–${MatchConstraints.maxBottles} bottles',
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: SetupStepper(
                value: _bottles,
                fewerLabel: 'Fewer bottles',
                moreLabel: 'More bottles',
                fewerKey: const Key('fewer-bottles'),
                moreKey: const Key('more-bottles'),
                onFewer: _bottles <= MatchConstraints.minBottles
                    ? null
                    : () => setState(() => _bottles -= 1),
                onMore: _bottles >= MatchConstraints.maxBottles
                    ? null
                    : () => setState(() => _bottles += 1),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Turn timer', style: AppTypography.emphasis),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (final entry in TurnTimerDuration.values.indexed) ...[
                        if (entry.$1 > 0) const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _TimerPill(
                            key: Key('timer-pill-${entry.$2.name}'),
                            label: _timerPillLabel(entry.$2),
                            selected: _timer == entry.$2,
                            onTap: () => setState(() => _timer = entry.$2),
                          ),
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

class _RuleHeader extends StatelessWidget {
  const _RuleHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.emphasis),
        Text(subtitle, style: AppTypography.label),
      ],
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.yellow : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? AppColors.yellow
              : AppColors.cream.withValues(alpha: 0.45),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(
              color: selected ? AppColors.ink : AppColors.cream,
              fontWeight: FontWeight.w800,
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
    TurnTimerDuration.seconds30 => '30s',
    TurnTimerDuration.seconds60 => '60s',
    TurnTimerDuration.seconds90 => '90s',
  };
}
