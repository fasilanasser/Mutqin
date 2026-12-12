import 'package:flutter/material.dart';

/// Raw palette values taken from the finalized Mutqin UI concept.
class AppColors {
  AppColors._();

  // Brand
  static const glacier = Color(0xFFB8DDFD);
  static const glacierSoft = Color(0xFFDCEBFB);
  static const glacierDeep = Color(0xFF7FBDF6);
  static const primary = Color(0xFF2F7CF6);
  static const primaryDark = Color(0xFF1F63D6);

  // Neutrals
  static const navy = Color(0xFF16243A);
  static const muted = Color(0xFF6B7A90);
  static const bg = Color(0xFFFAFBFD);
  static const card = Color(0xFFFFFFFF);
  static const stroke = Color(0xFFE7EDF6);

  // Semantic
  static const success = Color(0xFF1FA97A);
  static const warning = Color(0xFFF2994A);
  static const danger = Color(0xFFE5484D);
  static const gold = Color(0xFFD9B45B);

  // Mushaf page (the most ornate surface in the app)
  static const mushafPaper = Color(0xFFFFFDF7);
  static const mushafInk = Color(0xFF1B2A3F);
  static const mushafGold = Color(0xFFC9A227);

  // Dark mode
  static const bgDark = Color(0xFF0C131E);
  static const cardDark = Color(0xFF151F2C);
  static const strokeDark = Color(0xFF23303F);
  static const navyDark = Color(0xFFEAF1FA);
  static const mutedDark = Color(0xFF93A3B8);
}

/// A [ThemeExtension] so every widget reads colours from one place and dark
/// mode "just works" via `context.palette`.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.card,
    required this.cardAlt,
    required this.stroke,
    required this.text,
    required this.muted,
    required this.primary,
    required this.glacier,
    required this.glacierSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.gold,
    required this.isDark,
  });

  final Color bg;
  final Color card;
  final Color cardAlt;
  final Color stroke;
  final Color text;
  final Color muted;
  final Color primary;
  final Color glacier;
  final Color glacierSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color gold;
  final bool isDark;

  static const light = Palette(
    bg: AppColors.bg,
    card: AppColors.card,
    cardAlt: Color(0xFFF3F7FC),
    stroke: AppColors.stroke,
    text: AppColors.navy,
    muted: AppColors.muted,
    primary: AppColors.primary,
    glacier: AppColors.glacier,
    glacierSoft: AppColors.glacierSoft,
    success: AppColors.success,
    warning: AppColors.warning,
    danger: AppColors.danger,
    gold: AppColors.gold,
    isDark: false,
  );

  static const dark = Palette(
    bg: AppColors.bgDark,
    card: AppColors.cardDark,
    cardAlt: Color(0xFF1B2735),
    stroke: AppColors.strokeDark,
    text: AppColors.navyDark,
    muted: AppColors.mutedDark,
    primary: Color(0xFF5B9BFF),
    glacier: Color(0xFF2B4C6F),
    glacierSoft: Color(0xFF1E3247),
    success: Color(0xFF3DDC97),
    warning: Color(0xFFFFB067),
    danger: Color(0xFFFF6B6E),
    gold: Color(0xFFE8C979),
    isDark: true,
  );

  /// Soft, premium card shadow — almost invisible, exactly like the concept.
  List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: isDark ? Colors.black.withOpacity(0.35) : const Color(0xFF16243A).withOpacity(0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  List<BoxShadow> get softShadow => [
        BoxShadow(
          color: isDark ? Colors.black.withOpacity(0.3) : const Color(0xFF16243A).withOpacity(0.04),
          blurRadius: 14,
          offset: const Offset(0, 4),
          spreadRadius: -2,
        ),
      ];

  LinearGradient get glacierGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [const Color(0xFF1E3247), const Color(0xFF16202E)]
            : [const Color(0xFFE8F3FE), const Color(0xFFF7FBFF)],
      );

  LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4A93FF), Color(0xFF2F7CF6)],
      );

  @override
  Palette copyWith({
    Color? bg,
    Color? card,
    Color? cardAlt,
    Color? stroke,
    Color? text,
    Color? muted,
    Color? primary,
    Color? glacier,
    Color? glacierSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? gold,
    bool? isDark,
  }) {
    return Palette(
      bg: bg ?? this.bg,
      card: card ?? this.card,
      cardAlt: cardAlt ?? this.cardAlt,
      stroke: stroke ?? this.stroke,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      primary: primary ?? this.primary,
      glacier: glacier ?? this.glacier,
      glacierSoft: glacierSoft ?? this.glacierSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      gold: gold ?? this.gold,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) {
    if (other is! Palette) return this;
    return Palette(
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardAlt: Color.lerp(cardAlt, other.cardAlt, t)!,
      stroke: Color.lerp(stroke, other.stroke, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      glacier: Color.lerp(glacier, other.glacier, t)!,
      glacierSoft: Color.lerp(glacierSoft, other.glacierSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension PaletteX on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>() ?? Palette.light;
}
