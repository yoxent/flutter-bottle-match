import 'background_theme.dart';

/// Local presentation preferences. These are not match rules.
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.reducedMotion = false,
    this.hideHowToPlay = false,
    this.masterVolume = defaultVolume,
    this.bgmVolume = defaultVolume,
    this.sfxVolume = defaultVolume,
    this.backgroundTheme = BackgroundTheme.christmas,
  });

  /// The GDD requires separate controls and does not specify defaults.
  /// Sound and haptics start on; reduced motion starts off.
  /// Each volume starts at 70% and moves in steps of 5.
  /// The backdrop defaults to Christmas for the seasonal art pass.
  /// How-to-play starts shown until the player opts out.
  static const volumeStep = 5;
  static const defaultVolume = 70;

  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool reducedMotion;
  final bool hideHowToPlay;

  /// Percent from 0 to 100, in steps of [volumeStep].
  final int masterVolume;
  final int bgmVolume;
  final int sfxVolume;
  final BackgroundTheme backgroundTheme;

  static int snapVolume(int value) {
    final clamped = value.clamp(0, 100);
    return (clamped / volumeStep).round() * volumeStep;
  }

  /// Old installs stored a Sound effects switch that muted music too.
  /// A saved off switch becomes Master 0 so mute survives without that switch.
  AppSettings migrateLegacyMute() {
    if (soundEnabled) {
      return this;
    }
    return copyWith(soundEnabled: true, masterVolume: 0);
  }

  AppSettings copyWith({
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? reducedMotion,
    bool? hideHowToPlay,
    int? masterVolume,
    int? bgmVolume,
    int? sfxVolume,
    BackgroundTheme? backgroundTheme,
  }) {
    return AppSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      hideHowToPlay: hideHowToPlay ?? this.hideHowToPlay,
      masterVolume: masterVolume ?? this.masterVolume,
      bgmVolume: bgmVolume ?? this.bgmVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      backgroundTheme: backgroundTheme ?? this.backgroundTheme,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        soundEnabled == other.soundEnabled &&
        hapticsEnabled == other.hapticsEnabled &&
        reducedMotion == other.reducedMotion &&
        hideHowToPlay == other.hideHowToPlay &&
        masterVolume == other.masterVolume &&
        bgmVolume == other.bgmVolume &&
        sfxVolume == other.sfxVolume &&
        backgroundTheme == other.backgroundTheme;
  }

  @override
  int get hashCode => Object.hash(
    soundEnabled,
    hapticsEnabled,
    reducedMotion,
    hideHowToPlay,
    masterVolume,
    bgmVolume,
    sfxVolume,
    backgroundTheme,
  );
}
