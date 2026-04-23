import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/settings_model.dart';
import '../settings/settings_bottom_sheet.dart';
import 'all_packs_screen.dart';

/// Home screen with 3D Cover Flow dare pack carousel.
///
/// Uses Matrix4 perspective (setEntry 3,2) with rotateY and Z-translation
/// to create a linear Cover Flow effect. Side cards angle inward and
/// recede into depth. Finite list with nav arrows at bounds.
/// Minimalist "challenge pack" aesthetic — not a trading card game.
class HomeScreen extends StatefulWidget {
  final VoidCallback onStartGame;
  final SettingsModel settings;
  final ValueChanged<SettingsModel> onSettingsChanged;

  /// Available dare pack themes for the carousel.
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
  late PageController _pageController;
  late int _currentPage;

  /// Ordered list of theme keys for PageView indexing.
  late List<String> _themeKeys;

  // Visual identity per theme — minimalist dare pack style
  static const Map<String, _PackVisual> _packVisuals = {
    'family_friendly': _PackVisual(
      emoji: '🏠',
      tagline: 'Fun for everyone',
      accentColors: [Color(0xFF00C853), Color(0xFF69F0AE)],
    ),
    'icebreaker': _PackVisual(
      emoji: '🧊',
      tagline: 'Break the ice',
      accentColors: [Color(0xFF2979FF), Color(0xFF82B1FF)],
    ),
    'spicy': _PackVisual(
      emoji: '🌶️',
      tagline: 'Turn up the heat',
      accentColors: [Color(0xFFFF3D00), Color(0xFFFF9E80)],
    ),
    'rapid_fire_mix': _PackVisual(
      emoji: '🦅',
      tagline: 'List as many as you can',
      accentColors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
    ),
  };

  static const _defaultPack = _PackVisual(
    emoji: '🎲',
    tagline: 'Ready to play',
    accentColors: [AppTheme.neonRed, AppTheme.neonOrange],
  );

