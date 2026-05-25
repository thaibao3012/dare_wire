import 'package:flutter/foundation.dart';

/// Immutable settings model for persisting user preferences.
///
/// Follows Constitution's Architecture & State principle: lightweight
/// data class with no side effects. Persistence is handled by the repository.
class SettingsModel {
  /// Whether dark mode is enabled (default: true per Constitution).
  final bool isDarkMode;

  /// Whether the bomb timer is randomized (60–300s) or fixed.
  final bool isRandomTime;

  /// Fixed timer duration in seconds when [isRandomTime] is false.
  /// Range: 15–300 seconds.
  final int fixedTimeSeconds;

  /// Sensor sensitivity from 0 (hard to trigger) to 100 (extremely sensitive).
  /// Default: 50.0 (current game defaults).
  final double sensitivity;

  /// The active dare pack theme ID.
  /// Must match a valid themeId from assets/packs/{lang}/index.json.
  final String selectedThemeId;

  /// The 4 most recently used pack IDs, ordered newest-first.
  /// Used to populate the horizontal pill list on the HomeScreen.
  final List<String> recentPacks;

  /// Default recent packs for first-run experience.
  static const List<String> defaultRecentPacks = [
    'family_friendly',
    'icebreaker',
    'spicy',
    'rapid_fire_mix',
  ];

  const SettingsModel({
    this.isDarkMode = true,
    this.isRandomTime = true,
    this.fixedTimeSeconds = 30,
    this.sensitivity = 50.0,
    this.selectedThemeId = 'family_friendly',
    this.recentPacks = defaultRecentPacks,
  });

  /// Default settings for first-run experience.
  static const SettingsModel defaults = SettingsModel();

  /// Creates a copy with the given fields replaced.
  SettingsModel copyWith({
    bool? isDarkMode,
    bool? isRandomTime,
    int? fixedTimeSeconds,
    double? sensitivity,
    String? selectedThemeId,
    List<String>? recentPacks,
  }) {
    return SettingsModel(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isRandomTime: isRandomTime ?? this.isRandomTime,
      fixedTimeSeconds: fixedTimeSeconds ?? this.fixedTimeSeconds,
      sensitivity: sensitivity ?? this.sensitivity,
      selectedThemeId: selectedThemeId ?? this.selectedThemeId,
      recentPacks: recentPacks ?? this.recentPacks,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModel &&
          isDarkMode == other.isDarkMode &&
          isRandomTime == other.isRandomTime &&
          fixedTimeSeconds == other.fixedTimeSeconds &&
          sensitivity == other.sensitivity &&
          selectedThemeId == other.selectedThemeId &&
          listEquals(recentPacks, other.recentPacks);

  @override
  int get hashCode => Object.hash(
    isDarkMode,
    isRandomTime,
    fixedTimeSeconds,
    sensitivity,
    selectedThemeId,
    Object.hashAll(recentPacks),
  );
}
