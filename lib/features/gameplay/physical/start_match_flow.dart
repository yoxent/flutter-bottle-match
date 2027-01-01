import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../application/controllers/match_session_controller.dart';
import '../../../design_system/components/buttons/game_button.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import 'setup_draft.dart';

/// Starts a match from a [SetupDraft], including replace confirmation.
Future<void> startMatchFromDraft({
  required BuildContext context,
  required WidgetRef ref,
  required SetupDraft draft,
  String? replaceMatchId,
  void Function(String message)? onError,
  void Function(bool starting)? onStarting,
}) async {
  onStarting?.call(true);
  final outcome = await ref
      .read(matchSessionProvider.notifier)
      .startMatch(roster: draft.roster, settings: draft.settings);
  if (!context.mounted) {
    return;
  }
  switch (outcome) {
    case StartMatchReady():
      onStarting?.call(false);
      unawaited(context.push('/match/play'));
    case StartMatchNeedsConfirmation(:final existing):
      final authorized = existing.matchId == replaceMatchId;
      if (!authorized) {
        final replace = await confirmReplaceSavedMatch(context);
        if (!context.mounted) {
          return;
        }
        if (replace != true) {
          onStarting?.call(false);
          return;
        }
      }
      final confirmed = await ref
          .read(matchSessionProvider.notifier)
          .startMatch(
            roster: draft.roster,
            settings: draft.settings,
            replaceConfirmed: true,
          );
      if (!context.mounted) {
        return;
      }
      onStarting?.call(false);
      if (confirmed is StartMatchReady) {
        unawaited(context.push('/match/play'));
        return;
      }
      onError?.call(
        confirmed is StartMatchRejected
            ? confirmed.reason
            : 'The match could not be started.',
      );
    case StartMatchRejected(:final reason):
      onStarting?.call(false);
      onError?.call(reason);
  }
}

Future<bool?> confirmReplaceSavedMatch(BuildContext context) {
  return showFDialog<bool>(
    context: context,
    useSafeArea: true,
    builder: (context, style, animation) {
      return FDialog(
        semanticsLabel: 'Replace the saved match',
        builder: (context, style) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Replace the saved match?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'An unfinished match is saved on this device. '
                  'Starting a new one replaces it.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                GameButton(
                  key: const Key('confirm-replace-match'),
                  label: 'Replace match',
                  backgroundColor: AppColors.hotPink,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
                const SizedBox(height: AppSpacing.sm),
                GameButton(
                  key: const Key('cancel-replace-match'),
                  label: 'Keep saved match',
                  backgroundColor: AppColors.yellow,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
