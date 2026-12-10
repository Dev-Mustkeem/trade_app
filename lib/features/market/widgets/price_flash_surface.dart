import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/features/market/models/market_quote.dart';

/// Briefly changes only surface color when a quote moves up or down.
class PriceFlashSurface extends StatefulWidget {
  /// Creates a flash surface for [quote] around [child].
  const PriceFlashSurface({
    required this.quote,
    required this.enabled,
    required this.decoration,
    required this.child,
    super.key,
  });

  /// Latest quote controlling flash direction and restart sequence.
  final MarketQuote quote;

  /// Whether flash colors may be displayed.
  final bool enabled;

  /// Stable border and radius decoration applied to the surface.
  final BoxDecoration decoration;

  /// Row content rendered without geometry changes.
  final Widget child;

  /// Creates mutable state that owns the flash reset timer.
  ///
  /// Returns a [_PriceFlashSurfaceState].
  @override
  State<PriceFlashSurface> createState() => _PriceFlashSurfaceState();
}

class _PriceFlashSurfaceState extends State<PriceFlashSurface> {
  Timer? _resetTimer;
  Color _surfaceColor = AppColors.background;

  /// Reacts to a new quote sequence without changing row geometry.
  ///
  /// [oldWidget] is the previously rendered surface configuration.
  @override
  void didUpdateWidget(covariant PriceFlashSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && oldWidget.enabled) {
      _resetTimer?.cancel();
      _surfaceColor = AppColors.background;
    }
    if (widget.quote.flashSequence == oldWidget.quote.flashSequence) {
      return;
    }
    _showFlash();
  }

  /// Cancels the reset timer when the row leaves the widget tree.
  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  /// Applies the latest directional surface and schedules its reset.
  void _showFlash() {
    _resetTimer?.cancel();
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!widget.enabled || reduceMotion) {
      setState(() => _surfaceColor = AppColors.background);
      return;
    }

    final Color flashColor = switch (widget.quote.movementDirection) {
      PriceMovement.up => AppColors.gainSurface,
      PriceMovement.down => AppColors.lossSurface,
      PriceMovement.unchanged => AppColors.background,
    };
    if (flashColor == AppColors.background) {
      setState(() => _surfaceColor = AppColors.background);
      return;
    }
    setState(() => _surfaceColor = flashColor);
    _resetTimer = Timer(AppMotion.priceFlash, () {
      if (mounted) {
        setState(() => _surfaceColor = AppColors.background);
      }
    });
  }

  /// Builds the animated color-only surface.
  ///
  /// [context] supplies reduced-motion accessibility preferences.
  /// Returns an animated container with stable dimensions and decoration.
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.priceFlash,
      curve: AppMotion.stateChangeCurve,
      decoration: widget.decoration.copyWith(color: _surfaceColor),
      child: widget.child,
    );
  }
}
