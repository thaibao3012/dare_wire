# Tasks: HomeScreen UI Redesign — Card Grid Layout

**Feature**: `001-sensor-bomb-game` | **Generated**: 2026-04-25

> **STRICT CONSTRAINT**: Visualization layer ONLY. Do NOT modify functional logic, state management, callbacks, or navigation. All `onStartGame`, `onSettingsChanged`, `onLocaleChanged` callbacks and `Navigator.push` to `AllPacksScreen` remain unchanged.

---

## Phase 1: Setup

_(No tasks — no new dependencies)_

---

## Phase 2: Foundational — Background & Title (Priority: P1)

**Goal**: Update the background color to deep navy and scale up the "DAREWIRE" title to a hero-sized gradient matching the reference (pink→purple→orange gradient, fontSize ~40).

### Implementation

- [x] T001 Add a new deep navy background color constant `static const Color backgroundNavy = Color(0xFF0C0C1E);` and a dark surface for cards `static const Color surfaceNavy = Color(0xFF151530);` to `AppTheme` in `lib/core/theme/app_theme.dart`
- [x] T002 Update the `Scaffold.backgroundColor` in the `build()` method of `_HomeScreenState` to use `isDark ? const Color(0xFF0C0C1E) : Theme.of(context).scaffoldBackgroundColor` (deep navy for dark mode) in `lib/presentation/home/home_screen.dart`
- [x] T003 Replace the header row `ShaderMask` gradient from `[AppTheme.neonRed, AppTheme.neonOrange]` to `[Color(0xFFFF4080), Color(0xFFAA44FF), AppTheme.neonOrange]` (pink→purple→orange), increase `fontSize` from 20 to 40, and change `letterSpacing` from 3 to 4 in `lib/presentation/home/home_screen.dart`

**Checkpoint**: Background is deep navy, "DAREWIRE" title is a massive pink-purple gradient spanning the top.

---

## Phase 3: User Story 1 — Bomb Visual Update (Priority: P1) 🎯 MVP

**Goal**: Update the bomb circle to use a purple-tinted surface color and a soft purple glow to match the reference's character aesthetic. Keep the heartbeat animation and 💣 emoji unchanged.

**Independent Test**: Bomb circle uses `Color(0xFF2A1F4E)` (dark purple) background in dark mode with a purple-tinted glow shadow.

### Implementation for User Story 1

- [x] T004 [US1] Update the bomb `Container` background from `Color(0xFF1A1A1A)` to `const Color(0xFF2A1F4E)` (dark purple), and change the `boxShadow` color from `AppTheme.neonOrange.withValues(alpha: 0.08)` to `const Color(0xFFAA44FF).withValues(alpha: 0.12)` with `blurRadius: 50, spreadRadius: 8` in `lib/presentation/home/home_screen.dart`

**Checkpoint**: Bomb circle is purple-tinted with a soft violet glow, heartbeat animation still works.

---

## Phase 4: User Story 2 — 2×2 Pack Card Grid (Priority: P1)

**Goal**: Replace the horizontal pill `ListView` with a 2×2 grid of cards. Each card has a colored border (distinct per pack), an icon on the left, the pack title in bold white uppercase, and a colored subtitle. Tapping a card still calls the same `onSettingsChanged` logic.

**Independent Test**: Pack selection area shows a 2-column grid with 4 cards. Each card has a distinct colored border, icon, title, and subtitle. Tapping a card selects it (same functional behavior). The selected card has a brighter border or filled background.

### Implementation for User Story 2

- [x] T005 [US2] Add a new `_packCardData` getter method to `_HomeScreenState` that returns a `List<Map<String, dynamic>>` mapping each `themeId` to an icon (`IconData`), accent color (`Color`), and subtitle string. Use: `family_friendly` → `Icons.people_outline, Color(0xFF4488FF), "VIBE TỐT"`, `icebreaker` → `Icons.local_bar_outlined, Color(0xFFAA44FF), "PHÁ BĂNG"`, `spicy` → `Icons.local_fire_department_outlined, Color(0xFFFF4444), "NÓNG"`, `rapid_fire_mix` → `Icons.timer_outlined, Color(0xFFFFCC00), "RANDOM"` — with sensible defaults for unknown keys in `lib/presentation/home/home_screen.dart`
- [x] T006 [US2] Replace the "Guide text" `Padding` + horizontal `ListView.builder` + `SizedBox(height: 8)` block (lines 231–269) with a "◆ CHOOSE DARE PACKS ◆" label using `Text('◆  ${'choose_packs'.tr().toUpperCase()}  ◆')` styled as `fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 2, color: secondaryText`, followed by `const SizedBox(height: 16)`, followed by a `Padding(padding: EdgeInsets.symmetric(horizontal: 20))` wrapping a `Wrap(spacing: 12, runSpacing: 12, children: themeKeys.map((key) => _buildPackCard(...)).toList())` in `lib/presentation/home/home_screen.dart`
- [x] T007 [US2] Replace the `_buildPill()` method (lines 498–537) with a `_buildPackCard()` method that takes `{String key, String name, bool isSelected, bool isDark}` and returns a `GestureDetector` (same `onTap` logic) wrapping a `SizedBox(width: (MediaQuery.of(context).size.width - 52) / 2, height: 80)` containing an `AnimatedContainer` with `decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: isSelected ? accentColor.withValues(alpha: 0.15) : const Color(0xFF151530), border: Border.all(color: accentColor.withValues(alpha: isSelected ? 0.8 : 0.3), width: 1.5))`, with a `Row` child containing the icon (size 28, colored with accent) and a `Column` with the pack title (fontSize 13, fontWeight w800, white, uppercase) and subtitle (fontSize 10, accent color, letterSpacing 1) in `lib/presentation/home/home_screen.dart`

