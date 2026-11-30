import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/controllers/settings_controller.dart';
import '../../domain/models/background_theme.dart';
import '../tokens/spacing.dart';
import '../layout/game_viewport.dart';
import 'action_footer.dart';
import 'buttons/circle_icon_button.dart';
import 'hero_dangling_lights.dart';
import 'nav_header_backdrop.dart';
import 'nav_pearl_sweep.dart';

class GamePage extends ConsumerWidget {
  const GamePage({
    required this.body,
    this.title,
    this.showBack = false,
    this.onBack,
    this.actions = const [],
    this.footer,
    this.bleed = false,
    this.showHeaderArt = true,
    this.showNavDivider = true,
    this.showDanglingLights = false,
    this.reducedMotion = true,
    super.key,
  });

  final String? title;
  final Widget body;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? footer;

  /// Lets [body] paint the whole screen, including behind the system bars.
  final bool bleed;

  /// Draws [NavHeaderBackdrop]. Off on surfaces that only need controls.
  final bool showHeaderArt;

  /// Christmas pearl strip over the header bottom edge. Off when unused.
  final bool showNavDivider;

  /// Fairy-light strands (line / lights / glow / ornaments) above the header.
  final bool showDanglingLights;

  /// When true, ornament shine stays still.
  final bool reducedMotion;

  bool get _hasHeader => showBack || title != null || actions.isNotEmpty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final christmas =
        ref
            .watch(settingsControllerProvider)
            .maybeWhen(
              data: (value) => value.backgroundTheme,
              orElse: () => BackgroundTheme.christmas,
            ) ==
        BackgroundTheme.christmas;
    final showBackdrop = showHeaderArt && _hasHeader;
    final showPearl = christmas && showNavDivider && showBackdrop;
    final showLights = christmas && showDanglingLights;

    // Page stack, bottom → top:
    // bg (AppBackground) → body → header → pearl → lights → controls.
    final topInset = MediaQuery.paddingOf(context).top;
    final controlsTop = topInset + AppSpacing.md;
    final controlsBottom = controlsTop + CircleIconButton.chromeSize;
    final pearlTop = showPearl
        ? NavHeaderBackdrop.tileHeight - NavPearlSweep.tileHeight / 2
        : 0.0;
    final pearlBottom = showPearl ? pearlTop + NavPearlSweep.tileHeight : 0.0;
    final headerHeight = math.max(
      math.max(
        showBackdrop ? NavHeaderBackdrop.tileHeight : 0.0,
        controlsBottom,
      ),
      pearlBottom,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // Transparent Material so the whole page owns taps (décor under the
        // route cannot steal them through empty scaffold gaps).
        body: Material(
          type: MaterialType.transparency,
          child: bleed
              ? body
              : Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_hasHeader) SizedBox(height: headerHeight),
                        Expanded(
                          child: SafeArea(
                            top: !_hasHeader,
                            child: _ViewportColumn(
                              expand: true,
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                _hasHeader ? 0 : AppSpacing.md,
                                AppSpacing.lg,
                                AppSpacing.md,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: body),
                                  if (footer != null)
                                    ActionFooter(child: footer!),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (showBackdrop)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: NavHeaderBackdrop.tileHeight,
                        child: NavHeaderBackdrop(),
                      ),
                    if (showPearl)
                      Positioned(
                        top: pearlTop,
                        left: 0,
                        right: 0,
                        height: NavPearlSweep.tileHeight,
                        child: const NavPearlSweep(),
                      ),
                    if (showLights)
                      Positioned.fill(
                        child: HeroDanglingLights(reducedMotion: reducedMotion),
                      ),
                    if (_hasHeader)
                      Positioned(
                        top: controlsTop,
                        left: 0,
                        right: 0,
                        height: CircleIconButton.chromeSize,
                        child: _ViewportColumn(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Row(
                            children: [
                              if (showBack)
                                CircleIconButton(
                                  tooltip: 'Back',
                                  iconAsset: CircleIconButton.backAsset,
                                  onPressed:
                                      onBack ??
                                      () => Navigator.maybePop(context),
                                ),
                              if (title != null)
                                Expanded(
                                  child: Text(
                                    title!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall,
                                  ),
                                )
                              else
                                const Spacer(),
                              ...actions,
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Centered readable column used by [GamePage] sections that stay in-layout.
class _ViewportColumn extends StatelessWidget {
  const _ViewportColumn({
    required this.child,
    required this.padding,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// When true (body under [Expanded]), fill height and absorb taps.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0.0, GameViewport.maxWidth)
            : GameViewport.maxWidth;
        final column = SizedBox(
          width: width,
          height: expand ? constraints.maxHeight : null,
          child: Padding(padding: padding, child: child),
        );
        // Transparent fill so taps do not fall through gaps beside the column.
        if (!expand) {
          return Align(alignment: Alignment.topCenter, child: column);
        }
        return ColoredBox(
          color: Colors.transparent,
          child: Align(alignment: Alignment.topCenter, child: column),
        );
      },
    );
  }
}
