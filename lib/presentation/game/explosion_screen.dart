import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Explosion/Game Over screen shown when the bomb detonates.
///
/// Each round is completely stateless (per spec clarification),
/// so the actions are "Play Again" (restart a new round) and
/// "Home" (go back to the home screen).
class ExplosionScreen extends StatefulWidget {
  final VoidCallback onRestart;
  final VoidCallback onGoHome;

  const ExplosionScreen({
    super.key,
    required this.onRestart,
    required this.onGoHome,
  });

  @override
  State<ExplosionScreen> createState() => _ExplosionScreenState();
}

class _ExplosionScreenState extends State<ExplosionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.7,
            colors: [
              isDark ? const Color(0xFF4A0000) : AppTheme.lightExplosionBg,
              isDark ? AppTheme.background : AppTheme.lightBackground,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _opacityAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Explosion emoji with glow
                  Text(
                    '💥',
                    style: TextStyle(
                      fontSize: 120,
                      shadows: [
                        Shadow(
                          color: AppTheme.explosionRed.withValues(alpha: 0.6),
                          blurRadius: 40,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // BOOM text — massive neon gradient
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppTheme.explosionRed, AppTheme.neonOrange],
                    ).createShader(bounds),
                    child: Text(
                      'boom'.tr(),
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Subtitle — high contrast
                  Text(
                    'boom_subtitle'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.85)
                          : AppTheme.lightTextPrimary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 64),

                  // Play Again button — solid neon orange pill
                  SizedBox(
                    width: 240,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: widget.onRestart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.neonOrange,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        elevation: 0,
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                      child: Text('play_again'.tr()),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Home button — white outline pill
                  SizedBox(
                    width: 240,
                    height: 60,
                    child: OutlinedButton(
                      onPressed: widget.onGoHome,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isDark
                              ? Colors.white
                              : AppTheme.lightTextPrimary,
                          width: 2,
                        ),
                        shape: const StadiumBorder(),
                        foregroundColor: isDark
                            ? Colors.white
                            : AppTheme.lightTextPrimary,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      child: Text('go_home'.tr()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
