---
description: "Task list for Sensor Bomb Game feature implementation"
---

# Tasks: Sensor Bomb Game

**Input**: Design documents from `/specs/001-sensor-bomb-game/`
**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/sensor-service.md

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- **Mobile**: `lib/`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [x] T001 Initialize Flutter project `sensor_bomb`
- [x] T002 Update `pubspec.yaml` with `sensors_plus`, `vibration`, `audioplayers` dependencies
- [x] T003 [P] Create `assets` directory and configure assets in `pubspec.yaml`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [x] T004 Create Clean Architecture directory structure (`lib/core/`, `lib/data/`, `lib/domain/`, `lib/presentation/`)
- [x] T005 [P] Generate 4 dummy questions (1 Easy, 1 Medium, 1 Hard, 1 Extreme) creative, funny, and high-pressure micro-dares populated into the `assets/dares.json` file, ensuring a balanced mix of Easy, Medium, Hard, and Extreme intensities
- [x] T006 [P] Create base `Dare` model in `lib/domain/models/dare.dart`
- [x] T007 [P] Create base `GameSession` state model in `lib/domain/models/game_session.dart`
- [x] T008 [P] Add audio assets (`assets/audio/tick.wav`, `assets/audio/explosion.wav`)

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Game Initialization and Core Loop (Priority: P1) 🎯 MVP

**Goal**: A player starts a game, which initializes a random timer (15s-60s) and a micro-dare. Player reads, performs, and vigorously swipes to get the next dare. When the hidden timer reaches 0, the game explodes.

**Independent Test**: Can be fully tested by starting a game, seeing a dare, swiping to progress to the next dare, and waiting for the random timer to expire to show an explosion screen.

### Implementation for User Story 1

- [x] T009 [P] [US1] Implement `DareRepository` to parse JSON from assets in `lib/data/repositories/dare_repository.dart`
- [x] T010 [US1] Implement `GameController` (State manager) in `lib/domain/services/game_controller.dart` covering 100ms `Timer.periodic`, random start time, and state updates (depends on T009). Ensure dares list is shuffled when loaded or looped.
- [x] T011 [P] [US1] Build `HomeScreen` UI with "Start Game" button in `lib/presentation/home/home_screen.dart`
- [x] T012 [US1] Build `GameScreen` UI displaying current dare and connecting to `GameController` in `lib/presentation/game/game_screen.dart`
- [x] T013 [US1] Implement gesture detector for vigorous swipe on `GameScreen` to advance dare
- [x] T014 [US1] Build `ExplosionScreen` UI and restart logic in `lib/presentation/game/explosion_screen.dart`

**Checkpoint**: At this point, User Story 1 should be fully functional and testable independently (the bomb works, minus the sensor twists and audio).

---

## Phase 4: User Story 2 - Motion Sensor Penalty System (Priority: P1)

**Goal**: The device continuously monitors its accelerometer. If jerked moderately, timer receives a penalty; if thrown violently, it detonates instantly.

**Independent Test**: Can be fully tested by starting the game, shaking or moving the device violently, and verifying the game ends prematurely.

### Implementation for User Story 2

- [x] T015 [P] [US2] Implement `SensorService` per the contract in `lib/domain/services/sensor_service.dart` using `userAccelerometerEvents` and magnitude calculation
- [x] T016 [US2] Integrate `SensorService` into `GameController` to deduct time on Level 1 events, and transition to Exploded state instantly on Level 2 events.

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently. Jerking the phone while playing will visibly cut the game short.

---

## Phase 5: User Story 3 - Audiovisual Tension Scaling (Priority: P2)

**Goal**: The screen flashes red in sync with audible ticking and haptics. Frequency increases as the timer approaches zero.

**Independent Test**: Can be fully tested by observing the frequency of the red flashes, beeps, and vibrations increasing progressively from the start of the round until the explosion.

### Implementation for User Story 3

- [x] T017 [P] [US3] Implement `AvService` for sound preloading and vibration triggers in `lib/domain/services/av_service.dart`
- [x] T018 [US3] Update `GameController`'s 100ms loop to calculate tempo multiplier and trigger `AvService` correctly based on remaining time
- [x] T019 [US3] Update `GameScreen` UI state to flash the screen red in sync with the tempo multiplier

**Checkpoint**: All user stories should now be independently functional. The game should be frantic and terrifying to hold.

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [x] T020 [P] Implement app-wide Dark Mode + Neon Red/Orange theme in `lib/core/theme/app_theme.dart`
- [x] T021 Apply theme styles to all presentation screens
- [x] T022 Code cleanup, module reorganization, and documentation

---

## Phase 7: Bugfixes & Missing Audio

**Purpose**: Fix explosion sound never being triggered

- [x] T023 [US3] Add `playExplosion()` method and second `AudioPlayer` to `AvService` in `lib/domain/services/av_service.dart`, pre-loading `assets/audio/explosion.wav` during `initialize()`
- [x] T024 [US3] Inject `AvService` into `GameController` in `lib/domain/services/game_controller.dart` and call `avService.playExplosion()` once on every explosion path (timer expiry in `_onTimerTick`, penalty overflow in `applyPenalty`, instant detonation in `detonateInstantly`). Use a `_hasExploded` guard flag to ensure it fires exactly once per round. Update `lib/main.dart` to pass `AvService` to `GameController`.

---

## Phase 8: User Story 4 - Settings Menu (Priority: P2)

**Goal**: Players can configure the game experience through a Settings bottom sheet: toggle dark/light mode, switch between random and fixed timer, and adjust motion sensor sensitivity. All settings persist across app restarts.

**Independent Test**: Can be fully tested by opening settings, changing each value, verifying the game behavior changes accordingly, force-killing the app, and confirming all settings persist on relaunch.

### Implementation for User Story 4

