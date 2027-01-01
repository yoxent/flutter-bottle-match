/// App-wide page backdrop. Presentation only; not a match rule.
enum BackgroundTheme {
  bubble,
  christmas;

  String get label => switch (this) {
    BackgroundTheme.bubble => 'Bubble',
    BackgroundTheme.christmas => 'Christmas',
  };

  BackgroundTheme get next {
    final values = BackgroundTheme.values;
    return values[(index + 1) % values.length];
  }

  static BackgroundTheme fromStorage(String? raw) {
    if (raw == 'figma') {
      return BackgroundTheme.christmas;
    }
    for (final theme in BackgroundTheme.values) {
      if (theme.name == raw) {
        return theme;
      }
    }
    return BackgroundTheme.christmas;
  }
}
