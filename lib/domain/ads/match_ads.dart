import '../models/match_phase.dart';

/// Plays one interstitial after the champion panel has been shown.
abstract interface class MatchAds {
  Future<void> showMatchCompletedAd();
}

/// Used where LevelPlay cannot run, including the browser and widget tests.
class UnavailableMatchAds implements MatchAds {
  const UnavailableMatchAds();

  @override
  Future<void> showMatchCompletedAd() async {}
}

/// True only when play enters the championship, not when a saved one is opened.
bool isMatchJustCompleted(MatchPhase? previous, MatchPhase? next) {
  return next == MatchPhase.championship &&
      previous != null &&
      previous != MatchPhase.championship;
}
