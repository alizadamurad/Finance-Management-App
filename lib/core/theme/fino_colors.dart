import 'package:flutter/material.dart';

import 'fino_theme_type.dart';

@immutable
class FinoColors extends ThemeExtension<FinoColors> {
  const FinoColors({
    required this.bg,
    required this.cardBg,
    required this.subtleBg,
    required this.cardBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.safe,
    required this.safeBg,
    required this.warn,
    required this.warnBg,
    required this.danger,
    required this.dangerBg,
    required this.ai,
    required this.aiSecondary,
    required this.aiBg,
    required this.aiDark1,
    required this.aiDark2,
    required this.toastBg,
    required this.scrim,
  });

  // Yüzey & Metin Token'ları
  final Color bg;
  final Color cardBg;
  final Color subtleBg;
  final Color cardBorder;
  final Color textPrimary;
  final Color textSecondary;

  // Anlamsal Durum Renkleri (Limit, Bakiye, Uyarı)
  final Color safe;
  final Color safeBg;
  final Color warn;
  final Color warnBg;
  final Color danger;
  final Color dangerBg;

  // AI, Pro & Wrapped Renkleri
  final Color ai;
  final Color aiSecondary;
  final Color aiBg;
  final Color aiDark1;
  final Color aiDark2;

  // Yardımcı Overlay Renkleri
  final Color toastBg;
  final Color scrim;

