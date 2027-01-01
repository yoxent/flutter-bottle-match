import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/ads/match_ads.dart';
import 'package:flutter_bottle_match/domain/models/app_settings.dart';
import 'package:flutter_bottle_match/domain/models/match_phase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repositories.dart';
import 'support/silent_sound_output.dart';

void main() {
  testWidgets(
    'the championship interstitial waits until the champion panel has been shown',
    (tester) async {
      final matches = MemoryMatchRepository();
      final ads = _RecordingMatchAds();
      await _pump(tester, matches, ads);
      await _startOneWinMatch(tester);
      await _tap(tester, 'begin-round');
      await _solveShownBoard(tester, matches);

      expect(matches.active!.phase, MatchPhase.championship);
      expect(find.byKey(const Key('check-arrangement')), findsOneWidget);
      expect(find.byKey(const Key('champion-view-recap')), findsNothing);
      expect(ads.shows, 0);

      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('champion-view-recap')), findsOneWidget);
      expect(ads.shows, 0);

      await tester.pump(const Duration(milliseconds: 999));
      expect(find.byKey(const Key('champion-view-recap')), findsOneWidget);
      expect(ads.shows, 0);

      await tester.pump(const Duration(milliseconds: 1));
      expect(ads.shows, 1);
    },
  );
}

class _RecordingMatchAds implements MatchAds {
  var shows = 0;

  @override
  Future<void> showMatchCompletedAd() async {
    shows += 1;
  }
}

Future<void> _startOneWinMatch(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('new-game')));
  await tester.pumpAndSettle();
  await _tap(tester, 'continue-crew');
  await _tap(tester, 'fewer-round-wins');
  await _tap(tester, 'fewer-round-wins');
  await _tap(tester, 'continue-match-setup');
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
  await tester.tap(find.byKey(const Key('check-arrangement')));
  await tester.pump();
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
  MemoryMatchRepository matches,
  MatchAds ads,
) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(matches),
        settingsRepositoryProvider.overrideWithValue(
          MemorySettingsRepository()
            ..value = const AppSettings(reducedMotion: true),
        ),
        soundOutputProvider.overrideWithValue(const SilentSoundOutput()),
        matchAdsProvider.overrideWithValue(ads),
      ],
      child: const ColorfulBottleMatchApp(),
    ),
  );
  await tester.pumpAndSettle();
}
