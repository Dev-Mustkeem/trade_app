import 'package:flutter/material.dart';

/// Defines the immutable 021 Trade color palette from the design system.
abstract final class AppColors {
  /// Primary application background.
  static const Color background = Color(0xFFFFFFFF);

  /// Content displayed on the primary background.
  static const Color onBackground = Color(0xFF333238);

  /// Secondary neutral surface.
  static const Color surface = Color(0xFFF4F4F5);

  /// Content displayed on secondary neutral surfaces.
  static const Color onSurface = Color(0xFF333238);

  /// Elevated surface color.
  static const Color surfaceElevated = Color(0xFFFFFFFF);

  /// Content displayed on elevated surfaces.
  static const Color onSurfaceElevated = Color(0xFF333238);

  /// Champagne-gold brand accent.
  static const Color primary = Color(0xFFB18A3D);

  /// Content displayed on the brand accent.
  static const Color onPrimary = Color(0xFF271900);

  /// Deep gold used for active states and primary emphasis.
  static const Color primaryDeep = Color(0xFF7A590D);

  /// Content displayed on deep-gold surfaces.
  static const Color onPrimaryDeep = Color(0xFFFFFFFF);

  /// Light brand accent.
  static const Color primaryLight = Color(0xFFD1B66F);

  /// Soft brand accent.
  static const Color primarySoft = Color(0xFFE8D18B);

  /// Subtle brand-tinted surface.
  static const Color primaryTint = Color(0xFFFFEFD7);

  /// Content displayed on brand-tinted surfaces.
  static const Color onPrimaryTint = Color(0xFF271900);

  /// Primary text color.
  static const Color textPrimary = Color(0xFF333238);

  /// Secondary text color.
  static const Color textSecondary = Color(0xFF68676D);

  /// Muted text and icon color.
  static const Color textMuted = Color(0xFF929198);

  /// Standard component border.
  static const Color border = Color(0xFFD9D9DE);

  /// Subtle internal divider.
  static const Color borderSubtle = Color(0xFFE5E1E9);

  /// Positive market movement.
  static const Color gain = Color(0xFF006E2D);

  /// Content displayed on positive movement fills.
  static const Color onGain = Color(0xFFFFFFFF);

  /// Positive price-flash surface.
  static const Color gainSurface = Color(0xFFF6FFF1);

  /// Content displayed on positive price-flash surfaces.
  static const Color onGainSurface = Color(0xFF003914);

  /// Negative market movement.
  static const Color loss = Color(0xFFBF0715);

  /// Content displayed on negative movement fills.
  static const Color onLoss = Color(0xFFFFFFFF);

  /// Negative price-flash surface.
  static const Color lossSurface = Color(0xFFFFEDEA);

  /// Content displayed on negative price-flash surfaces.
  static const Color onLossSurface = Color(0xFF410002);
}
