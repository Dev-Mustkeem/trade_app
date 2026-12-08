import 'dart:ui';

/// Contains application-wide identity and responsive layout configuration.
abstract final class AppConfig {
  /// Visible application name used by the root platform application.
  static const String applicationName = '021 Trade';

  /// Default locale used for Indian currency and date presentation.
  static const Locale locale = Locale('en', 'IN');

  /// Width of the supplied mobile UI references in logical pixels.
  static const double referenceViewportWidth = 390;

  /// Width below which compact layout safeguards are applied.
  static const double compactBreakpoint = 360;

  /// Width at which the application begins using a bounded content column.
  static const double tabletBreakpoint = 600;

  /// Width at which the application is considered a wide display.
  static const double wideBreakpoint = 840;

  /// Maximum width of the primary application content column.
  static const double maxContentWidth = 430;
}
