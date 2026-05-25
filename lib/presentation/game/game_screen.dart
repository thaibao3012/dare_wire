import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/game_session.dart';

/// The main gameplay screen that displays the current dare and handles swipe.
///
/// Listens to GameSession for state changes. The red flash overlay is
/// driven by the AvService through the [flashRed] method.
class GameScreen extends StatefulWidget {
  final GameSession session;
  final VoidCallback onSwipe;
  final VoidCallback onExploded;

  /// When true (Rapid Fire mode), swiping is disabled and the prompt is locked.
  final bool isCategory;

  const GameScreen({
    super.key,
    required this.session,
    required this.onSwipe,
    required this.onExploded,
    this.isCategory = false,
  });

  @override
  GameScreenState createState() => GameScreenState();
}

class GameScreenState extends State<GameScreen> {
  /// Minimum vertical swipe velocity to count as "vigorous" (pixels/sec).
  static const double _minSwipeVelocity = 800.0;

  /// Flash opacity for the red overlay.
  double _flashOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (widget.session.gameState == GameState.exploded) {
      widget.onExploded();
      return;
    }
    if (mounted) setState(() {});
  }

  /// Triggers a brief red flash on the screen.
  ///
  /// [intensity] controls how strong the flash is (0.0 → 1.0).
  /// Higher intensity = more opaque red. The flash fades quickly.
  void flashRed(double intensity) {
    if (!mounted) return;
    setState(() {
      _flashOpacity = (intensity * 0.5).clamp(0.0, 0.5);
    });
    // Fade out after a short delay
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) {
        setState(() {
          _flashOpacity = 0.0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dare = widget.session.currentDare;

    return GestureDetector(
      onVerticalDragEnd: widget.isCategory
          ? null // Rapid Fire: swipe disabled
          : (details) {
              final velocity = details.primaryVelocity ?? 0;
              // Only advance dare on vigorous swipe (fast enough)
              if (velocity.abs() > _minSwipeVelocity) {
                widget.onSwipe();
              }
            },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            // Red flash overlay (driven by AV sync)
            AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              color: Color.fromRGBO(255, 0, 0, _flashOpacity),
            ),

            // Dare content
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Dare text
                      Text(
                        dare?.text ?? '...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 48),

                      // Swipe hint or locked indicator
                      Text(
                        widget.isCategory ? '' : 'swipe_hard'.tr(),
                        style: TextStyle(
                          color: widget.isCategory
                              ? AppTheme.neonOrange
                              : isDark
                              ? AppTheme.textSecondary
                              : AppTheme.lightTextSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
