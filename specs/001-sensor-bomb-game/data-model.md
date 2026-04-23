# Data Model: Dare Packs

**Date**: 2026-04-23  
**Feature**: Dare Packs (Theme Selection)  

## Entity: DareTheme (NEW)

Wrapper entity representing a themed collection of dares.

| Field | Type | Constraints | Notes |
|-------|------|-------------|-------|
| `themeId` | String | required, unique | Kebab-case ID (e.g., `"family_friendly"`) |
| `themeName` | String | required | Display name (e.g., `"Family Friendly"`) |
| `dares` | List\<Dare\> | required, non-empty | Collection of dares for this theme |

**JSON Location**: `assets/dares.json`  
**Parsed By**: `DareRepository.loadDares()`  
**Runtime Storage**: `Map<String, List<Dare>>` keyed by `themeId`  

## Entity: Dare (UNCHANGED)

| Field | Type | Constraints |
|-------|------|-------------|
| `id` | int | required, unique within theme |
| `intensity` | DareIntensity | enum: easy, medium, hard, extreme |
| `text` | String | required |

No model code changes needed — `Dare.fromJson()` is already correct.

## Entity: SettingsModel (MODIFIED)

New field added:

| Field | Type | Default | Constraints | Persistence Key |
|-------|------|---------|-------------|-----------------|
| `selectedThemeId` | String | `"family_friendly"` | Must match a valid `themeId` from dares.json | `settings_selected_theme_id` |

### Updated copyWith Signature
```dart
SettingsModel copyWith({
  bool? isDarkMode,
  bool? isRandomTime,
  int? fixedTimeSeconds,
  double? sensitivity,
  String? selectedThemeId,  // NEW
})
```

### Updated Equality
Add `selectedThemeId` to `==` and `hashCode`.

## Relationships

```
SettingsModel.selectedThemeId  ──references──▶  DareTheme.themeId
DareRepository._themes[themeId]  ──contains──▶  List<Dare>
GameController  ──uses──▶  DareRepository.getNextDare()  (theme-filtered)
```

## Repository Changes

### DareRepository

| Method | Change |
|--------|--------|
| `loadDares()` | Parse nested JSON into `Map<String, List<Dare>>`. Set default active theme. Expose `List<String> get themeIds` and `Map<String, String> get themeNames`. |
| `setActiveTheme(String themeId)` | **NEW** — Swaps the active dare pool. Reshuffles the new pool. |
| `getNextDare()` | No API change — operates on active pool |
| `getNextDareWithBias()` | No API change — operates on active pool |

### LocalSettingsRepository

| Method | Change |
|--------|--------|
| `loadSettings()` | Read `settings_selected_theme_id` key (default: `"family_friendly"`) |
| `saveSettings()` | Write `settings_selected_theme_id` key |
