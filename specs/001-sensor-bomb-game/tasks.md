# Tasks: Light Mode Dynamic Theming Audit

**Feature**: `001-sensor-bomb-game` | **Generated**: 2026-04-28

> **Goal**: Ensure every screen dynamically switches between Dark and Light mode by replacing hardcoded `AppTheme.*` / `Colors.*` references with `isDark` ternaries or `Theme.of(context)` lookups.

---

## Phase 1: Foundational — AppTheme Enhancement

**Goal**: Ensure `AppTheme` has all needed light-mode counterparts so screens can reference them.

- [x] T001 In `lib/core/theme/app_theme.dart`, verify that `lightBackground`, `lightSurface`, `lightTextPrimary`, `lightTextSecondary` exist (they do — lines 56–59). Add a new `static const Color lightSurfaceNavy = Color(0xFFE8E8F0);` (light equivalent of `surfaceNavy`) for card backgrounds that currently use `surfaceNavy` in light mode. Also add `static const Color lightExplosionBg = Color(0xFFFFF0F0);` for the explosion screen gradient center in light mode

**Checkpoint**: AppTheme has complete light-mode palette.

---

## Phase 2: User Story 1 — GameScreen Dynamic Theming (Priority: P1) 🎯

**Goal**: Make the gameplay screen fully theme-aware.

- [x] T002 [US1] In `lib/presentation/game/game_screen.dart` (line 91), replace `backgroundColor: AppTheme.background` with `backgroundColor: Theme.of(context).scaffoldBackgroundColor`
- [x] T003 [US1] In `lib/presentation/game/game_screen.dart` (line 112–113), replace `color: AppTheme.textPrimary` with `color: Theme.of(context).colorScheme.onSurface` so the dare text becomes dark in light mode
- [x] T004 [US1] In `lib/presentation/game/game_screen.dart` (lines 124–127), add `final isDark = Theme.of(context).brightness == Brightness.dark;` at the top of the `build` method, then replace `AppTheme.textSecondary` on line 127 with `isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary`

**Checkpoint**: Dare text and swipe hint dynamically switch to dark text on light backgrounds.

---

## Phase 3: User Story 2 — ExplosionScreen Dynamic Theming (Priority: P1)

**Goal**: Make the Game Over screen fully theme-aware.

- [x] T005 [US2] In `lib/presentation/game/explosion_screen.dart`, add `final isDark = Theme.of(context).brightness == Brightness.dark;` at the top of the `build` method. Replace `backgroundColor: AppTheme.background` (line 57) with `backgroundColor: Theme.of(context).scaffoldBackgroundColor`. Update the `RadialGradient` colors (lines 63–66) to use `isDark ? const Color(0xFF4A0000) : AppTheme.lightExplosionBg` for center and `isDark ? AppTheme.background : AppTheme.lightBackground` for the outer edge
- [x] T006 [US2] In `lib/presentation/game/explosion_screen.dart`, update the BOOM title's ShaderMask `color: Colors.white` (line 110) — this is fine for dark mode (white + shader), but in light mode use the same approach (ShaderMask always needs white as base). Keep it as-is. Instead update the subtitle `color: Colors.white.withValues(alpha: 0.85)` (line 122) to `isDark ? Colors.white.withValues(alpha: 0.85) : AppTheme.lightTextPrimary`
- [x] T007 [US2] In `lib/presentation/game/explosion_screen.dart`, update the "Play Again" button's `foregroundColor: Colors.white` (line 137) — keep white since it's on a vibrant orange background (accent preservation). Update the "Home" button (lines 158–160): replace `BorderSide(color: Colors.white, width: 2)` with `BorderSide(color: isDark ? Colors.white : AppTheme.lightTextPrimary, width: 2)` and `foregroundColor` to `isDark ? Colors.white : AppTheme.lightTextPrimary`

**Checkpoint**: Explosion screen gradient, text, and buttons dynamically adapt to light mode.

---

## Phase 4: User Story 3 — HomeScreen Dynamic Theming (Priority: P2)

**Goal**: Fix pack card backgrounds and text in light mode.

- [x] T008 [US3] In `lib/presentation/home/home_screen.dart` (line 546), replace the pack card's unselected `color: AppTheme.surfaceNavy` with `isDark ? AppTheme.surfaceNavy : AppTheme.lightSurfaceNavy` so cards don't appear as dark navy blocks in light mode
- [x] T009 [US3] In `lib/presentation/home/home_screen.dart` (line 566), replace the pack card name `color: Colors.white` with `isDark ? Colors.white : AppTheme.lightTextPrimary` so text is dark in light mode
- [x] T010 [US3] In `lib/presentation/home/home_screen.dart` (line 335), the play button icon `color: Colors.white` is fine — it sits on a vibrant red accent background (accent preservation rule). SKIP — no change needed. In line 471, the HTP step icon `color: Colors.white` is also on a neon gradient background — SKIP. These are intentional white-on-accent.

**Checkpoint**: Pack cards use light surfaces and dark text in light mode; accent-on-white icons preserved.

---

## Phase 5: Polish & Cross-Cutting Concerns

- [x] T011 Run `dart format lib/core/theme/app_theme.dart lib/presentation/game/game_screen.dart lib/presentation/game/explosion_screen.dart lib/presentation/home/home_screen.dart` and `flutter analyze --no-pub` to ensure zero warnings

---

## Dependencies

```
T001 → T002 → T003 → T004 (GameScreen)
T001 → T005 → T006 → T007 (ExplosionScreen)
T001 → T008 → T009 → T010 (HomeScreen)
T002–T010 → T011
```

**Total**: 11 tasks · T002/T005/T008 can run in parallel after T001
