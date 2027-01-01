import '../models/app_settings.dart';

/// Persistence contract for sound, haptics, reduced motion, volumes, and
/// background theme.
abstract interface class SettingsRepository {
  Future<AppSettings> read();

  Future<void> save(AppSettings settings);
}
