import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import '../../domain/models/dare.dart';

/// Loads and manages themed dare collections from assets/dares.json.
///
/// Parses the nested JSON into a map keyed by themeId.
/// Only dares from the active theme are served via getNextDare().
/// Shuffles the active pool on load and reshuffles when exhausted
/// (per spec: "loops, but reshuffled when looping").
class DareRepository {
  /// All themes: themeId → list of dares.
  final Map<String, List<Dare>> _themes = {};

  /// Theme display names: themeId → themeName.
  final Map<String, String> _themeNames = {};

  /// Theme types: themeId → type ("dare" or "category").
  final Map<String, String> _themeTypes = {};

  /// The currently active dare pool (from the selected theme).
  List<Dare> _remainingDares = [];

  /// All dares for the current active theme (for reshuffling).
  List<Dare> _activeThemeDares = [];

  String _activeThemeId = '';
  final Random _random = Random();

  /// Loads all dare themes from the bundled JSON asset.
  Future<void> loadDares() async {
    final jsonString = await rootBundle.loadString('assets/dares.json');
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

    _themes.clear();
    _themeNames.clear();
    _themeTypes.clear();

    for (final themeJson in jsonList) {
      final map = themeJson as Map<String, dynamic>;
      final themeId = map['themeId'] as String;
      final themeName = map['themeName'] as String;
      final daresJson = map['dares'] as List<dynamic>;

      final themeType = (map['type'] as String?) ?? 'dare';

      _themeNames[themeId] = themeName;
      _themeTypes[themeId] = themeType;
      _themes[themeId] = daresJson
          .map((e) => Dare.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // Default to first theme
    if (_themes.isNotEmpty) {
      setActiveTheme(_themes.keys.first);
    }
  }

  /// Available theme IDs in load order.
  List<String> get themeIds => _themeNames.keys.toList();

  /// Map of themeId → display name.
  Map<String, String> get themeNames => Map.unmodifiable(_themeNames);

  /// Map of themeId → type ("dare" or "category").
  Map<String, String> get themeTypes => Map.unmodifiable(_themeTypes);

  /// Switches the active dare pool to the given [themeId].
  /// Reshuffles the pool on switch.
  void setActiveTheme(String themeId) {
    final dares = _themes[themeId];
    if (dares == null) {
      throw ArgumentError('Unknown themeId: $themeId');
    }
    _activeThemeId = themeId;
    _activeThemeDares = dares;
    _shuffleAndReset();
  }

  /// Returns the currently active theme ID.
  String get activeThemeId => _activeThemeId;

  /// Returns the next dare from the active theme, reshuffling if exhausted.
  Dare getNextDare() {
    if (_remainingDares.isEmpty) {
      _shuffleAndReset();
    }
    return _remainingDares.removeAt(0);
  }

  void _shuffleAndReset() {
    _remainingDares = List.from(_activeThemeDares);
    _remainingDares.shuffle(_random);
  }

  int get totalDares => _activeThemeDares.length;
  int get remainingCount => _remainingDares.length;
}
