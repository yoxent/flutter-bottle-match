import 'package:flutter_bottle_match/domain/models/configuration.dart';
import 'package:flutter_bottle_match/domain/models/turn_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('limits are 10, 20, and 30 seconds', () {
    expect(TurnTimerDuration.off.limit, isNull);
    expect(TurnTimerDuration.seconds10.limit, const Duration(seconds: 10));
    expect(TurnTimerDuration.seconds20.limit, const Duration(seconds: 20));
    expect(TurnTimerDuration.seconds30.limit, const Duration(seconds: 30));
  });

  test('MatchSettings maps legacy 60 and 90 timers to 30', () {
    MatchSettings settings(String timer) => MatchSettings.fromJson({
      'winRule': 'firstToTarget',
      'targetRoundWins': 3,
      'selectedPlayerId': null,
      'bottleCount': 5,
      'timer': timer,
      'physicalEquipmentConfirmed': false,
    });

    expect(settings('seconds60').timer, TurnTimerDuration.seconds30);
    expect(settings('seconds90').timer, TurnTimerDuration.seconds30);
    expect(settings('seconds10').timer, TurnTimerDuration.seconds10);
    expect(settings('off').timer, TurnTimerDuration.off);
  });

  test('TurnClock maps legacy duration names to 30', () {
    TurnClock clock(String duration) => TurnClock.fromJson({
      'duration': duration,
      'remainingMs': 30000,
      'runningSince': null,
    });

    expect(clock('seconds60').duration, TurnTimerDuration.seconds30);
    expect(clock('seconds90').duration, TurnTimerDuration.seconds30);
  });

  test('unknown timer name still throws', () {
    expect(
      () => MatchSettings.fromJson({
        'winRule': 'firstToTarget',
        'targetRoundWins': 3,
        'selectedPlayerId': null,
        'bottleCount': 5,
        'timer': 'seconds45',
        'physicalEquipmentConfirmed': false,
      }),
      throwsFormatException,
    );
  });
}
