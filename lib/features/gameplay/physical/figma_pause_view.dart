import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../application/audio/button_press.dart';
import '../../../application/controllers/settings_controller.dart';
import '../../../design_system/components/buttons/figma_toggle.dart';
import '../../../design_system/components/buttons/press_motion.dart';
import '../../../design_system/components/buttons/primary_button.dart';
import '../../../design_system/components/game_page.dart';
import '../../../design_system/components/panel_small.dart';
import '../../../design_system/layout/game_viewport.dart';
import '../../../design_system/tokens/colors.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../design_system/tokens/typography.dart';
import '../../../domain/models/background_theme.dart';
import '../../../domain/models/match_phase.dart';
import '../../../domain/models/match_snapshot.dart';
import 'player_faces.dart';

/// Christmas pause (Figma `513:13754`). Bubble keeps the legacy pause body.
bool showsFigmaPause(MatchSnapshot? snapshot, BackgroundTheme theme) {
  return theme == BackgroundTheme.christmas &&
      snapshot != null &&
      snapshot.phase == MatchPhase.paused;
}

/// Pause & settings screen while a Christmas match is paused.
class FigmaPauseView extends ConsumerStatefulWidget {
  const FigmaPauseView({
    required this.snapshot,
    required this.onResume,
    required this.onEndMatch,
    required this.onSkipTurn,
    this.canSkipTurn = false,
    this.error,
    super.key,
  });

  final MatchSnapshot snapshot;
  final VoidCallback onResume;
  final VoidCallback onEndMatch;
  final VoidCallback onSkipTurn;
  final bool canSkipTurn;
  final String? error;

  @override
  ConsumerState<FigmaPauseView> createState() => _FigmaPauseViewState();
}

class _FigmaPauseViewState extends ConsumerState<FigmaPauseView> {
  var _confirmingEnd = false;
  String? _settingsError;

  static const _preferencesAsset =
      'assets/images/figma/settings-cartridge-preferences.png';
  static const _preferencesImageWidth = 378.0;
  static const _preferencesImageHeight = 177.0;
  static const _preferencesBleedX = (_preferencesImageWidth - 342.0) / 2;
  static const _preferencesBleedTop = 4.0;
  static const _preferencesBleedBottom = 27.0;

  static const _sessionAsset = PanelSmall.asset;
  static const _cartridgeGap = 16.0;

  static const _mascotWidth = 158.0;
  static const _mascotHeight = 175.0;
  static const _fallbackMascot = 'assets/images/mascots/Orange Paw.png';

  static const _pausedStyle = TextStyle(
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

  static const _endMatchStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: Color(0xFFFF2D55),
  );