- [x] T025 [US4] Add `shared_preferences` dependency to `pubspec.yaml` and run `flutter pub get`
- [x] T026 [P] [US4] Create immutable `SettingsModel` data class with `copyWith()` in `lib/domain/models/settings_model.dart`. Fields: `isDarkMode` (bool, default `true`), `isRandomTime` (bool, default `true`), `fixedTimeSeconds` (int, default `30`, range 15–300), `sensitivity` (double, default `50.0`, range 0–100)
- [x] T027 [P] [US4] Implement `LocalSettingsRepository` in `lib/data/repositories/settings_repository.dart` per the contract in `contracts/settings-repository.md`. Use `SharedPreferences` with `settings_` prefixed keys. `loadSettings()` returns defaults on first run; `saveSettings()` persists all 4 fields
- [x] T028 [US4] Refactor `SensorService` in `lib/domain/services/sensor_service.dart` to accept dynamic thresholds. Replace `static const` thresholds with instance fields. Add a `updateThresholds(double sensitivity)` method that maps the 0–100 scale to Level 1 (30.0→3.0 m/s²) and Level 2 (50.0→8.0 m/s²) using linear interpolation per data-model.md
- [x] T029 [US4] Update `GameController.startGame()` in `lib/domain/services/game_controller.dart` to accept a `SettingsModel` parameter. If `isRandomTime` is `false`, use `fixedTimeSeconds * 1000` as the bomb duration instead of `Random().nextInt(...)`
- [x] T030 [US4] Add `lightTheme` getter to `AppTheme` in `lib/core/theme/app_theme.dart`. Use a light background (`Color(0xFFF5F5F5)`), dark text, and preserve the neon red/orange accent colors for buttons and badges
- [x] T031 [US4] Build `SettingsBottomSheet` widget in `lib/presentation/settings/settings_bottom_sheet.dart`. Include: Dark Mode toggle switch, Random Time toggle with conditional fixed-time slider (15s–300s), Sensitivity slider (0–100) with "Default" reset button. Add light haptic feedback (using `Vibration.vibrate(duration: 10)`) on slider value changes. Style with `AppTheme` constants (dark surface, neon accents, soft rounded corners)
- [x] T032 [US4] Update `HomeScreen` in `lib/presentation/home/home_screen.dart` to add a ⚙️ gear `IconButton` in the top-right corner that opens the `SettingsBottomSheet` via `showModalBottomSheet`
- [x] T033 [US4] Wire settings into `GameFlow` in `lib/main.dart`: load `SettingsModel` on init via `LocalSettingsRepository`, store in a `ValueNotifier<SettingsModel>`, pass to `HomeScreen` for the settings sheet, pass to `GameController.startGame()` for timer mode, call `SensorService.updateThresholds()` before each game start with the current sensitivity value
- [x] T034 [US4] Wire theme toggle in `lib/main.dart`: wrap `MaterialApp` with `ValueListenableBuilder` on the settings notifier's `isDarkMode` field, switch between `AppTheme.darkTheme` and `AppTheme.lightTheme`. Ensure theme change is immediate (no restart needed)
- [x] T035 [US4] Verify full settings flow: run `flutter analyze`, confirm zero issues, and test on device — toggle theme, set fixed timer, adjust sensitivity, restart app and confirm persistence

**Checkpoint**: The game now has a fully configurable settings menu. All 4 user stories are complete and independently functional.

---

## Phase 9: Bugfixes — Settings UI & Timer Logic

**Purpose**: Fix UI alignment issues in the Settings Bottom Sheet and correct the random timer range.

- [x] T036 [US4] Fix Fixed Time slider alignment in `lib/presentation/settings/settings_bottom_sheet.dart`: remove the `left: 40` padding, change `crossAxisAlignment` to `center`, and center the value text above the slider
- [x] T037 [US4] Fix Sensitivity value text alignment in `lib/presentation/settings/settings_bottom_sheet.dart`: replace the 3-column `spaceBetween` Row with a centered layout — put "Hard" left, "Sensitive" right, and the numeric value centered using `Expanded` with `TextAlign.center`
- [x] T038 [US4] Fix random timer range in `lib/domain/services/game_controller.dart`: change random duration from 15–60s to 60–300s (i.e., `60000 + _random.nextInt(241000)` yielding 60000ms–300000ms)

---

## Phase 10: Dare Packs — Theme Selection [US5]

**Goal**: Allow users to select from themed dare packs (Family Friendly, Icebreaker, Spicy) via the Settings screen. Game only shows dares from the selected pack.

**Independent Test**: Open settings → select a dare pack → start game → verify only dares from that pack appear. Force-kill → relaunch → confirm pack selection persisted.

### Implementation for User Story 5

- [x] T039 [US5] Restructure `assets/dares.json` to use the nested theme schema: `[{"themeId": String, "themeName": String, "dares": [{id, intensity, dare}]}]`. Create 3 packs: "Family Friendly" (~17 dares), "Icebreaker" (~17 dares), "Spicy" (~17 dares) with a balanced mix of Easy, Medium, Hard, and Extreme intensities
- [x] T040 [US5] Add `selectedThemeId` (String, default `"family_friendly"`) field to `SettingsModel` in `lib/domain/models/settings_model.dart`. Update `copyWith()`, `==`, and `hashCode` to include the new field
- [x] T041 [US5] Add `settings_selected_theme_id` persistence key to `LocalSettingsRepository` in `lib/data/repositories/settings_repository.dart`. Update `loadSettings()` and `saveSettings()` to read/write the new key
- [x] T042 [US5] Refactor `DareRepository` in `lib/data/repositories/dare_repository.dart` to parse the nested JSON into `Map<String, List<Dare>>`. Add `List<String> get themeIds`, `Map<String, String> get themeNames`, and `void setActiveTheme(String themeId)` method that swaps and reshuffles the active dare pool. Existing `getNextDare()` and `getNextDareWithBias()` must operate only on the active theme's pool
- [x] T043 [US5] Add a "Dare Pack" section to `SettingsBottomSheet` in `lib/presentation/settings/settings_bottom_sheet.dart`. Use a horizontal `SingleChildScrollView` with `ChoiceChip` widgets for each theme. Selected chip uses `AppTheme.neonRed` accent. Pass available theme names from `DareRepository` via a new constructor parameter `themeNames` (Map<String, String>)
- [x] T044 [US5] Update `HomeScreen` in `lib/presentation/home/home_screen.dart` to pass `themeNames` from `DareRepository` through to `SettingsBottomSheet`
- [x] T045 [US5] Wire theme selection in `GameFlow._handleStartGame()` in `lib/main.dart`: read `settings.selectedThemeId`, call `_dareRepository.setActiveTheme(settings.selectedThemeId)` before `_controller.startGame()`
- [x] T046 [US5] Verify full Dare Packs flow: run `flutter analyze`, confirm zero issues, test on device — select each pack, play a round from each, verify persistence across restarts

**Checkpoint**: Dare Packs are fully functional. Users can select themed dare collections that persist across sessions.

---

## Phase 11: Move Dare Packs to HomeScreen [US6]

**Goal**: Move Dare Pack selection from SettingsBottomSheet to HomeScreen as a horizontal carousel. All packs free.

**Independent Test**: Launch app → see pack carousel above Start button → tap a pack → it highlights → tap Start Game → only that pack's dares appear.

### Implementation for User Story 6

