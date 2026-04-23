# Contract: DareRepository

**Date**: 2026-04-23  
**Feature**: Dare Packs  

## Interface

```dart
class DareRepository {
  /// Loads all dare themes from assets/dares.json.
  /// Parses nested structure into Map<String, List<Dare>>.
  /// Sets first theme as active by default.
  Future<void> loadDares();

  /// Returns list of available theme IDs.
  List<String> get themeIds;

  /// Returns map of themeId → display name.
  Map<String, String> get themeNames;

  /// Switches the active dare pool to the given theme.
  /// Reshuffles the pool on switch.
  /// Throws if themeId is not found.
  void setActiveTheme(String themeId);

  /// Returns the next dare from the active theme pool.
  /// Reshuffles when exhausted.
  Dare getNextDare();

  /// Returns a dare biased toward a given intensity.
  Dare getNextDareWithBias(DareIntensity preferredIntensity);

  /// Total dares in current active theme.
  int get totalDares;

  /// Remaining dares before reshuffle.
  int get remainingCount;
}
```

## Invariants

1. `loadDares()` MUST be called before any other method.
2. `setActiveTheme()` MUST reset and reshuffle the dare pool.
3. `getNextDare()` MUST only return dares from the active theme.
4. Theme switching mid-game is supported but not expected in normal flow.
