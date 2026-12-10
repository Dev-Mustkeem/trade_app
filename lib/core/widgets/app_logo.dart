import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_typography.dart';

/// Displays the compact 021 brand mark used in primary screen headers.
class AppLogo extends StatelessWidget {
  /// Creates the fixed-size 021 brand mark.
  const AppLogo({super.key});

  /// Builds the bordered, brand-tinted logo tile.
  ///
  /// [context] supplies the inherited text direction.
  /// Returns the exact 33 logical-pixel header logo.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        border: Border.all(color: AppColors.primary),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '021',
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.primaryDeep,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
