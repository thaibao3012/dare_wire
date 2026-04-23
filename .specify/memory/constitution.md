<!--
Sync Impact Report:
- Version change: 0.0.0 -> 1.0.0
- List of modified principles:
  - Added: I. Architecture & State
  - Added: II. UI/UX Design
  - Added: III. Performance
  - Added: IV. Code Quality
- Added sections: None
- Removed sections: [SECTION_2_NAME], [SECTION_3_NAME]
- Templates requiring updates (✅ updated / ⚠ pending):
  - ✅ .specify/templates/plan-template.md (Checked)
  - ✅ .specify/templates/spec-template.md (Checked)
  - ✅ .specify/templates/tasks-template.md (Checked)
- Follow-up TODOs: None
-->

# Dare Wire Constitution

## Core Principles

### I. Architecture & State
Use basic clean architecture to ensure a scalable structure. Keep state management lightweight, prioritizing `ValueNotifier` or `ChangeNotifier`. The application MUST be strictly local-first; absolutely no external API calls or backend infrastructure are permitted.

### II. UI/UX Design
Apply a Minimalist design style characterized by Dark mode combined with Neon colors (specifically red and orange) to achieve extremely high contrast. The interface MUST reflect a Gen Z aesthetic, prioritizing one-handed interactions. This means utilizing large interactive buttons, soft rounded corners, and smooth, highly responsive transition animations.

### III. Performance
The application MUST be explicitly optimized for continuous reading of sensor data streams to ensure a fluid experience. Audio assets MUST be preloaded directly into RAM to guarantee instant playback with absolute zero latency.

### IV. Code Quality
Maintain strict modularization of widgets to promote reusability and maintainability. The game logic (including the game loop, timers, and sensor stream processing) MUST be strictly separated from the UI layer.

## Governance
This Constitution supersedes all other practices. Any new PRs or changes must verify compliance with these development principles.

**Version**: 1.0.0 | **Ratified**: 2026-04-22 | **Last Amended**: 2026-04-22