  @override
  void initState() {
    super.initState();
    _themeKeys = widget.themeNames.keys.toList();

    _currentPage = _themeKeys.indexOf(widget.settings.selectedThemeId);
    if (_currentPage < 0) _currentPage = 0;

    _pageController = PageController(
      viewportFraction: 0.65,
      initialPage: _currentPage,
    );
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settings.selectedThemeId != oldWidget.settings.selectedThemeId) {
      _syncCarouselToSelection(widget.settings.selectedThemeId);
    }
  }

  /// Syncs the carousel to the given [id], injecting it into [_themeKeys]
  /// if it doesn't already exist in the display list.
  void _syncCarouselToSelection(String id) {
    final existingIndex = _themeKeys.indexOf(id);

    if (existingIndex >= 0) {
      // Pack is already in the carousel — just jump to it
      if (existingIndex != _currentPage) {
        setState(() => _currentPage = existingIndex);
        _pageController.jumpToPage(existingIndex);
      }
      return;
    }

    // Pack is NOT in the carousel — inject it if it's a valid theme
    if (!widget.themeNames.containsKey(id)) return; // guard: invalid ID

    // Inject right after the current page (or at 0 if list is empty)
    final injectionIndex = _themeKeys.isEmpty
        ? 0
        : (_currentPage + 1).clamp(0, _themeKeys.length);
    _themeKeys.insert(injectionIndex, id);

    // Rebuild PageController with the new list length
    _pageController.dispose();
    _pageController = PageController(
      viewportFraction: 0.65,
      initialPage: injectionIndex,
    );
    setState(() => _currentPage = injectionIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _hapticTick() {
    Vibration.vibrate(duration: 10);
  }

  void _onPageChanged(int index) {
    _hapticTick();
    setState(() => _currentPage = index);
    widget.onSettingsChanged(
      widget.settings.copyWith(selectedThemeId: _themeKeys[index]),
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.settings.isDarkMode;
    final secondaryText = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;

    // Compact card sizing — 1:1.45 aspect ratio, max 220px tall
    final double cardHeight = 220.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content (rendered first → below settings button)
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 16),

                    // App title
                    const Text('💣', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 6),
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

                    const SizedBox(height: 20),

                    // --- 3D Cover Flow Carousel ---
                    if (_themeKeys.isNotEmpty) ...[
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

                      // 3D carousel with nav arrows
                      SizedBox(
                        height: cardHeight + 16, // breathing room for shadows
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // PageView with 3D transforms
                            PageView.builder(
                              controller: _pageController,
                              onPageChanged: _onPageChanged,
                              pageSnapping: true,
                              itemCount: _themeKeys.length,
                              itemBuilder: (context, index) {
                                return AnimatedBuilder(
                                  animation: _pageController,
                                  builder: (context, child) {
                                    // Delta from center
                                    double delta = 0.0;
                                    if (_pageController
                                        .position
                                        .haveDimensions) {
                                      final page =
                                          _pageController.page ??
                                          _currentPage.toDouble();
                                      delta = page - index;
                                    } else {
                                      delta = (_currentPage - index).toDouble();
                                    }

                                    final absDelta = delta.abs();

                                    // Scale: center 1.0, sides shrink
                                    final scale = (1.0 - (absDelta * 0.15))
                                        .clamp(0.75, 1.0);

                                    // Opacity: center 1.0, sides fade
                                    final opacity = (1.0 - (absDelta * 0.6))
                                        .clamp(0.4, 1.0);

                                    // 3D Matrix4 transform
                                    final transform = Matrix4.identity()
                                      ..setEntry(3, 2, 0.001) // perspective
                                      ..rotateY(delta * 0.4); // angle inward
                                    transform.scaleByDouble(
                                      scale,
                                      scale,
                                      1.0,
                                      1.0,
                                    );

                                    final themeId = _themeKeys[index];
                                    final isCenter = absDelta < 0.5;
                                    final visual =
                                        _packVisuals[themeId] ?? _defaultPack;
                                    final themeType =
                                        widget.themeTypes[themeId] ?? 'dare';

                                    return Transform(
                                      transform: transform,
                                      alignment: Alignment.center,
                                      child: Opacity(
                                        opacity: opacity,
                                        child: _buildPackCard(
                                          themeName:
                                              widget.themeNames[themeId] ??
                                              themeId,
                                          visual: visual,
                                          isCenter: isCenter,
                                          isDark: isDark,
                                          themeType: themeType,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),

                            // Left arrow — hidden on first page
                            if (_currentPage > 0)
                              Positioned(
                                left: 4,
                                child: _buildNavArrow(
                                  icon: Icons.chevron_left_rounded,
                                  onTap: () => _goToPage(_currentPage - 1),
                                  isDark: isDark,
                                ),
                              ),

                            // Right arrow — hidden on last page
                            if (_currentPage < _themeKeys.length - 1)
                              Positioned(
                                right: 4,
                                child: _buildNavArrow(
                                  icon: Icons.chevron_right_rounded,
                                  onTap: () => _goToPage(_currentPage + 1),
                                  isDark: isDark,
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Page dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_themeKeys.length, (i) {
                          final isActive = i == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: isActive
                                  ? const LinearGradient(
                                      colors: [
                                        AppTheme.neonRed,
                                        AppTheme.neonOrange,
                                      ],
                                    )
                                  : null,
                              color: isActive
                                  ? null
                                  : secondaryText.withValues(alpha: 0.2),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 16),

                      // "See All Packs" → navigates to AllPacksScreen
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

                      const SizedBox(height: 12),
                    ] else
                      const SizedBox(height: 80),

                    // Start Button
                    SizedBox(
                      width: 220,
                      height: 64,
                      child: ElevatedButton(
                        onPressed: widget.onStartGame,
                        child: const Text('START GAME'),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Gear icon — top right, rendered LAST for highest Z-index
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
          ],
        ),
      ),
    );
  }

  /// Builds a single minimalist dare pack card.
  ///
  /// 1:1.45 aspect ratio, borderRadius 28, neon glow shadow when centered,
  /// solid dark surface when not centered. Minimalist dare aesthetic.
  Widget _buildPackCard({
    required String themeName,
    required _PackVisual visual,
    required bool isCenter,
    required bool isDark,
    String themeType = 'dare',
  }) {
    final isCategory = themeType == 'category';
    return AspectRatio(
      aspectRatio: 1 / 1.45,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          // Center card: vibrant accent gradient
          // Side cards: solid muted surface
          gradient: isCenter
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: visual.accentColors,
                )
              : null,
          color: isCenter
              ? null
              : (isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF2F2F2)),
          // Subtle tight shadow — no heavy glow
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.1),
              blurRadius: 4,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // "RAPID FIRE" label for category packs
              if (isCategory) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: isCenter
                        ? Colors.white.withValues(alpha: 0.25)
                        : visual.accentColors.first.withValues(alpha: 0.15),
                  ),
                  child: Text(
                    'RAPID FIRE',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: isCenter
                          ? Colors.white
                          : visual.accentColors.first,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Pack name — bold, minimalist (no emoji)
              Text(
                themeName.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isCenter
                      ? Colors.white
                      : (isDark
                            ? AppTheme.textPrimary
                            : AppTheme.lightTextPrimary),
                  letterSpacing: 1.5,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 6),

              // Tagline
              Text(
                visual.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isCenter
                      ? Colors.white.withValues(alpha: 0.75)
                      : (isDark
                            ? AppTheme.textSecondary
                            : AppTheme.lightTextSecondary),
                  letterSpacing: 0.5,
                ),
              ),

              const Spacer(flex: 3),

              // Minimal status indicator
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isCenter
                      ? Colors.white.withValues(alpha: 0.2)
                      : (isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.04)),
                ),
                child: Text(
                  isCenter ? '● ACTIVE' : 'SWIPE',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: isCenter
                        ? Colors.white
                        : (isDark
                              ? AppTheme.textSecondary
                              : AppTheme.lightTextSecondary),
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Glassmorphic navigation arrow button.
  Widget _buildNavArrow({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: () {
        _hapticTick();
        onTap();
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.06),
              ),
            ),
            child: Icon(
              icon,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.75)
                  : Colors.black.withValues(alpha: 0.5),
              size: 26,
            ),
          ),
        ),
      ),
    );
  }
}

/// Visual identity data for a dare pack.
class _PackVisual {
  final String emoji;
  final String tagline;
  final List<Color> accentColors;

  const _PackVisual({
    required this.emoji,
    required this.tagline,
    required this.accentColors,
  });
}
