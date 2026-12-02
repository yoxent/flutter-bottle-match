import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/app.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/domain/models/configuration.dart';
import 'package:flutter_bottle_match/features/gameplay/physical/setup_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/match_fixtures.dart';
import 'support/memory_repositories.dart';
import 'support/silent_sound_output.dart';

void main() {
  testWidgets('back moves through setup, then home', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();
    expect(find.text('Gather your crew'), findsOneWidget);
    await _tap(tester, 'continue-crew');
    expect(find.text('Match Setup'), findsOneWidget);
    await _tap(tester, 'continue-match-setup');
    expect(find.byKey(const Key('continue-summary')), findsOneWidget);
    await _tap(tester, 'continue-summary');
    expect(find.text('How to play'), findsOneWidget);

    await _back(tester);
    expect(find.byKey(const Key('continue-summary')), findsOneWidget);

    await _back(tester);
    expect(find.byKey(const Key('continue-match-setup')), findsOneWidget);

    await _back(tester);
    expect(find.text('Gather your crew'), findsOneWidget);

    await _back(tester);
    expect(find.text('Create A Match'), findsOneWidget);
  });

  testWidgets('back from a match returns to the page that opened it', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('new-game')));
    await tester.pumpAndSettle();
    await _tap(tester, 'continue-crew');
    await _tap(tester, 'continue-match-setup');
    await _tap(tester, 'continue-summary');
    await _tap(tester, 'got-it');

    expect(find.byKey(const Key('begin-round')), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);
    await _systemBack(tester);

    expect(find.text('How to play'), findsOneWidget);
    expect(find.text('Create A Match'), findsNothing);
  });

  testWidgets('back from a recovered match returns to recovery', (
    tester,
  ) async {
    await _pump(
      tester,
      matches: MemoryMatchRepository()..active = sampleMatch(),
    );

    final context = tester.element(find.byKey(const Key('new-game')));
    GoRouter.of(context).go('/recovery');
    await tester.pumpAndSettle();
    await _tap(tester, 'resume-saved-match');
    expect(find.byKey(const Key('begin-round')), findsNothing);
    expect(find.byTooltip('Back'), findsNothing);
    expect(find.text('Pause'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);

    await _back(tester);

    expect(find.textContaining('not reshuffled'), findsOneWidget);
    expect(find.text('Players'), findsNothing);
    expect(find.text('Create A Match'), findsNothing);
  });

  testWidgets('closing settings returns to the home hero', (tester) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-panel')), findsOneWidget);

    await tester.tap(find.byKey(const Key('close-settings')));
    await tester.pumpAndSettle();

    expect(find.text('Create A Match'), findsOneWidget);
    expect(find.byKey(const Key('settings-panel')), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('back from replaced setup still returns home', (tester) async {
    await _pump(tester);
    final context = tester.element(find.text('Create A Match'));
    GoRouter.of(context).go(
      '/match',
      extra: SetupDraft(
        roster: sampleMatch().roster,
        settings: const MatchSettings(physicalEquipmentConfirmed: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gather your crew'), findsOneWidget);
    await _back(tester);

    expect(find.text('Create A Match'), findsOneWidget);
    expect(find.text('Gather your crew'), findsNothing);
  });
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Back'));
  await tester.pumpAndSettle();
}

Future<void> _systemBack(WidgetTester tester) async {
  // Round opening has no header Back; leave via the system/route pop path.
  final handled = await tester.binding.handlePopRoute();
  expect(handled, isTrue);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester, {
  MemoryMatchRepository? matches,
}) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        matchRepositoryProvider.overrideWithValue(
          matches ?? MemoryMatchRepository(),
        ),
        settingsRepositoryProvider.overrideWithValue(
          MemorySettingsRepository(),
        ),
        soundOutputProvider.overrideWithValue(const SilentSoundOutput()),
      ],
      child: const ColorfulBottleMatchApp(),
    ),
  );
  await tester.pumpAndSettle();
}
