import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/design_system/components/buttons/circle_icon_button.dart';
import 'package:flutter_bottle_match/domain/models/app_settings.dart';
import 'package:flutter_bottle_match/domain/models/match_phase.dart';
import 'package:flutter_bottle_match/domain/rules/match_constraints.dart';
import 'package:flutter_bottle_match/features/gameplay/physical/match_copy.dart';
import 'package:flutter_bottle_match/features/gameplay/physical/player_faces.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/match_fixtures.dart';
import 'support/memory_repositories.dart';
import 'support/silent_sound_output.dart';

void main() {
  test('players use the first ten piece colors', () {
    // Palette stays at 15 faces; match setup caps bottles separately.
    expect(bottleColors, hasLength(15));
    expect(bottleColors.toSet(), hasLength(bottleColors.length));
    expect(playerColors, bottleColors.sublist(0, MatchConstraints.maxPlayers));
  });

  testWidgets('a player icon is chosen on edit player', (tester) async {
    await _pump(tester, MemoryMatchRepository());
    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('crew-player-0')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-mascot-grid')), findsOneWidget);
    expect(playerFaces, hasLength(15));
    expect(
      find.descendant(
        of: find.byKey(const Key('edit-mascot-3')),
        matching: find.byKey(Key('player-face-${playerFaces[3].label}')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('edit-mascot-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-player')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('crew-player-0')),
        matching: find.byKey(Key('player-face-${playerFaces[3].label}')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('crew-player-1')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byKey(const Key('edit-mascot-3')),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
  });

  testWidgets('match summary rack builds for max bottles', (tester) async {
    await _pump(tester, MemoryMatchRepository());
    await _openMatchSetup(tester);
    for (
      var i = 0;
      i < MatchConstraints.maxBottles - MatchConstraints.defaultBottles;
      i++
    ) {
      await _tap(tester, 'more-bottles');
    }
    await _tap(tester, 'continue-match-setup');
    expect(find.byKey(const Key('continue-summary')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('match setup steps bottles and round wins', (tester) async {
    final matches = MemoryMatchRepository();
    await _pump(tester, matches);
    await _openMatchSetup(tester);

    expect(find.text('Match Setup'), findsOneWidget);
    expect(find.text('${MatchConstraints.defaultTarget}'), findsWidgets);
    expect(find.text('${MatchConstraints.defaultBottles}'), findsWidgets);

    await _tap(tester, 'more-bottles');
    expect(find.text('6'), findsWidgets);

    await _tap(tester, 'fewer-bottles');
    expect(find.text('5'), findsWidgets);

    await _tap(tester, 'more-round-wins');
    expect(find.text('4'), findsWidgets);

    await _tap(tester, 'timer-pill-seconds30');
    await _tap(tester, 'continue-match-setup');
    expect(find.byKey(const Key('continue-summary')), findsOneWidget);
    expect(find.text('30s'), findsOneWidget);
  });

  testWidgets('the first exact order scores one round win', (tester) async {
    final matches = MemoryMatchRepository();
    await _pump(tester, matches);
    await _startMatch(tester);

    expect(find.text('Begin round'), findsOneWidget);
    expect(find.byKey(const Key('turn-order-preview')), findsOneWidget);
    expect(find.text('ROUND 01'), findsOneWidget);
    expect(find.byKey(const Key('nav-header-backdrop')), findsOneWidget);
    expect(find.byKey(const Key('nav-pearl-sweep')), findsOneWidget);
    expect(find.textContaining('bottles'), findsOneWidget);
    expect(find.text('A fresh mix!'), findsOneWidget);
    expect(find.text("Here's this round's player order."), findsOneWidget);
    expect(
      find.text('This order repeats until someone solves the puzzle.'),
      findsOneWidget,
    );
    expect(find.text('Player 1'), findsWidgets);
    expect(find.text('Player 2'), findsWidgets);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byKey(const Key('round-opening-settings')), findsOneWidget);
    expect(find.byTooltip('Pause'), findsNothing);
    final stage = tester.getRect(find.byKey(const Key('turn-order-preview')));
    final begin = tester.getCenter(find.byKey(const Key('begin-round')));
    expect(begin.dy, greaterThan(stage.top + stage.height * 0.7));
    await _tap(tester, 'begin-round');
    expect(find.text('Play'), findsNothing);
    expect(find.byKey(const Key('check-arrangement')), findsOneWidget);
    expect(find.byKey(const Key('turn-nameplate')), findsOneWidget);
    expect(
      tester
          .widget<CircleIconButton>(find.byKey(const Key('undo-move')))
          .onPressed,
      isNull,
    );
    await _tap(tester, 'bottle-position-0');
    await _tap(tester, 'bottle-position-1');
    expect(find.byKey(const Key('move-to-1')), findsNothing);
    await _solveShownBoard(tester, matches);

    expect(find.text('Round winner!'), findsOneWidget);
    expect(find.text('ROUND COMPLETE'), findsOneWidget);
    expect(find.byKey(const Key('round-win-settings')), findsOneWidget);
    expect(find.text('Perfect match!  +1 round win'), findsOneWidget);
    expect(find.text('First to 3 round wins'), findsOneWidget);
    expect(find.byKey(const Key('round-win-standings')), findsOneWidget);
    expect(find.byKey(const Key('next-round')), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.text('Pause'), findsNothing);
    expect(matches.active!.wins.where((win) => !win.reversed), hasLength(1));
    expect(matches.active!.phase, MatchPhase.roundResult);
  });

  testWidgets('check feedback auto-advances after dial reveal hold', (
    tester,
  ) async {
    final matches = MemoryMatchRepository();
    final settings = MemorySettingsRepository()
      ..value = const AppSettings(hideHowToPlay: true, reducedMotion: false);
    await _pump(tester, matches, settings: settings);
    await _openSummary(tester);
    await _tap(tester, 'continue-summary');
    await _tap(tester, 'begin-round');

    await tester.tap(find.byKey(const Key('check-arrangement')));
    await tester.pump();

    expect(find.text('Checking...'), findsOneWidget);
    expect(find.byKey(const Key('next-player-feedback')), findsNothing);
    expect(find.text("Check complete. Next player's turn."), findsNothing);

    final correct = matches.active!.board!.guesses.last.correct;
    final steps = correct.clamp(0, 10);
    final revealMs = steps == 0 ? 0 : steps * 160 + (steps - 1) * 100;
    await tester.pump(Duration(milliseconds: revealMs + 50));
    await tester.pump(); // schedule miss auto-advance; do not drain the 1s hold

    expect(find.text('Checking...'), findsNothing);
    expect(find.byKey(const Key('next-player-feedback')), findsNothing);
    expect(find.text('NEXT PLAYER'), findsNothing);
    expect(find.text("Check complete. Next player's turn."), findsOneWidget);
    expect(find.byKey(const Key('check-arrangement')), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(); // handoff spotlight may loop; do not settle

    expect(find.byKey(const Key('player-ready')), findsOneWidget);
    expect(find.byKey(const Key('check-arrangement')), findsNothing);
  });

  testWidgets('pausing during check feedback shows the pause screen', (
    tester,
  ) async {
    final matches = MemoryMatchRepository();
    final settings = MemorySettingsRepository()
      ..value = const AppSettings(reducedMotion: true);
    await _pump(tester, matches, settings: settings);
    await _startMatch(tester);
    await _tap(tester, 'begin-round');

    await tester.tap(find.byKey(const Key('check-arrangement')));
    await tester.pump(); // reveal completes; 1s hold pending — do not settle

    expect(find.text("Check complete. Next player's turn."), findsOneWidget);

    await tester.tap(find.byKey(const Key('digital-play-pause')));
    await tester.pumpAndSettle();

    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.byKey(const Key('next-player-feedback')), findsNothing);
    expect(matches.active!.phase, MatchPhase.paused);
  });

  testWidgets('a wrong check shows the count before the pass-the-phone page', (
    tester,
  ) async {
    final matches = MemoryMatchRepository();
    final settings = MemorySettingsRepository()
      ..value = const AppSettings(reducedMotion: true);
    await _pump(tester, matches, settings: settings);
    await _startMatch(tester);
    await _tap(tester, 'begin-round');

    expect(find.byKey(const Key('check-arrangement')), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.text('PASS THE PHONE!'), findsNothing);

    await tester.tap(find.byKey(const Key('check-arrangement')));
    await tester.pump(); // schedule reduced-motion reveal callback
    await tester.pump(); // apply dial target + start 1s hold

    final board = matches.active!.board!;
    final correct = board.guesses.last.correct;
    expect(find.text('NICE TRY!'), findsNothing);
    expect(find.text("Check complete. Next player's turn."), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('correct-count-value'))).data,
      '$correct',
    );
    expect(find.byKey(const Key('next-player-feedback')), findsNothing);
    expect(find.text('NEXT PLAYER'), findsNothing);
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.text('PASS THE PHONE!'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(); // reduced-motion handoff is static; still avoid settle

    final current = currentPlayerName(matches.active!);
    expect(find.text('NICE TRY!'), findsNothing);
    expect(find.text('PASS THE PHONE!'), findsNothing);
    expect(find.text('ROUND 01'), findsOneWidget);
    expect(find.text(current), findsWidgets);
    expect(
      [
        'Your turn!',
        'Ready?',
        'Are you ready?',
        "It's your turn!",
      ].where((line) => find.text(line).evaluate().isNotEmpty),
      hasLength(1),
    );
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.text("I'm ready"), findsOneWidget);
    expect(find.text('NEW ROUND!'), findsNothing);
    expect(find.byKey(const Key('check-arrangement')), findsNothing);
    expect(find.byKey(const Key('player-ready')), findsOneWidget);

    await _tap(tester, 'player-ready');

    expect(find.text('PASS THE PHONE!'), findsNothing);
    expect(find.byKey(const Key('check-arrangement')), findsOneWidget);
  });

  testWidgets('new game replaces the saved match without asking again', (
    tester,
  ) async {
    final matches = MemoryMatchRepository()
      ..active = sampleMatch(phase: MatchPhase.paused);
    await _pump(tester, matches);
    expect(find.text('Create A Match'), findsOneWidget);

    await _startMatch(tester);

    expect(find.text('Replace the saved match?'), findsNothing);
    expect(find.byKey(const Key('begin-round')), findsOneWidget);
    expect(matches.active!.matchId, isNot('match-1'));
  });

  testWidgets('replacing an unfinished match asks first', (tester) async {
    final matches = MemoryMatchRepository();
    await _pump(tester, matches);
    await _startMatch(tester);
    final savedId = matches.active!.matchId;

    // Round opening has no header Back; leave via the system/route pop path.
    final handled = await tester.binding.handlePopRoute();
    expect(handled, isTrue);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('got-it')));
    await tester.pumpAndSettle();

    expect(find.text('Replace the saved match?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cancel-replace-match')));
    await tester.pumpAndSettle();

    expect(matches.active!.matchId, savedId);
    expect(matches.active!.phase, MatchPhase.paused);
  });

  testWidgets('undo restores the last swap on the play board', (tester) async {
    final matches = MemoryMatchRepository();
    await _pump(tester, matches);
    await _startMatch(tester);
    await _tap(tester, 'begin-round');

    final initial = [...matches.active!.board!.pending];
    await _tap(tester, 'bottle-position-0');
    await _tap(tester, 'bottle-position-1');
    final afterOne = [...matches.active!.board!.pending];
    expect(afterOne, isNot(equals(initial)));

    await _tap(tester, 'bottle-position-1');
    await _tap(tester, 'bottle-position-2');
    final afterTwo = [...matches.active!.board!.pending];
    expect(afterTwo, isNot(equals(afterOne)));

    await _tap(tester, 'undo-move');

    expect(matches.active!.board!.pending, afterOne);
    expect(find.byKey(const Key('check-arrangement')), findsOneWidget);
    await _tap(tester, 'bottle-position-0');
    expect(find.byKey(const Key('move-to-1')), findsNothing);
  });

  testWidgets('how to play can be skipped after opt-out', (tester) async {
    final matches = MemoryMatchRepository();
    final settings = MemorySettingsRepository()
      ..value = const AppSettings(hideHowToPlay: true, reducedMotion: true);
    await _pump(tester, matches, settings: settings);

    await _openSummary(tester);
    await _tap(tester, 'continue-summary');

    expect(find.text('How to play'), findsNothing);
    expect(find.byKey(const Key('begin-round')), findsOneWidget);
  });
}

Future<void> _openMatchSetup(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('new-game')));
  await tester.pumpAndSettle();
  await _tap(tester, 'continue-crew');
}