- [x] T047 [US6] Remove Dare Pack UI from `lib/presentation/settings/settings_bottom_sheet.dart`: delete the `themeNames` constructor param, remove it from `show()`, and remove the entire "Dare Pack Selection" block (lines 237–291). Keep all other settings intact.
- [x] T048 [US6] Redesign `lib/presentation/home/home_screen.dart`: add a horizontal scrollable dare pack carousel between the subtitle and Start button. Each pack is a pill-shaped container with neon gradient border when selected. Tapping updates `settings.selectedThemeId` via `onSettingsChanged`. The `themeNames` param stays for the carousel data.
- [x] T049 [US6] Update `lib/main.dart`: ensure HomeScreen still receives `themeNames` from `_dareRepository.themeNames` (no change needed if already wired, just verify).
- [x] T050 [US6] Verify: run `flutter analyze`, confirm zero issues, hot-reload and test carousel interaction on device.

**Checkpoint**: Dare Pack selection lives on the HomeScreen. Settings menu is simplified.

---

## Phase 12: Cover Flow Card Carousel [US7]

**Goal**: Replace the pill-shaped horizontal scroll with a PageView-based scaling card carousel (Cover Flow effect). Center card at 1.0 scale, side cards at 0.85 scale with lower opacity.

**Independent Test**: Launch app → see card carousel with visible side cards → swipe between cards → center card scales up, side cards scale down → Start Game loads correct pack.

### Implementation for User Story 7

- [x] T051 [US7] Rewrite the Dare Pack carousel in `lib/presentation/home/home_screen.dart`: convert from StatelessWidget to StatefulWidget. Replace SingleChildScrollView with `PageView.builder` using `PageController(viewportFraction: 0.7)`. Wrap each card in `AnimatedBuilder` listening to PageController. Center card = scale 1.0 + opacity 1.0; side cards = scale 0.85 + opacity 0.5. Each card: tall rounded container (height ~160), gradient background when selected, large icon + theme name + dare count. `onPageChanged` fires `onSettingsChanged` with updated `selectedThemeId`. Initialize page index from current `settings.selectedThemeId`.
- [x] T052 [US7] Verify: run `flutter analyze`, confirm zero issues, hot-reload and test Cover Flow carousel on device.

**Checkpoint**: Dare Pack carousel has a premium Cover Flow effect with scaling cards.

---

## Phase 13: 3D Carousel with Navigation Buttons [US8]

**Goal**: Enhanced Cover Flow with stronger 3D depth (0.8 scale), glassmorphic nav arrows, enhanced shadows, responsive sizing.

### Implementation for User Story 8

- [x] T053 [US8] Upgrade `lib/presentation/home/home_screen.dart`: (1) Scale side cards to 0.8 with 0.5 opacity, (2) Add left/right arrow buttons using `_pageController.animateToPage()` with glassmorphism style, (3) Enhance card BoxShadow (selected: blurRadius 24, spreadRadius 2; unselected: blurRadius 16), (4) Make card height responsive via `MediaQuery.of(context).size.height * 0.2`, (5) Hide left arrow on first page, right arrow on last page.
- [x] T054 [US8] Verify: run `flutter analyze`, confirm zero issues, hot-reload and test on device.

**Checkpoint**: 3D carousel with nav buttons is fully functional and responsive.

---

## Phase 14: Physical Card Deck UI [US9]

**Goal**: Vertical rectangular cards (aspect ratio ~0.7), borderRadius 32, shadow-only depth (no borders on selected), clean minimalist whitespace, floating center card feel.

### Implementation for User Story 9

- [x] T055 [US9] Rewrite card carousel in `lib/presentation/home/home_screen.dart`: (1) AspectRatio ~0.7 vertical cards, (2) borderRadius 32, (3) shadow-only depth on center card (no border), (4) center scale 1.0 / side 0.8 / opacity 0.5, (5) clean typography with ample whitespace, (6) nav arrows at screen edges, (7) subtle solid/gradient backgrounds (dark mode compatible).
- [x] T056 [US9] Verify: `flutter analyze` zero issues, hot-reload test on device.

**Checkpoint**: Premium physical card deck feel achieved.

---

## Phase 15: Playing Card Aspect Ratio [US10]

**Goal**: Strict 1:1.45 playing card aspect ratio using AspectRatio widget, PageView height derived from screen width.

### Implementation for User Story 10

- [x] T057 [US10] Wrap card Container in `AspectRatio(aspectRatio: 1/1.45)` in `lib/presentation/home/home_screen.dart`. Compute cardHeight from `screenWidth * 0.7 * 1.45`, clamped 220-380px. Keep all 3D scaling, nav arrows, shadows.
- [x] T058 [US10] Verify: `flutter analyze` zero issues, `dart format` applied.

**Checkpoint**: Cards match physical playing card proportions (1:1.45).

---

## Phase 16: 3D Matrix Cover Flow Carousel [US11]

**Goal**: Advanced 3D perspective using Matrix4 transformations — rotateY for side cards angled inward, Z-translation for depth, scale for size, neon glow shadows, "See All" placeholder for future expansion.

### Implementation for User Story 11

- [x] T059 [US11] Full rewrite of carousel in `lib/presentation/home/home_screen.dart`: (1) `Matrix4.identity()..setEntry(3,2,0.001)` for perspective, (2) `viewportFraction: 0.65`, (3) delta-based `rotateY(delta * 0.4)`, (4) `translationValues(0, 0, -delta.abs() * 100)`, (5) scale `1.0 - (delta.abs() * 0.15)`, (6) center opacity 1.0 / side 0.4, (7) neon glow BoxShadow on center only, (8) minimalist dare aesthetic (bold typography, solid dark/neon colors), (9) finite list with nav arrows disabled at bounds, (10) "See All Packs" placeholder TextButton above Start Game.
- [x] T060 [US11] Verify: `flutter analyze` zero issues, `dart format`, hot-reload test on device.

**Checkpoint**: 3D Cover Flow with Matrix4 perspective and rotateY is fully functional.

---

## Phase 18: UI Bug Fix & Visual Refinement [US13]

**Goal**: Fix Settings button hitbox/visibility, remove heavy card shadows, reduce card size, and simplify card content to text-only.

### Implementation for User Story 13

- [x] T063 [P] [US13] Fix Settings IconButton Z-index and color: Move Positioned widget to render AFTER the main content in the outermost Stack so it sits on top. Make icon color adaptive (dark in light mode, light in dark mode) in `lib/presentation/home/home_screen.dart`.
- [x] T064 [P] [US13] Remove heavy glowing BoxShadow from dare pack cards. Replace with a subtle tight shadow (blurRadius: 4, spreadRadius: 0, opacity ~0.1). Update `_buildPackCard` in `lib/presentation/home/home_screen.dart`.
- [x] T065 [P] [US13] Reduce card max height to 200-240px. Update card sizing calculation to use smaller dimensions while maintaining 1/1.45 aspect ratio in `lib/presentation/home/home_screen.dart`.
- [x] T066 [US13] Remove emoji from card center. Card displays only: theme name (large, bold), subtitle/tagline (smaller), and "ACTIVE" indicator pill at bottom. Vertically center text content in `_buildPackCard` in `lib/presentation/home/home_screen.dart`.
- [x] T067 [US13] Verify: `flutter analyze` zero issues, `dart format`, hot-reload test on device.

