# Research: Dare Packs (Theme Selection)

**Date**: 2026-04-23  
**Feature**: Dare Packs — themed dare collections  

## Decision 1: JSON Schema Migration Strategy

**Decision**: Restructure `assets/dares.json` from a flat array to a nested array-of-themes structure.

**Rationale**: The current schema is a flat `List<{id, intensity, dare}>`. The new requirement groups dares by theme. A single-file nested structure keeps the asset pipeline simple (one file to bundle, one load operation) while cleanly separating themes.

**Alternatives Considered**:
- **Multiple JSON files** (one per theme): Adds complexity to asset loading, requires dynamic path resolution, harder to maintain. Rejected.
- **SQLite or Hive**: Over-engineered for ~150 static dares. Violates Constitution's lightweight state management. Rejected.

**New Schema**:
```json
[
  {
    "themeId": "family_friendly",
    "themeName": "Family Friendly",
    "dares": [
      {"id": 1, "intensity": "Easy", "dare": "..."}
    ]
  }
]
```

## Decision 2: DareRepository Refactoring Approach

**Decision**: `DareRepository` will parse all themes on `loadDares()` and store them in a `Map<String, List<Dare>>`. A new method `setActiveTheme(String themeId)` swaps the active dare pool without reloading JSON. The existing `getNextDare()` and `getNextDareWithBias()` APIs remain unchanged.

**Rationale**: Parsing all themes upfront avoids repeated JSON parsing. The `Map` lookup is O(1). The active theme can be swapped mid-session if needed, though in practice it's set before each round.

**Alternatives Considered**:
- **Re-parse JSON on every theme switch**: Wasteful I/O. Rejected.
- **Pass themeId to every `getNextDare()` call**: Pollutes the API surface. Rejected.

## Decision 3: SettingsModel Extension

**Decision**: Add `selectedThemeId` (String, default `"family_friendly"`) to `SettingsModel`. Persist via `SharedPreferences` with key `settings_selected_theme_id`.

**Rationale**: Consistent with existing settings pattern. String type allows future dynamic theme IDs without enum refactoring.

## Decision 4: UI Control Type

**Decision**: Use a horizontal scrollable `ChoiceChip` list inside the SettingsBottomSheet.

**Rationale**: 
- `DropdownButton` feels heavy and dated in a minimalist Gen Z dark-mode UI.
- `SegmentedControl` limits to 3-4 items and doesn't scale.
- `ChoiceChip` in a horizontal `SingleChildScrollView` is lightweight, scales to any number of themes, provides clear visual selection feedback (neon accent when active), and works well with one-handed interaction.

## Decision 5: Theme-aware Game Start Flow

**Decision**: In `_handleStartGame()` in `main.dart`, read `settings.selectedThemeId` and call `_dareRepository.setActiveTheme(settings.selectedThemeId)` before `_controller.startGame()`.

**Rationale**: Keeps `GameController` unaware of themes (separation of concerns). The repository handles dare filtering; the controller just calls `getNextDare()`.
