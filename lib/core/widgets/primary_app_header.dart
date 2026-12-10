import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/widgets/app_logo.dart';
import 'package:trade_app/core/widgets/wallet_capsule.dart';

/// Primary header shared by Watchlist, Market, Trade, and Holdings.
class PrimaryAppHeader extends StatelessWidget {
  /// Creates the application header.
  const PrimaryAppHeader({
    required this.title,
    required this.subtitle,
    required this.balancePaise,
    required this.onControlsPressed,
    this.controlsTooltip = 'Feed & Controls',
    super.key,
  });

  /// Active feature title.
  final String title;

  /// Production-facing market-feed subtitle.
  final String subtitle;

  /// Available wallet balance represented as integer paise.
  final int balancePaise;

  /// Callback invoked by the header tune button.
  final VoidCallback? onControlsPressed;

  /// Accessibility label for the tune action.
  final String controlsTooltip;

  /// Builds the fixed-height primary application header.
  ///
  /// [context] supplies inherited theme and accessibility information.
  /// Returns a 62 logical-pixel header matching the supplied mobile screens.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Row(
        children: <Widget>[
          const AppLogo(),
          const SizedBox(width: AppSpacing.space2),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleLarge,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space2),
          WalletCapsule(balancePaise: balancePaise),
          const SizedBox(width: AppSpacing.space2),
          SizedBox.square(
            dimension: 36,
            child: IconButton(
              key: const Key('primary-header-controls'),
              onPressed: onControlsPressed,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: AppColors.background,
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(Icons.tune_rounded, size: 20),
              tooltip: controlsTooltip,
            ),
          ),
        ],
      ),
    );
  }
}
