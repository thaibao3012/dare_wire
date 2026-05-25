import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/settings_model.dart';

/// Persists and retrieves user settings using shared_preferences.
///
/// All methods are async because SharedPreferences I/O is asynchronous.
/// Keys are prefixed with `settings_` to avoid collisions with future features.
class LocalSettingsRepository {
  static const String _keyIsDarkMode = 'settings_is_dark_mode';
  static const String _keyIsRandomTime = 'settings_is_random_time';
  static const String _keyFixedTimeSeconds = 'settings_fixed_time_seconds';
  static const String _keySensitivity = 'settings_sensitivity';
  static const String _keySelectedThemeId = 'settings_selected_theme_id';
  static const String _keyRecentPacks = 'settings_recent_packs';

  /// Loads settings from disk. Returns default SettingsModel on first run.
  Future<SettingsModel> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    return SettingsModel(
      isDarkMode:
          prefs.getBool(_keyIsDarkMode) ?? SettingsModel.defaults.isDarkMode,
      isRandomTime:
          prefs.getBool(_keyIsRandomTime) ??
          SettingsModel.defaults.isRandomTime,
      fixedTimeSeconds:
          prefs.getInt(_keyFixedTimeSeconds) ??
          SettingsModel.defaults.fixedTimeSeconds,
      sensitivity:
          prefs.getDouble(_keySensitivity) ??
          SettingsModel.defaults.sensitivity,
      selectedThemeId:
          prefs.getString(_keySelectedThemeId) ??
          SettingsModel.defaults.selectedThemeId,
      recentPacks:
          prefs.getStringList(_keyRecentPacks) ??
          SettingsModel.defaultRecentPacks,
    );
  }

  /// Persists the given settings to disk.
  Future<void> saveSettings(SettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_keyIsDarkMode, settings.isDarkMode);
    await prefs.setBool(_keyIsRandomTime, settings.isRandomTime);
    await prefs.setInt(_keyFixedTimeSeconds, settings.fixedTimeSeconds);
    await prefs.setDouble(_keySensitivity, settings.sensitivity);
    await prefs.setString(_keySelectedThemeId, settings.selectedThemeId);
    await prefs.setStringList(_keyRecentPacks, settings.recentPacks);
  }
}
