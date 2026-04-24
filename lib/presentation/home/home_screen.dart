import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/settings_model.dart';
import '../settings/settings_bottom_sheet.dart';
import 'all_packs_screen.dart';

/// Ultra-minimalist HomeScreen with horizontal scrolling pill selection.
///
/// Packs are displayed as pill chips in a single horizontal [ListView].
/// Selected pill gets a vibrant neon background; unselected pills show
/// only a subtle border. All pills have identical dimensions — only
/// color/border/fontWeight change on selection (zero layout shift).
class HomeScreen extends StatefulWidget {
  final VoidCallback onStartGame;
  final SettingsModel settings;
  final ValueChanged<SettingsModel> onSettingsChanged;

  /// Available dare pack themes for the pill selector.
  final Map<String, String> themeNames;

  /// Theme types: themeId → "dare" or "category".
  final Map<String, String> themeTypes;

  const HomeScreen({
    super.key,
    required this.onStartGame,
    required this.settings,
    required this.onSettingsChanged,
    this.themeNames = const {},
    this.themeTypes = const {},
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
    // Auto-scroll to the selected pill when selection changes externally
    if (widget.settings.selectedThemeId != oldWidget.settings.selectedThemeId) {
      _scrollToSelectedPill();
    }
  }

  /// Scrolls the horizontal list to make the selected pill visible.
  void _scrollToSelectedPill() {
    final keys = widget.themeNames.keys.toList();
    final index = keys.indexOf(widget.settings.selectedThemeId);
    if (index < 0) return;

    // Wait for the frame to finish so ScrollController has dimensions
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
        child: Stack(
          children: [
            // Main content
            Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 48),

                      // App logo
                      const Text('💣', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 8),

                      // App title — neon gradient
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [AppTheme.neonRed, AppTheme.neonOrange],
                        ).createShader(bounds),
                        child: const Text(
                          'SENSOR BOMB',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Handle with care... or don\'t.',
                        style: TextStyle(
                          fontSize: 11,
                          color: secondaryText,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // --- Horizontal Pill Selection ---
                      if (themeKeys.isNotEmpty) ...[
                        Text(
                          'CHOOSE YOUR PACK',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: secondaryText.withValues(alpha: 0.6),
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Fixed-height horizontal scrolling pill list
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
                              final isSelected =
                                  key == widget.settings.selectedThemeId;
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

                        const SizedBox(height: 12),

                        // "See All Packs" → AllPacksScreen
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AllPacksScreen(
                                  themeNames: widget.themeNames,
                                  themeTypes: widget.themeTypes,
                                  selectedThemeId:
                                      widget.settings.selectedThemeId,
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'See All Packs',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: secondaryText,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),
                      ] else
                        const SizedBox(height: 80),

                      // Start Button — most prominent element
                      SizedBox(
                        width: 220,
                        height: 64,
                        child: ElevatedButton(
                          onPressed: widget.onStartGame,
                          child: const Text('START GAME'),
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),

            // Settings gear — top right, highest Z-index
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.settings_rounded, size: 28),
                color: isDark ? Colors.white70 : Colors.black54,
                onPressed: () => SettingsBottomSheet.show(
                  context,
                  settings: widget.settings,
                  onSettingsChanged: widget.onSettingsChanged,
                ),
              ),
            ),

            // Info button — top left, balances settings gear
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.help_outline_rounded, size: 28),
                color: isDark ? Colors.white70 : Colors.black54,
                onPressed: () => _showHowToPlay(context, isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
                'Cách Chơi',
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
                title: 'Chọn Bộ Thẻ',
                description: 'Lướt chọn chủ đề bạn muốn chơi và bấm Bắt Đầu.',
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.record_voice_over,
                title: 'Đọc To',
                description:
                    'Làm theo thử thách hoặc trả lời nhanh câu hỏi trên màn hình.',
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.vibration,
                title: 'Chuyền Tay',
                description:
                    'Nhanh chóng chuyền điện thoại cho người bên cạnh thật nhẹ nhàng.',
                textPrimary: textPrimary,
                textSecondary: textSecondary,
              ),
              const SizedBox(height: 14),
              _buildRuleStep(
                icon: Icons.local_fire_department,
                title: 'BÙM!',
                description:
                    'Ai làm rung mạnh điện thoại hoặc hết giờ, người đó chịu phạt!',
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
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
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
