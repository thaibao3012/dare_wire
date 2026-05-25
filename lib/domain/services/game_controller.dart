import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../../data/repositories/dare_repository.dart';
import '../models/dare.dart';
import '../models/game_session.dart';
import '../models/settings_model.dart';
import 'av_service.dart';

/// Core game controller that manages the game loop, timer, and dare progression.
///
/// Runs a Timer.periodic at 100ms intervals to update the elapsed time
/// and check for explosion. Keeps game logic strictly separated from UI
/// per the Constitution's Code Quality principle.
class GameController {
  final GameSession session;
  final DareRepository dareRepository;
  final AvService avService;
  final Random _random = Random();

  Timer? _gameTimer;

  /// Guard flag — ensures explosion sound fires exactly once per round.
  bool _hasExploded = false;

  /// The type of the current active theme ("dare" or "category").
  /// When "category" (Rapid Fire), swiping to advance dares is disabled.
  String _activeThemeType = 'dare';

  /// Callback invoked every tick so the UI/services can react.
  /// Provides the current progress ratio (0.0 → 1.0).
  void Function(double progress)? onTick;

  /// Callback invoked when the bomb explodes.
  VoidCallback? onExplode;

  GameController({
    required this.session,
    required this.dareRepository,
    required this.avService,
  });

  /// Starts a new game round.
  ///
  /// If [settings] is provided and `isRandomTime` is false, uses the
  /// fixed timer duration. Otherwise generates a random duration (60–300s).
  Future<void> startGame({SettingsModel? settings}) async {
    final int durationMs;
    if (settings != null && !settings.isRandomTime) {
      durationMs = settings.fixedTimeSeconds * 1000;
    } else {
      // Random duration: 60s to 300s (60000ms to 300000ms)
      durationMs = 60000 + _random.nextInt(241000);
    }

    // Get first dare
    final firstDare = _getNextDare();

    session.startGame(durationMs, firstDare);
    _hasExploded = false;

    // Start the 100ms game loop
    _gameTimer = Timer.periodic(
      const Duration(milliseconds: 100),
      _onTimerTick,
    );
  }

  /// Called every 100ms by the periodic timer.
  void _onTimerTick(Timer timer) {
    if (session.gameState != GameState.active) {
      timer.cancel();
      return;
    }

    session.tick(100);

    if (session.gameState == GameState.exploded) {
      timer.cancel();
      _triggerExplosion();
      return;
    }

    onTick?.call(session.progress);
  }

  /// Advances to the next dare on swipe.
  ///
  /// Blocked in "category" (Rapid Fire) mode — the prompt stays locked
  /// until the bomb explodes.
  void advanceDare() {
    if (session.gameState != GameState.active) return;
    if (_activeThemeType == 'category') return; // Rapid Fire: locked

    final dare = _getNextDare();
    session.setCurrentDare(dare);
  }

  /// Gets the next dare from the active pool.
  Dare _getNextDare() {
    return dareRepository.getNextDare();
  }

  /// Sets the active theme type for game rule enforcement.
  void setThemeType(String type) {
    _activeThemeType = type;
  }

  /// Applies a time penalty from a moderate sensor event.
  void applyPenalty() {
    // Deduct 2-3 seconds randomly
    final penaltyMs = 2000 + _random.nextInt(1001);
    session.applyPenalty(penaltyMs);

    if (session.gameState == GameState.exploded) {
      _gameTimer?.cancel();
      _triggerExplosion();
    }
  }

  /// Triggers instant detonation from an extreme sensor event.
  void detonateInstantly() {
    session.detonate();
    _gameTimer?.cancel();
    _triggerExplosion();
  }

  /// Centralized explosion handler — plays explosion sound exactly once
  /// and notifies the UI.
  void _triggerExplosion() {
    if (!_hasExploded) {
      _hasExploded = true;
      avService.playExplosion();
    }
    onExplode?.call();
  }

  /// Resets everything for a new round.
  void resetGame() {
    _gameTimer?.cancel();
    _hasExploded = false;
    session.reset();
  }

  /// Cleans up resources.
  void dispose() {
    _gameTimer?.cancel();
  }
}
