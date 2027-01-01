import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/design_system/components/buttons/press_motion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('press motion scales and dips while held', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PressMotion(
              extent: 48,
              onPressed: () => taps += 1,
              child: const SizedBox(
                key: Key('face'),
                width: 48,
                height: 48,
                child: ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('face'))),
    );
    await tester.pump();
    await tester.pump(PressMotionStyle.duration);

    final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    final slide = tester.widget<AnimatedSlide>(find.byType(AnimatedSlide));
    expect(scale.scale, PressMotionStyle.scale);
    expect(slide.offset.dy, PressMotionStyle.dip / 48);

    await gesture.up();
    await tester.pump();
    await tester.pump(PressMotionStyle.duration);

    expect(taps, 1);
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });
}
