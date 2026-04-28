# Tasks: Revert to 2×2 Wrap Grid with LRU Recent Packs

**Feature**: `001-sensor-bomb-game` | **Generated**: 2026-04-27

> **CONSTRAINT**: Revert UI layout from horizontal `ListView` pills back to the original `Wrap` 2×2 card grid. The `recentPacks` data layer (SettingsModel, repository, `_selectAndPromote` LRU logic) is already implemented and must NOT be modified.

---

## Phase 1: Setup

_(No changes needed — data layer already complete)_

---

## Phase 2: User Story 1 — Revert to 2×2 Wrap Grid Using recentKeys (Priority: P1) 🎯 MVP

**Goal**: Replace the horizontal `ListView.builder` with the original `Wrap(spacing: 12, runSpacing: 12)` 2×2 grid layout, but render from `recentKeys` (max 4 LRU packs) instead of all packs.

**Independent Test**: HomeScreen shows exactly 4 pack cards in a 2×2 grid (2 per row). Selecting a new pack from "See All" promotes it to index 0 and evicts the oldest. No horizontal scrolling.

### Implementation for User Story 1

- [x] T001 [US1] In `build()` (lines 278–298 of `lib/presentation/home/home_screen.dart`), replace the `SizedBox(height: 48, child: ListView.builder(scrollDirection: Axis.horizontal, ...))` block with `Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Wrap(spacing: 12, runSpacing: 12, children: recentKeys.map((key) { ... _buildPackCard(...) }).toList()))` — keep sourcing from `recentKeys`
- [x] T002 [US1] Rename `_buildPackPill()` back to `_buildPackCard()` (lines 540–582 of `lib/presentation/home/home_screen.dart`): restore half-screen-width cards with `Container(width: (screenWidth - 52) / 2, height: 80)`, `borderRadius: 14`, icon size 28, subtitle text, and the `Expanded > Column` layout. Keep the `GestureDetector(onTap: () => _selectAndPromote(key))` wrapper
- [x] T003 [US1] Update the section label (line 268) from `'recent_packs'` back to `'choose_packs'` i18n key, and restore `padding: EdgeInsets.only(bottom: 16)` in `lib/presentation/home/home_screen.dart`
- [x] T004 [US1] Remove the `_scrollController` and `_scrollToSelectedPill()` method since horizontal scrolling is no longer used. Remove the `ScrollController` field (line 51), `dispose` call for it (around line 148), `_estimatedPillWidth` constant (line 58), `didUpdateWidget` scroll trigger (lines 106–111), and the `_scrollToSelectedPill` method body in `lib/presentation/home/home_screen.dart`

**Checkpoint**: HomeScreen shows a fixed 2×2 grid of 4 recent packs. LRU promotion still works on tap and from AllPacksScreen.

---

## Phase 3: Polish & Cross-Cutting Concerns

- [x] T005 Run `dart format lib/presentation/home/home_screen.dart` and `flutter analyze --no-pub` to ensure zero warnings

---

## Dependencies & Execution Order

```
T001 (Wrap grid) → T002 (card builder) → T003 (label) → T004 (cleanup scroll) → T005 (format)
```

All tasks are sequential (same file).

---

## Implementation Strategy

1. T001: Swap ListView → Wrap
2. T002: Pill → Card (restore original card dimensions)
3. T003: Label key revert
4. T004: Remove scroll infrastructure
5. T005: Format + analyze
