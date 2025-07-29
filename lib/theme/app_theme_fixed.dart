import 'package:flutter/material.dart';

class AppThemeFixed {
  static const colors = _AppThemeColors();
  
  // Common colors for direct access
  static const Color primaryColor = Color(0xFF00BFA5); // Same as colors.primary
  static const Color backgroundColor = Color(0xFF121212); // Same as colors.background
  static const Color errorColor = Colors.red; // Same as colors.error
  static const Color successColor = Colors.green; // Same as colors.success
  static const Color accentColor = Color(0xFF64FFDA); // Same as colors.secondaryLight
  static const Color darkBackground = Color(0xFF121212); // Same as colors.background
  static const Color textSecondary = Colors.white70; // Same as colors.textSecondary
  
  // Input decoration
  static InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: colors.primary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.secondary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.secondary),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    );
  }
  
  // Card decoration
  static BoxDecoration get cardDecoration {
    return BoxDecoration(
      color: colors.card,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }
  
  // Button style
  static ButtonStyle get primaryButtonStyle {
    return ButtonStyle(
      backgroundColor: MaterialStateProperty.all(colors.primary),
      foregroundColor: MaterialStateProperty.all(Colors.white),
      padding: MaterialStateProperty.all(
        const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      ),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _AppThemeColors {
  const _AppThemeColors();
  
  final primary = const Color(0xFF00BFA5); // teal
  final secondary = const Color(0xFF1DE9B6); // light teal
  final secondaryLight = const Color(0xFF64FFDA); // lighter teal
  final error = Colors.red;
  final success = Colors.green;
  final background = const Color(0xFF121212);
  final card = const Color(0xFF1E1E1E);
  final text = Colors.white;
  final textSecondary = Colors.white70;
  final accentColor = const Color(0xFF64FFDA); // accent color for buttons
  final darkBackground = const Color(0xFF121212); // dark background
}
