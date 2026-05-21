/// PROJECT KHANAY KA SCENE — AI Food Concierge Design System

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Dark base ──
  static const Color bgDeep = Color(0xFF08060D);
  static const Color bgPlum = Color(0xFF120E1A);
  static const Color bgNavy = Color(0xFF0E1224);
  static const Color bgCard = Color(0xFF16122A);
  static const Color bgCardElevated = Color(0xFF1E1835);
  static const Color bgDark = bgDeep;

  // ── Warm food gradients ──
  static const Color saffron = Color(0xFFE85D04);
  static const Color mango = Color(0xFFFFB703);
  static const Color amber = Color(0xFFFF9F1C);
  static const Color primaryOrange = saffron;
  static const Color accentYellow = mango;
  static const Color primaryGreen = Color(0xFF2DD4A0);
  static const Color accentPink = Color(0xFFFF6B9D);

  // ── Accents ──
  static const Color mintConfirm = Color(0xFF34D399);
  static const Color roseReject = Color(0xFFF87171);
  static const Color aiCyan = Color(0xFF22D3EE);
  static const Color aiViolet = Color(0xFFA78BFA);

  // ── Text ──
  static const Color textPrimary = Color(0xFFF8F4FF);
  static const Color textSecondary = Color(0xFFB8B0CC);
  static const Color textMuted = Color(0xFF6E6588);

  // ── Status ──
  static const Color statusPending = amber;
  static const Color statusConfirmed = mintConfirm;
  static const Color statusRejected = roseReject;

  // ── Gradients ──
  static const LinearGradient warmGradient = LinearGradient(
    colors: [saffron, amber, mango],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = warmGradient;

  static const LinearGradient primaryGradient = warmGradient;

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1A1528), Color(0xFF14102A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient aiGlowGradient = LinearGradient(
    colors: [aiViolet, aiCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient confirmGradient = LinearGradient(
    colors: [Color(0xFF065F46), mintConfirm],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient rejectGradient = LinearGradient(
    colors: [Color(0xFF7F1D1D), roseReject],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme {
    final base = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDeep,
      primaryColor: saffron,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: saffron,
        secondary: mintConfirm,
        surface: bgCard,
        error: roseReject,
      ),
      textTheme: base.copyWith(
        displayLarge: base.displayLarge?.copyWith(
          color: textPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        displayMedium: base.displayMedium?.copyWith(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: base.headlineMedium?.copyWith(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.titleLarge?.copyWith(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: base.titleMedium?.copyWith(
          color: textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: base.bodyLarge?.copyWith(color: textPrimary, fontSize: 15),
        bodyMedium: base.bodyMedium?.copyWith(color: textSecondary, fontSize: 14),
        bodySmall: base.bodySmall?.copyWith(color: textMuted, fontSize: 12),
        labelSmall: base.labelSmall?.copyWith(
          color: textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCard.withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: saffron, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgCardElevated,
        contentTextStyle: GoogleFonts.plusJakartaSans(color: textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// 5-minute delivery countdown from [confirmedAtIso]. Caps at 300s; handles timezone skew.
const int kDeliveryCountdownSeconds = 300;

int computeDeliverySecondsRemaining(String? confirmedAtIso) {
  if (confirmedAtIso == null || confirmedAtIso.isEmpty) {
    return kDeliveryCountdownSeconds;
  }
  final parsed = DateTime.tryParse(confirmedAtIso);
  if (parsed == null) return kDeliveryCountdownSeconds;

  final confirmed = parsed.isUtc ? parsed.toLocal() : parsed;
  final elapsed = DateTime.now().difference(confirmed).inSeconds;

  // Server/client timezone mismatch can make elapsed negative → huge bogus timer
  if (elapsed < 0) return kDeliveryCountdownSeconds;

  final remaining = kDeliveryCountdownSeconds - elapsed;
  if (remaining > kDeliveryCountdownSeconds) return kDeliveryCountdownSeconds;
  if (remaining < 0) return 0;
  return remaining;
}

/// Glass card with optional gradient border glow
BoxDecoration glassDecoration({
  Color? color,
  double borderRadius = 18,
  Gradient? borderGradient,
  Color? glowColor,
}) {
  return BoxDecoration(
    color: (color ?? AppTheme.bgCard).withValues(alpha: 0.88),
    borderRadius: BorderRadius.circular(borderRadius),
    border: Border.all(
      color: Colors.white.withValues(alpha: borderGradient != null ? 0.12 : 0.07),
      width: 1,
    ),
    boxShadow: [
      if (glowColor != null)
        BoxShadow(
          color: glowColor.withValues(alpha: 0.15),
          blurRadius: 24,
          spreadRadius: -4,
        ),
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.45),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );
}

/// Gradient border wrapper decoration (use with Container + padding child)
Decoration gradientBorderDecoration({
  Gradient gradient = AppTheme.warmGradient,
  double borderRadius = 18,
  double borderWidth = 1.5,
}) {
  return BoxDecoration(
    borderRadius: BorderRadius.circular(borderRadius),
    gradient: gradient,
    boxShadow: [
      BoxShadow(
        color: AppTheme.saffron.withValues(alpha: 0.2),
        blurRadius: 20,
        spreadRadius: -6,
      ),
    ],
  );
}
