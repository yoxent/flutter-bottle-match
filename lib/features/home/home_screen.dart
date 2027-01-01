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
import '../../domain/models/background_theme.dart';
import '../../domain/models/match_phase.dart';
import '../../domain/models/match_snapshot.dart';
import '../settings/settings_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  static const _iconAsset = 'assets/images/appicon.png';
  static const _figmaLogoAsset = 'assets/images/figma/logo.png';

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
    final theme = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        ),
      ),
    );
    final reducedMotion = ref.watch(
      settingsControllerProvider.select(
        (settings) => settings.maybeWhen(
          data: (value) => value.reducedMotion,
          orElse: () => true,
        ),
      ),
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
              data: (snapshot) => _Hero(
                snapshot: snapshot,
                theme: theme,
                reducedMotion: reducedMotion,
              ),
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
  const _Hero({
    required this.snapshot,
    required this.theme,
    required this.reducedMotion,
  });

  final MatchSnapshot? snapshot;
  final BackgroundTheme theme;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final unfinished =
        snapshot != null && snapshot!.phase != MatchPhase.championship;
    final bottomPad = MediaQuery.paddingOf(context).bottom + AppSpacing.xxl;
    final holidayChrome = theme == BackgroundTheme.christmas;
    final logoAsset = holidayChrome
        ? HomeScreen._figmaLogoAsset
        : HomeScreen._iconAsset;

    final logo = Semantics(
      label: AppInfo.name,
      image: true,
      child: Image.asset(
        logoAsset,
        key: const Key('home-icon'),
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );

    final cta = PrimaryButton(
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
    );

    if (!holidayChrome) {
      return Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: Center(child: logo)),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                bottomPad,
              ),
              child: cta,
            ),
          ),
        ],
      );
    }

    return _FigmaHomeEnter(
      reducedMotion: reducedMotion,
      bottomPad: bottomPad,
      logo: logo,
      cta: cta,
    );
  }
}

/// Staggered fade + rise for the Figma home hero (logo → CTA). No game-rules row.
class _FigmaHomeEnter extends StatefulWidget {
  const _FigmaHomeEnter({
    required this.reducedMotion,
    required this.bottomPad,
    required this.logo,
    required this.cta,
  });

  final bool reducedMotion;
  final double bottomPad;
  final Widget logo;
  final Widget cta;

  @override
  State<_FigmaHomeEnter> createState() => _FigmaHomeEnterState();
}

class _FigmaHomeEnterState extends State<_FigmaHomeEnter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  late final Animation<double> _logoMotion;
  late final Animation<double> _ctaMotion;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _logoMotion = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0, 0.17, curve: Cubic(0.28, 0, 0.18, 1)),
    );
    _ctaMotion = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.03, 0.19, curve: Cubic(0.28, 0, 0.18, 1)),
    );
    _applyMotionPreference();
  }

  @override
  void didUpdateWidget(covariant _FigmaHomeEnter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      _applyMotionPreference();
    }
  }

  void _applyMotionPreference() {
    if (widget.reducedMotion) {
      _enter.value = 1;
      return;
    }
    if (_enter.value == 0 && !_enter.isAnimating) {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: Center(
            child: AnimatedBuilder(
              animation: _logoMotion,
              builder: (context, child) {
                return Opacity(
                  opacity: _logoMotion.value,
                  child: Transform.translate(
                    offset: Offset(0, 36 * (1 - _logoMotion.value)),
                    child: child,
                  ),
                );
              },
              child: widget.logo,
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
              widget.bottomPad,
            ),
            child: AnimatedBuilder(
              animation: _ctaMotion,
              builder: (context, child) {
                return Opacity(
                  opacity: _ctaMotion.value,
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - _ctaMotion.value)),
                    child: child,
                  ),
                );
              },
              child: widget.cta,
            ),
          ),
        ),
      ],
    );
  }
}
