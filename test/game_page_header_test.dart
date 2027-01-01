import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/application/providers.dart';
import 'package:flutter_bottle_match/design_system/components/game_page.dart';
import 'package:flutter_bottle_match/design_system/tokens/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_repositories.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('default row shows back and left-aligned title', (tester) async {
    await _pumpGamePage(tester, showBack: true, title: 'Gather your crew');

    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('Gather your crew'), findsOneWidget);

    final title = tester.widget<Text>(find.text('Gather your crew'));
    expect(title.textAlign, isNot(TextAlign.center));
    expect(title.textAlign, TextAlign.left);
  });

  testWidgets('title and subtitle both visible', (tester) async {
    await _pumpGamePage(tester, title: 'Match Setup', subtitle: 'Round 2 of 5');

    expect(find.text('Match Setup'), findsOneWidget);
    expect(find.text('Round 2 of 5'), findsOneWidget);
  });

  testWidgets('subtitle uses Christmas header caption typography', (
    tester,
  ) async {
    await _pumpGamePage(tester, title: 'ROUND 01', subtitle: '5 bottles');

    final subtitle = tester.widget<Text>(find.text('5 bottles'));
    expect(subtitle.style?.fontSize, 13);
    expect(subtitle.style?.height, closeTo(20 / 13, 0.001));
    expect(subtitle.style?.fontWeight, FontWeight.w600);
    expect(subtitle.style?.color, AppColors.figmaCaption);
  });

  testWidgets('header override replaces default title row', (tester) async {
    await _pumpGamePage(
      tester,
      title: 'Ignored title',
      header: const KeyedSubtree(
        key: Key('custom-header'),
        child: Text('Custom header'),
      ),
    );

    expect(find.text('Ignored title'), findsNothing);
    expect(find.byKey(const Key('custom-header')), findsOneWidget);
    expect(find.text('Custom header'), findsOneWidget);
  });

  testWidgets(
    'header override hides default back and title when showBack is true',
    (tester) async {
      await _pumpGamePage(
        tester,
        showBack: true,
        title: 'Ignored title',
        header: const KeyedSubtree(
          key: Key('custom-header'),
          child: Text('Custom header'),
        ),
      );

      expect(find.byTooltip('Back'), findsNothing);
      expect(find.text('Ignored title'), findsNothing);
      expect(find.byKey(const Key('custom-header')), findsOneWidget);
      expect(find.text('Custom header'), findsOneWidget);
    },
  );

  testWidgets('bleed paints header art and controls', (tester) async {
    await _pumpGamePage(
      tester,
      bleed: true,
      showBack: true,
      title: 'Digital play',
    );

    expect(find.byKey(const Key('nav-header-backdrop')), findsOneWidget);
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.text('Digital play'), findsOneWidget);
  });
}

Future<void> _pumpGamePage(
  WidgetTester tester, {
  String? title,
  String? subtitle,
  bool showBack = false,
  bool bleed = false,
  Widget? header,
}) async {
  tester.view.physicalSize = const Size(500, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          MemorySettingsRepository(),
        ),
      ],
      child: MaterialApp(
        home: GamePage(
          bleed: bleed,
          showBack: showBack,
          title: title,
          subtitle: subtitle,
          header: header,
          body: const SizedBox.shrink(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
