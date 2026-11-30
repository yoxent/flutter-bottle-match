import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/controllers/saved_match_controller.dart';
import '../../application/controllers/settings_controller.dart';
import '../../core/constants/app_info.dart';
import '../../design_system/components/buttons/circle_icon_button.dart';
import '../../design_system/components/buttons/primary_button.dart';
import '../../design_system/components/game_page.dart';
import '../../design_system/tokens/spacing.dart';
import '../../domain/models/match_phase.dart';
import '../../domain/models/match_snapshot.dart';
import '../settings/settings_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const _iconAsset = 'assets/images/appicon.png';

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settingsMotion;
  var _settingsOpen = false;

  @override
  void initState() {
    super.initState();
    _settingsMotion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void dispose() {
    _settingsMotion.dispose();
    super.dispose();
  }

  bool get _reduceMotion {
    return ref
        .read(settingsControllerProvider)
        .maybeWhen(data: (value) => value.reducedMotion, orElse: () => true);
  }

  Future<void> _openSettings() async {
    if (_settingsOpen) {
      return;
    }
    setState(() => _settingsOpen = true);
    if (_reduceMotion) {
      _settingsMotion.value = 1;
      return;
    }
    await _settingsMotion.forward();
  }

  Future<void> _closeSettings() async {
    if (!_settingsOpen) {
      return;
    }
    if (_reduceMotion) {
      _settingsMotion.value = 0;
      if (mounted) {
        setState(() => _settingsOpen = false);
      }
      return;
    }
    await _settingsMotion.reverse();
    if (mounted) {
      setState(() => _settingsOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(savedMatchProvider);
    final settings = ref.watch(settingsControllerProvider);
    final reducedMotion = settings.maybeWhen(
      data: (value) => value.reducedMotion,
      orElse: () => true,
    );

    return PopScope(
      canPop: !_settingsOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _settingsOpen) {
          _closeSettings();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          GamePage(
            showHeaderArt: false,
            showNavDivider: false,
            showDanglingLights: true,
            reducedMotion: reducedMotion,
            actions: [
              Opacity(
                opacity: _settingsOpen ? 0 : 1,
                child: IgnorePointer(
                  ignoring: _settingsOpen,
                  child: CircleIconButton(
                    tooltip: 'Settings',
                    iconAsset: CircleIconButton.settingsAsset,
                    onPressed: _openSettings,
                  ),
                ),
              ),
            ],
            body: saved.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text(
                  'Saved match unavailable\n$error',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              data: (snapshot) => _Hero(snapshot: snapshot),
            ),
          ),
          if (_settingsOpen)
            SettingsPanel(animation: _settingsMotion, onClose: _closeSettings),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.snapshot});

  final MatchSnapshot? snapshot;

  @override
  Widget build(BuildContext context) {
    final unfinished =
        snapshot != null && snapshot!.phase != MatchPhase.championship;
    final bottomPad = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;

    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: Center(
            child: Semantics(
              label: AppInfo.name,
              image: true,
              // Intrinsic app icon size — no max box or BoxFit scale.
              child: Image.asset(
                HomeScreen._iconAsset,
                key: const Key('home-icon'),
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              bottomPad,
            ),
            child: PrimaryButton(
              key: const Key('new-game'),
              label: 'Create A Match',
              semanticsLabel: 'Create A Match',
              onPressed: () {
                final replaceId = unfinished ? snapshot!.matchId : null;
                context.push(
                  replaceId == null
                      ? '/match'
                      : Uri(
                          path: '/match',
                          queryParameters: {'replace': replaceId},
                        ).toString(),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
