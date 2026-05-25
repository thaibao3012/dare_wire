# Quickstart: Dare Packs

**Date**: 2026-04-23  
**Feature**: Dare Packs (Theme Selection)  

## Integration Scenario 1: Select a Theme and Play

1. Launch app → HomeScreen appears
2. Tap ⚙️ gear icon → SettingsBottomSheet opens
3. Scroll to "Dare Pack" section → see horizontal ChoiceChips: "Family Friendly", "Icebreaker", "Spicy"
4. Tap "Spicy" → chip highlights with neon accent, setting is persisted
5. Close settings → tap "START GAME"
6. Game shows dares ONLY from the "Spicy" pack
7. Verify no dare from other packs appears

## Integration Scenario 2: Theme Persistence

1. Open settings → select "Icebreaker" → close settings
2. Force-kill the app
3. Relaunch → open settings → "Icebreaker" should be pre-selected
4. Start game → dares should come from "Icebreaker" pack

## Integration Scenario 3: Default Fallback

1. Fresh install (no SharedPreferences data)
2. Open settings → "Family Friendly" should be selected by default
3. Start game → dares come from "Family Friendly" pack

## Verification Checklist

- [ ] All 3 themes appear in the SettingsBottomSheet
- [ ] Selected theme chip has neon accent highlight
- [ ] Game only shows dares from the selected theme
- [ ] Theme selection persists across app restarts
- [ ] Default theme is "Family Friendly" on fresh install
- [ ] `flutter analyze` returns zero issues
