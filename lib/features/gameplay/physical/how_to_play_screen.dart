import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/radii.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../board/bottle_faces.dart';
import '../board/milk_bottle.dart';
import 'setup_draft.dart';
import 'start_match_flow.dart';

/// Opt-out tutorial shown once unless the player chooses don't show again.
class HowToPlayScreen extends ConsumerStatefulWidget {
  const HowToPlayScreen({
    required this.initial,
    this.replaceMatchId,
    super.key,
  });

  final SetupDraft initial;
  final String? replaceMatchId;

  @override
  ConsumerState<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends ConsumerState<HowToPlayScreen> {
  var _dontShowAgain = false;
  var _starting = false;
  String? _error;

  static const _steps = <(String, String)>[
    (
      'Arrange the bottles',
      'Drag and drop, or tap two bottles, to swap their positions.',
    ),
    (
      'Check your arrangement',
      'One valid Check uses your turn. See how many positions match, then pass the phone.',
    ),
    (
      'Win the round',
      'Match the whole hidden order to earn 1 round win. The round ends immediately.',
    ),
    (
      'Win the match',
      'First to the chosen round-win target wins. Turn order is shuffled every round.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GamePage(
      title: 'How to play',
      showBack: true,
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null) ...[
            Text(_error!, style: AppTypography.body),
            const SizedBox(height: AppSpacing.sm),
          ],
          Align(
            child: PrimaryButton(
              key: const Key('got-it'),
              label: _starting ? 'Starting' : 'Got it',
              onPressed: _starting ? null : _gotIt,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            key: const Key('dont-show-again'),
            onTap: () => setState(() => _dontShowAgain = !_dontShowAgain),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: _dontShowAgain,
                  onChanged: (value) {
                    setState(() => _dontShowAgain = value ?? false);
                  },
                  side: const BorderSide(color: AppColors.cream),
                  activeColor: AppColors.yellow,
                  checkColor: AppColors.ink,
                ),
                Text("Don't show again", style: AppTypography.body),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _HeroShelf(),
            const SizedBox(height: AppSpacing.lg),
            for (var index = 0; index < _steps.length; index++) ...[
              if (index > 0) const SizedBox(height: AppSpacing.md),
              _StepRow(
                number: index + 1,
                title: _steps[index].$1,
                body: _steps[index].$2,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _gotIt() async {
    if (_dontShowAgain) {
      await ref
          .read(settingsControllerProvider.notifier)
          .setHideHowToPlay(true);
    }
    if (!mounted) {
      return;
    }
    await startMatchFromDraft(
      context: context,
      ref: ref,
      draft: widget.initial,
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
  }
}

class _HeroShelf extends StatelessWidget {
  const _HeroShelf();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Column(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < 5; index++) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.xs),
                  SizedBox(
                    width: 40,
                    height: 60,
                    child: MilkBottle(
                      asset: bottleFaceFor(index).asset,
                      selected: false,
                    ),
                  ),
                ],
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(AppRadii.pill),
            ),
            child: const SizedBox(width: double.infinity, height: 14),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.ink,
          child: Text(
            '$number',
            style: AppTypography.label.copyWith(color: AppColors.ink),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.emphasis),
              const SizedBox(height: AppSpacing.xxs),
              Text(body, style: AppTypography.body),
            ],
          ),
        ),
      ],
    );
  }
}
