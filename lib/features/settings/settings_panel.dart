import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../application/controllers/settings_controller.dart';
import '../../design_system/components/buttons/circle_icon_button.dart';
import '../../design_system/components/buttons/figma_toggle.dart';
import '../../design_system/components/panel_small.dart';
import '../../design_system/components/section_card.dart';
import '../../design_system/components/volume_slider.dart';
import '../../design_system/layout/game_viewport.dart';
import '../../design_system/tokens/spacing.dart';
import '../../design_system/tokens/typography.dart';
import '../../domain/models/background_theme.dart';

/// Flip to true to show Background theme in settings. Kept for holiday/off-season.
const kShowBackgroundThemeSelector = false;

/// Flip to true to show the session cartridge (How to play / Skip turn).
const kShowHowToPlayPanel = true;

/// Settings overlay over a dimmed scrim (Figma node `520:5473`). Close sits
/// where the home settings icon is.
class SettingsPanel extends ConsumerStatefulWidget {
  const SettingsPanel({
    required this.animation,
    required this.onClose,
    super.key,
  });

  final Animation<double> animation;
  final VoidCallback onClose;

  @override
  ConsumerState<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends ConsumerState<SettingsPanel> {
  String? _error;

  static const _sessionAsset = PanelSmall.asset;
  static const _closeIconAsset = 'assets/images/figma/icon-close-lilac.png';
  static const _preferencesAsset = 'assets/images/figma/panel-timer.png';

  /// Session uses `panel-small.png` (378×112 with blur around 342×84 face).
  static const _sessionImageWidth = PanelSmall.imageWidth;
  static const _sessionImageHeight = PanelSmall.imageHeight;
  static const _sessionBleedX = PanelSmall.bleedX;
  static const _sessionBleedTop = PanelSmall.bleedTop;
  static const _sessionBleedBottom = PanelSmall.bleedBottom;

  /// Preferences use `panel-timer.png` (378×147 with blur around 342×116 face).
  static const _preferencesImageWidth = 378.0;
  static const _preferencesImageHeight = 147.0;
  static const _preferencesBleedX =
      (_preferencesImageWidth - PanelSmall.faceWidth) / 2;
  static const _preferencesBleedTop = 4.0;
  static const _preferencesBleedBottom =
      _preferencesImageHeight - 116.0 - _preferencesBleedTop;
  static const _cartridgeGap = 16.0;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final fade = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final media = MediaQuery.of(context);
    final side =
        math.max(0.0, (media.size.width - GameViewport.maxWidth) / 2) +
        AppSpacing.lg;

    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: fade,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onClose,
            child: const ColoredBox(color: Color(0x99000000)),
          ),
        ),
        FadeTransition(
          opacity: fade,
          child: settings.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data: (value) => Align(
              alignment: Alignment.center,
              child: Material(
                key: const Key('settings-panel'),
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: _sessionImageWidth,
                  ),
                  child: SingleChildScrollView(
                    // Panel images are 378 wide (shadow bleed); no
                    // horizontal inset or the face content wraps/overflows.
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xl,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _VolumeCartridge(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              VolumeSlider(
                                id: 'master',
                                label: 'Master volume',
                                percent: value.masterVolume,
                                onChanged: (percent) => _save(
                                  () => ref
                                      .read(settingsControllerProvider.notifier)
                                      .setMasterVolume(percent),
                                ),
                              ),
                              const SizedBox(height: 2),
                              VolumeSlider(
                                id: 'music',
                                label: 'Background music',
                                percent: value.bgmVolume,
                                onChanged: (percent) => _save(
                                  () => ref
                                      .read(settingsControllerProvider.notifier)
                                      .setBgmVolume(percent),
                                ),
                              ),
                              const SizedBox(height: 2),
                              VolumeSlider(
                                id: 'effects',
                                label: 'Sound effects',
                                percent: value.sfxVolume,
                                onChanged: (percent) => _save(
                                  () => ref
                                      .read(settingsControllerProvider.notifier)
                                      .setSfxVolume(percent),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: _cartridgeGap),
                        SizedBox(
                          width: _preferencesImageWidth,
                          height: _preferencesImageHeight,
                          child: Stack(
                            children: [
                              IgnorePointer(
                                child: Image.asset(
                                  _preferencesAsset,
                                  width: _preferencesImageWidth,
                                  height: _preferencesImageHeight,
                                  filterQuality: FilterQuality.high,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              Positioned.fill(
                                child: Padding(
                                  // Face pad 16/28/16/28 + panel-timer blur bleed.
                                  padding: const EdgeInsets.fromLTRB(
                                    _preferencesBleedX + 28,
                                    _preferencesBleedTop + 16,
                                    _preferencesBleedX + 28,
                                    _preferencesBleedBottom + 16,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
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
                                      const SizedBox(height: 8),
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
                              ),
                            ],
                          ),
                        ),
                        if (kShowHowToPlayPanel) ...[
                          const SizedBox(height: _cartridgeGap),
                          _Cartridge(
                            asset: _sessionAsset,
                            imageWidth: _sessionImageWidth,
                            imageHeight: _sessionImageHeight,
                            // Face pad 14/28/19/28 + panel-small blur bleed.
                            contentPadding: const EdgeInsets.fromLTRB(
                              _sessionBleedX + 28,
                              _sessionBleedTop + 14,
                              _sessionBleedX + 28,
                              _sessionBleedBottom + 19,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                              'settings-how-to-play',
                                            ),
                                            label: 'How to play',
                                            onTap: _openHowToPlay,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.centerRight,
                                          child: Opacity(
                                            opacity: 0.45,
                                            child: Text(
                                              'Skip turn',
                                              style: AppTypography.settingsRow,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (kShowBackgroundThemeSelector) ...[
                          const SizedBox(height: _cartridgeGap),
                          SectionCard(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: FSelect<BackgroundTheme>.rich(
                              key: const Key('background-theme'),
                              label: const Text('Background theme'),
                              format: (theme) => theme.label,
                              size: FTextFieldSizeVariant.lg,
                              control: FSelectControl.lifted(
                                value: value.backgroundTheme,
                                onChange: (theme) {
                                  if (theme == null) {
                                    return;
                                  }
                                  _save(
                                    () => ref
                                        .read(
                                          settingsControllerProvider.notifier,
                                        )
                                        .setBackgroundTheme(theme),
                                  );
                                },
                              ),
                              children: [
                                for (final theme in BackgroundTheme.values)
                                  FSelectItem(
                                    key: Key('background-theme-${theme.name}'),
                                    title: Text(theme.label),
                                    value: theme,
                                  ),
                              ],
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            _error!,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: media.padding.top + AppSpacing.md,
          right: side,
          child: FadeTransition(
            opacity: fade,
            child: CircleIconButton(
              key: const Key('close-settings'),
              tooltip: 'Close settings',
              iconAsset: _closeIconAsset,
              onPressed: widget.onClose,
            ),
          ),
        ),
      ],
    );
  }

  void _openHowToPlay() {
    widget.onClose();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.push('/match/howto');
    });
  }

  void _save(Future<void> Function() action) {
    setState(() => _error = null);
    unawaited(
      action().catchError((Object _) {
        if (mounted) {
          setState(() => _error = 'Could not save that setting.');
        }
      }),
    );
  }
}

class _VolumeCartridge extends StatelessWidget {
  const _VolumeCartridge({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: PanelRecap.imageWidth,
      height: PanelRecap.imageHeight,
      child: Stack(
        children: [
          IgnorePointer(
            child: Image.asset(
              PanelRecap.asset,
              width: PanelRecap.imageWidth,
              height: PanelRecap.imageHeight,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
          Positioned.fill(
            child: Padding(
              // Face pad 0/20/0/20 + panel-recap blur bleed.
              padding: const EdgeInsets.fromLTRB(
                PanelRecap.bleedX + 20,
                PanelRecap.bleedTop,
                PanelRecap.bleedX + 20,
                PanelRecap.bleedBottom,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [child],
              ),
            ),
          ),
        ],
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
            // Visual only; row GestureDetector owns the tap.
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
    // Layout hugs the 22px label; hit area expands without growing the row.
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
              Text(label, style: AppTypography.settingsRow),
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
