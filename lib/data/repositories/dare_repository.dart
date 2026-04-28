import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart' show rootBundle;
import '../../domain/models/dare.dart';

/// Loads pack metadata from `assets/packs/{lang}/index.json` and lazy-loads
/// individual pack dare files on demand.
///
/// Architecture: Manifest Pattern with Locale Routing
///   - setLanguage(lang) → sets locale, clears cache
///   - loadIndex()        → reads `{lang}/index.json` → populates themeNames/Types
///   - loadPackDares(id)  → reads `{lang}/<id>.json`  → populates _themes[id]
///   - setActiveTheme()   → switches active pool (must load first)
class DareRepository {
  /// All themes: themeId → list of dares (populated lazily).
  final Map<String, List<Dare>> _themes = {};

  /// Theme display names: themeId → themeName.
  final Map<String, String> _themeNames = {};

  /// Theme types: themeId → type ("dare" or "category").
  final Map<String, String> _themeTypes = {};

  /// Pack file paths: themeId → filename (e.g. "icebreaker.json").
  final Map<String, String> _packFiles = {};

  /// Pack icon names: themeId → icon identifier (e.g. "local_fire_department_outlined").
  final Map<String, String> _themeIcons = {};

  /// Pack accent colors: themeId → hex string (e.g. "FFFF4444").
  final Map<String, String> _themeColors = {};

  /// The currently active dare pool (from the selected theme).
  List<Dare> _remainingDares = [];

  /// All dares for the current active theme (for reshuffling).
  List<Dare> _activeThemeDares = [];

  String _activeThemeId = '';

  /// Current language code for locale-routed asset loading.
  String _currentLang = 'en';

  final Random _random = Random();

  /// Sets the active language and clears all cached data so that
  /// the next [loadIndex] and [loadPackDares] calls fetch from
  /// the correct locale subdirectory.
  void setLanguage(String langCode) {
    if (_currentLang == langCode) return;
    _currentLang = langCode;
    // Invalidate all cached data — forces full reload for new locale
    _themes.clear();
    _themeNames.clear();
    _themeTypes.clear();
    _packFiles.clear();
    _themeIcons.clear();
    _themeColors.clear();
    _remainingDares = [];
    _activeThemeDares = [];
    _activeThemeId = '';
  }

  /// The current language code.
  String get currentLang => _currentLang;

  /// Loads pack metadata from the index manifest.
  ///
  /// This is lightweight — only reads themeId, themeName, type, and
  /// the filename pointer. No dare content is loaded here.
  /// Reads from `assets/packs/{_currentLang}/index.json`.
  Future<void> loadIndex() async {
    final jsonString = await rootBundle.loadString(
      'assets/packs/$_currentLang/index.json',
    );
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

    _themeNames.clear();
    _themeTypes.clear();
    _packFiles.clear();
    _themeIcons.clear();
    _themeColors.clear();

    for (final entry in jsonList) {
      final map = entry as Map<String, dynamic>;
      final themeId = map['themeId'] as String;
      _themeNames[themeId] = map['themeName'] as String;
      _themeTypes[themeId] = (map['type'] as String?) ?? 'dare';
      _packFiles[themeId] = map['file'] as String;
      _themeIcons[themeId] = (map['iconName'] as String?) ?? 'category';
      _themeColors[themeId] = (map['colorHex'] as String?) ?? 'FF888888';
    }
  }

  /// Lazy-loads the dare content for a specific pack.
  ///
  /// Reads `assets/packs/{_currentLang}/<filename>` and parses the
  /// JSON array into [Dare] objects. Subsequent calls for the same
  /// themeId are no-ops (cached in [_themes]).
  Future<void> loadPackDares(String themeId) async {
    // Already loaded — skip
    if (_themes.containsKey(themeId)) return;

    final filename = _packFiles[themeId];
    if (filename == null) {
      throw ArgumentError('Unknown themeId: $themeId (not in index)');
    }

    final jsonString = await rootBundle.loadString(
      'assets/packs/$_currentLang/$filename',
    );
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

    _themes[themeId] = jsonList
        .map((e) => Dare.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Available theme IDs in load order.
  List<String> get themeIds => _themeNames.keys.toList();

  /// Map of themeId → display name.
  Map<String, String> get themeNames => Map.unmodifiable(_themeNames);

  /// Map of themeId → type ("dare" or "category").
  Map<String, String> get themeTypes => Map.unmodifiable(_themeTypes);

  /// Map of themeId → icon name string.
  Map<String, String> get themeIcons => Map.unmodifiable(_themeIcons);

  /// Map of themeId → hex color string.
  Map<String, String> get themeColors => Map.unmodifiable(_themeColors);

  /// Switches the active dare pool to the given [themeId].
  ///
  /// The pack must have been loaded via [loadPackDares] first.
  /// Reshuffles the pool on switch.
  void setActiveTheme(String themeId) {
    final dares = _themes[themeId];
    if (dares == null) {
      throw StateError(
        'Pack "$themeId" not loaded. Call loadPackDares() first.',
      );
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
