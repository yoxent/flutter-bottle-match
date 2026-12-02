import '../rules/match_constraints.dart';
import '../serialization/json_object.dart';

/// How a saved match was started.
///
/// New matches are [fullyDigital]. [physicalCompanion] remains so a version 1
/// snapshot can still be read. The app no longer offers that mode.
enum GameMode { physicalCompanion, fullyDigital }

/// The two confirmed ways a match can end.
enum WinRule {
  /// Any player who reaches the target becomes champion.
  firstToTarget,

  /// Only the selected player reaching the target ends the match.
  selectedPlayerReachesTarget,
}

/// Optional turn timer. Off is the default.
enum TurnTimerDuration {
  off,
  seconds10,
  seconds20,
  seconds30;

  Duration? get limit => switch (this) {
    TurnTimerDuration.off => null,
    TurnTimerDuration.seconds10 => const Duration(seconds: 10),
    TurnTimerDuration.seconds20 => const Duration(seconds: 20),
    TurnTimerDuration.seconds30 => const Duration(seconds: 30),
  };
}

/// Reads a persisted timer name. Legacy `seconds60` / `seconds90` become 30s.
TurnTimerDuration readTurnTimerDuration(String name, String field) {
  if (name == 'seconds60' || name == 'seconds90') {
    return TurnTimerDuration.seconds30;
  }
  return enumByName(TurnTimerDuration.values, name, field);
}

/// How the roster is ordered at the start of each round.
///
/// The same order repeats for every turn cycle inside that round.
/// [random] is the default. A saved match that omits this field stays random.
enum TurnOrder {
  /// Roster order, every round.
  linear,

  /// Roster order on odd rounds, reversed on even rounds.
  snake,

  /// Roster order, with the starting player moving forward one seat each round.
  rotating,

  /// A fresh shuffle every round. The same order may come up again.
  random,
}

/// Locked match rules. Names and avatars can change later; these cannot.
class MatchSettings {
  const MatchSettings({
    this.winRule = WinRule.firstToTarget,
    this.targetRoundWins = MatchConstraints.defaultTarget,
    this.selectedPlayerId,
    this.bottleCount = MatchConstraints.defaultBottles,
    this.timer = TurnTimerDuration.off,
    this.turnOrder = TurnOrder.random,
    this.rejectPreviousCombinations = false,
    this.physicalEquipmentConfirmed = false,
  });

  final WinRule winRule;
  final int targetRoundWins;
  final String? selectedPlayerId;
  final int bottleCount;
  final TurnTimerDuration timer;
  final TurnOrder turnOrder;

  /// When true, a combination that was already checked cannot be submitted again.
  final bool rejectPreviousCombinations;

  /// Kept on the version 1 snapshot. Play starts the match, so this value
  /// does not decide whether setup is valid.
  final bool physicalEquipmentConfirmed;

  Map<String, Object?> toJson() => {
    'winRule': winRule.name,
    'targetRoundWins': targetRoundWins,
    'selectedPlayerId': selectedPlayerId,
    'bottleCount': bottleCount,
    'timer': timer.name,
    'turnOrder': turnOrder.name,
    'rejectPreviousCombinations': rejectPreviousCombinations,
    'physicalEquipmentConfirmed': physicalEquipmentConfirmed,
  };

  factory MatchSettings.fromJson(Map<String, Object?> json) {
    final object = JsonObject(json);
    return MatchSettings(
      winRule: enumByName(WinRule.values, object.string('winRule'), 'winRule'),
      targetRoundWins: object.integer('targetRoundWins'),
      selectedPlayerId: object.optionalString('selectedPlayerId'),
      bottleCount: MatchConstraints.clampBottleCount(
        object.integer('bottleCount'),
      ),
      timer: readTurnTimerDuration(object.string('timer'), 'timer'),
      turnOrder: _readTurnOrder(object),
      rejectPreviousCombinations:
          object.optionalBool('rejectPreviousCombinations') ?? false,
      physicalEquipmentConfirmed: object.boolean('physicalEquipmentConfirmed'),
    );
  }
}

TurnOrder _readTurnOrder(JsonObject object) {
  final name = object.optionalString('turnOrder');
  if (name == null) {
    return TurnOrder.random;
  }
  return enumByName(TurnOrder.values, name, 'turnOrder');
}
