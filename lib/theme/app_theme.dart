import 'package:flutter/material.dart';

class AppTheme {
  // Colors - Dark Theme
  static const Color primaryColor = Color(0xFF3B82F6);
  static const Color secondaryColor = Color(0xFF10B981);
  static const Color darkBackgroundColor = Color(0xFF1A1A1A);
  static const Color darkSurfaceColor = Color(0xFF374151);
  static const Color darkCardColor = Color(0xFF4B5563);
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  // Colors - Light Theme
  static const Color lightBackgroundColor = Color(0xFFF8FAFC);
  static const Color lightSurfaceColor = Color(0xFFFFFFFF);
  static const Color lightCardColor = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF1E293B);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Common Colors
  static const Color errorColor = Color(0xFFEF4444);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color successColor = Color(0xFF10B981);

  // Get theme-aware colors
  static Color backgroundColor(bool isDark) =>
      isDark ? darkBackgroundColor : lightBackgroundColor;
  static Color surfaceColor(bool isDark) =>
      isDark ? darkSurfaceColor : lightSurfaceColor;
  static Color cardColor(bool isDark) =>
      isDark ? darkCardColor : lightCardColor;
  static Color textPrimary(bool isDark) =>
      isDark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool isDark) =>
      isDark ? darkTextSecondary : lightTextSecondary;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryColor, Color(0xFF1E40AF)],
  );

  static LinearGradient backgroundGradient(bool isDark) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors:
        isDark
            ? [Color(0xFF1E1E1E), Color(0xFF2C2C2C)]
            : [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
  );

  // Text Styles
  static TextStyle headingLarge(double screenWidth, bool isDark) => TextStyle(
    fontSize: screenWidth * 0.08,
    fontWeight: FontWeight.bold,
    color: textPrimary(isDark),
    letterSpacing: -0.5,
  );

  static TextStyle headingMedium(double screenWidth, bool isDark) => TextStyle(
    fontSize: screenWidth * 0.06,
    fontWeight: FontWeight.bold,
    color: textPrimary(isDark),
  );

  static TextStyle headingSmall(double screenWidth, bool isDark) => TextStyle(
    fontSize: screenWidth * 0.05,
    fontWeight: FontWeight.w600,
    color: textPrimary(isDark),
  );

  static TextStyle bodyLarge(double screenWidth, bool isDark) => TextStyle(
    fontSize: screenWidth * 0.04,
    color: textPrimary(isDark),
    height: 1.4,
  );

  static TextStyle bodyMedium(double screenWidth, bool isDark) => TextStyle(
    fontSize: screenWidth * 0.035,
    color: textSecondary(isDark),
    height: 1.4,
  );

  static TextStyle bodySmall(double screenWidth, bool isDark) =>
      TextStyle(fontSize: screenWidth * 0.03, color: textSecondary(isDark));

  // Button Styles
  static ButtonStyle primaryButtonStyle(double screenHeight, bool isDark) =>
      ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: textPrimary(isDark),
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      );

  static ButtonStyle secondaryButtonStyle(double screenHeight, bool isDark) =>
      ElevatedButton.styleFrom(
        backgroundColor: secondaryColor,
        foregroundColor: textPrimary(isDark),
        padding: EdgeInsets.symmetric(vertical: screenHeight * 0.018),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      );

  // Input Decoration
  static InputDecoration inputDecoration({
    required String hintText,
    required bool hasFocus,
    required bool isDark,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(color: textSecondary(isDark), fontSize: 16),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    border: InputBorder.none,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  );

  // Container Decorations
  static BoxDecoration cardDecoration(bool isDark) => BoxDecoration(
    color: surfaceColor(isDark),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: cardColor(isDark)),
  );

  static BoxDecoration inputDecoration2({
    required bool hasFocus,
    required bool isDark,
  }) => BoxDecoration(
    color: surfaceColor(isDark),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: hasFocus ? primaryColor : cardColor(isDark),
      width: 1,
    ),
  );

  // Spacing
  static double spacing(double screenHeight, double factor) =>
      screenHeight * factor;
  static double horizontalPadding(double screenWidth) => screenWidth * 0.06;
  static double verticalPadding(double screenHeight) => screenHeight * 0.02;
}
