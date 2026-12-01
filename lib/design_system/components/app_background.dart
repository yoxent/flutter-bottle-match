import 'package:flutter/material.dart';

import '../../domain/models/background_theme.dart';
import 'bubble_field.dart';
import 'christmas_field.dart';
import 'figma_field.dart';

/// Chooses the mounted page backdrop from [BackgroundTheme].
class AppBackground extends StatelessWidget {
  const AppBackground({
    required this.theme,
    required this.reducedMotion,
    super.key,
  });

  final BackgroundTheme theme;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return switch (theme) {
      BackgroundTheme.bubble => BubbleField(reducedMotion: reducedMotion),
      BackgroundTheme.christmas => const ChristmasField(),
      BackgroundTheme.figma => const FigmaField(),
    };
  }
}
