import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/utils/app_formatters.dart';

/// Displays the available wallet balance in the primary header.
class WalletCapsule extends StatelessWidget {
  /// Creates a wallet capsule for [balancePaise].
  const WalletCapsule({required this.balancePaise, super.key});

  /// Wallet balance represented as integer paise.
  final int balancePaise;

  /// Builds the fixed-height financial-value capsule.
  ///
  /// [context] supplies inherited directionality.
  /// Returns a compact capsule that preserves tabular financial figures.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      constraints: const BoxConstraints(minWidth: 108),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        AppFormatters.currencyFromPaise(balancePaise),
        maxLines: 1,
        overflow: TextOverflow.fade,
        softWrap: false,
        style: AppTypography.financial(
          AppTypography.labelMedium.copyWith(
            color: AppColors.textPrimary,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}
