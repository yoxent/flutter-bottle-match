import 'package:flutter_bottle_match/domain/models/background_theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromStorage maps figma and unknowns to christmas', () {
    expect(BackgroundTheme.fromStorage('bubble'), BackgroundTheme.bubble);
    expect(BackgroundTheme.fromStorage('christmas'), BackgroundTheme.christmas);
    expect(BackgroundTheme.fromStorage('figma'), BackgroundTheme.christmas);
    expect(BackgroundTheme.fromStorage(null), BackgroundTheme.christmas);
    expect(BackgroundTheme.fromStorage('nope'), BackgroundTheme.christmas);
  });

  test('next cycles bubble and christmas only', () {
    expect(BackgroundTheme.christmas.next, BackgroundTheme.bubble);
    expect(BackgroundTheme.bubble.next, BackgroundTheme.christmas);
    expect(BackgroundTheme.values, hasLength(2));
  });
}
