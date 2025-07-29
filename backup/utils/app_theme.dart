// lib/utils/app_theme.dart
import 'package:flutter/material.dart';
import 'color_extensions.dart';

/// Centralized theme service to ensure consistent UI across the app
class AppTheme {
  static const Color primaryColor = Color(0xFF1DB954); // Spotify green for vibrance
  static const Color accentColor = Colors.greenAccent;
  static const Color darkBackground = Color(0xFF0A0A0A); // Near black
  static const Color cardBackground = Color(0xFF121212); // Slightly lighter than background
  static const Color surfaceColor = Color(0xFF1E1E1E); // For cards, dialogs, etc.
  
  // Text colors
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textDisabled = Colors.white38;
  
  // Status colors
  static const Color errorColor = Color(0xFFE53935); // Vibrant red
  static const Color successColor = Color(0xFF43A047); // Vibrant green
  static const Color warningColor = Color(0xFFFFB300); // Amber
  static const Color infoColor = Color(0xFF039BE5); // Light blue
  
  // Gradients
  static LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, primaryColor.withAlphaValue(0.7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient onlineGradient = LinearGradient(
    colors: [successColor.withAlphaValue(0.8), successColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient offlineGradient = LinearGradient(
    colors: [Colors.grey.shade800, Colors.grey.shade600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Input decoration
  static InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.white70, size: 22),
      hintStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: Colors.white10,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
    );
  }

  // Button styles
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: Colors.black87,
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );

  static ButtonStyle outlinedButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    side: const BorderSide(color: Colors.white24),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );

  // Card decoration
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardBackground,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white10, width: 0.5),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlphaValue(0.2),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // Main theme data
  static ThemeData themeData = ThemeData.dark().copyWith(
    scaffoldBackgroundColor: darkBackground,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark().copyWith(
      primary: primaryColor,
      secondary: accentColor,
      surface: surfaceColor,
      error: errorColor,
      background: darkBackground,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: surfaceColor,
      elevation: 0,
      centerTitle: true,
    ),
    // Fixed CardTheme
    cardTheme: CardTheme(
      color: cardBackground,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: primaryButtonStyle,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: outlinedButtonStyle,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accentColor,
      ),
    ),
    // Fixed IconTheme
    iconTheme: const IconThemeData(
      color: Colors.white70,
    ),
    // Fixed DialogTheme
    dialogTheme: DialogTheme(
      backgroundColor: surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}
