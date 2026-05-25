import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/settings_model.dart';

/// Minimalist Settings bottom sheet with dark/light toggle, timer config,
/// sensor sensitivity slider, and language switcher.
///
/// Styled per Constitution's UI/UX Design principle: dark surface, neon
/// accents, soft rounded corners, one-handed interaction.
class SettingsBottomSheet extends StatefulWidget {
  final SettingsModel settings;
  final ValueChanged<SettingsModel> onSettingsChanged;

  /// Callback to change the app locale.
  final ValueChanged<Locale>? onLocaleChanged;

  const SettingsBottomSheet({
    super.key,
    required this.settings,
    required this.onSettingsChanged,
    this.onLocaleChanged,
  });

  /// Opens this sheet as a modal bottom sheet.
  static void show(
    BuildContext context, {
    required SettingsModel settings,
    required ValueChanged<SettingsModel> onSettingsChanged,
    ValueChanged<Locale>? onLocaleChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsBottomSheet(
        settings: settings,
        onSettingsChanged: onSettingsChanged,
        onLocaleChanged: onLocaleChanged,
      ),
    );
  }

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
  late SettingsModel _current;

  /// Supported locales with display labels.
  static const _localeOptions = [
    (locale: Locale('en', 'US'), label: 'English'),
    (locale: Locale('vi', 'VN'), label: 'Tiếng Việt'),
    (locale: Locale('es', 'ES'), label: 'Español'),
  ];

  @override
  void initState() {
    super.initState();
    _current = widget.settings;
  }

  void _update(SettingsModel updated) {
    setState(() => _current = updated);
    widget.onSettingsChanged(updated);
  }

  void _hapticTick() {
    Vibration.vibrate(duration: 10);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _current.isDarkMode;
    final bg = isDark ? AppTheme.backgroundNavy : AppTheme.lightBackground;
    final textColor = isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
    final secondaryText = isDark
        ? AppTheme.textSecondary
        : AppTheme.lightTextSecondary;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: secondaryText,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Text(
            'settings'.tr(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 24),

          // --- Minimalist grouped settings card ---
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // --- Dark Mode Toggle ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: _buildSwitchTile(
                    icon: Icons.dark_mode_rounded,
                    label: 'dark_mode'.tr(),
                    value: _current.isDarkMode,
                    textColor: textColor,
                    secondaryText: secondaryText,
                    onChanged: (v) => _update(_current.copyWith(isDarkMode: v)),
                  ),
                ),

                // --- Random Time Toggle ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: _buildSwitchTile(
                    icon: Icons.timer_rounded,
                    label: 'random_time'.tr(),
                    value: _current.isRandomTime,
                    textColor: textColor,
                    secondaryText: secondaryText,
                    onChanged: (v) =>
                        _update(_current.copyWith(isRandomTime: v)),
                  ),
                ),

                // --- Fixed Time Slider (only if random is OFF) ---
                if (!_current.isRandomTime) ...[
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '${_current.fixedTimeSeconds}s',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.neonOrange,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SliderTheme(
                        data: _sliderTheme(context),
                        child: Slider(
                          value: _current.fixedTimeSeconds.toDouble(),
                          min: 15,
                          max: 300,
                          divisions: 57,
                          onChanged: (v) {
                            _hapticTick();
                            _update(
                              _current.copyWith(fixedTimeSeconds: v.round()),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '15s',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '300s',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],

                // --- Sensitivity Slider ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.vibration_rounded,
                        color: AppTheme.neonRed,
                        size: 22,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'sensitivity'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          _hapticTick();
                          _update(_current.copyWith(sensitivity: 50.0));
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.neonOrange,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        child: Text('default_btn'.tr()),
                      ),
                    ],
                  ),
                ),
                // Value display — centered above slider
                Center(
                  child: Text(
                    '${_current.sensitivity.round()}',
                    style: TextStyle(
                      color: AppTheme.neonOrange,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SliderTheme(
                  data: _sliderTheme(context),
                  child: Slider(
                    value: _current.sensitivity,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: (v) {
                      _hapticTick();
                      _update(_current.copyWith(sensitivity: v));
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'hard'.tr(),
                        style: TextStyle(color: secondaryText, fontSize: 12),
                      ),
                      Text(
                        'sensitive'.tr(),
                        style: TextStyle(color: secondaryText, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                // --- Language Switcher ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: _buildLanguageSwitcher(textColor, secondaryText),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  /// Builds the language picker row.
  Widget _buildLanguageSwitcher(Color textColor, Color secondaryText) {
    final currentLocale = context.locale;

    return Row(
      children: [
        const Icon(Icons.language_rounded, color: AppTheme.neonRed, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'language'.tr(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: DropdownButton<Locale>(
              value: currentLocale,
              dropdownColor: _current.isDarkMode
                  ? AppTheme.surfaceNavy
                  : AppTheme.lightSurface,
              underline: const SizedBox.shrink(),
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AppTheme.neonOrange,
              ),
              iconEnabledColor: AppTheme.neonOrange,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.neonOrange,
              ),
              items: _localeOptions.map((opt) {
                return DropdownMenuItem<Locale>(
                  value: opt.locale,
                  child: Text(opt.label),
                );
              }).toList(),
              onChanged: (newLocale) {
                if (newLocale != null && newLocale != currentLocale) {
                  widget.onLocaleChanged?.call(newLocale);
                  Navigator.pop(context);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String label,
    required bool value,
    required Color textColor,
    required Color secondaryText,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.neonRed, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppTheme.neonRed,
          activeTrackColor: AppTheme.neonRed.withValues(alpha: 0.5),
          inactiveThumbColor: secondaryText,
          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
          onChanged: onChanged,
        ),
      ],
    );
  }

  SliderThemeData _sliderTheme(BuildContext context) {
    return SliderTheme.of(context).copyWith(
      activeTrackColor: AppTheme.neonRed,
      inactiveTrackColor: AppTheme.neonRed.withValues(alpha: 0.2),
      thumbColor: AppTheme.neonOrange,
      overlayColor: AppTheme.neonRed.withValues(alpha: 0.15),
      trackHeight: 4,
    );
  }
}