**Checkpoint**: Pack selector is a 2×2 grid of bordered cards with icons and colored subtitles.

---

## Phase 5: User Story 3 — Circular Play Button (Priority: P2)

**Goal**: Convert the wide pill start button to a circular play button centered below the grid, matching the reference (pink-coral circle, ~70px diameter, white play icon, soft pink glow).

**Independent Test**: Start button is a circular 70×70 container with neonRed fill, centered play icon (size 36), and a soft glow shadow. Tapping it fires `onStartGame`.

### Implementation for User Story 3

- [x] T008 [US3] Replace the start button `Container` (lines 307–334): change `constraints: BoxConstraints(minWidth: 200)` to `width: 70, height: 70`, change `borderRadius: BorderRadius.circular(32)` to `shape: BoxShape.circle`, remove the gradient and replace with `color: AppTheme.neonRed`, change `boxShadow` to `color: AppTheme.neonRed.withValues(alpha: 0.5), blurRadius: 24, spreadRadius: 6`, and change the icon `size` from 42 to 36 in `lib/presentation/home/home_screen.dart`

**Checkpoint**: Circular pink play button sits centered below the grid.

---

## Phase 6: User Story 4 — Header & Spacing Refinement (Priority: P3)

**Goal**: Remove the icon buttons from the header row (they're not shown in the reference design) and center the title. Move settings/info access to long-press or another location, or simply hide them visually while keeping them small and transparent in the corners.

**Independent Test**: Header shows only the large "DAREWIRE" title. Info and Settings icon buttons remain functional but are moved to small, unobtrusive positions with lower opacity.

### Implementation for User Story 4

- [x] T009 [US4] Reduce the header icon buttons' `size` from 26 to 20, change their `color` from `Colors.white54` / `Colors.black45` to `Colors.white24` / `Colors.black12`, and increase the header padding from `EdgeInsets.symmetric(horizontal: 4, vertical: 4)` to `EdgeInsets.symmetric(horizontal: 8, vertical: 4)` — making them nearly invisible but still tappable, matching the reference which shows no visible icons in `lib/presentation/home/home_screen.dart`
- [x] T010 [US4] Reduce the bomb `Expanded(flex: 5)` to `Expanded(flex: 3)` to give more vertical space to the card grid and play button section, matching the reference's visual weight distribution in `lib/presentation/home/home_screen.dart`

**Checkpoint**: Title dominates the top, icons are ghosted, layout proportions match reference.

---

## Phase 7: Polish & Cross-Cutting Concerns

- [x] T011 Run `dart format lib/presentation/home/home_screen.dart lib/core/theme/app_theme.dart` and `flutter analyze --no-pub` to ensure zero warnings

---

## Dependencies & Execution Order

```
T001 → T002 → T003 → T004 → T005 → T006 → T007 → T008 → T009 → T010 → T011
```

All tasks are sequential (same two files).

### Parallel Opportunities

- None — all tasks modify the same file

---

## Implementation Strategy

### MVP First (US1)

1. T001–T003: Background + title (highest visual impact)
2. T004: Bomb purple glow
3. **STOP AND VALIDATE**: Confirm base aesthetic matches reference
4. T005–T007: Card grid (core layout change)
5. T008: Circular play button
6. T009–T010: Spacing polish
7. T011: Format + analyze

### Summary

| Phase | Tasks | Description |
|-------|-------|-------------|
| Foundational | T001–T003 | Navy background + hero title |
| US1 | T004 | Purple bomb glow |
| US2 | T005–T007 | 2×2 card grid replaces pills |
| US3 | T008 | Circular play button |
| US4 | T009–T010 | Header & spacing refinement |
| Polish | T011 | Format + analyze |
| **Total** | **11 tasks** | |
