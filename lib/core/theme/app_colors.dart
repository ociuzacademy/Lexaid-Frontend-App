import 'package:flutter/material.dart';

/// Brand palette. Only [AppTheme] reads these; widgets use
/// `Theme.of(context).colorScheme` or [StatusColors].
///
/// A calm "public service" look: deep navy + teal accent on cool greys.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF1E3A8A);
  static const Color primaryDeep = Color(0xFF0F1F4D);
  static const Color primarySoft = Color(0xFFE6ECFA);
  static const Color secondary = Color(0xFF0F766E);
  static const Color secondarySoft = Color(0xFFDDF3F0);
  static const Color rating = Color(0xFFF59E0B);

  // Neutrals (light)
  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color field = Color(0xFFF1F4F9);
  static const Color outline = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);

  // Status (light)
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF1D4ED8);
  static const Color infoSoft = Color(0xFFDBEAFE);
  static const Color error = Color(0xFFB91C1C);
  static const Color errorSoft = Color(0xFFFEE2E2);

  // Dark mode
  static const Color darkPrimary = Color(0xFF93B4F5);
  static const Color darkPrimarySoft = Color(0xFF1E2A4A);
  static const Color darkSecondary = Color(0xFF5EC4B6);
  static const Color darkSecondarySoft = Color(0xFF123B37);
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF131B2E);
  static const Color darkField = Color(0xFF1A2338);
  static const Color darkOutline = Color(0xFF263149);
  static const Color darkTextPrimary = Color(0xFFE2E8F0);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkSuccessSoft = Color(0xFF12301F);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkWarningSoft = Color(0xFF3A2A0A);
  static const Color darkInfo = Color(0xFF93C5FD);
  static const Color darkInfoSoft = Color(0xFF172B4D);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkErrorSoft = Color(0xFF3B1414);
}
