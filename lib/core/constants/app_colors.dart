import 'package:flutter/material.dart';

class AppColors {
  // Brand Greens (from Phase 1 PDF)
  static const Color primary = Color(0xFF0E6838); // Forest Turf Green
  static const Color primaryDark = Color(0xFF094E27);
  static const Color primaryHeader = Color(0xFF0B5D34); // Curved Header Green
  static const Color primaryLight = Color(0xFFE2F5E9); // Light Mint Tint

  // Electric Neon Lime Accents (from Phase 1 PDF)
  static const Color accentLime = Color(0xFFD4F833);
  static const Color accentLimeLight = Color(0xFFE8FFA6);

  // Backgrounds & Card Surfaces (Light Pitch Theme)
  static const Color background = Color(0xFFF4F8F5); // Soft stadium mint white
  static const Color surface = Colors.white; // Pure white cards
  static const Color cardBg = Colors.white;
  static const Color surfaceLight = Color(0xFFF9FAF9);

  // Status & Slots
  static const Color statusOpenBg = Color(0xFFDCFCE7);
  static const Color statusOpenText = Color(0xFF15803D);
  static const Color statusOpenBorder = Color(0xFF0E6838);

  static const Color statusBookedBg = Color(0xFFF0F3F1);
  static const Color statusBookedText = Color(0xFF6B7280);
  static const Color statusBookedBorder = Color(0xFFD1D5DB);

  static const Color statusBlockedBg = Color(0xFFFEEBEB);
  static const Color statusBlockedText = Color(0xFFDC2626);
  static const Color statusBlockedBorder = Color(0xFFFCA5A5);

  // Peak Slots & Special Badges
  static const Color peakAmber = Color(0xFFD97706);
  static const Color peakAmberLight = Color(0xFFFEF3C7);
  static const Color peakAmberGlow = Color(0x33D97706);
  static const Color femaleFriendlyPink = Color(0xFFEC4899);

  // Typography
  static const Color textPrimary = Color(0xFF111827); // Pitch black
  static const Color textSecondary = Color(0xFF4B5563); // Cool grey
  static const Color textMuted = Color(0xFF9CA3AF); // Muted slate
  static const Color textLight = Colors.white;

  // Borders & Dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF1F3F2);
  static const Color borderDotted = Color(0xFF9CA3AF);

  // Turf Visual Colors
  static const Color turfFieldDark = Color(0xFF0B532C);
  static const Color turfFieldMedium = Color(0xFF13773F);
  static const Color turfFieldLight = Color(0xFF1EA85B);
  static const Color turfLine = Colors.white;
  static const Color turfGlow = Color(0x33CEFF27);

  // Payment Brand Colors
  static const Color bkash = Color(0xFFE2136E);
  static const Color nagad = Color(0xFFF7941D);
  static const Color rocket = Color(0xFF8C3494);

  // Legacy compatibility getters
  static const Color slotAvailableDay = Color(0xFF0E6838);
  static const Color slotAvailableNight = Color(0xFFD97706);
  static const Color slotBooked = Color(0xFFDC2626);
  static const Color slotBookedBg = Color(0xFFF0F3F1);
  static const Color slotBookedBorder = Color(0xFFD1D5DB);
  static const Color primaryGlow = Color(0x220E6838);
}
