import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/settings_model.dart';
import '../settings/settings_bottom_sheet.dart';
import 'all_packs_screen.dart';

/// HomeScreen with layout matching the redesign mockup:
///
/// ┌──────────────────────────┐
/// │       DAREWIRE           │  ← hero gradient title (pink→purple)
/// │     💣 (heartbeat)       │  ← Expanded (flex: 3), purple glow
/// │  ◆ CHOOSE DARE PACKS ◆  │
/// │  ┌─────┐  ┌─────┐       │  ← 2×2 card grid
/// │  └─────┘  └─────┘       │
/// │  ┌─────┐  ┌─────┐       │
/// │  └─────┘  └─────┘       │
/// │    SEE ALL PACKS →      │
/// │        (▶)              │  ← circular play button
/// └──────────────────────────┘
class HomeScreen extends StatefulWidget {
  final VoidCallback onStartGame;
  final SettingsModel settings;
  final ValueChanged<SettingsModel> onSettingsChanged;

  /// Available dare pack themes for the pill selector.
  final Map<String, String> themeNames;

  /// Theme types: themeId → "dare" or "category".
  final Map<String, String> themeTypes;

  /// Callback to change the app locale (from Settings).
  final ValueChanged<Locale>? onLocaleChanged;

  const HomeScreen({
    super.key,
    required this.onStartGame,
    required this.settings,
    required this.onSettingsChanged,
    this.themeNames = const {},
    this.themeTypes = const {},
    this.onLocaleChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  // Lub-dub heartbeat animation for the bomb hero
  late final AnimationController _breathController;
  late final Animation<double> _breathAnimation;

  /// Estimated width of each pill (padding + avg text + margin).
  static const double _estimatedPillWidth = 130.0;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _breathAnimation = TweenSequence<double>([
      // Lub out
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.15,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      // Lub in
      TweenSequenceItem(
        tween: Tween(
          begin: 1.15,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
      // Dub out
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.20,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 12,
      ),
      // Dub in
      TweenSequenceItem(
        tween: Tween(
          begin: 1.20,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 12,
      ),
      // Rest / pause
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 56),
    ]).animate(_breathController);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settings.selectedThemeId != oldWidget.settings.selectedThemeId) {
      _scrollToSelectedPill();
    }
  }

  /// Scrolls the horizontal list to make the selected pill visible.
  void _scrollToSelectedPill() {
    final keys = widget.themeNames.keys.toList();
    final index = keys.indexOf(widget.settings.selectedThemeId);
    if (index < 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final targetOffset = index * _estimatedPillWidth;
      final maxScroll = _scrollController.position.maxScrollExtent;
      _scrollController.animateTo(
        targetOffset.clamp(0.0, maxScroll),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _breathController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.settings.isDarkMode;
    final secondaryText = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;
    final themeKeys = widget.themeNames.keys.toList();

    return Scaffold(
      backgroundColor: isDark
          ? AppTheme.backgroundNavy
          : Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ═══════════════════════════════════════
            // HEADER ROW: ❓  DAREWIRE  ⚙️
            // ═══════════════════════════════════════
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Info button (left) — ghosted
                  IconButton(
                    icon: const Icon(Icons.help_outline_rounded, size: 20),
                    color: isDark ? Colors.white24 : Colors.black12,
                    onPressed: () => _showHowToPlay(context, isDark),
                  ),

                  // App title — hero pink→purple→orange gradient
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [
                        Color(0xFFFF4080),
                        Color(0xFFAA44FF),
                        AppTheme.neonOrange,
                      ],
                    ).createShader(bounds),
                    child: Text(
                      'app_title'.tr(),
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                  ),

                  // Settings button (right)
                  IconButton(
                    icon: const Icon(Icons.settings_rounded, size: 20),
                    color: isDark ? Colors.white24 : Colors.black12,
                    onPressed: () => SettingsBottomSheet.show(
                      context,
                      settings: widget.settings,
                      onSettingsChanged: widget.onSettingsChanged,
                      onLocaleChanged: widget.onLocaleChanged,
                    ),
                  ),
                ],
              ),
            ),

            // ═══════════════════════════════════════
            // HERO BOMB VISUAL (center, dominant)
            // ═══════════════════════════════════════
            Expanded(
              flex: 3,
              child: Center(
                child: ScaleTransition(
                  scale: _breathAnimation,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? const Color(0xFF2A1F4E)
                          : const Color(0xFFE8E8E8),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(
                            0xFFAA44FF,
                          ).withValues(alpha: 0.12),
                          blurRadius: 50,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('💣', style: TextStyle(fontSize: 80)),
                    ),
                  ),
                ),
              ),
            ),

            // ═══════════════════════════════════════
            // BOTTOM SECTION: Pills → See All → Start
            // ═══════════════════════════════════════
            if (themeKeys.isNotEmpty) ...[
              // Section label — "◆ CHOOSE DARE PACKS ◆"
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  '◆  ${"choose_packs".tr().toUpperCase()}  ◆',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondaryText,
                    letterSpacing: 2,
                  ),
                ),
              ),

              // 2×2 Pack card grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: themeKeys.map((key) {
                    final name = widget.themeNames[key] ?? key;
                    final isSelected = key == widget.settings.selectedThemeId;
                    return _buildPackCard(
                      key: key,
                      name: name,
                      isSelected: isSelected,
                      isDark: isDark,
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 8),

              // "See All Packs" → AllPacksScreen
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AllPacksScreen(
                        themeNames: widget.themeNames,
                        themeTypes: widget.themeTypes,
                        selectedThemeId: widget.settings.selectedThemeId,
                        onPackSelected: (selectedId) {
                          widget.onSettingsChanged(
                            widget.settings.copyWith(
                              selectedThemeId: selectedId,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                child: Text(
                  'see_all_packs'.tr(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: secondaryText,
                    letterSpacing: 1.5,
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ] else
              const SizedBox(height: 68),

            // START GAME — circular play button
            GestureDetector(
              onTap: widget.onStartGame,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.neonRed,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neonRed.withValues(alpha: 0.5),
                      blurRadius: 24,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════
  // BOTTOM SHEET: How to Play
  // ═══════════════════════════════════════════════════════

  /// Shows the "How to Play" rules bottom sheet.
  void _showHowToPlay(BuildContext context, bool isDark) {
    final bgColor = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final textPrimary = isDark
        ? AppTheme.textPrimary
        : AppTheme.lightTextPrimary;
    final textSecondary = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final bottomPad = MediaQuery.of(context).padding.bottom + 24;
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.only(
            top: 12,
            left: 24,
            right: 24,
            bottom: bottomPad,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                'how_to_play'.tr(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),

              // Rule steps
              _buildRuleStep(
                icon: Icons.touch_app,
                title: 'rule1_title'.tr(),
                description: 'rule1_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.record_voice_over,
                title: 'rule2_title'.tr(),
                description: 'rule2_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.vibration,
                title: 'rule3_title'.tr(),
                description: 'rule3_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.local_fire_department,
                title: 'rule4_title'.tr(),
                description: 'rule4_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds a single rule step row with icon, title, and description.
  Widget _buildRuleStep({
    required IconData icon,
    required String title,
    required String description,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppTheme.neonRed, AppTheme.neonOrange],
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════
  // PACK CARD BUILDER (2×2 grid)
  // ═══════════════════════════════════════════════════════

  /// Returns icon, accent color, and subtitle for each pack theme.
  static const _packVisuals = <String, (IconData, Color, String)>{
    'family_friendly': (Icons.people_outline, Color(0xFF4488FF), 'VIBE TỐT'),
    'icebreaker': (Icons.local_bar_outlined, Color(0xFFAA44FF), 'PHÁ BĂNG'),
    'spicy': (Icons.local_fire_department_outlined, Color(0xFFFF4444), 'NÓNG'),
    'rapid_fire_mix': (Icons.timer_outlined, Color(0xFFFFCC00), 'RANDOM'),
  };

  /// Fallback visuals for unknown pack keys.
  static const _defaultVisual = (
    Icons.category_outlined,
    Color(0xFF888888),
    '',
  );

  /// Builds a single card in the 2×2 pack grid.
  Widget _buildPackCard({
    required String key,
    required String name,
    required bool isSelected,
    required bool isDark,
  }) {
    final visual = _packVisuals[key] ?? _defaultVisual;
    final icon = visual.$1;
    final accent = visual.$2;
    final subtitle = visual.$3;
    final cardWidth = (MediaQuery.of(context).size.width - 52) / 2;

    return GestureDetector(
      onTap: () {
        widget.onSettingsChanged(
          widget.settings.copyWith(selectedThemeId: key),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: cardWidth,
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected
              ? accent.withValues(alpha: 0.15)
              : AppTheme.surfaceNavy,
          border: Border.all(
            color: accent.withValues(alpha: isSelected ? 0.8 : 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: accent,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
