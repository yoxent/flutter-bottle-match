import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/background_theme.dart';
import '../providers.dart';

final settingsControllerProvider =
    AsyncNotifierProvider<SettingsController, AppSettings>(
      SettingsController.new,
    );

class SettingsController extends AsyncNotifier<AppSettings> {
  AppSettings? _unsaved;
  AppSettings? _lastPersisted;
  Future<void>? _flushing;

  @override
  Future<AppSettings> build() async {
    final stored = await ref.watch(settingsRepositoryProvider).read();
    final migrated = stored.migrateLegacyMute();
    if (migrated != stored) {
      try {
        await ref.read(settingsRepositoryProvider).save(migrated);
      } catch (_) {
        // Keep the in-memory mute even if this write fails.
      }
    }
    _unsaved = null;
    _lastPersisted = migrated;
    return migrated;
  }

  Future<void> setSoundEnabled(bool value) {
    return _save((current) => current.copyWith(soundEnabled: value));
  }

  Future<void> setHapticsEnabled(bool value) {
    return _save((current) => current.copyWith(hapticsEnabled: value));
  }

  Future<void> setReducedMotion(bool value) {
    return _save((current) => current.copyWith(reducedMotion: value));
  }

  Future<void> setHideHowToPlay(bool value) {
    return _save((current) => current.copyWith(hideHowToPlay: value));
  }

  Future<void> setBackgroundTheme(BackgroundTheme value) {
    return _save((current) => current.copyWith(backgroundTheme: value));
  }

  Future<void> cycleBackgroundTheme() {
    return _save(
      (current) =>
          current.copyWith(backgroundTheme: current.backgroundTheme.next),
    );
  }

  Future<void> setMasterVolume(int percent) {
    return _save(
      (current) => current.copyWith(
        masterVolume: AppSettings.snapVolume(percent),
        soundEnabled: true,
      ),
    );
  }

  Future<void> setBgmVolume(int percent) {
    return _save(
      (current) => current.copyWith(
        bgmVolume: AppSettings.snapVolume(percent),
        soundEnabled: true,
      ),
    );
  }

  Future<void> setSfxVolume(int percent) {
    return _save(
      (current) => current.copyWith(
        sfxVolume: AppSettings.snapVolume(percent),
        soundEnabled: true,
      ),
    );
  }

  Future<void> _save(AppSettings Function(AppSettings current) update) {
    final previous = state.requireValue;
    final next = update(previous);
    if (next == previous) {
      return Future<void>.value();
    }
    // Publish immediately so a drag is not blocked on the previous disk write.
    state = AsyncData(next);
    _unsaved = next;
    return _ensureFlush();
  }

  Future<void> _ensureFlush() async {
    while (true) {
      final inFlight = _flushing;
      if (inFlight != null) {
        try {
          await inFlight;
        } catch (_) {
          if (_unsaved == null) {
            rethrow;
          }
        }
        continue;
      }
      if (_unsaved == null) {
        return;
      }
      final run = _writeLoop();
      _flushing = run;
      try {
        await run;
      } finally {
        if (identical(_flushing, run)) {
          _flushing = null;
        }
      }
    }
  }

  Future<void> _writeLoop() async {
    while (_unsaved != null) {
      final snapshot = _unsaved!;
      _unsaved = null;
      try {
        await ref.read(settingsRepositoryProvider).save(snapshot);
        _lastPersisted = snapshot;
      } catch (error) {
        if (_unsaved != null) {
          continue;
        }
        if (state.requireValue == snapshot) {
          state = AsyncData(_lastPersisted ?? snapshot);
        }
        rethrow;
      }
    }
  }
}
