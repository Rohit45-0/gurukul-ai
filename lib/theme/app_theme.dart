import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Brand Palette ──────────────────────────────────────────
  static const Color primary700 = Color(0xFF1F4E79);
  static const Color primary500 = Color(0xFF2D6EA3);
  static const Color primaryContainer = Color(0xFFDBEAFE);
  static const Color onPrimaryContainer = Color(0xFF1F4E79);

  static const Color accent500 = Color(0xFF0F8B8D);
  static const Color accentContainer = Color(0xFFCCF2F3);
  static const Color onAccentContainer = Color(0xFF0A5C5E);

  static const Color success = Color(0xFF2E8B57);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color onSuccessContainer = Color(0xFF1A5C38);

  static const Color warning = Color(0xFFD8891C);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF7C4A00);

  static const Color danger = Color(0xFFC44536);
  static const Color dangerContainer = Color(0xFFFEE2E2);
  static const Color onDangerContainer = Color(0xFF7F1D1D);

  static const Color bgColor = Color(0xFFF7F4EE);
  static const Color surfaceColor = Color(0xFFFFFDF9);
  static const Color surfaceVariantColor = Color(0xFFF0ECE3);
  static const Color textColor = Color(0xFF1D2733);
  static const Color mutedColor = Color(0xFF65758B);
  static const Color outlineColor = Color(0xFFCBC8BF);

  // ── Light Theme ───────────────────────────────────────────
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primary700,
        onPrimary: Colors.white,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: accent500,
        onSecondary: Colors.white,
        secondaryContainer: accentContainer,
        onSecondaryContainer: onAccentContainer,
        tertiary: success,
        onTertiary: Colors.white,
        tertiaryContainer: successContainer,
        onTertiaryContainer: onSuccessContainer,
        error: danger,
        onError: Colors.white,
        errorContainer: dangerContainer,
        onErrorContainer: onDangerContainer,
        surface: surfaceColor,
        onSurface: textColor,
        surfaceContainerHighest: surfaceVariantColor,
        onSurfaceVariant: mutedColor,
        outline: outlineColor,
        outlineVariant: Color(0xFFE5E1D8),
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: Color(0xFF1D2733),
        onInverseSurface: Color(0xFFF7F4EE),
        inversePrimary: Color(0xFF93C5FD),
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: bgColor,
      textTheme: _buildTextTheme(base.textTheme),
      appBarTheme: AppBarThemeData(
        backgroundColor: surfaceColor,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 3,
        surfaceTintColor: primary700,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceVariantColor,
        selectedColor: primaryContainer,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        side: BorderSide.none,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surfaceVariantColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary700, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 2),
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: mutedColor,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: mutedColor),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: primary700, size: 22);
          }
          return const IconThemeData(color: mutedColor, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primary700,
            );
          }
          return GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: mutedColor,
          );
        }),
        elevation: 3,
        shadowColor: Colors.black.withAlpha(20),
        height: 72,
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE5E1D8),
        thickness: 1,
        space: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary700,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary700,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary700,
          side: const BorderSide(color: primary700, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ── Dark Theme ────────────────────────────────────────────
  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF93C5FD),
        onPrimary: Color(0xFF1F4E79),
        primaryContainer: Color(0xFF1E3A5F),
        onPrimaryContainer: Color(0xFFDBEAFE),
        secondary: Color(0xFF4DD0D2),
        onSecondary: Color(0xFF0A5C5E),
        secondaryContainer: Color(0xFF0A4A4B),
        onSecondaryContainer: Color(0xFFCCF2F3),
        surface: Color(0xFF1C1B1F),
        onSurface: Color(0xFFE6E1E5),
        surfaceContainerHighest: Color(0xFF2B2A2E),
        onSurfaceVariant: Color(0xFFCAC4D0),
        error: Color(0xFFE57373),
        onError: Color(0xFF7F1D1D),
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFF141318),
      textTheme: _buildDarkTextTheme(base.textTheme),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF1C1B1F),
        indicatorColor: const Color(0xFF1E3A5F),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Color(0xFF93C5FD), size: 22);
          }
          return const IconThemeData(color: Color(0xFFCAC4D0), size: 22);
        }),
        height: 72,
      ),
    );
  }

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.manrope(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      displayMedium: GoogleFonts.manrope(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      displaySmall: GoogleFonts.manrope(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineLarge: GoogleFonts.manrope(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineMedium: GoogleFonts.manrope(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineSmall: GoogleFonts.manrope(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleLarge: GoogleFonts.manrope(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleSmall: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textColor,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedColor,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: mutedColor,
        letterSpacing: 0.3,
      ),
    );
  }

  static TextTheme _buildDarkTextTheme(TextTheme base) {
    return base.copyWith(
      headlineSmall: GoogleFonts.manrope(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: const Color(0xFFE6E1E5),
      ),
      titleLarge: GoogleFonts.manrope(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE6E1E5),
      ),
      titleMedium: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE6E1E5),
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFE6E1E5),
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: const Color(0xFFCAC4D0),
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: const Color(0xFF938F99),
      ),
    );
  }

  // ── Semantic Color Helpers ────────────────────────────────
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
      case 'submitted':
      case 'marked':
      case 'paid':
        return success;
      case 'absent':
      case 'overdue':
      case 'rejected':
        return danger;
      case 'pending':
      case 'due':
      case 'low':
        return warning;
      default:
        return mutedColor;
    }
  }

  static Color statusContainerColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
      case 'submitted':
      case 'marked':
      case 'paid':
        return successContainer;
      case 'absent':
      case 'overdue':
      case 'rejected':
        return dangerContainer;
      case 'pending':
      case 'due':
      case 'low':
        return warningContainer;
      default:
        return surfaceVariantColor;
    }
  }
}
