import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/settings_model.dart';
import '../settings/settings_bottom_sheet.dart';
import 'all_packs_screen.dart';

/// HomeScreen with layout matching the design mockup:
///
/// ┌──────────────────────────┐
/// │ ❓    DAREWIRE    ⚙️     │  ← header row
/// │                          │
/// │      ● 💣 (hero) ●      │  ← Expanded (flex: 5)
/// │                          │
/// │  [pill] [pill] [pill] →  │  ← Expanded (flex: 3)
/// │  XEM TẤT CẢ BỘ CÂU HỎI │
/// │ ████ START GAME █████████│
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

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  /// Estimated width of each pill (padding + avg text + margin).
  static const double _estimatedPillWidth = 130.0;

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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ═══════════════════════════════════════
            // HEADER ROW: ❓  DAREWIRE  ⚙️
            // ═══════════════════════════════════════
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Info button (left)
                  IconButton(
                    icon: const Icon(Icons.help_outline_rounded, size: 26),
                    color: isDark ? Colors.white54 : Colors.black45,
                    onPressed: () => _showHowToPlay(context, isDark),
                  ),

                  // App title — neon gradient (center)
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [AppTheme.neonRed, AppTheme.neonOrange],
                    ).createShader(bounds),
                    child: Text(
                      'app_title'.tr(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 3,
                      ),
                    ),
                  ),

                  // Settings button (right)
                  IconButton(
                    icon: const Icon(Icons.settings_rounded, size: 26),
                    color: isDark ? Colors.white54 : Colors.black45,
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
              flex: 5,
              child: Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? const Color(0xFF1A1A1A)
                        : const Color(0xFFE8E8E8),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonOrange.withValues(alpha: 0.08),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('💣', style: TextStyle(fontSize: 80)),
                  ),
                ),
              ),
            ),

            // ═══════════════════════════════════════
            // BOTTOM SECTION: Pills → See All → Start
            // ═══════════════════════════════════════
            if (themeKeys.isNotEmpty) ...[
              // Guide text — onboarding hint
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'choose_packs'.tr(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: secondaryText.withValues(alpha: 0.6),
                    letterSpacing: 1.0,
                  ),
                ),
              ),

              // Horizontal scrolling pill list
              SizedBox(
                height: 44,
                child: ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: themeKeys.length,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemBuilder: (context, index) {
                    final key = themeKeys[index];
                    final name = widget.themeNames[key] ?? key;
                    final isSelected = key == widget.settings.selectedThemeId;
                    return _buildPill(
                      key: key,
                      name: name,
                      isSelected: isSelected,
                      isDark: isDark,
                      secondaryText: secondaryText,
                    );
                  },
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

            // START GAME button — full width
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: widget.onStartGame,
                  child: Text('start_game'.tr()),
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
  // PILL BUILDER
  // ═══════════════════════════════════════════════════════

  /// Builds a single pill chip for pack selection.
  ///
  /// Selected and unselected pills have IDENTICAL dimensions (padding,
  /// margin, height). Only color, border, and font weight change.
  Widget _buildPill({
    required String key,
    required String name,
    required bool isSelected,
    required bool isDark,
    required Color secondaryText,
  }) {
    return GestureDetector(
      onTap: () {
        widget.onSettingsChanged(
          widget.settings.copyWith(selectedThemeId: key),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? AppTheme.neonRed : Colors.transparent,
          border: isSelected
              ? Border.all(color: Colors.transparent)
              : Border.all(color: secondaryText.withValues(alpha: 0.2)),
        ),
        alignment: Alignment.center,
        child: Text(
          name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary),
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
