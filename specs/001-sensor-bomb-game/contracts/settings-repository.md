# Contract: LocalSettingsRepository

## Interface

```dart
/// Persists and retrieves user settings using shared_preferences.
///
/// All methods are async because SharedPreferences I/O is asynchronous.
class LocalSettingsRepository {
  /// Loads settings from disk. Returns default SettingsModel on first run.
  Future<SettingsModel> loadSettings();

  /// Persists the given settings to disk.
  Future<void> saveSettings(SettingsModel settings);
}
```

## Behavior

- `loadSettings()` reads from `SharedPreferences`. If any key is missing (first run), it uses the default value from `SettingsModel`.
- `saveSettings()` writes all 4 fields atomically to `SharedPreferences`.
- Keys are prefixed with `settings_` to avoid collisions with future features.

## Dependencies

- `shared_preferences` package (latest stable)
- `SettingsModel` from `lib/domain/models/settings_model.dart`
