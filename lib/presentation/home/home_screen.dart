import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/pack_visual_mapper.dart';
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

  /// Pack icon names: themeId → icon identifier string.
  final Map<String, String> themeIcons;

  /// Pack accent colors: themeId → hex color string.
  final Map<String, String> themeColors;

  /// Callback to change the app locale (from Settings).
  final ValueChanged<Locale>? onLocaleChanged;

  const HomeScreen({
    super.key,
    required this.onStartGame,
    required this.settings,
    required this.onSettingsChanged,
    this.themeNames = const {},
    this.themeTypes = const {},
    this.themeIcons = const {},
    this.themeColors = const {},
    this.onLocaleChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  // Lub-dub heartbeat animation for the bomb hero
  late final AnimationController _breathController;
  late final Animation<double> _breathAnimation;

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

  /// Selects [packId]. If already visible in the grid, only updates the
  /// selection highlight without reordering. If new, inserts at index 0
  /// and evicts the oldest to maintain exactly 4 items (LRU).
  void _selectAndPromote(String packId) {
    if (widget.settings.recentPacks.contains(packId)) {
      // Pack already visible — just highlight it, no reorder.
      widget.onSettingsChanged(
        widget.settings.copyWith(selectedThemeId: packId),
      );
      return;
    }
    // New pack — LRU insert at front, evict oldest.
    final current = List<String>.from(widget.settings.recentPacks);
    current.insert(0, packId);
    final capped = current.take(4).toList();
    widget.onSettingsChanged(
      widget.settings.copyWith(selectedThemeId: packId, recentPacks: capped),
    );
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.settings.isDarkMode;
    final secondaryText = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;
    final recentKeys = widget.settings.recentPacks
        .where((k) => widget.themeNames.containsKey(k))
        .toList();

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
                  // Logo (left) — custom app logo
                  GestureDetector(
                    onTap: () => _showHowToPlay(context, isDark),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/dare_app_logo.png',
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                      ),
                    ),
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
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1FAA44FF),
                          blurRadius: 50,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/dare_app_icon.png',
                        width: 220,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ═══════════════════════════════════════
            // BOTTOM SECTION: Pills → See All → Start
            // ═══════════════════════════════════════
            if (recentKeys.isNotEmpty) ...[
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

              // 2×2 Pack card grid (LRU recent 4)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: recentKeys.map((key) {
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
                        themeIcons: widget.themeIcons,
                        themeColors: widget.themeColors,
                        selectedThemeId: widget.settings.selectedThemeId,
                        onPackSelected: (selectedId) {
                          _selectAndPromote(selectedId);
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
    final bgColor = isDark ? AppTheme.backgroundNavy : AppTheme.lightBackground;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final bottomPad = MediaQuery.of(context).padding.bottom + 24;
        final textPrimary = isDark
            ? AppTheme.textPrimary
            : AppTheme.lightTextPrimary;
        final textSecondary = isDark
            ? AppTheme.textSecondary
            : AppTheme.lightTextSecondary;
        return Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.radiusLarge),
            ),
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

              // Title — bold neon orange uppercase
              Text(
                'how_to_play'.tr().toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.neonOrange,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 28),

              // Rule steps
              _buildRuleStep(
                icon: Icons.touch_app,
                title: 'rule1_title'.tr(),
                description: 'rule1_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 20),
              _buildRuleStep(
                icon: Icons.record_voice_over,
                title: 'rule2_title'.tr(),
                description: 'rule2_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 20),
              _buildRuleStep(
                icon: Icons.vibration,
                title: 'rule3_title'.tr(),
                description: 'rule3_desc'.tr(),
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 20),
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
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppTheme.neonRed, AppTheme.neonOrange],
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.neonRed.withValues(alpha: 0.3),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13,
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

  /// Fallback visuals for unknown pack keys.

  /// Returns (icon, accentColor, localizedSubtitle) for a given pack key.
  (IconData, Color, String) _getPackVisuals(String key) {
    final icon = PackVisualMapper.iconFromName(
      widget.themeIcons[key] ?? 'category',
    );
    final accent = PackVisualMapper.colorFromHex(
      widget.themeColors[key] ?? 'FF888888',
    );
    final subtitle = 'pack_subtitle_$key'.tr();
    // If key not found in translations, .tr() returns the key itself —
    // treat that as empty to avoid showing raw keys.
    final resolvedSubtitle = subtitle.startsWith('pack_subtitle_')
        ? ''
        : subtitle;
    return (icon, accent, resolvedSubtitle);
  }

  /// Builds a single card in the 2×2 pack grid.
  Widget _buildPackCard({
    required String key,
    required String name,
    required bool isSelected,
    required bool isDark,
  }) {
    final (icon, accent, subtitle) = _getPackVisuals(key);
    final cardWidth = (MediaQuery.of(context).size.width - 52) / 2;

    return GestureDetector(
      onTap: () => _selectAndPromote(key),
      child: Container(
        width: cardWidth,
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected
              ? accent.withValues(alpha: 0.15)
              : isDark
              ? AppTheme.surfaceNavy
              : AppTheme.lightSurfaceNavy,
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
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : AppTheme.lightTextPrimary,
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
