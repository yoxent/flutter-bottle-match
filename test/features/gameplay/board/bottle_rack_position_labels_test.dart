import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/features/gameplay/board/bottle_rack.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _labelAsset = 'assets/images/UI/screen/panels/number-container.png';

void main() {
  testWidgets('shows one position chip per bottle when enabled', (
    tester,
  ) async {
    const bottleCount = 5;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 420,
              child: BottleRack(
                arrangement: List<int>.generate(bottleCount, (index) => index),
                opening: List<int>.generate(bottleCount, (index) => index),
                showPositionLabels: true,
                onSwap: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_numberContainerImages(tester), bottleCount);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('$bottleCount'), findsOneWidget);
  });

  testWidgets('hides position chips by default', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 420,
              child: BottleRack(
                arrangement: const [0, 1, 2],
                opening: const [0, 1, 2],
                onSwap: (_, _) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_numberContainerImages(tester), 0);
  });
}

int _numberContainerImages(WidgetTester tester) {
  return tester
      .widgetList<Image>(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == _labelAsset,
        ),
      )
      .length;
}
