import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/features/market/models/feed_interval.dart';

/// Compact three-option market-feed interval control.
class FeedIntervalControl extends StatelessWidget {
  /// Creates the control with [selected] and [onSelected].
  const FeedIntervalControl({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Active feed interval.
  final FeedInterval selected;

  /// Callback invoked when a different interval is selected.
  final ValueChanged<FeedInterval> onSelected;

  /// Builds the exact compact segmented control from the Market reference.
  ///
  /// [context] supplies inherited text direction and semantics.
  /// Returns three equal-width interval targets in a neutral capsule.
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: Container(
        width: 176,
        height: 38,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Row(
          children: FeedInterval.values
              .map((FeedInterval interval) {
                final bool isSelected = interval == selected;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    label: '${interval.label} market feed',
                    child: InkWell(
                      onTap: () => onSelected(interval),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      child: AnimatedContainer(
                        duration: AppMotion.stateChange,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.background
                              : Colors.transparent,
                          border: isSelected
                              ? Border.all(color: AppColors.primary)
                              : null,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                        ),
                        child: Text(
                          interval.label,
                          style: AppTypography.labelMedium.copyWith(
                            color: isSelected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
      ),
    );
  }
}