**Checkpoint**: Settings button is tappable and visible, cards are compact with clean text-only content.

---

## Phase 19: Rapid Fire Mode Integration [US14]

**Goal**: Add a new "category" content type ("Rapid Fire") to the data schema, visually distinguish category packs from dare packs on the HomeScreen carousel, and ensure GameController loads content seamlessly for both types.

### Implementation for User Story 14

- [x] T068 [US14] Update `assets/dares.json`: Add `"type": "dare"` field to all existing theme objects (`family_friendly`, `icebreaker`, `spicy`). Add a new theme object with `"themeId": "rapid_fire_birds"`, `"themeName": "Rapid Fire: Birds"`, `"type": "category"`, and 10-15 category prompts in the `"dares"` array (e.g., `"Name a bird that can't fly"`, `"Name a colorful tropical bird"`).
- [x] T069 [US14] Update `lib/data/repositories/dare_repository.dart`: (1) Parse the new `"type"` field from JSON during `loadDares()`. (2) Store type per theme in a new `Map<String, String> _themeTypes` map. (3) Expose `Map<String, String> get themeTypes => Map.unmodifiable(_themeTypes)`. (4) No changes to `getNextDare()` or `getNextDareWithBias()` — they already work generically.
- [x] T070 [US14] Update `lib/presentation/home/home_screen.dart`: (1) Accept `themeTypes` map (or access it from widget props). (2) In `_packVisuals`, add a visual entry for `rapid_fire_birds` with a distinct Electric Purple → Blue gradient (`[Color(0xFF7C4DFF), Color(0xFF448AFF)]`). (3) In `_buildPackCard`, if the theme type is `"category"`, display a small `"RAPID FIRE"` label/tag at the top of the card using a `Container` with rounded corners and the accent color. (4) Maintain 1:1.45 aspect ratio and existing scaling effect for both types.
- [x] T071 [US14] Update `lib/main.dart`: Pass `themeTypes: _dareRepository.themeTypes` to `HomeScreen` constructor. Ensure `HomeScreen` widget accepts the new `themeTypes` parameter.
- [x] T072 [US14] Ensure GameController correctly loads dare text for both `"dare"` and `"category"` type themes — no engine logic changes needed, verify `setActiveTheme()` works for the new theme ID.
- [x] T073 [US14] Verify: `flutter analyze` zero issues, `dart format`, hot-reload test on device — test selecting "Rapid Fire: Birds" pack and starting a game.

**Checkpoint**: Rapid Fire mode is integrated — category packs are visually distinct, data loads correctly, gameplay works for both dare and category types.

---

## Phase 20: Simplify Data Models & Enforce Rapid Fire Rules [US15]

**Goal**: Remove the `intensity` property entirely from the data layer and UI. Enforce the "locked question" rule for category (Rapid Fire) themes — disable swiping to change the prompt. Update dummy data with diverse Rapid Fire prompts.

### Implementation for User Story 15

