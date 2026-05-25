# Implementation Plan: Move Dare Packs to HomeScreen (All Free)

**Branch**: `001-sensor-bomb-game` | **Date**: 2026-04-23 | **Spec**: `specs/001-sensor-bomb-game/spec.md`  
**Input**: Refactor — move Dare Pack selection from Settings to HomeScreen. All packs free.

## Summary

Move the themed Dare Pack selector from SettingsBottomSheet to HomeScreen as an elegant horizontal carousel above the "Start Game" button. Remove theme-related UI and constructor params from SettingsBottomSheet. Keep all existing data/logic infrastructure (DareRepository, SettingsModel persistence) unchanged.

## Technical Context

**Language/Version**: Dart 3.x / Flutter 3.x  
**Primary Dependencies**: `shared_preferences`, `vibration`, `sensors_plus`, `audioplayers`  
**Storage**: `SharedPreferences` (settings), bundled JSON asset (dares)  
**Target Platform**: iOS (physical device)  
**Project Type**: Mobile app (Flutter)  

## Constitution Check

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Architecture & State | ✅ PASS | Local-first, ValueNotifier pattern unchanged |
| II. UI/UX Design | ✅ PASS | Carousel on HomeScreen — one-handed, large targets, neon accents |
| III. Performance | ✅ PASS | No new I/O — same Map lookup |
| IV. Code Quality | ✅ PASS | UI-only refactor, logic layer untouched |

## Changes

### 1. [MODIFY] `lib/presentation/settings/settings_bottom_sheet.dart`
- Remove `themeNames` constructor param
- Remove `themeNames` from `show()` static method
- Remove entire "Dare Pack Selection" UI block (lines 237-291)

### 2. [MODIFY] `lib/presentation/home/home_screen.dart`
- Convert from `StatelessWidget` to `StatefulWidget` (needs local selectedThemeId tracking)
- Remove `themeNames` constructor param (already available via callback integration)
- Add horizontal card carousel between subtitle and Start button
- Each card: rounded container with gradient border when selected, theme name + emoji
- Tapping a card updates `settings.selectedThemeId` via `onSettingsChanged`

### 3. [MODIFY] `lib/main.dart`
- Remove `themeNames:` parameter from HomeScreen constructor call
- Pass `themeNames` map directly to HomeScreen as a separate prop for the carousel
