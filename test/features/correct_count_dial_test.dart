import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/features/gameplay/physical/correct_count_dial.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reveals glints sequentially then calls onRevealComplete', (
    tester,
  ) async {
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CorrectCountDial(
              initialCount: 0,
              targetCount: 3,
              bottleCount: 10,
              animate: true,
              reducedMotion: false,
              onRevealComplete: () => completeCount += 1,
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    const fadeMs = 160;
    const stepDelayMs = 100;

    for (var step = 0; step < 3; step++) {
      await tester.pump(const Duration(milliseconds: fadeMs));
      await tester.pump(const Duration(milliseconds: stepDelayMs));
    }
    await tester.pump(const Duration(milliseconds: fadeMs));

    expect(completeCount, 1);
    expect(find.text('3'), findsOneWidget);

    for (var i = 1; i <= 3; i++) {
      final opacity = _opacityForGlint(tester, i);
      expect(opacity, 1.0, reason: 'segment-glint-$i');
    }
    for (var i = 4; i <= 10; i++) {
      final opacity = _opacityForGlint(tester, i);
      expect(opacity, 0.0, reason: 'segment-glint-$i');
    }
  });

  testWidgets('dims glints sequentially on decrement reveal', (tester) async {
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CorrectCountDial(
              initialCount: 5,
              targetCount: 2,
              bottleCount: 10,
              animate: true,
              reducedMotion: false,
              onRevealComplete: () => completeCount += 1,
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    const fadeMs = 160;
    const stepDelayMs = 100;

    for (var step = 0; step < 3; step++) {
      await tester.pump(const Duration(milliseconds: fadeMs));
      await tester.pump(const Duration(milliseconds: stepDelayMs));
    }
    await tester.pump(const Duration(milliseconds: fadeMs));

    expect(completeCount, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('correct-count-value'))).data,
      '2',
    );

    for (var i = 1; i <= 2; i++) {
      expect(_opacityForGlint(tester, i), 1.0, reason: 'segment-glint-$i');
    }
    for (var i = 3; i <= 5; i++) {
      expect(_opacityForGlint(tester, i), 0.0, reason: 'segment-glint-$i');
    }
  });

  testWidgets('animate false snaps to target with callback once', (
    tester,
  ) async {
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CorrectCountDial(
              initialCount: 1,
              targetCount: 4,
              bottleCount: 10,
              animate: false,
              reducedMotion: false,
              onRevealComplete: () => completeCount += 1,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(completeCount, 1);
    expect(
      tester.widget<Text>(find.byKey(const Key('correct-count-value'))).data,
      '4',
    );

    for (var i = 1; i <= 4; i++) {
      expect(_opacityForGlint(tester, i), 1.0, reason: 'segment-glint-$i');
    }
    for (var i = 5; i <= 10; i++) {
      expect(_opacityForGlint(tester, i), 0.0, reason: 'segment-glint-$i');
    }
  });

  testWidgets('reducedMotion completes in first frame with callback once', (
    tester,
  ) async {
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: CorrectCountDial(
              initialCount: 0,
              targetCount: 3,
              bottleCount: 10,
              animate: true,
              reducedMotion: true,
              onRevealComplete: () => completeCount += 1,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(completeCount, 1);
    expect(find.text('3'), findsOneWidget);
    expect(find.byKey(const Key('correct-count-value')), findsOneWidget);

    for (var i = 1; i <= 3; i++) {
      expect(_opacityForGlint(tester, i), 1.0);
    }
  });

  testWidgets('a six-bottle dial hides channels above the bottle count', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CorrectCountDial(
              initialCount: 0,
              targetCount: 0,
              bottleCount: 6,
              animate: false,
              reducedMotion: true,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    for (var i = 1; i <= 6; i++) {
      expect(find.byKey(Key('segment-channel-$i')), findsOneWidget);
    }
    for (var i = 7; i <= 10; i++) {
      expect(find.byKey(Key('segment-channel-$i')), findsNothing);
      expect(find.byKey(Key('segment-glint-$i')), findsNothing);
    }
  });
}

double _opacityForGlint(WidgetTester tester, int index) {
  final finder = find.byKey(Key('segment-glint-$index'));
  expect(finder, findsOneWidget);
  final widget = tester.widget<AnimatedOpacity>(finder);
  return widget.opacity;
}
