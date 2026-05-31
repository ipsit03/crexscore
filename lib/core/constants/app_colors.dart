import 'package:flutter/material.dart';

/// CrexScore Design System — Color Tokens
abstract class AppColors {
  // ── Backgrounds ──────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0D1117);
  static const Color cardBackground = Color(0xFF161B22);
  static const Color cardBackgroundElevated = Color(0xFF1C2128);
  static const Color surfaceVariant = Color(0xFF21262D);
  static const Color divider = Color(0xFF30363D);

  // ── Accents ───────────────────────────────────────────────────────────────
  static const Color primaryAccent = Color(0xFF00E676);
  static const Color primaryAccentDark = Color(0xFF00C853);
  static const Color secondaryAccent = Color(0xFF00B0FF);
  static const Color secondaryAccentDark = Color(0xFF0091EA);
  static const Color tertiaryAccent = Color(0xFFFFD600);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textDisabled = Color(0xFF484F58);
  static const Color textInverse = Color(0xFF0D1117);

  // ── Status ────────────────────────────────────────────────────────────────
  static const Color error = Color(0xFFFF5252);
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD600);
  static const Color info = Color(0xFF00B0FF);

  // ── Cricket-specific ──────────────────────────────────────────────────────
  static const Color boundary4 = Color(0xFF00B0FF);
  static const Color boundary6 = Color(0xFF00E676);
  static const Color wicket = Color(0xFFFF5252);
  static const Color dot = Color(0xFF8B949E);
  static const Color wide = Color(0xFFFFD600);
  static const Color noBall = Color(0xFFFF7043);
  static const Color liveIndicator = Color(0xFFFF1744);

  // ── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryAccent, secondaryAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [cardBackground, cardBackgroundElevated],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient scoreGradient = LinearGradient(
    colors: [Color(0xFF00E676), Color(0xFF00BCD4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient overlayGradient = LinearGradient(
    colors: [Colors.transparent, Color(0xCC0D1117)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Glassmorphism ─────────────────────────────────────────────────────────
  static Color glassBackground = const Color(0xFF161B22).withOpacity(0.7);
  static Color glassBorder = const Color(0xFF30363D).withOpacity(0.5);

  // ── Achievement Badge Colors ───────────────────────────────────────────────
  static const Color badgeGold = Color(0xFFFFD700);
  static const Color badgeSilver = Color(0xFFC0C0C0);
  static const Color badgeBronze = Color(0xFFCD7F32);
  static const Color badgePlatinum = Color(0xFFE5E4E2);
}
