import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Full-screen library of all dare packs, grouped by type.
///
/// "ACTION DARES" section (type == "dare") and "RAPID FIRE" section
/// (type == "category"). Tapping a pack selects it and pops back to
/// the HomeScreen, which syncs its carousel via didUpdateWidget.
class AllPacksScreen extends StatelessWidget {
  final Map<String, String> themeNames;
  final Map<String, String> themeTypes;
  final String selectedThemeId;
  final ValueChanged<String> onPackSelected;

  const AllPacksScreen({
    super.key,
    required this.themeNames,
    required this.themeTypes,
    required this.selectedThemeId,
    required this.onPackSelected,
  });

  // Mirror of pack visuals — keeps AllPacksScreen self-contained
  static const Map<String, _PackMeta> _packMeta = {
    'family_friendly': _PackMeta(
      tagline: 'Fun for everyone',
      colors: [Color(0xFF00C853), Color(0xFF69F0AE)],
    ),
    'icebreaker': _PackMeta(
      tagline: 'Break the ice',
      colors: [Color(0xFF2979FF), Color(0xFF82B1FF)],
    ),
    'spicy': _PackMeta(
      tagline: 'Turn up the heat',
      colors: [Color(0xFFFF3D00), Color(0xFFFF9E80)],
    ),
    'rapid_fire_mix': _PackMeta(
      tagline: 'List as many as you can',
      colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
    ),
  };

  static const _defaultMeta = _PackMeta(
    tagline: 'Ready to play',
    colors: [AppTheme.neonRed, AppTheme.neonOrange],
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.background : AppTheme.lightBackground;
    final textColor = isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
    final subtextColor = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;

    // Split themes by type
    final dareKeys = <String>[];
    final categoryKeys = <String>[];
    for (final key in themeNames.keys) {
      final type = themeTypes[key] ?? 'dare';
      if (type == 'category') {
        categoryKeys.add(key);
      } else {
        dareKeys.add(key);
      }
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'ALL PACKS',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: 3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: [
          // --- ACTION DARES section ---
          if (dareKeys.isNotEmpty) ...[
            _buildSectionHeader(
              'ACTION DARES',
              AppTheme.neonOrange,
              subtextColor,
            ),
            const SizedBox(height: 8),
            ...dareKeys.map(
              (key) => _buildPackTile(
                key: key,
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
                context: context,
              ),
            ),
            const SizedBox(height: 20),
          ],

          // --- RAPID FIRE section ---
          if (categoryKeys.isNotEmpty) ...[
            _buildSectionHeader(
              'RAPID FIRE',
              const Color(0xFF7C4DFF),
              subtextColor,
            ),
            const SizedBox(height: 8),
            ...categoryKeys.map(
              (key) => _buildPackTile(
                key: key,
                isDark: isDark,
                textColor: textColor,
                subtextColor: subtextColor,
                context: context,
              ),
            ),
          ],

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    Color accentColor,
    Color subtextColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: subtextColor,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackTile({
    required String key,
    required bool isDark,
    required Color textColor,
    required Color subtextColor,
    required BuildContext context,
  }) {
    final meta = _packMeta[key] ?? _defaultMeta;
    final name = themeNames[key] ?? key;
    final isSelected = key == selectedThemeId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            onPackSelected(key);
            Navigator.pop(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isDark
                  ? Colors.white.withValues(alpha: isSelected ? 0.08 : 0.03)
                  : Colors.black.withValues(alpha: isSelected ? 0.06 : 0.02),
              border: isSelected
                  ? Border.all(
                      color: meta.colors.first.withValues(alpha: 0.5),
                      width: 1.5,
                    )
                  : null,
            ),
            child: Row(
              children: [
                // Accent gradient circle
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: meta.colors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Name + tagline
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        meta.tagline,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: subtextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Selected checkmark
                if (isSelected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: meta.colors.first,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PackMeta {
  final String tagline;
  final List<Color> colors;

  const _PackMeta({required this.tagline, required this.colors});
}
