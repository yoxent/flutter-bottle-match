import 'dart:math';

import 'package:flutter_bottle_match/domain/models/bottle_board.dart';
import 'package:flutter_bottle_match/domain/models/configuration.dart';
import 'package:flutter_bottle_match/domain/models/match_phase.dart';
import 'package:flutter_bottle_match/domain/models/match_snapshot.dart';
import 'package:flutter_bottle_match/domain/rules/physical_session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/match_fixtures.dart';

void main() {
  test('moveBottle pushes prior pending onto undoStack', () {
    final at = sampleUpdatedAt;
    var match = _accept(openFirstRound(_setup(), random: Random(1), at: at));
    match = _accept(beginRound(match, at: at));

    final priorPending = List<int>.of(match.board!.pending);
    match = _accept(moveBottle(match, from: 0, to: 1, at: at));

    expect(match.board!.undoStack, hasLength(1));
    expect(match.board!.undoStack.single, priorPending);
    expect(match.board!.pending, isNot(priorPending));
    expect(match.board!.pending.toSet(), priorPending.toSet());
  });

  test('undoBottleMove pops and restores pending', () {
    final at = sampleUpdatedAt;
    var match = _accept(openFirstRound(_setup(), random: Random(1), at: at));
    match = _accept(beginRound(match, at: at));

    final startPending = List<int>.of(match.board!.pending);
    match = _accept(moveBottle(match, from: 0, to: 1, at: at));
    final afterFirstMove = List<int>.of(match.board!.pending);

    match = _accept(moveBottle(match, from: 2, to: 3, at: at));
    expect(match.board!.undoStack, hasLength(2));

    match = _accept(undoBottleMove(match, at: at));
    expect(match.board!.pending, afterFirstMove);
    expect(match.board!.undoStack, hasLength(1));

    match = _accept(undoBottleMove(match, at: at));
    expect(match.board!.pending, startPending);
    expect(match.board!.undoStack, isEmpty);
  });

  test('undoBottleMove rejects empty stack', () {
    final at = sampleUpdatedAt;
    var match = _accept(openFirstRound(_setup(), random: Random(1), at: at));
    match = _accept(beginRound(match, at: at));

    expect(undoBottleMove(match, at: at), isA<SessionRejected>());
    expect(
      (undoBottleMove(match, at: at) as SessionRejected).reason,
      'Nothing to undo.',
    );
  });

  test('submitArrangement clears undoStack', () {
    final at = sampleUpdatedAt;
    var match = _accept(openFirstRound(_setup(), random: Random(1), at: at));
    match = _accept(beginRound(match, at: at));
    match = _accept(moveBottle(match, from: 0, to: 1, at: at));
    expect(match.board!.undoStack, isNotEmpty);

    match = _accept(submitArrangement(match, at: at));
    expect(match.board!.undoStack, isEmpty);
    expect(match.phase, MatchPhase.playerHandoff);
  });

  test('missing undoStack deserializes to empty', () {
    final board = BottleBoard.fromJson(const {
      'target': [0, 1, 2, 3, 4],
      'committed': [1, 0, 2, 3, 4],
      'pending': [1, 0, 2, 3, 4],
      'guesses': <Object?>[],
      'hint': null,
      'practice': false,
    });
    expect(board.undoStack, isEmpty);
  });

  test('round-trip JSON keeps undoStack', () {
    const board = BottleBoard(
      target: [0, 1, 2, 3, 4],
      committed: [1, 0, 2, 3, 4],
      pending: [2, 0, 1, 3, 4],
      undoStack: [
        [1, 0, 2, 3, 4],
        [0, 1, 2, 3, 4],
      ],
    );

    final roundTrip = BottleBoard.fromJson(board.toJson());
    expect(roundTrip.undoStack, board.undoStack);
  });

  test('expireTurn discards pending and clears undoStack', () {
    final at = sampleUpdatedAt;
    var match = _accept(
      openFirstRound(
        _setup(timer: TurnTimerDuration.seconds30),
        random: Random(1),
        at: at,
      ),
    );
    match = _accept(beginRound(match, at: at));
    final committed = List<int>.of(match.board!.committed);
    match = _accept(moveBottle(match, from: 0, to: 1, at: at));
    expect(match.board!.undoStack, isNotEmpty);

    match = _accept(expireTurn(match, at: at.add(const Duration(seconds: 30))));
    expect(match.board!.pending, committed);
    expect(match.board!.undoStack, isEmpty);
  });
}

MatchSnapshot _setup({
  TurnTimerDuration timer = TurnTimerDuration.off,
  MatchSettings? settings,
}) {
  return MatchSnapshot(
    matchId: 'match-1',
    mode: GameMode.physicalCompanion,
    settings:
        settings ??
        MatchSettings(
          targetRoundWins: 1,
          physicalEquipmentConfirmed: true,
          timer: timer,
        ),
    roster: const [maya, leo],
    updatedAt: sampleUpdatedAt,
  );
}

MatchSnapshot _accept(SessionResult result) {
  expect(result, isA<SessionAccepted>());
  return (result as SessionAccepted).snapshot;
}