  /// Whose turn was active when paused; else first in this round's order.
  static String _mascotAssetFor(MatchSnapshot snapshot) {
    if (snapshot.roster.isEmpty) {
      return _fallbackMascot;
    }
    final order = snapshot.roundOrder;
    String? id;
    final index = snapshot.currentPlayerIndex;
    if (index != null && index >= 0 && index < order.length) {
      id = order[index];
    } else if (order.isNotEmpty) {
      id = order.first;
    }
    final rosterIndex = id == null
        ? -1
        : snapshot.roster.indexWhere((player) => player.id == id);
    final player = rosterIndex < 0
        ? snapshot.roster.first
        : snapshot.roster[rosterIndex];
    return 'assets/images/mascots/${playerFaceFor(player.avatarIndex).label}.png';
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        SafeArea(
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
                child: settings.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text('$error')),
                  data: (value) => Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              IgnorePointer(
                                child: Image.asset(
                                  _mascotAssetFor(widget.snapshot),
                                  width: _mascotWidth,
                                  height: _mascotHeight,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'PAUSED',
                                textAlign: TextAlign.center,
                                style: _pausedStyle,
                              ),
                              const SizedBox(height: 18),
                              PrimaryButton(
                                key: const Key('resume-match'),
                                label: 'Resume match',
                                onPressed: widget.onResume,
                              ),
                              const SizedBox(height: 50),
                              _Cartridge(
                                asset: _preferencesAsset,
                                imageWidth: _preferencesImageWidth,
                                imageHeight: _preferencesImageHeight,
                                contentPadding: const EdgeInsets.fromLTRB(
                                  _preferencesBleedX + 28,
                                  _preferencesBleedTop + 16,
                                  _preferencesBleedX + 28,
                                  _preferencesBleedBottom + 21,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _ToggleRow(
                                      label: 'Sound effects',
                                      value: value.soundEnabled,
                                      onChanged: (enabled) => _save(
                                        () => ref
                                            .read(
                                              settingsControllerProvider
                                                  .notifier,
                                            )
                                            .setSoundEnabled(enabled),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _ToggleRow(
                                      label: 'Haptics',
                                      value: value.hapticsEnabled,
                                      onChanged: (enabled) => _save(
                                        () => ref
                                            .read(
                                              settingsControllerProvider
                                                  .notifier,
                                            )
                                            .setHapticsEnabled(enabled),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    _ToggleRow(
                                      label: 'Reduced motion',
                                      value: value.reducedMotion,
                                      onChanged: (enabled) => _save(
                                        () => ref
                                            .read(
                                              settingsControllerProvider
                                                  .notifier,
                                            )
                                            .setReducedMotion(enabled),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: _cartridgeGap),
                              _Cartridge(
                                asset: _sessionAsset,
                                imageWidth: PanelSmall.imageWidth,
                                imageHeight: PanelSmall.imageHeight,
                                contentPadding: const EdgeInsets.fromLTRB(
                                  PanelSmall.bleedX + 28,
                                  PanelSmall.bleedTop + 14,
                                  PanelSmall.bleedX + 28,
                                  PanelSmall.bleedBottom + 19,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(
                                      height: 22,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Align(
                                              alignment: Alignment.centerLeft,
                                              child: _LinkLabel(
                                                key: const Key(
                                                  'pause-how-to-play',
                                                ),
                                                label: 'How to play',
                                                onTap: () => context.push(
                                                  '/match/howto?view=1',
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Align(
                                              alignment:
                                                  Alignment.centerRight,
                                              child: widget.canSkipTurn
                                                  ? _LinkLabel(
                                                      key: const Key(
                                                        'pause-skip-turn',
                                                      ),
                                                      label: 'Skip turn',
                                                      onTap:
                                                          widget.onSkipTurn,
                                                    )
                                                  : Opacity(
                                                      opacity: 0.45,
                                                      child: Text(
                                                        'Skip turn',
                                                        style: AppTypography
                                                            .settingsRow,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Group hint unlocks after 3 complete turn cycles.',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.crewPlayerSeat
                                          .copyWith(
                                            color: AppColors.figmaCaption,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_settingsError != null ||
                                  widget.error != null) ...[
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  _settingsError ?? widget.error!,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.body.copyWith(
                                    color: AppColors.danger,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: Center(
                          child: GestureDetector(
                            key: const Key('end-match'),
                            onTap: () =>
                                setState(() => _confirmingEnd = true),
                            behavior: HitTestBehavior.opaque,
                            child: const Text(
                              'End match',
                              style: _endMatchStyle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_confirmingEnd)
          _EndMatchConfirmDialog(
            onCancel: () => setState(() => _confirmingEnd = false),
            onConfirm: () {
              setState(() => _confirmingEnd = false);
              widget.onEndMatch();
            },
          ),
      ],
    );
  }

  void _save(Future<void> Function() action) {
    setState(() => _settingsError = null);
    unawaited(
      action().catchError((Object _) {
        if (mounted) {
          setState(() => _settingsError = 'Could not save that setting.');
        }
      }),
    );
  }
}

/// Figma `592:22791` — End this match? confirmation over a dim scrim.
class _EndMatchConfirmDialog extends StatelessWidget {
  const _EndMatchConfirmDialog({
    required this.onCancel,
    required this.onConfirm,
  });

  static const _panelAsset =
      'assets/images/UI/screen/panels/panel-confirm.png';
  static const _buttonAsset = 'assets/images/UI/buttons/confirm-button.png';

  static const _imageWidth = 386.0;
  static const _imageHeight = 226.0;
  static const _faceWidth = 350.0;
  static const _faceHeight = 195.0;
  static const _bleedX = (_imageWidth - _faceWidth) / 2;
  static const _bleedTop = 4.0;
  static const _bleedBottom = _imageHeight - _faceHeight - _bleedTop;

  static const _titleStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 27,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const _bodyStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: Color(0xFFCCB5EB),
  );

  static const _cancelStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: Colors.white,
  );

  static const _confirmLabelStyle = TextStyle(
    fontFamily: AppFontFamily.display,
    fontSize: 19,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    color: Color(0xFF3D1A05),
  );

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCancel,
            child: const ColoredBox(color: Color(0x99000000)),
          ),
          Center(
            child: SizedBox(
              width: _imageWidth,
              height: _imageHeight,
              child: Stack(
                children: [
                  IgnorePointer(
                    child: Image.asset(
                      _panelAsset,
                      width: _imageWidth,
                      height: _imageHeight,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _bleedX + 22,
                      _bleedTop + 19,
                      _bleedX + 22,
                      _bleedBottom + 24,
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'End this match?',
                          textAlign: TextAlign.center,
                          style: _titleStyle,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Finish this session and view the current scores.',
                          textAlign: TextAlign.center,
                          style: _bodyStyle,
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: Center(
                                  child: GestureDetector(
                                    key: const Key('end-match-cancel'),
                                    onTap: onCancel,
                                    behavior: HitTestBehavior.opaque,
                                    child: const Text(
                                      'Cancel',
                                      style: _cancelStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            _ConfirmButton(
                              key: const Key('end-match-confirm'),
                              onPressed: onConfirm,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmButton extends ConsumerWidget {
  const _ConfirmButton({required this.onPressed, super.key});

  static const width = 164.0;
  static const height = 56.0;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final face = SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IgnorePointer(
            child: Image.asset(
              _EndMatchConfirmDialog._buttonAsset,
              width: width,
              height: height,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          IgnorePointer(
            child: Text(
              'End match',
              textAlign: TextAlign.center,
              style: _EndMatchConfirmDialog._confirmLabelStyle,
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      label: 'End match',
      excludeSemantics: true,
      child: buttonTap(
        ref,
        onPressed: onPressed,
        child: PressMotion(
          onPressed: onPressed,
          extent: height,
          child: face,
        ),
      ),
    );
  }
}

class _Cartridge extends StatelessWidget {
  const _Cartridge({
    required this.asset,
    required this.imageWidth,
    required this.imageHeight,
    required this.contentPadding,
    required this.child,
  });

  final String asset;
  final double imageWidth;
  final double imageHeight;
  final EdgeInsets contentPadding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: imageWidth,
      height: imageHeight,
      child: Stack(
        children: [
          IgnorePointer(
            child: Image.asset(
              asset,
              width: imageWidth,
              height: imageHeight,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          Padding(padding: contentPadding, child: child),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: FigmaToggle.trackHeight,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.settingsRow,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            IgnorePointer(
              child: FigmaToggle(
                semanticsLabel: label,
                value: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkLabel extends StatelessWidget {
  const _LinkLabel({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 143.0;
        final hitExtraY = (AppTouch.minimum - 22).clamp(0.0, double.infinity);
        return SizedBox(
          height: 22,
          width: width,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Text(
                label,
                textAlign: TextAlign.right,
                style: AppTypography.settingsRow,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: -hitExtraY / 2,
                height: 22 + hitExtraY,
                child: GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
