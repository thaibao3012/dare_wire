import 'package:flutter/foundation.dart';
import 'dare.dart';

/// Possible states of a game round.
enum GameState { idle, active, exploded }

/// Core game session state, managed as a ChangeNotifier.
///
/// The hidden timer is computed as:
///   remainingTimeMs = baseTimerDurationMs - elapsedTimeMs - penaltyTimeMs
///
/// The actual countdown is NEVER shown to the user.
class GameSession extends ChangeNotifier {
  GameState _gameState = GameState.idle;
  int _baseTimerDurationMs = 0;
  int _elapsedTimeMs = 0;
  int _penaltyTimeMs = 0;
  Dare? _currentDare;

  // --- Getters ---
  GameState get gameState => _gameState;
  int get baseTimerDurationMs => _baseTimerDurationMs;
  int get elapsedTimeMs => _elapsedTimeMs;
  int get penaltyTimeMs => _penaltyTimeMs;
  Dare? get currentDare => _currentDare;

  /// Computed remaining time in milliseconds.
  int get remainingTimeMs {
    final remaining = _baseTimerDurationMs - _elapsedTimeMs - _penaltyTimeMs;
    return remaining > 0 ? remaining : 0;
  }

  /// Progress ratio from 0.0 (just started) to 1.0 (about to explode).
  double get progress {
    if (_baseTimerDurationMs == 0) return 0.0;
    return 1.0 - (remainingTimeMs / _baseTimerDurationMs);
  }

  // --- Mutations ---

  /// Starts a new round with the given random duration.
  void startGame(int durationMs, Dare firstDare) {
    _gameState = GameState.active;
    _baseTimerDurationMs = durationMs;
    _elapsedTimeMs = 0;
    _penaltyTimeMs = 0;
    _currentDare = firstDare;
    notifyListeners();
  }

  /// Called every tick (100ms) to advance the elapsed time.
  void tick(int deltaMs) {
    if (_gameState != GameState.active) return;
    _elapsedTimeMs += deltaMs;
    if (remainingTimeMs <= 0) {
      _gameState = GameState.exploded;
    }
    notifyListeners();
  }

  /// Applies a penalty (2-3 seconds) from a moderate sensor event.
  void applyPenalty(int penaltyMs) {
    if (_gameState != GameState.active) return;
    _penaltyTimeMs += penaltyMs;
    if (remainingTimeMs <= 0) {
      _gameState = GameState.exploded;
    }
    notifyListeners();
  }

  /// Immediately detonates the bomb (extreme sensor event).
  void detonate() {
    if (_gameState != GameState.active) return;
    _gameState = GameState.exploded;
    notifyListeners();
  }

  /// Sets the current dare being displayed.
  void setCurrentDare(Dare dare) {
    _currentDare = dare;
    notifyListeners();
  }

  /// Resets the session back to idle for a new round.
  void reset() {
    _gameState = GameState.idle;
    _baseTimerDurationMs = 0;
    _elapsedTimeMs = 0;
    _penaltyTimeMs = 0;
    _currentDare = null;
    notifyListeners();
  }
}
