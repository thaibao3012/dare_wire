import 'package:flutter/material.dart';

/// Converts string identifiers from index.json into Flutter [IconData]
/// and [Color] objects.
///
/// This decouples pack visuals from the widget tree — adding a new pack
/// only requires editing JSON files, zero Dart changes.
class PackVisualMapper {
  PackVisualMapper._();

  /// Converts a hex string (e.g. `'FFFF4444'`) into a Flutter [Color].
  ///
  /// Falls back to grey `Color(0xFF888888)` on invalid input.
  static Color colorFromHex(String hex) {
    try {
      final cleaned = hex.replaceFirst('#', '');
      return Color(int.parse(cleaned, radix: 16));
    } catch (_) {
      return const Color(0xFF888888);
    }
  }

  /// Maps a string icon name to its Flutter [IconData] equivalent.
  ///
  /// Supports the most common Material icons used in the app.
  /// Falls back to [Icons.category_outlined] for unknown names.
  static IconData iconFromName(String name) {
    return switch (name) {
      'people_outline' => Icons.people_outline,
      'local_bar_outlined' => Icons.local_bar_outlined,
      'local_fire_department_outlined' => Icons.local_fire_department_outlined,
      'timer_outlined' => Icons.timer_outlined,
      'category_outlined' => Icons.category_outlined,
      'quiz' => Icons.quiz_outlined,
      'music_note' => Icons.music_note_outlined,
      'sports_esports' => Icons.sports_esports_outlined,
      'chat_bubble_outline' => Icons.chat_bubble_outline,
      'emoji_emotions' => Icons.emoji_emotions_outlined,
      'psychology' => Icons.psychology_outlined,
      'travel_explore' => Icons.travel_explore,
      'favorite_outline' => Icons.favorite_outline,
      'star_outline' => Icons.star_outline,
      'lightbulb_outline' => Icons.lightbulb_outline,
      _ => Icons.category_outlined,
    };
  }
}
