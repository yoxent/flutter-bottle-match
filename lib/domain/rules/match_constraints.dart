/// Confirmed numeric limits from the GDD. Difficulty does not change scoring.
abstract final class MatchConstraints {
  static const minPlayers = 2;
  static const maxPlayers = 10;
  static const minBottles = 5;
  static const maxBottles = 10;
  static const minTarget = 1;
  static const maxTarget = 20;
  static const defaultTarget = 3;
  static const defaultBottles = 5;
  static const maxNameLength = 20;
  static const roundWinPoints = 1;

  /// Clamps a persisted or edited bottle count into the supported range.
  static int clampBottleCount(int bottleCount) {
    if (bottleCount < minBottles) {
      return minBottles;
    }
    if (bottleCount > maxBottles) {
      return maxBottles;
    }
    return bottleCount;
  }
}

/// Suggested bottle-count labels. They do not change feedback, timer, or points.
String bottleDifficultyLabel(int bottleCount) {
  if (bottleCount >= 5 && bottleCount <= 6) {
    return 'Easy';
  }
  if (bottleCount >= 7 && bottleCount <= 8) {
    return 'Medium';
  }
  if (bottleCount >= 9 && bottleCount <= 10) {
    return 'Hard';
  }
  return 'Outside the supported range';
}