  // Hazır Gradyanlar (Prototipteki FAB, AI Buton ve Wrapped Kartları)
  LinearGradient get fabGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [safe, ai],
  );

  LinearGradient get aiButtonGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ai, aiSecondary],
  );

  LinearGradient get wrappedGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: const [0.0, 0.58, 1.0],
    colors: [aiDark1, aiDark2, ai],
  );

  /// Günlük harcama oranına göre (0.0 - 1.0+) otomatik durum rengi döndürür.
  Color limitStatusColor(double ratio) {
    if (ratio >= 1.0) return danger;
    if (ratio >= 0.75) return warn;
    return safe;
  }

  /// Günlük harcama oranına göre yumuşak arka plan rengi döndürür.
  Color limitStatusBg(double ratio) {
    if (ratio >= 1.0) return dangerBg;
    if (ratio >= 0.75) return warnBg;
    return safeBg;
  }

  // ------------------------------------------------------------
  // 1. SAKİN ZÜMRÜT (emerald_light)
  // ------------------------------------------------------------
  static const emeraldLight = FinoColors(
    bg: Color(0xFFF8FAFC),
    cardBg: Color(0xFFFFFFFF),
    subtleBg: Color(0xFFF1F5F9),
    cardBorder: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    safe: Color(0xFF059669),
    safeBg: Color(0xFFECFDF5),
    warn: Color(0xFFD97706),
    warnBg: Color(0xFFFFFBEB),
    danger: Color(0xFFE11D48),
    dangerBg: Color(0xFFFFF1F2),
    ai: Color(0xFF6366F1),
    aiSecondary: Color(0xFF8B5CF6),
    aiBg: Color(0xFFEEF2FF),
    aiDark1: Color(0xFF1E1B4B),
    aiDark2: Color(0xFF312E81),
    toastBg: Color(0xFF0F172A),
    scrim: Color(0x99020617),
  );

  // ------------------------------------------------------------
  // 2. GECE MODU (midnight_dark)
  // ------------------------------------------------------------
  static const midnightDark = FinoColors(
    bg: Color(0xFF090D16),
    cardBg: Color(0xFF131B2E),
    subtleBg: Color(0xFF1A243B),
    cardBorder: Color(0xFF1E293B),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    safe: Color(0xFF10B981),
    safeBg: Color(0xFF064E3B),
    warn: Color(0xFFF59E0B),
    warnBg: Color(0xFF451A03),
    danger: Color(0xFFFB7185),
    dangerBg: Color(0xFF4C0519),
    ai: Color(0xFF8B5CF6),
    aiSecondary: Color(0xFFA78BFA),
    aiBg: Color(0xFF2E1065),
    aiDark1: Color(0xFF160E2E),
    aiDark2: Color(0xFF2E1065),
    toastBg: Color(0xFF1E293B),
    scrim: Color(0xB3020617),
  );

  // ------------------------------------------------------------
  // 3. SICAK MİNİMALİST (warm_minimal)
  // ------------------------------------------------------------
  static const warmMinimal = FinoColors(
    bg: Color(0xFFFAF8F5),
    cardBg: Color(0xFFFFFFFF),
    subtleBg: Color(0xFFF5F2EB),
    cardBorder: Color(0xFFE7E5E4),
    textPrimary: Color(0xFF1C1917),
    textSecondary: Color(0xFF78716C),
    safe: Color(0xFF15803D),
    safeBg: Color(0xFFF0FDF4),
    warn: Color(0xFFCA8A04),
    warnBg: Color(0xFFFEFCE8),
    danger: Color(0xFFDC2626),
    dangerBg: Color(0xFFFEF2F2),
    ai: Color(0xFF7C3AED),
    aiSecondary: Color(0xFF8B5CF6),
    aiBg: Color(0xFFF5F3FF),
    aiDark1: Color(0xFF231942),
    aiDark2: Color(0xFF3B2864),
    toastBg: Color(0xFF1C1917),
    scrim: Color(0x991C1917),
  );

  static FinoColors fromType(FinoThemeType type) {
    return switch (type) {
      FinoThemeType.emeraldLight => emeraldLight,
      FinoThemeType.midnightDark => midnightDark,
      FinoThemeType.warmMinimal => warmMinimal,
    };
  }

  @override
  FinoColors copyWith({
    Color? bg,
    Color? cardBg,
    Color? subtleBg,
    Color? cardBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? safe,
    Color? safeBg,
    Color? warn,
    Color? warnBg,
    Color? danger,
    Color? dangerBg,
    Color? ai,
    Color? aiSecondary,
    Color? aiBg,
    Color? aiDark1,
    Color? aiDark2,
    Color? toastBg,
    Color? scrim,
  }) {
    return FinoColors(
      bg: bg ?? this.bg,
      cardBg: cardBg ?? this.cardBg,
      subtleBg: subtleBg ?? this.subtleBg,
      cardBorder: cardBorder ?? this.cardBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      safe: safe ?? this.safe,
      safeBg: safeBg ?? this.safeBg,
      warn: warn ?? this.warn,
      warnBg: warnBg ?? this.warnBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      ai: ai ?? this.ai,
      aiSecondary: aiSecondary ?? this.aiSecondary,
      aiBg: aiBg ?? this.aiBg,
      aiDark1: aiDark1 ?? this.aiDark1,
      aiDark2: aiDark2 ?? this.aiDark2,
      toastBg: toastBg ?? this.toastBg,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  FinoColors lerp(ThemeExtension<FinoColors>? other, double t) {
    if (other is! FinoColors) return this;
    return FinoColors(
      bg: Color.lerp(bg, other.bg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      subtleBg: Color.lerp(subtleBg, other.subtleBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      safeBg: Color.lerp(safeBg, other.safeBg, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnBg: Color.lerp(warnBg, other.warnBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      ai: Color.lerp(ai, other.ai, t)!,
      aiSecondary: Color.lerp(aiSecondary, other.aiSecondary, t)!,
      aiBg: Color.lerp(aiBg, other.aiBg, t)!,
      aiDark1: Color.lerp(aiDark1, other.aiDark1, t)!,
      aiDark2: Color.lerp(aiDark2, other.aiDark2, t)!,
      toastBg: Color.lerp(toastBg, other.toastBg, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}

abstract final class FinoCategoryColors {
  // Her çiftin ilk rengi açık, ikincisi koyu tema içindir.
  static const emerald = (Color(0xFF048860), Color(0xFF34D399));
  static const amber = (Color(0xFFBF6505), Color(0xFFFBBF24));
  static const brown = (Color(0xFF92400E), Color(0xFFE5AB76));
  static const blue = (Color(0xFF2563EB), Color(0xFF60A5FA));
  static const orange = (Color(0xFFC2410C), Color(0xFFFB923C));
  static const cyan = (Color(0xFF0E7490), Color(0xFF22D3EE));
  static const fuchsia = (Color(0xFFA21CAF), Color(0xFFE879F9));
  static const rose = (Color(0xFFE11D48), Color(0xFFFB7185));
  static const indigo = (Color(0xFF4F46E5), Color(0xFFA5B4FC));
  static const teal = (Color(0xFF0F766E), Color(0xFF2DD4BF));
  static const violet = (Color(0xFF7C3AED), Color(0xFFB794F6));
  static const sky = (Color(0xFF0369A1), Color(0xFF38BDF8));
  static const red = (Color(0xFFDC2626), Color(0xFFFF8181));
  static const purple = (Color(0xFF9333EA), Color(0xFFC084FC));
  static const lime = (Color(0xFF4D7C0F), Color(0xFFA3E635));
  static const pink = (Color(0xFFBE185D), Color(0xFFF472B6));
  static const ochre = (Color(0xFFB45309), Color(0xFFFDBA74));
  static const deepViolet = (Color(0xFF6D28D9), Color(0xFFA78BFA));
  static const slate = (Color(0xFF64748B), Color(0xFF94A3B8));
  static const gold = (Color(0xFFA16207), Color(0xFFFACC15));
  static const steelBlue = (Color(0xFF47718B), Color(0xFF93BED7));
  static const periwinkle = (Color(0xFF6366F1), Color(0xFF9DA9FF));
  static const graphite = (Color(0xFF475569), Color(0xFFCBD5E1));

  // Abonelik kategorileri
  static const subDigital = Color(0xFFE11D48);
  static const subAi = Color(0xFF6366F1);
  static const subSport = Color(0xFF059669);
  static const subBill = Color(0xFFD97706);
  static const subOther = Color(0xFF64748B);

  /// İkon kutuları için tema parlaklığına uyumlu yumuşak arka plan
  static Color softBg(Color color, {required bool isDark}) {
    return color.withValues(alpha: isDark ? 0.20 : 0.12);
  }
}
