import 'package:flutter/material.dart';
import "../../../utils/color_extensions.dart";

/// Helper extension to convert deprecated `withOpacity` calls to the newer `withValues` method
extension ColorWithValues on Color {
  /// Creates a copy of this color with the given opacity value.
  /// This provides a direct replacement for the deprecated `withOpacity` method.
  /// 
  /// Simply call this on any color: `Colors.black.withAlphaValue(0.5)`
  Color withAlphaValue(double opacity) {
    // Use withValues as the modern replacement for withOpacity
    return withValues(alpha: opacity);
  }
}
