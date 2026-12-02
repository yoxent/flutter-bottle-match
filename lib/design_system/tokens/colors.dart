import 'package:flutter/material.dart';

/// Party-game palette. Widgets use these tokens instead of raw color values.
abstract final class AppColors {
  static const background = Color(0xFF33157C);

  /// Christmas theme page backdrop.
  static const christmasBackground = Color(0xFF1A0C3B);

  /// Figma theme page backdrop (Rainbow Light Curtain fallthrough).
  static const figmaBackground = Color(0xFF14092E);

  /// Figma setup secondary caption (`#c9b8e8`).
  static const figmaCaption = Color(0xFFC9B8E8);

  /// Figma setup stepper count (`#ffe51c`).
  static const figmaCount = Color(0xFFFFE51C);

  /// Figma match summary ticket heading (`#fff9f4`).
  static const figmaTicketTitle = Color(0xFFFFF9F4);

  /// Figma review roster name (`#3d1b30`).
  static const figmaTicketPlayerName = Color(0xFF3D1B30);

  /// Figma review roster seat (`#704853`).
  static const figmaTicketPlayerSeat = Color(0xFF704853);

  /// Figma match summary fact label (`#754b57`).
  static const figmaTicketFactLabel = Color(0xFF754B57);

  /// Figma match summary fact value (`#633049`).
  static const figmaTicketFactValue = Color(0xFF633049);

  /// Figma match summary timer value (`#4f2b42`).
  static const figmaTicketTimerValue = Color(0xFF4F2B42);

  /// Figma match summary bottle rack border (`#734765`).
  static const figmaRackBorder = Color(0xFF734765);

  /// Figma match summary bottle rack gradient top (`#4a2963`).
  static const figmaRackGradientTop = Color(0xFF4A2963);

  /// Figma match summary bottle rack gradient bottom (`#241238`).
  static const figmaRackGradientBottom = Color(0xFF241238);
  static const card = Color(0xFF3B1764);
  static const cream = Color(0xFFFFF7E8);
  static const creamMuted = Color(0xFFD8C7E8);
  static const ink = Color(0xFF1A0530);

  /// Primary image-button label on the yellow plate.
  static const primaryButtonLabel = Color(0xFF5D2112);
  static const hotPink = Color(0xFFFF2E8A);
  static const cyan = Color(0xFF2DE2E6);
  static const electricBlue = Color(0xFF3D5AFE);
  static const yellow = Color(0xFFFFE14A);
  static const lime = Color(0xFFB8F25A);
  static const danger = Color(0xFFFF5A6A);

  /// Round-opening stage. The page itself uses [background].
  static const stagePanelTop = Color(0xFF35138E);
  static const stagePill = Color(0xFF6A38C8);
  static const stageYellow = Color(0xFFFFE500);
  static const stageBlob = Color(0xFF7C4DDB);
  static const stageBlobDeep = Color(0xFF2A0A72);
}

/// Fifteen distinct piece colors. Players use the first ten.
abstract final class PieceColors {
  static const crimson = Color(0xFFE6194B);
  static const tangerine = Color(0xFFFF7F00);
  static const goldenYellow = Color(0xFFFFD700);
  static const chartreuse = Color(0xFF9ACD32);
  static const forestGreen = Color(0xFF228B22);
  static const emerald = Color(0xFF00A86B);
  static const turquoise = Color(0xFF40E0D0);
  static const deepTeal = Color(0xFF008B8B);
  static const royalBlue = Color(0xFF2455D6);
  static const navy = Color(0xFF191970);
  static const violet = Color(0xFF7B2CBF);
  static const magenta = Color(0xFFD500A9);
  static const hotPink = Color(0xFFFF1493);
  static const coral = Color(0xFFFF4F50);
  static const slateBlue = Color(0xFF6A5ACD);

  static const values = <Color>[
    crimson,
    tangerine,
    goldenYellow,
    chartreuse,
    forestGreen,
    emerald,
    turquoise,
    deepTeal,
    royalBlue,
    navy,
    violet,
    magenta,
    hotPink,
    coral,
    slateBlue,
  ];
}
