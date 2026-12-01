import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../application/controllers/settings_controller.dart';
import '../../design_system/components/buttons/circle_icon_button.dart';
import '../../design_system/components/buttons/game_switch.dart';
import '../../design_system/components/section_card.dart';
import '../../design_system/components/volume_slider.dart';
import '../../design_system/layout/game_viewport.dart';
import '../../design_system/tokens/colors.dart';
import '../../design_system/tokens/radii.dart';
import '../../design_system/tokens/spacing.dart';
import '../../domain/models/background_theme.dart';

/// Flip to true to show Background theme in settings. Kept for holiday/off-season.
const kShowBackgroundThemeSelector = false;

/// Bottom sheet settings over a dimmed scrim. The close control sits where the
/// home settings icon is.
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

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final fade = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: widget.animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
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
        SlideTransition(
          position: slide,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: 0.88,
              widthFactor: 1,
              child: Material(
                key: const Key('settings-panel'),
                color: AppColors.card,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.md,
                    ),
                    child: settings.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Text('$error'),
                      data: (value) => ListView(
                        children: [
                          GameSwitch(
                            value: value.soundEnabled,
                            semanticsLabel: 'Sound',
                            label: const Text('Sound'),
                            description: const Text(
                              'Turns music and effects off.',
                            ),
                            onChange: (enabled) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setSoundEnabled(enabled),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          VolumeSlider(
                            id: 'master',
                            label: 'Master',
                            percent: value.masterVolume,
                            onChanged: (percent) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setMasterVolume(percent),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          VolumeSlider(
                            id: 'music',
                            label: 'Music',
                            percent: value.bgmVolume,
                            onChanged: (percent) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setBgmVolume(percent),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          VolumeSlider(
                            id: 'effects',
                            label: 'Effects',
                            percent: value.sfxVolume,
                            onChanged: (percent) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setSfxVolume(percent),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          GameSwitch(
                            value: value.hapticsEnabled,
                            semanticsLabel: 'Haptics',
                            label: const Text('Haptics'),
                            description: const Text(
                              'Vibration separate from sound.',
                            ),
                            onChange: (enabled) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setHapticsEnabled(enabled),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          GameSwitch(
                            value: value.reducedMotion,
                            semanticsLabel: 'Reduced motion',
                            label: const Text('Reduced motion'),
                            description: const Text(
                              'Short fades instead of movement.',
                            ),
                            onChange: (enabled) => _save(
                              () => ref
                                  .read(settingsControllerProvider.notifier)
                                  .setReducedMotion(enabled),
                            ),
                          ),
                          if (kShowBackgroundThemeSelector) ...[
                            const SizedBox(height: AppSpacing.md),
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
                                      key: Key(
                                        'background-theme-${theme.name}',
                                      ),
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
        ),
        Positioned(
          top: media.padding.top + AppSpacing.md,
          right: side,
          child: CircleIconButton(
            key: const Key('close-settings'),
            tooltip: 'Close settings',
            icon: FLucideIcons.x,
            onPressed: widget.onClose,
          ),
        ),
      ],
    );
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
