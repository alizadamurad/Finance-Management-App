import 'package:flutter/material.dart';

enum FinoThemeType {
  emeraldLight(
    storageKey: 'emerald_light',
    label: 'Sakin Zümrüt',
    subtitle: 'Ferah açık yüzey ve zümrüt vurgular',
    brightness: Brightness.light,
    previewBackground: Color(0xFFF8FAFC),
    previewCard: Color(0xFFFFFFFF),
    previewAccent: Color(0xFF059669),
    previewAi: Color(0xFF6366F1),
  ),
  midnightDark(
    storageKey: 'midnight_dark',
    label: 'Gece Modu',
    subtitle: 'Derin lacivert karanlık yüzey',
    brightness: Brightness.dark,
    previewBackground: Color(0xFF090D16),
    previewCard: Color(0xFF131B2E),
    previewAccent: Color(0xFF10B981),
    previewAi: Color(0xFF8B5CF6),
  ),
  warmMinimal(
    storageKey: 'warm_minimal',
    label: 'Sıcak Minimalist',
    subtitle: 'Yumuşak krem tonlar ve doğal kontrast',
    brightness: Brightness.light,
    previewBackground: Color(0xFFFAF8F5),
    previewCard: Color(0xFFFFFFFF),
    previewAccent: Color(0xFF15803D),
    previewAi: Color(0xFF7C3AED),
  );

  const FinoThemeType({
    required this.storageKey,
    required this.label,
    required this.subtitle,
    required this.brightness,
    required this.previewBackground,
    required this.previewCard,
    required this.previewAccent,
    required this.previewAi,
  });

  final String storageKey;
  final String label;
  final String subtitle;
  final Brightness brightness;
  final Color previewBackground;
  final Color previewCard;
  final Color previewAccent;
  final Color previewAi;

  bool get isDark => brightness == Brightness.dark;

  static FinoThemeType fromStorageKey(String? key) {
    return FinoThemeType.values.firstWhere(
      (e) => e.storageKey == key,
      orElse: () => FinoThemeType.emeraldLight,
    );
  }
}
