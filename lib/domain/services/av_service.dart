import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

/// Manages audio playback and haptic feedback for the tension system.
///
/// Pre-loads tick and explosion audio into RAM for zero-latency playback
/// per the Constitution's Performance principle.
class AvService {
  final AudioPlayer _tickPlayer = AudioPlayer();
  final AudioPlayer _explosionPlayer = AudioPlayer();
  bool _isInitialized = false;

  /// Pre-loads the tick and explosion audio files into memory.
  Future<void> initialize() async {
    // Set the source for reuse. Using AssetSource for bundled assets.
    await _tickPlayer.setSource(AssetSource('audio/tick.wav'));
    await _tickPlayer.setReleaseMode(ReleaseMode.stop);
    await _explosionPlayer.setSource(AssetSource('audio/explosion.mp3'));
    await _explosionPlayer.setReleaseMode(ReleaseMode.stop);
    _isInitialized = true;
  }

  /// Plays the tick/beep sound.
  Future<void> playTick() async {
    if (!_isInitialized) return;
    // Stop any currently playing tick, then play fresh
    await _tickPlayer.stop();
    await _tickPlayer.seek(Duration.zero);
    await _tickPlayer.resume();
  }

  /// Plays the explosion sound once.
  Future<void> playExplosion() async {
    if (!_isInitialized) return;
    await _explosionPlayer.stop();
    await _explosionPlayer.seek(Duration.zero);
    await _explosionPlayer.resume();
  }

  /// Triggers a haptic vibration pulse.
  ///
  /// Duration in ms determines how long the vibration lasts.
  Future<void> vibrate({int durationMs = 50}) async {
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      await Vibration.vibrate(duration: durationMs);
    }
  }

  /// Cleans up resources.
  void dispose() {
    _tickPlayer.dispose();
    _explosionPlayer.dispose();
  }
}
