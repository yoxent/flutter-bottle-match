import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/controllers/settings_controller.dart';
import '../../domain/models/background_theme.dart';
import '../tokens/spacing.dart';
import '../tokens/typography.dart';
import '../layout/game_viewport.dart';
import 'action_footer.dart';
import 'buttons/circle_icon_button.dart';
import 'figma_nav_header.dart';
import 'hero_dangling_lights.dart';
import 'nav_header_backdrop.dart';
import 'nav_pearl_sweep.dart';

/// Shared page chrome for Bottle Match.
///
/// Fullscreen uses immersive sticky system UI with the header flush to the
/// physical top (no status-bar inset on art or controls). Bleed bodies pad
/// content with [bleedContentTop] so it clears the pearl band.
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

  /// Pearl strip bottom under bleed chrome (`NavHeaderBackdrop` + half pearl).
  ///
  /// Bleed match-flow bodies use this as top padding instead of status-bar
  /// inset so content stays clear of the absolute header under immersive mode.
  static const double bleedContentTop =
      NavHeaderBackdrop.tileHeight + NavPearlSweep.tileHeight / 2;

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
    final theme = ref
        .watch(settingsControllerProvider)
        .maybeWhen(
          data: (value) => value.backgroundTheme,
          orElse: () => BackgroundTheme.christmas,
        );
    final holidayChrome = theme == BackgroundTheme.christmas;
    final showBackdrop = showHeaderArt && _hasHeader;
    // Former Figma chrome now rides on Christmas. Legacy pearl/lights off.
    final showFigmaChrome = holidayChrome && showNavDivider && showBackdrop;
    final showChristmasPearl = false;
    final showLights = false;

    // Page stack, bottom → top:
    // bg (AppBackground) → body → header → pearl → lights → controls.
    // Figma chrome follows UI template 643:16425 (no back). Gather (with back)
    // keeps the same surface; title sits beside the back control.
    // Controls sit on the header art at design padding (flush physical top).
    final controlsTop = showFigmaChrome
        ? FigmaNavHeader.controlsPaddingTop
        : AppSpacing.md;
    final controlsBottom = controlsTop + CircleIconButton.chromeSize;
    final chromeHeight = showFigmaChrome
        ? FigmaNavHeader.tileHeight
        : (showBackdrop ? NavHeaderBackdrop.tileHeight : 0.0);
    final pearlHeight = showFigmaChrome
        ? FigmaPearlSweep.tileHeight
        // ignore: dead_code
        : (showChristmasPearl ? NavPearlSweep.tileHeight : 0.0);
    final pearlTop = showFigmaChrome
        ? FigmaNavHeader.pearlTop
        : (pearlHeight > 0 ? chromeHeight - pearlHeight / 2 : 0.0);
    final pearlBottom = pearlHeight > 0 ? pearlTop + pearlHeight : 0.0;
    final surfaceBottom = showFigmaChrome
        ? FigmaNavHeader.surfaceHeight
        : chromeHeight;
    final headerHeight = math.max(
      math.max(math.max(chromeHeight, surfaceBottom), controlsBottom),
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
              ? Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: NavHeaderBackdrop.tileHeight,
                      child: NavHeaderBackdrop(),
                    ),
                    Positioned(
                      top:
                          NavHeaderBackdrop.tileHeight -
                          NavPearlSweep.tileHeight / 2,
                      left: 0,
                      right: 0,
                      height: NavPearlSweep.tileHeight,
                      child: const NavPearlSweep(),
                    ),
                    body,
                  ],
                )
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
                    if (showFigmaChrome)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: FigmaNavHeader.tileHeight,
                        child: FigmaNavHeader(),
                      )
                    else if (showBackdrop)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: NavHeaderBackdrop.tileHeight,
                        child: NavHeaderBackdrop(),
                      ),
                    if (showFigmaChrome)
                      Positioned(
                        top: pearlTop,
                        left: 0,
                        right: 0,
                        height: FigmaPearlSweep.tileHeight,
                        child: const FigmaPearlSweep(),
                      )
                    else if (showChristmasPearl)
                      // ignore: dead_code
                      Positioned(
                        top: pearlTop,
                        left: 0,
                        right: 0,
                        height: NavPearlSweep.tileHeight,
                        child: const NavPearlSweep(),
                      ),
                    if (showLights)
                      // ignore: dead_code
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
                          child: showFigmaChrome
                              ? _FigmaHeaderControls(
                                  title: title,
                                  showBack: showBack,
                                  onBack: onBack,
                                  actions: actions,
                                )
                              : Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (title != null)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal:
                                              CircleIconButton.chromeSize,
                                        ),
                                        child: Text(
                                          title!,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.headlineSmall,
                                        ),
                                      ),
                                    Row(
                                      children: [
                                        if (showBack)
                                          CircleIconButton(
                                            tooltip: 'Back',
                                            iconAsset:
                                                CircleIconButton.backAsset,
                                            onPressed:
                                                onBack ??
                                                () =>
                                                    Navigator.maybePop(context),
                                          )
                                        else
                                          const SizedBox(
                                            width: CircleIconButton.chromeSize,
                                          ),
                                        const Spacer(),
                                        if (actions.isEmpty)
                                          const SizedBox(
                                            width: CircleIconButton.chromeSize,
                                          )
                                        else
                                          ...actions,
                                      ],
                                    ),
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

/// Figma UI template header controls (`643:16425`).
///
/// No back: title left, actions right. With back (Gather): back, then title.
class _FigmaHeaderControls extends StatelessWidget {
  const _FigmaHeaderControls({
    required this.title,
    required this.showBack,
    required this.onBack,
    required this.actions,
  });

  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.headline.copyWith(
      fontFamily: AppFontFamily.display,
      fontSize: 22,
      height: 28 / 22,
    );

    return Row(
      children: [
        if (showBack) ...[
          CircleIconButton(
            tooltip: 'Back',
            iconAsset: CircleIconButton.backAsset,
            onPressed: onBack ?? () => Navigator.maybePop(context),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (title != null)
          Expanded(
            child: Text(
              title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.left,
              style: titleStyle,
            ),
          )
        else
          const Spacer(),
        if (actions.isEmpty && !showBack)
          const SizedBox(width: CircleIconButton.chromeSize)
        else if (actions.isEmpty)
          const SizedBox.shrink()
        else ...[
          if (title != null) const SizedBox(width: AppSpacing.sm),
          ...actions,
        ],
      ],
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
