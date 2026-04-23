# Feature Specification: Sensor Bomb Game

**Feature Branch**: `001-sensor-bomb-game`  
**Created**: 2026-04-22  
**Status**: Draft  
**Input**: User description: "Build a local party game called 'Sensor Bomb' based on the Hot Potato mechanic..."

## Clarifications

### Session 2026-04-22
- Q: Edge Case - Idle State → A: The timer continues ticking down normally until it explodes.
- Q: Data Model - Dare Exhaustion → A: The list of dares loops, but is reshuffled when looping.
- Q: Scope - Scoring and State → A: Each round is completely stateless. The game ends, and the group can simply tap "Restart" for a new round.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Game Initialization and Core Loop (Priority: P1)

A group of friends gathers around a single device. One player starts the game, which secretly initializes a random countdown timer between 15 and 60 seconds. A micro-dare is displayed on the screen. The player reads the dare out loud, performs it, and aggressively swipes the screen to advance to the next dare before carefully passing the phone to the next player. 

**Why this priority**: This is the fundamental Hot Potato gameplay loop required for the app to function. 

**Independent Test**: Can be fully tested by starting a game, seeing a dare, swiping to progress to the next dare, and waiting for the random timer to expire to show an explosion screen.

**Acceptance Scenarios**:
1. **Given** the app is open on the home screen, **When** a user taps "Start Game", **Then** a random timer (15s-60s) begins secretly in the background and the first dare is shown.
2. **Given** the game is active, **When** the player vigorously swipes the screen, **Then** a new micro-dare replaces the previous one.
3. **Given** the active game timer expires, **When** the countdown reaches zero, **Then** the game immediately ends, displaying the explosion screen.

---

### User Story 2 - Motion Sensor Penalty System (Priority: P1)

While the game is active and players are passing the phone, the device continuously monitors its accelerometer and gyroscope. If a player panics and jerks or handles the phone too aggressively, the hidden timer receives a severe penalty or detonates instantly.

**Why this priority**: The motion sensor twist is the core unique mechanic that creates psychological tension and differentiates the game.

**Independent Test**: Can be fully tested by starting the game, shaking or moving the device violently, and verifying the game ends prematurely.

**Acceptance Scenarios**:
1. **Given** the game is active, **When** the device detects a moderate jerk or aggressive movement, **Then** the hidden explosion timer is reduced by 2 to 3 seconds.
2. **Given** the game is active, **When** the device detects an extreme violent movement (like throwing), **Then** the bomb detonates instantly and ends the game.

---

### User Story 3 - Audiovisual Tension Scaling (Priority: P2)

As the hidden timer counts down, the screen flashes red in sync with an audible ticking rhythm. This ticking rhythm and accompanying haptic feedback accelerate as the timer gets closer to zero, maximizing tension.

**Why this priority**: Crucial for building the frantic atmosphere of the game without revealing the exact time remaining.

**Independent Test**: Can be fully tested by observing the frequency of the red flashes, beeps, and vibrations increasing progressively from the start of the round until the explosion.

**Acceptance Scenarios**:
1. **Given** the game is in the first half of its duration, **When** observing the screen and listening, **Then** the red flash, beep, and haptic vibration occur at a slow, steady rhythm.
2. **Given** the hidden timer approaches zero (e.g., last 5 seconds), **When** observing the device, **Then** the audiovisual and haptic feedback frequency increases dramatically to a rapid tempo.

### Edge Cases

- **Idle Phone / No Motion**: If the phone is placed on a flat surface or held completely still, the hidden timer continues ticking down normally until it explodes. The game does not pause.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST initialize a random hidden countdown timer between 15 and 60 seconds upon game start.
- **FR-002**: System MUST NEVER display the actual remaining time to the user during active gameplay.
- **FR-003**: System MUST randomly select and display text-based micro-dares from a pre-loaded collection. When the collection is exhausted, the system MUST reshuffle the collection and loop through it again to provide continuous play.
- **FR-004**: System MUST advance to a new dare ONLY when a vigorous swipe gesture is detected.
- **FR-005**: System MUST monitor device motion sensors (accelerometer/gyroscope) continuously during gameplay.
- **FR-006**: System MUST penalize the hidden timer by 2-3 seconds when moderate aggressive movement is detected.
- **FR-007**: System MUST trigger an instant explosion (game over) if extreme aggressive movement is detected.
- **FR-008**: System MUST synchronize red screen flashes, audio "beeps", and haptic vibrations.
- **FR-009**: System MUST progressively increase the frequency of the AV/haptic sync as the hidden timer approaches zero.
- **FR-010**: System MUST display an explosion/game over screen and provide a way to restart the game once the timer reaches zero.

### Out of Scope

- **Player Tracking & Scoring**: The game will not maintain player names, scoreboard, or track losses across multiple consecutive rounds. Each round is entirely stateless.

### Key Entities

- **GameSession**: Manages the current game state, the active timer, penalty deductions, and the status (Playing, Exploded).
- **Dare**: A simple text string representing the action the user must perform.
- **SensorTracker**: Monitors real-time device motion to detect "moderate" and "extreme" acceleration spikes.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Accelerometer inputs are processed with zero perceptible delay to immediately apply penalties when aggressive motion occurs.
- **SC-002**: Swiping to the next dare occurs instantly (under 100ms) with no stuttering.
- **SC-003**: Audio and visual feedback remain perfectly synchronized within 50ms variance throughout the entire accelerating tempo sequence.
- **SC-004**: The game operates completely offline without any network requests.

## Assumptions

- A sufficient catalog of micro-dares (e.g., 50-100 items) will be hardcoded into the application to ensure variety.
- Players are using modern smartphones with functioning accelerometers and haptic engines.
- The device screen will remain awake automatically while a game session is active.
- Audio volume will be managed by the device hardware buttons, and players must have their device unmuted to hear the ticking.
