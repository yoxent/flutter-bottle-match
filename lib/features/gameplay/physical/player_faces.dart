import 'package:flutter/material.dart';

import '../../../design_system/tokens/colors.dart';

/// Avatar choices. Color belongs to the player, not the icon.
/// Each file in [assets/images/UI/player-icons] is already colored.
class PlayerFace {
  const PlayerFace({required this.label, required this.asset});

  final String label;
  final String asset;
}

const bottleColors = PieceColors.values;

const playerColors = <Color>[
  PieceColors.crimson,
  PieceColors.tangerine,
  PieceColors.goldenYellow,
  PieceColors.chartreuse,
  PieceColors.forestGreen,
  PieceColors.emerald,
  PieceColors.turquoise,
  PieceColors.deepTeal,
  PieceColors.royalBlue,
  PieceColors.navy,
  PieceColors.violet,
  PieceColors.magenta,
];

Color playerColorFor(int playerIndex) {
  final index = playerIndex < 0 ? 0 : playerIndex % playerColors.length;
  return playerColors[index];
}

Color bottleColorFor(int bottleIndex) {
  final index = bottleIndex < 0 ? 0 : bottleIndex % bottleColors.length;
  return bottleColors[index];
}

const playerFaces = <PlayerFace>[
  PlayerFace(
    label: 'Blue Planet',
    asset: 'assets/images/UI/player-icons/Blue Planet.png',
  ),
  PlayerFace(
    label: 'Bubble Pop',
    asset: 'assets/images/UI/player-icons/Bubble Pop.png',
  ),
  PlayerFace(
    label: 'Galaxy Scout',
    asset: 'assets/images/UI/player-icons/Galaxy Scout.png',
  ),
  PlayerFace(
    label: 'Goggle Racer',
    asset: 'assets/images/UI/player-icons/Goggle Racer.png',
  ),
  PlayerFace(
    label: 'Green Leaf',
    asset: 'assets/images/UI/player-icons/Green Leaf.png',
  ),
  PlayerFace(
    label: 'Neon Bolt',
    asset: 'assets/images/UI/player-icons/Neon Bolt.png',
  ),
  PlayerFace(
    label: 'Orange Paw',
    asset: 'assets/images/UI/player-icons/Orange Paw.png',
  ),
  PlayerFace(
    label: 'Petal Pop',
    asset: 'assets/images/UI/player-icons/Petal Pop.png',
  ),
  PlayerFace(
    label: 'Pink Heart',
    asset: 'assets/images/UI/player-icons/Pink Heart.png',
  ),
  PlayerFace(
    label: 'Playful Cat-Tail',
    asset: 'assets/images/UI/player-icons/Playful Cat-Tail.png',
  ),
  PlayerFace(
    label: 'Prism Spark',
    asset: 'assets/images/UI/player-icons/Prism Spark.png',
  ),
  PlayerFace(
    label: 'Purple Moon',
    asset: 'assets/images/UI/player-icons/Purple Moon.png',
  ),
  PlayerFace(
    label: 'Ribbon Cheer',
    asset: 'assets/images/UI/player-icons/Ribbon Cheer.png',
  ),
  PlayerFace(
    label: 'Royal Rascal',
    asset: 'assets/images/UI/player-icons/Royal Rascal.png',
  ),
  PlayerFace(
    label: 'Yellow Star',
    asset: 'assets/images/UI/player-icons/Yellow Star.png',
  ),
];

PlayerFace playerFaceFor(int index) {
  if (playerFaces.isEmpty) {
    return const PlayerFace(
      label: 'Yellow Star',
      asset: 'assets/images/UI/player-icons/Yellow Star.png',
    );
  }
  final safe = index < 0 ? 0 : index % playerFaces.length;
  return playerFaces[safe];
}

/// Circular player avatar drawn from the player-icons art.
class PlayerFaceImage extends StatelessWidget {
  const PlayerFaceImage({
    required this.face,
    this.size = 46,
    this.dimmed = false,
    super.key,
  });

  final PlayerFace face;
  final double size;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Opacity(
        opacity: dimmed ? 0.45 : 1,
        child: Image.asset(
          face.asset,
          key: Key('player-face-${face.label}'),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
