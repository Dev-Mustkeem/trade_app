import 'package:flutter/animation.dart';

/// Defines purposeful motion durations and curves used by the application.
abstract final class AppMotion {
  /// Duration for button, tab, and selection state changes.
  static const Duration stateChange = Duration(milliseconds: 100);

  /// Duration for gain and loss price-flash transitions.
  static const Duration priceFlash = Duration(milliseconds: 300);

  /// Duration for a surface entering the viewport.
  static const Duration surfaceEnter = Duration(milliseconds: 240);

  /// Duration for a surface leaving the viewport.
  static const Duration surfaceExit = Duration(milliseconds: 160);

  /// Curve for standard state changes and price flashes.
  static const Curve stateChangeCurve = Curves.easeOut;

  /// Curve for entering sheets and modal surfaces.
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// Curve for leaving sheets and modal surfaces.
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);
}
