# Sensor Service Contract

Since this is a strictly local application, this contract defines the internal interface boundary between the Game Logic layer and the hardware sensors.

## Interface: `SensorService`

### Methods

- **`void startListening(Function(double force, SensorEventLevel level) onSpike)`**
  Starts listening to `userAccelerometerEvents`. Evaluates the linear acceleration magnitude at each tick. If the magnitude exceeds the thresholds, it invokes `onSpike` with the calculated force and the categorized `SensorEventLevel`.

- **`void stopListening()`**
  Cancels the active stream subscription.

### Enums

```dart
enum SensorEventLevel {
  moderate, // Corresponds to Level 1 threshold
  extreme,  // Corresponds to Level 2 threshold
}
```

### Configuration Constants
To be tuned during implementation testing on physical devices:
- `LEVEL_1_THRESHOLD` (e.g., ~15.0 m/s²): Minimum magnitude to trigger a moderate penalty.
- `LEVEL_2_THRESHOLD` (e.g., ~30.0 m/s²): Minimum magnitude to trigger instant detonation.