Future<void> _openSummary(WidgetTester tester) async {
  await _openMatchSetup(tester);
  await _tap(tester, 'continue-match-setup');
}

Future<void> _startMatch(WidgetTester tester) async {
  await _openSummary(tester);
  await _tap(tester, 'continue-summary');
  await _tap(tester, 'got-it');
}

Future<void> _solveShownBoard(
  WidgetTester tester,
  MemoryMatchRepository matches,
) async {
  final target = [...matches.active!.board!.target];
  while (true) {
    final pending = [...matches.active!.board!.pending];
    var destination = -1;
    for (var index = 0; index < target.length; index++) {
      if (pending[index] != target[index]) {
        destination = index;
        break;
      }
    }
    if (destination < 0) {
      break;
    }
    final from = pending.indexOf(target[destination]);
    await _tap(tester, 'bottle-position-$from');
    await _tap(tester, 'bottle-position-$destination');
  }
  await _tap(tester, 'check-arrangement');
  // Win 08b auto-advances after the dial; no Continue control.
  expect(find.byKey(const Key('continue-after-reveal')), findsNothing);
  expect(find.byKey(const Key('next-player-feedback')), findsNothing);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester,
  MemoryMatchRepository matches, {
  MemorySettingsRepository? settings,
}) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(matches),
        settingsRepositoryProvider.overrideWithValue(
          settings ??
              (MemorySettingsRepository()
                ..value = const AppSettings(reducedMotion: true)),
        ),
        soundOutputProvider.overrideWithValue(const SilentSoundOutput()),
      ],
      child: const ColorfulBottleMatchApp(),
    ),
  );
  await tester.pumpAndSettle();
}
