import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Explosion/Game Over screen shown when the bomb detonates.
///
/// Each round is completely stateless (per spec clarification),
/// so the only action is "Play Again" which restarts a new round.
class ExplosionScreen extends StatefulWidget {
  final VoidCallback onRestart;

  const ExplosionScreen({super.key, required this.onRestart});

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
    return Scaffold(
      backgroundColor: const Color(0xFF1A0000),
      body: SafeArea(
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
                // Explosion emoji
                const Text('💥', style: TextStyle(fontSize: 100)),
                const SizedBox(height: 16),

                // BOOM text
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppTheme.explosionRed, AppTheme.neonOrange],
                  ).createShader(bounds),
                  child: Text(
                    'boom'.tr(),
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'boom_subtitle'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 64),

                // Restart button
                SizedBox(
                  width: 220,
                  height: 64,
                  child: ElevatedButton(
                    onPressed: widget.onRestart,
                    child: Text('play_again'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
