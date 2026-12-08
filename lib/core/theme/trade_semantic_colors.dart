import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';

/// Supplies market-specific semantic colors through the active Flutter theme.
@immutable
class TradeSemanticColors extends ThemeExtension<TradeSemanticColors> {
  /// Creates a complete immutable set of market semantic colors.
  ///
  /// All parameters are required so a theme cannot silently omit an essential
  /// market state color.
  const TradeSemanticColors({
    required this.gain,
    required this.onGain,
    required this.gainSurface,
    required this.onGainSurface,
    required this.loss,
    required this.onLoss,
    required this.lossSurface,
    required this.onLossSurface,
  });

  /// Default light-mode market semantic palette.
  static const TradeSemanticColors light = TradeSemanticColors(
    gain: AppColors.gain,
    onGain: AppColors.onGain,
    gainSurface: AppColors.gainSurface,
    onGainSurface: AppColors.onGainSurface,
    loss: AppColors.loss,
    onLoss: AppColors.onLoss,
    lossSurface: AppColors.lossSurface,
    onLossSurface: AppColors.onLossSurface,
  );

  /// Positive market movement color.
  final Color gain;

  /// Content color displayed on a positive movement fill.
  final Color onGain;

  /// Positive price-flash surface color.
  final Color gainSurface;

  /// Content color displayed on a positive price-flash surface.
  final Color onGainSurface;

  /// Negative market movement color.
  final Color loss;

  /// Content color displayed on a negative movement fill.
  final Color onLoss;

  /// Negative price-flash surface color.
  final Color lossSurface;

  /// Content color displayed on a negative price-flash surface.
  final Color onLossSurface;

  /// Returns a copy with the supplied semantic color replacements.
  ///
  /// Omitted parameters retain their existing values.
  @override
  TradeSemanticColors copyWith({
    Color? gain,
    Color? onGain,
    Color? gainSurface,
    Color? onGainSurface,
    Color? loss,
    Color? onLoss,
    Color? lossSurface,
    Color? onLossSurface,
  }) {
    return TradeSemanticColors(
      gain: gain ?? this.gain,
      onGain: onGain ?? this.onGain,
      gainSurface: gainSurface ?? this.gainSurface,
      onGainSurface: onGainSurface ?? this.onGainSurface,
      loss: loss ?? this.loss,
      onLoss: onLoss ?? this.onLoss,
      lossSurface: lossSurface ?? this.lossSurface,
      onLossSurface: onLossSurface ?? this.onLossSurface,
    );
  }

  /// Interpolates between this palette and [other] by [t].
  ///
  /// Returns this palette unchanged when [other] is incompatible.
  @override
  TradeSemanticColors lerp(
    covariant ThemeExtension<TradeSemanticColors>? other,
    double t,
  ) {
    if (other is! TradeSemanticColors) {
      return this;
    }

    return TradeSemanticColors(
      gain: Color.lerp(gain, other.gain, t)!,
      onGain: Color.lerp(onGain, other.onGain, t)!,
      gainSurface: Color.lerp(gainSurface, other.gainSurface, t)!,
      onGainSurface: Color.lerp(onGainSurface, other.onGainSurface, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      onLoss: Color.lerp(onLoss, other.onLoss, t)!,
      lossSurface: Color.lerp(lossSurface, other.lossSurface, t)!,
      onLossSurface: Color.lerp(onLossSurface, other.onLossSurface, t)!,
    );
  }
}

/// Provides convenient access to market semantic colors from a build context.
extension TradeSemanticColorsContext on BuildContext {
  /// Returns the active market semantic palette.
  ///
  /// Throws a [StateError] when the application theme omits the required
  /// [TradeSemanticColors] extension.
  TradeSemanticColors get tradeColors {
    final TradeSemanticColors? colors = Theme.of(
      this,
    ).extension<TradeSemanticColors>();
    if (colors == null) {
      throw StateError('TradeSemanticColors is not registered in ThemeData.');
    }
    return colors;
  }
}
