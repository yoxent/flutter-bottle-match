import 'package:flutter/material.dart';
import 'package:flutter_bottle_match/features/gameplay/board/shelf_rack.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the rack follows the bottle count', () {
    expect(shelfRackFor(5).asset, endsWith('Rack_01.png'));
    expect(shelfRackFor(5).shelfTops, hasLength(1));

    expect(shelfRackFor(6).asset, endsWith('Rack_02.png'));
    expect(shelfRackFor(10).asset, endsWith('Rack_02.png'));
    expect(shelfRackFor(10).shelfTops, hasLength(2));

    expect(shelfRackFor(11).asset, endsWith('Rack_03.png'));
    expect(shelfRackFor(15).asset, endsWith('Rack_03.png'));
    expect(shelfRackFor(15).shelfTops, hasLength(3));
  });

  test('six or more bottles split evenly from the top shelf', () {
    expect(shelfRowCounts(5), [5]);
    expect(shelfRowCounts(6), [3, 3]);
    expect(shelfRowCounts(7), [4, 3]);
    expect(shelfRowCounts(8), [4, 4]);
    expect(shelfRowCounts(11), [4, 4, 3]);
    expect(shelfRowCounts(14), [5, 5, 4]);
    expect(shelfRowCounts(15), [5, 5, 5]);
  });

  testWidgets('split rows stay centered on their shelves', (tester) async {
    await _pump(tester, 6);
    expect(_sameRow(tester, 0, 2), isTrue);
    expect(_rect(tester, 3).top, greaterThan(_rect(tester, 0).top));
    expect(
      _groupCenter(tester, 0, 2),
      closeTo(_groupCenter(tester, 3, 5), 0.5),
    );

    await _pump(tester, 7);
    expect(_sameRow(tester, 0, 3), isTrue);
    expect(_rect(tester, 4).top, greaterThan(_rect(tester, 0).top));
    expect(
      _groupCenter(tester, 0, 3),
      closeTo(_groupCenter(tester, 4, 6), 0.5),
    );
  });

  testWidgets('FittedShelfRack picks Rack_01 / 02 / 03 by count', (
    tester,
  ) async {
    Future<void> pumpCount(int count) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 304,
                height: 220,
                child: FittedShelfRack(
                  itemCount: count,
                  itemBuilder: (context, index) =>
                      SizedBox(key: Key('fitted-$index')),
                ),
              ),
            ),
          ),
        ),
      );
    }

    await pumpCount(5);
    expect(_rackAsset(tester), endsWith('Rack_01.png'));
    expect(find.byKey(const Key('fitted-0')), findsOneWidget);
    expect(find.byKey(const Key('fitted-4')), findsOneWidget);

    await pumpCount(7);
    expect(_rackAsset(tester), endsWith('Rack_02.png'));
    expect(_sameRow(tester, 0, 3, prefix: 'fitted-'), isTrue);
    expect(
      _rect(tester, 4, prefix: 'fitted-').top,
      greaterThan(_rect(tester, 0, prefix: 'fitted-').top),
    );
    expect(
      _groupCenter(tester, 0, 3, prefix: 'fitted-'),
      closeTo(_groupCenter(tester, 4, 6, prefix: 'fitted-'), 0.5),
    );

    await pumpCount(12);
    expect(_rackAsset(tester), endsWith('Rack_03.png'));
  });
}

Future<void> _pump(WidgetTester tester, int count) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ShelfBoard(
          itemCount: count,
          itemBuilder: (context, index) => SizedBox(key: Key('bottle-$index')),
        ),
      ),
    ),
  );
}

String _rackAsset(WidgetTester tester) {
  final image = tester.widget<Image>(find.byType(Image));
  final provider = image.image;
  expect(provider, isA<AssetImage>());
  return (provider as AssetImage).assetName;
}

Rect _rect(WidgetTester tester, int index, {String prefix = 'bottle-'}) {
  return tester.getRect(find.byKey(Key('$prefix$index')));
}

bool _sameRow(
  WidgetTester tester,
  int start,
  int end, {
  String prefix = 'bottle-',
}) {
  final top = _rect(tester, start, prefix: prefix).top;
  for (var index = start + 1; index <= end; index++) {
    if ((_rect(tester, index, prefix: prefix).top - top).abs() > 0.5) {
      return false;
    }
  }
  return true;
}

double _groupCenter(
  WidgetTester tester,
  int start,
  int end, {
  String prefix = 'bottle-',
}) {
  return (_rect(tester, start, prefix: prefix).left +
          _rect(tester, end, prefix: prefix).right) /
      2;
}
