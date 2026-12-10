import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';

/// Empty-state action card for a watchlist with no stocks.
class WatchlistEmptyState extends StatelessWidget {
  /// Creates an empty state for [watchlistName].
  const WatchlistEmptyState({
    required this.watchlistName,
    required this.onAddStocks,
    super.key,
  });

  /// Name interpolated into the empty-state title.
  final String watchlistName;

  /// Callback that requests the Add Stocks screen.
  final VoidCallback onAddStocks;

  /// Builds the exact neutral action card from the supplied reference.
  ///
  /// [context] supplies inherited Material behavior. Returns a centered icon,
  /// explanation, and primary action without imposing page-level padding.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.bookmark_add_outlined,
            size: 28,
            color: AppColors.primaryDeep,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            'No stocks in $watchlistName',
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium,
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            'Select from the 10 supported NSE stocks to start tracking live prices.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          FilledButton(
            onPressed: onAddStocks,
            style: FilledButton.styleFrom(
              foregroundColor: AppColors.onPrimaryDeep,
              backgroundColor: AppColors.primaryDeep,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space6,
                vertical: AppSpacing.space2,
              ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTypography.labelLarge,
            ),
            child: const Text('Add Stocks'),
          ),
        ],
      ),
    );
  }
}
