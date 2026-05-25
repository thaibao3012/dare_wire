import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

/// Severity levels for detected motion events.
enum SensorEventLevel {
  moderate, // Level 1: deducts 2-3 seconds
  extreme, // Level 2: instant detonation
}

/// Monitors device linear acceleration (excluding gravity) to detect
/// aggressive handling.
///
/// Uses `userAccelerometerEvents` from sensors_plus and calculates
/// the total impact force as: sqrt(x² + y² + z²).
///
/// Two configurable thresholds determine the severity level.
/// Thresholds can be updated dynamically based on user sensitivity settings.
class SensorService {
  // --- Sensitivity mapping constants ---
  // At sensitivity 0 (hard): requires extreme force
  static const double _level1Min = 3.0;
  static const double _level1Max = 30.0;
  static const double _level2Min = 8.0;
  static const double _level2Max = 50.0;

  /// Level 1 threshold (m/s²) — moderate jerk/shake.
  double level1Threshold = 15.0;

  /// Level 2 threshold (m/s²) — extreme throw/violent movement.
  double level2Threshold = 30.0;

  /// Cooldown duration between penalty events to avoid rapid-fire penalties.
  static const Duration _cooldownDuration = Duration(milliseconds: 500);

  StreamSubscription<UserAccelerometerEvent>? _subscription;
  DateTime _lastEventTime = DateTime(2000);

  /// Updates acceleration thresholds based on user sensitivity (0–100).
  ///
  /// Linear interpolation:
  ///   sensitivity 0   → level1=30, level2=50  (hard to trigger)
  ///   sensitivity 50  → level1=15, level2=30  (default)
  ///   sensitivity 100 → level1=3,  level2=8   (feather touch)
  void updateThresholds(double sensitivity) {
    final ratio = sensitivity / 100.0;
    level1Threshold = _level1Max - ratio * (_level1Max - _level1Min);
    level2Threshold = _level2Max - ratio * (_level2Max - _level2Min);
  }

  /// Starts listening to the user accelerometer stream.
  ///
  /// [onSpike] is called when the magnitude exceeds a threshold,
  /// providing the calculated force and the categorized level.
  void startListening(
    void Function(double force, SensorEventLevel level) onSpike,
  ) {
    _subscription = userAccelerometerEventStream().listen((event) {
      final magnitude = sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      );

      if (magnitude >= level2Threshold) {
        _fireIfCooldownExpired(magnitude, SensorEventLevel.extreme, onSpike);
      } else if (magnitude >= level1Threshold) {
        _fireIfCooldownExpired(magnitude, SensorEventLevel.moderate, onSpike);
      }
    });
  }

  void _fireIfCooldownExpired(
    double force,
    SensorEventLevel level,
    void Function(double force, SensorEventLevel level) onSpike,
  ) {
    final now = DateTime.now();
    if (now.difference(_lastEventTime) >= _cooldownDuration) {
      _lastEventTime = now;
      onSpike(force, level);
    }
  }

  /// Stops listening and cancels the stream subscription.
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }
}
