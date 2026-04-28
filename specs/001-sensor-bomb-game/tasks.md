# Tasks: Data-Driven Pack Icons & Colors

**Feature**: `001-sensor-bomb-game` | **Generated**: 2026-04-28

> **Goal**: Move hardcoded pack visuals (`_packVisuals` in HomeScreen, `_packColors` in AllPacksScreen) into `index.json` so adding a new pack only requires editing JSON — zero Dart changes.

---

## Phase 1: Foundational — Data Layer & Utility

**Goal**: Extend the repository to parse `iconName` and `colorHex` from index.json, and create a mapper utility to convert string identifiers into Flutter objects.

- [x] T001 In `lib/data/repositories/dare_repository.dart`, add two new maps: `final Map<String, String> _themeIcons = {};` and `final Map<String, String> _themeColors = {};`. In `loadIndex()` (line 74–80), parse `iconName` and `colorHex` from each entry with fallbacks: `(map['iconName'] as String?) ?? 'category'` and `(map['colorHex'] as String?) ?? 'FF888888'`. Clear both maps in `loadIndex()` and `setLanguage()`. Add public getters: `Map<String, String> get themeIcons` and `Map<String, String> get themeColors`
- [x] T002 [P] Create `lib/core/utils/pack_visual_mapper.dart` with a class `PackVisualMapper` containing: (1) `static Color colorFromHex(String hex)` that parses a hex string like `'FF4488FF'` into `Color(0xFF4488FF)` with fallback to grey `Color(0xFF888888)`, and (2) `static IconData iconFromName(String name)` with a `switch` mapping string names (`'people_outline'`, `'local_bar_outlined'`, `'local_fire_department_outlined'`, `'timer_outlined'`, `'category_outlined'`, `'quiz'`, `'music_note'`, `'sports_esports'`) to their `Icons.*` equivalents, defaulting to `Icons.category_outlined`

**Checkpoint**: Repository exposes `themeIcons` and `themeColors` maps. `PackVisualMapper` converts strings to Flutter `IconData` and `Color`.

---

## Phase 2: User Story 1 — Refactor HomeScreen (Priority: P1) 🎯 MVP

**Goal**: Remove `_packVisuals`, `_defaultVisual`, and `_getPackVisuals` from HomeScreen and replace with data-driven lookups.

- [x] T003 [US1] In `lib/presentation/home/home_screen.dart`, add new widget parameter `final Map<String, String> themeIcons;` and `final Map<String, String> themeColors;` (with default `const {}`) to the `HomeScreen` class (lines 27–42). Pass these from `main.dart` (line 254): `themeIcons: _dareRepository.themeIcons, themeColors: _dareRepository.themeColors,`
- [x] T004 [US1] In `lib/presentation/home/home_screen.dart`, REMOVE the `_packVisuals` static map (lines 489–494), the `_defaultVisual` constant (line 505), and the `_getPackVisuals` method (lines 507–517). Replace the call site in `_buildPackCard` (line 526: `final (icon, accent, subtitle) = _getPackVisuals(key);`) with three lines: `final icon = PackVisualMapper.iconFromName(widget.themeIcons[key] ?? 'category');`, `final accent = PackVisualMapper.colorFromHex(widget.themeColors[key] ?? 'FF888888');`, `final subtitle = 'pack_subtitle_$key'.tr();` followed by `final resolvedSubtitle = subtitle.startsWith('pack_subtitle_') ? '' : subtitle;`. Add import for `pack_visual_mapper.dart`

**Checkpoint**: HomeScreen renders pack cards using data from the repository maps. No hardcoded visuals remain.

---

## Phase 3: User Story 2 — Refactor AllPacksScreen (Priority: P2)

**Goal**: Remove `_packColors` and `_defaultColors` from AllPacksScreen and replace with data-driven lookups.

- [x] T005 [US2] In `lib/presentation/home/all_packs_screen.dart`, add new constructor parameters `final Map<String, String> themeIcons;` and `final Map<String, String> themeColors;` (with default `const {}`). REMOVE the `_packColors` static map (lines 25–34), the `_defaultColors` constant (lines 36–38), and the `_PackColors` class (lines 247–251). In `_buildPackTile` (line 174), replace `final colors = _packColors[key] ?? _defaultColors;` with `final accent = PackVisualMapper.colorFromHex(themeColors[key] ?? 'FF888888');`. Update the two usages of `colors.colors.first` (lines 198 and 235) to use `accent` directly. Add import for `pack_visual_mapper.dart`
- [x] T006 [US2] In `lib/presentation/home/home_screen.dart`, update the `AllPacksScreen` navigation push (search for `AllPacksScreen(`) to pass `themeIcons: widget.themeIcons, themeColors: widget.themeColors,` alongside the existing `themeNames` and `themeTypes` parameters

**Checkpoint**: AllPacksScreen renders packs using data-driven colors. No hardcoded color maps remain.

---

## Phase 4: User Story 3 — Update JSON Data Files (Priority: P3)

**Goal**: Add `iconName` and `colorHex` fields to all `index.json` files.

- [x] T007 [P] [US3] Update `assets/packs/en/index.json` to add `iconName` and `colorHex` fields: family_friendly → `"iconName": "people_outline", "colorHex": "FF4488FF"`, icebreaker → `"iconName": "local_bar_outlined", "colorHex": "FFAA44FF"`, spicy → `"iconName": "local_fire_department_outlined", "colorHex": "FFFF4444"`, rapid_fire_mix → `"iconName": "timer_outlined", "colorHex": "FFFFCC00"`
- [x] T008 [P] [US3] Update `assets/packs/vi/index.json` with the same `iconName` and `colorHex` fields as T007 (identical values — visuals are language-independent)

**Checkpoint**: Both JSON index files contain `iconName` and `colorHex`. The app renders identically to before the refactoring.

---

## Phase 5: Polish & Cross-Cutting Concerns

- [x] T009 Run `dart format lib/data/repositories/dare_repository.dart lib/core/utils/pack_visual_mapper.dart lib/presentation/home/home_screen.dart lib/presentation/home/all_packs_screen.dart lib/main.dart` and `flutter analyze --no-pub` to ensure zero warnings

---

## Dependencies

```
T001 ─┐
      ├──→ T003 → T004 ──→ T006 ──→ T009
T002 ─┘                       ↑
                    T005 ──────┘
                    T007 (parallel)
                    T008 (parallel)
```

**Total**: 9 tasks · 3 parallelizable

## JSON Template (for reference)

After refactoring, each entry in `index.json` will look like:

```json
{
  "themeId": "spicy",
  "themeName": "Spicy",
  "type": "dare",
  "file": "spicy.json",
  "iconName": "local_fire_department_outlined",
  "colorHex": "FFFF4444"
}
```

To add a new pack, just add a new entry — no Dart code changes needed!