- [x] T074 [P] [US15] Update `assets/dares.json`: (1) Remove `"intensity"` field from ALL dare objects across all themes. (2) Replace the `rapid_fire_birds` theme with diverse category prompts covering multiple topics (e.g., "Name Asian countries", "Name underwater plants", "Name types of pasta"). Keep 12-15 prompts.
- [x] T075 [US15] Refactor `lib/domain/models/dare.dart`: (1) Remove the entire `DareIntensity` enum. (2) Remove the `intensity` field from the `Dare` class. (3) Update `Dare.fromJson()` to no longer parse `intensity`. The model should only have `id` and `text`.
- [x] T076 [US15] Refactor `lib/data/repositories/dare_repository.dart`: (1) Remove the `getNextDareWithBias(DareIntensity)` method entirely. (2) Remove all imports/references to `DareIntensity`. (3) `getNextDare()` remains as-is — it already works generically.
- [x] T077 [US15] Refactor `lib/domain/services/game_controller.dart`: (1) Remove the `DareIntensity` import. (2) Simplify `_getNextDare()` to always call `dareRepository.getNextDare()` — remove the progress-based bias logic. (3) Add a `String? activeThemeType` field. (4) Add setter `void setThemeType(String type)`. (5) In `advanceDare()`, check `if (activeThemeType == 'category') return;` to block dare changes during Rapid Fire mode.
- [x] T078 [US15] Refactor `lib/presentation/game/game_screen.dart`: (1) Remove the intensity badge `Container` and `_intensityColor()` method entirely. (2) Remove the `DareIntensity` and `AppTheme.intensity*` references. (3) Accept a new `bool isCategory` parameter. (4) If `isCategory == true`, hide the "⬆ SWIPE HARD ⬆" hint and show "🔒 LOCKED PROMPT" instead. (5) Conditionally disable the swipe `GestureDetector` when `isCategory == true` (i.e., don't call `onSwipe`).
- [x] T079 [US15] Update `lib/main.dart`: (1) In `_handleStartGame()`, set `_controller.setThemeType(_dareRepository.themeTypes[settings.selectedThemeId] ?? 'dare')`. (2) Pass `isCategory: (_dareRepository.themeTypes[settings.selectedThemeId] ?? 'dare') == 'category'` to `GameScreen`.
- [x] T080 [P] [US15] Cleanup `lib/core/theme/app_theme.dart`: Remove the `intensityEasy`, `intensityMedium`, `intensityHard`, `intensityExtreme` color constants — they are now unused.
- [x] T081 [US15] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T082 [US15] Functional test on device: (1) Select a "dare" pack → start game → swipe works → verify no intensity badge shows. (2) Select "Rapid Fire" pack → start game → verify prompt is LOCKED (swipe does nothing) → verify "🔒 LOCKED PROMPT" label shown.

**Checkpoint**: Intensity removed from entire codebase. Rapid Fire mode locks the question. Dare mode allows normal swiping.

---

## Phase 21: AllPacksScreen with Category Grouping & Carousel Sync [US16]

**Goal**: Create a full-screen "All Packs" library accessible from the HomeScreen. Packs are grouped by type ("Action Dares" vs "Rapid Fire"). Tapping a pack selects it, pops the screen, and the HomeScreen carousel jumps to the correct card.

### Implementation for User Story 16

- [x] T083 [P] [US16] Create `lib/presentation/home/all_packs_screen.dart`: (1) Accept `themeNames`, `themeTypes`, `selectedThemeId`, `packVisuals` (or use a shared map), and a `ValueChanged<String> onPackSelected` callback. (2) Use a `Scaffold` with a centered `AppBar` titled "ALL PACKS". (3) Build a `ListView` with two section headers: "ACTION DARES" (type=dare) and "RAPID FIRE" (type=category). (4) Under each header, render a `ListTile`/Card per pack showing: theme name, tagline, and a leading colored circle using the pack's accent gradient. (5) Show a trailing checkmark icon on the currently selected pack. (6) On tap: call `onPackSelected(themeId)` then `Navigator.pop(context)`. (7) Style: minimalist dark/light adaptive using `AppTheme`, neon-accented section headers.
- [x] T084 [US16] Wire "See All Packs" button in `lib/presentation/home/home_screen.dart`: (1) Replace the current placeholder `TextButton` (lines ~317-328) with an active `onPressed` that pushes `AllPacksScreen` via `Navigator.push(context, MaterialPageRoute(...))`. (2) Pass the required data: `widget.themeNames`, `widget.themeTypes`, `widget.settings.selectedThemeId`, and an `onPackSelected` callback. (3) In the `onPackSelected` callback: call `widget.onSettingsChanged(widget.settings.copyWith(selectedThemeId: selectedId))` to persist the selection.
- [x] T085 [US16] Implement carousel sync in `lib/presentation/home/home_screen.dart`: (1) Override `didUpdateWidget(oldWidget)`. (2) Compare `widget.settings.selectedThemeId != oldWidget.settings.selectedThemeId`. (3) If changed, calculate the new index via `_themeKeys.indexOf(widget.settings.selectedThemeId)`. (4) Update `_currentPage` and call `_pageController.jumpToPage(newIndex)` to visually jump the carousel. (5) This ensures the carousel reflects any external selection change (e.g., from AllPacksScreen).
- [x] T086 [US16] Update "See All Packs" TextButton styling in `lib/presentation/home/home_screen.dart`: Make the button text active (remove the `withValues(alpha: 0.4)` opacity) and use `secondaryText` color to show it's interactive. Add a subtle `>` chevron trailing icon.
- [x] T087 [US16] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T088 [US16] Functional test: (1) Tap "See All Packs" → AllPacksScreen opens with two grouped sections. (2) Currently selected pack shows checkmark. (3) Tap a different pack → screen pops → carousel jumps to that pack's card. (4) Verify settings persist after selection change.

**Checkpoint**: AllPacksScreen library is functional with category grouping, two-way sync with HomeScreen carousel, and persistent selection state.

---

## Phase 22: Dynamic Injection — Safe Carousel Sync [US17]

**Goal**: Prevent index-out-of-bounds when AllPacksScreen selects a pack that is not currently in the HomeScreen carousel's `_themeKeys` display list. Inject missing packs into `_themeKeys` on-the-fly, rebuild the `PageController`, and focus the carousel on the newly injected card.

### Implementation for User Story 17

- [x] T089 [US17] Refactor `didUpdateWidget` in `lib/presentation/home/home_screen.dart`: (1) When `selectedThemeId` changes, call `_syncCarouselToSelection(widget.settings.selectedThemeId)`. (2) In `_syncCarouselToSelection(String id)`: check if `id` exists in `_themeKeys`. (3) If **found**: update `_currentPage` and `_pageController.jumpToPage(index)` — same as current logic. (4) If **NOT found**: insert `id` into `_themeKeys` at position `_currentPage + 1` (or `0` if list is empty). Dispose the old `_pageController`, create a new one with the same `viewportFraction` and `initialPage` set to the injection index. Call `setState` to rebuild. (5) Also ensure `widget.themeNames` is checked to confirm the ID exists in the full repository before injecting (guard against invalid IDs).
- [x] T090 [US17] Update card rendering in `lib/presentation/home/home_screen.dart`: Ensure the card builder (`_buildPackCard`) gracefully handles theme keys that may not have a static entry in `_packVisuals` — it already falls back to `_defaultPack`, but verify the `widget.themeNames[themeId]` lookup also falls back safely (use `?? themeId` as display name).
- [x] T091 [US17] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T092 [US17] Functional test: (1) Ensure app does not crash when AllPacksScreen selects a pack already in the carousel — carousel jumps correctly. (2) Simulate edge case: if a pack is removed from `_themeKeys` display list, selecting it from AllPacksScreen injects it back and carousel focuses on it without RangeError.

**Checkpoint**: HomeScreen carousel handles any pack selection from AllPacksScreen safely — no index-out-of-bounds, dynamic injection works, PageController rebuilds cleanly.

---

## Phase 23: Ultra-Minimalist Pill Selection Refactor [US18]

**Goal**: Replace the entire 3D Cover Flow carousel, nav arrows, page dots, and card system with a simple horizontal `Wrap` of pill-shaped selectors. Only the pack name is displayed. Selected pill gets a vibrant neon background; unselected pills are transparent with subtle border. Massive code reduction.

### Implementation for User Story 18

- [x] T093 [US18] Rewrite `lib/presentation/home/home_screen.dart`: (1) Remove `PageController`, `_pageController`, `_currentPage`, `_onPageChanged()`, `_goToPage()`, `_hapticTick()`, `_syncCarouselToSelection()`, `_buildPackCard()`, `_buildNavArrow()`, `_PackVisual` class, and all `_packVisuals`/`_defaultPack` constants. (2) Remove `dart:ui` and `vibration` imports (no longer needed). (3) Remove `didUpdateWidget` and `dispose` overrides (no PageController to manage). (4) Convert from `StatefulWidget` to `StatelessWidget` since all state is now driven by `widget.settings.selectedThemeId` — no local `_currentPage` needed. (5) Build the body as a simple `Column` inside a `SingleChildScrollView` wrapped in a `SafeArea`: bomb emoji (fontSize 56), "SENSOR BOMB" ShaderMask title, subtitle, `SizedBox(height: 32)`, "CHOOSE YOUR PACK" label, `SizedBox(height: 12)`, a `Wrap` of pills, "See All Packs" button, and "START GAME" button. (6) For the pill `Wrap`: iterate `widget.themeNames.entries`. For each entry, create an `InkWell`→`AnimatedContainer` pill with `borderRadius: 20`, `padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8)`. If selected: `background = neonRed`, `textColor = white`, `border = none`. If unselected: `background = transparent`, `textColor = secondaryText`, `border = Border.all(color: secondaryText.withOpacity(0.2))`. On tap: call `onSettingsChanged(settings.copyWith(selectedThemeId: key))`. (7) Keep the settings gear icon as a `Positioned` widget in an outer `Stack`. (8) Keep the "See All Packs" `TextButton` with `Navigator.push` to `AllPacksScreen`, passing `onPackSelected` callback.
- [x] T094 [US18] Verify AllPacksScreen sync still works in `lib/presentation/home/home_screen.dart`: Since the pill selection is purely driven by `widget.settings.selectedThemeId` (no local index state), returning from AllPacksScreen with a new selection will automatically highlight the correct pill on rebuild — no `didUpdateWidget` or `_syncCarouselToSelection` needed.
- [x] T095 [US18] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T096 [US18] Functional test: (1) Pills render horizontally, wrap to next line if needed. (2) Tapping a pill selects it (neon bg) and deselects others. (3) "See All Packs" → AllPacksScreen → select → pop → correct pill highlighted. (4) "START GAME" works. (5) Settings gear accessible.

**Checkpoint**: HomeScreen is ultra-minimalist — pills only, no carousel, no cards, no arrows, no dots. Clean and professional.

---

## Phase 24: Horizontal Scrolling Pills with Stable Sizing [US19]

**Goal**: Replace the `Wrap` widget with a fixed-height horizontal `ListView` so pills stay on one line and scroll horizontally. Ensure selected/unselected pills have identical dimensions (only color changes) to prevent layout jumps. Convert back to `StatefulWidget` to manage a `ScrollController` for auto-scrolling to the selected pill on return from AllPacksScreen.

### Implementation for User Story 19

- [x] T097 [US19] Refactor pill layout in `lib/presentation/home/home_screen.dart`: (1) Convert `HomeScreen` back to a `StatefulWidget` to manage a `ScrollController`. (2) Replace the `Wrap` widget with a `SizedBox(height: 44)` containing a `ListView.builder` with `scrollDirection: Axis.horizontal`, `itemCount: themeNames.length`, `padding: EdgeInsets.symmetric(horizontal: 24)`. (3) Each item is a `GestureDetector` → `AnimatedContainer` with `duration: 200ms`, `margin: EdgeInsets.only(right: 8)`, `padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8)`, `borderRadius: 20`. (4) Selected pill: `color: AppTheme.neonRed`, `border: null`, `text: white, w700`. (5) Unselected pill: `color: transparent`, `border: Border.all(secondaryText.withOpacity(0.2))`, `text: primary, w500`. (6) **Critical**: Both selected and unselected pills MUST have identical `padding`, `margin`, and `height` — only `color`, `border`, and `text style` change. No scale transforms.
- [x] T098 [US19] Implement auto-scroll in `lib/presentation/home/home_screen.dart`: (1) In `didUpdateWidget`, if `selectedThemeId` changed, calculate the approximate scroll offset (index × estimated item width ~120) and call `_scrollController.animateTo(offset, duration: 300ms, curve: easeOut)`. (2) Clamp the offset to `_scrollController.position.maxScrollExtent` to avoid overscroll. (3) Dispose `_scrollController` in `dispose()`.
- [x] T099 [US19] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T100 [US19] Functional test: (1) Pills render on ONE horizontal line, scrollable left/right. (2) No layout jump when tapping pills — size stays constant. (3) "See All Packs" → select different pack → pop → pill list auto-scrolls to show selected pill. (4) First pill has left padding (not edge-stuck).

**Checkpoint**: Horizontal pill selection is smooth, single-line, scrollable, with stable sizing and auto-scroll on external selection.

---

## Phase 25: "How to Play" Info Button & Bottom Sheet [US20]

**Goal**: Add a minimalist info button (top-left, balancing the settings gear on top-right) that opens a `showModalBottomSheet` with game rules in Vietnamese. Clean, modular, no external dependencies.

### Implementation for User Story 20

- [x] T101 [US20] Add info button in `lib/presentation/home/home_screen.dart`: (1) Inside the existing `Stack` (alongside the settings `Positioned`), add a new `Positioned(top: 8, left: 8)` containing an `IconButton` with `Icons.help_outline_rounded`, size 28. (2) Color: adaptive — `isDark ? Colors.white70 : Colors.black54` (matches settings button). (3) `onPressed`: call `_showHowToPlay(context, isDark)`.
- [x] T102 [US20] Implement `_showHowToPlay` method in `lib/presentation/home/home_screen.dart`: (1) Call `showModalBottomSheet` with `isScrollControlled: true`, `backgroundColor: transparent`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32)))`. (2) Builder returns a `Container` with: top drag handle (centered gray bar, 40×4, borderRadius 2), title "Cách Chơi" (fontSize 22, w800, centered), and 4 rule items. (3) Each rule item is a `Padding` → `Row` with: a `CircleAvatar(radius: 20)` containing the step icon (neon gradient bg), a `SizedBox(width: 14)`, and an `Expanded` → `Column(crossAxisAlignment: start)` with title (fontSize 14, w700) and description (fontSize 12, w400, secondaryText color). (4) Steps: ① `Icons.touch_app` / "Chọn Bộ Thẻ" / "Lướt chọn chủ đề bạn muốn chơi và bấm Bắt Đầu.", ② `Icons.record_voice_over` / "Đọc To" / "Làm theo thử thách hoặc trả lời nhanh câu hỏi trên màn hình.", ③ `Icons.vibration` / "Chuyền Tay" / "Nhanh chóng chuyền điện thoại cho người bên cạnh thật nhẹ nhàng.", ④ `Icons.local_fire_department` / "BÙM!" / "Ai làm rung mạnh điện thoại hoặc hết giờ, người đó chịu phạt!". (5) Background color: `isDark ? Color(0xFF1A1A1A) : Colors.white`. (6) Bottom padding: `MediaQuery.of(context).padding.bottom + 24`.
- [x] T103 [US20] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T104 [US20] Functional test: (1) Info button visible top-left, tappable. (2) Bottom sheet opens with smooth animation, rounded corners. (3) All 4 steps display correctly with icons and Vietnamese text. (4) Sheet dismissible by drag-down or tapping outside. (5) Works in both dark and light mode.

**Checkpoint**: "How to Play" bottom sheet is functional, minimalist, and visually balanced with the settings button.

---

## Phase 26: HomeScreen Layout Refactor to Match Mockup [US21]

**Goal**: Restructure the HomeScreen widget tree to match the attached mockup image. The new layout uses a **full-screen Column** instead of a centered ScrollView: app title moves to the top header row (between ❓ and ⚙️), a large bomb hero visual dominates the center (~40% height), pills + "See All" sit below, and a full-width "Start game" button anchors the bottom. **No changes** to state management, theme colors, or selection logic.

### Implementation for User Story 21

- [x] T105 [US21] Restructure the main body layout in `lib/presentation/home/home_screen.dart`: (1) Replace the `Stack` → `Center` → `SingleChildScrollView` → `Column` structure with a `Column` that uses `Expanded` for vertical distribution (no scrolling needed — content fills screen). (2) **Top header row** (height ~56): a `Padding(horizontal: 8)` → `Row(mainAxisAlignment: spaceBetween)` with: left = info `IconButton(Icons.help_outline_rounded)`, center = `ShaderMask` title "DAREWIRE" (neonRed→neonOrange gradient, fontSize 20, w900, letterSpacing 3), right = settings `IconButton(Icons.settings_rounded)`. Remove the old `Positioned` widgets for info/settings buttons (they're now in-flow in the Row). (3) **Hero bomb area** (Expanded, flex: 5): a `Center` child containing a `Container(width: 220, height: 220)` with `BoxDecoration(shape: circle, color: Color(0xFF1A1A1A), boxShadow: [subtle neonOrange glow])` and a centered `Text('💣', fontSize: 80)`. (4) **Bottom content area** (Expanded, flex: 3): a `Column(mainAxisAlignment: end)` containing: the pill `SizedBox(height: 44)` + `ListView.builder`, `SizedBox(height: 8)`, "XEM TẤT CẢ BỘ CÂU HỎI →" text button (uppercase, letterSpacing 1.5, fontSize 11, w600), `SizedBox(height: 16)`, full-width START button, `SizedBox(height: 24)`.
- [x] T106 [US21] Update the START button in `lib/presentation/home/home_screen.dart`: (1) Change from `SizedBox(width: 220, height: 64)` to `Padding(horizontal: 24)` → `SizedBox(width: double.infinity, height: 60)`. (2) Change button text from 'START GAME' to 'BẮT ĐẦU'. (3) Keep all existing `ElevatedButton` styling from `AppTheme.primaryButton`. (4) Keep `onPressed: widget.onStartGame`.
- [x] T107 [US21] Clean up removed elements in `lib/presentation/home/home_screen.dart`: (1) Remove the old subtitle text 'Handle with care... or don\'t.'. (2) Remove the 'CHOOSE YOUR PACK' label. (3) Remove the two `Positioned` widgets (info + settings) since they're now inline in the header Row. (4) Remove the `SizedBox(height: 48)` top spacer. (5) Update "See All Packs" TextButton text to "XEM TẤT CẢ BỘ CÂU HỎI →" with uppercase style and `letterSpacing: 1.5`.
- [x] T108 [US21] Verify: `flutter analyze` zero issues, `dart format` clean. Functional test: layout matches mockup proportions — title in header, large bomb hero center, pills near bottom, full-width START GAME button.

**Checkpoint**: HomeScreen layout matches the mockup — clean header, large bomb hero, pills + full-width start button at bottom.

---

## Phase 27: Guide Text Above Pill Selection [US22]

**Goal**: Add a subtle Vietnamese guide text ("Vuốt để chọn chủ đề:") centered above the horizontal pill list to improve onboarding. Must be clean, low-opacity, and consistent with the minimalist aesthetic.

### Implementation for User Story 22

- [x] T109 [US22] Add guide text widget in `lib/presentation/home/home_screen.dart`: Inside the `if (themeKeys.isNotEmpty)` block, insert a `Text` widget directly BEFORE the `SizedBox(height: 44)` pill list. Content: `'Vuốt để chọn chủ đề:'`. Styling: `fontSize: 11`, `fontWeight: FontWeight.w500`, `color: secondaryText.withValues(alpha: 0.6)`, `letterSpacing: 1.0`. Wrap in a `Padding(bottom: 10)` for spacing. Ensure it is horizontally centered (default in Column).
- [x] T110 [US22] Verify: `flutter analyze` zero issues, `dart format` clean.

**Checkpoint**: Guide text is visible above pills, subtle and non-intrusive.

---

## Phase 28: Modular JSON Data Storage (Manifest Pattern) [US23]

**Goal**: Replace the monolithic `assets/dares.json` with a modular manifest-based architecture. A lightweight `assets/packs/index.json` provides metadata for the HomeScreen (themeId, themeName, type, file). Individual pack files (`assets/packs/<themeId>.json`) contain only the dares array and are lazy-loaded when a game starts. This improves scalability and prepares for future OTA content updates.

**Current data flow**: `dares.json` (full load) → `DareRepository.loadDares()` → `_themes`, `_themeNames`, `_themeTypes` → HomeScreen + GameController

**Target data flow**: `index.json` (metadata only, loaded at init) → HomeScreen pills. Individual `<themeId>.json` (lazy-loaded on "Start Game") → GameController.

### Implementation for User Story 23

- [x] T111 [P] [US23] Create `assets/packs/index.json`: An array of pack metadata objects. Schema: `[{"themeId": "family_friendly", "themeName": "Family Friendly", "type": "dare", "file": "family_friendly.json"}, {"themeId": "icebreaker", "themeName": "Icebreaker", "type": "dare", "file": "icebreaker.json"}, {"themeId": "spicy", "themeName": "Spicy", "type": "dare", "file": "spicy.json"}, {"themeId": "rapid_fire_mix", "themeName": "Rapid Fire 🔥", "type": "category", "file": "rapid_fire_mix.json"}]`. Extract this data directly from the current `assets/dares.json` top-level fields.
- [x] T112 [P] [US23] Create individual pack files from the current `assets/dares.json`: (1) `assets/packs/family_friendly.json` — extract the `dares` array from the "family_friendly" theme: `[{"id": 1, "dare": "..."}, ...]`. (2) `assets/packs/icebreaker.json` — same for "icebreaker". (3) `assets/packs/spicy.json` — same for "spicy". (4) `assets/packs/rapid_fire_mix.json` — same for "rapid_fire_mix". Each file contains ONLY the JSON array of dare objects (no wrapper).
- [x] T113 [US23] Update `pubspec.yaml`: Replace `- assets/dares.json` with `- assets/packs/` in the `flutter.assets` section. Run `flutter pub get`.
- [x] T114 [US23] Refactor `lib/data/repositories/dare_repository.dart` — Phase A (Index Loading): (1) Rename `loadDares()` to `loadIndex()`. (2) Change it to load `assets/packs/index.json` instead of `assets/dares.json`. (3) Parse only metadata: for each entry, store `_themeNames[themeId] = themeName`, `_themeTypes[themeId] = type`, and a NEW `_packFiles` map: `Map<String, String> _packFiles = {}` storing `_packFiles[themeId] = file`. (4) Do NOT load any dares data in this method — just metadata. (5) Remove the old `_themes` population logic from this method. (6) Keep `setActiveTheme` call at end but guard: only call if `_themes` has the key (it won't yet — handled in T115).
- [x] T115 [US23] Refactor `lib/data/repositories/dare_repository.dart` — Phase B (Lazy Loading): (1) Add new async method `Future<void> loadPackDares(String themeId)` that: reads `assets/packs/${_packFiles[themeId]}` via rootBundle, parses the JSON array into `List<Dare>`, and stores in `_themes[themeId]`. (2) Update `setActiveTheme(String themeId)` to throw a clear error if `_themes[themeId]` is null (meaning pack wasn't loaded yet — caller must call `loadPackDares` first). (3) Remove `loadDares()` method entirely if still present (replaced by `loadIndex()` in T114).
- [x] T116 [US23] Update `lib/main.dart` — Wire new loading flow: (1) In `_initializeApp()`: change `_dareRepository.loadDares()` → `_dareRepository.loadIndex()`. (2) In `_handleStartGame()`: BEFORE `_dareRepository.setActiveTheme(...)`, add `await _dareRepository.loadPackDares(settings.selectedThemeId)`. This triggers lazy loading of the specific pack file. (3) Ensure `_handleStartGame` is `async` (it already is). (4) No other changes needed — themeNames/themeTypes getters still work from index data.
- [x] T117 [US23] Delete the old monolithic file `assets/dares.json`.
- [x] T118 [US23] Verify: `flutter analyze` zero issues, `dart format` clean.
- [x] T119 [US23] Functional test: (1) App starts — HomeScreen shows all 4 pack pills from index.json. (2) Tap "Start Game" — the correct pack file lazy-loads and game plays normally. (3) Switch packs and start again — different pack loads correctly. (4) Rapid Fire pack still locks dare swiping. (5) No regression in "See All Packs" screen.

**Checkpoint**: Data layer is modular — index.json drives the UI, individual pack files lazy-load on demand. Old dares.json is deleted.

---

## Phase 29: Internationalization (i18n) with easy_localization [US24]

**Goal**: Support English (en-US), Vietnamese (vi-VN), and Spanish (es-ES) for both UI strings and data packs. UI strings use `easy_localization` `.tr()`. Data packs are locale-routed: `assets/packs/{lang}/index.json`. A Language Switcher in Settings enables runtime locale changes.

**String Inventory** (all hardcoded strings to extract):
- **HomeScreen**: 'DAREWIRE', 'Choose dare packs:', 'SEE ALL PACKS →', 'START GAME', 'Cách Chơi' (How To Play title), 'Chọn Bộ Thẻ', 'Đọc To', 'Chuyền Tay', 'BÙM!', all rule descriptions
- **SettingsBottomSheet**: 'SETTINGS', 'Dark Mode', 'Random Time', 'DEFAULT', 'Sensitivity', 'Hard', 'Sensitive'
- **GameScreen**: '⬆ SWIPE HARD ⬆'
- **ExplosionScreen**: 'BOOM!', "You're holding the bomb 😵", 'PLAY AGAIN'
- **AllPacksScreen**: 'ALL PACKS', 'ACTION DARES', 'RAPID FIRE', all pack taglines

### Implementation for User Story 24

- [x] T120 [US24] Add `easy_localization` dependency: Run `flutter pub add easy_localization` in the project root. Verify it appears in `pubspec.yaml` dependencies.
- [x] T121 [P] [US24] Create `assets/translations/en-US.json`: All UI strings as key-value pairs. Keys should be snake_case.
- [x] T122 [P] [US24] Create `assets/translations/vi-VN.json`: Vietnamese translations for all keys from T121.
- [x] T123 [P] [US24] Create `assets/translations/es-ES.json`: Spanish translations for all keys from T121.
- [x] T124 [US24] Restructure `assets/packs/` into locale subdirectories: en/, vi/, es/ with localized index.json and pack files.
- [x] T125 [US24] Update `pubspec.yaml` assets: Add `- assets/translations/` to the flutter assets section. Run `flutter pub get`.
- [x] T126 [US24] Wrap root app with EasyLocalization in `lib/main.dart`: ensureInitialized, supportedLocales, fallbackLocale, localizationsDelegates.
- [x] T127 [US24] Refactor `lib/data/repositories/dare_repository.dart` to accept locale: setLanguage(), locale-routed loadIndex/loadPackDares paths.
- [x] T128 [US24] Update `lib/main.dart` to pass locale to DareRepository: _handleLocaleChanged callback, setLanguage + reload flow.
- [x] T129 [US24] Replace all hardcoded strings in `lib/presentation/home/home_screen.dart` with `.tr()` calls. Added onLocaleChanged parameter.
- [x] T130 [US24] Replace all hardcoded strings in `lib/presentation/settings/settings_bottom_sheet.dart`. Added Language Switcher DropdownButton with 3 locales.
- [x] T131 [US24] Replace all hardcoded strings in `lib/presentation/game/game_screen.dart` and `lib/presentation/game/explosion_screen.dart`.
- [x] T132 [US24] Replace all hardcoded strings in `lib/presentation/home/all_packs_screen.dart`. Refactored _PackMeta to _PackColors with dynamic tagline lookup.
- [x] T133 [US24] Verify: `flutter analyze` zero issues, `dart format` clean.

**Checkpoint**: Full i18n — 3 locales, locale-aware pack loading, runtime language switching in Settings.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User Story 1 must be built first to establish the game loop.
  - User Story 2 and 3 can be built independently on top of US1.
- **User Story 4 (Phase 8)**: Depends on US1 (GameController), US2 (SensorService), and Phase 6 (AppTheme) being complete.
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2)
- **User Story 2 (P1)**: Depends on `GameController` from US1 being established.
- **User Story 3 (P2)**: Depends on `GameController` and `GameScreen` from US1 being established.
- **User Story 4 (P2)**: Depends on US1 (`GameController`), US2 (`SensorService`), and Phase 6 (`AppTheme`).

### Parallel Opportunities

- Foundational tasks (T005-T008) can run in parallel.
- `DareRepository` and `HomeScreen` UI can be built in parallel.
- `SensorService` and `AvService` can be implemented simultaneously before wiring them into the `GameController`.
- `SettingsModel` (T026) and `LocalSettingsRepository` (T027) can be built in parallel since they target different files.

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Test User Story 1 independently

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Test independently → Deploy/Demo (MVP!)
3. Add User Story 2 → Test motion penalties independently → Deploy/Demo
4. Add User Story 3 → Test audio/haptics sync independently → Deploy/Demo
5. Add User Story 4 → Test settings persistence & game behavior changes → Deploy/Demo
