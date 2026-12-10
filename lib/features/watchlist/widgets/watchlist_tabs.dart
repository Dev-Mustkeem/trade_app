import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';

/// Horizontally scrollable watchlist selector from the supplied design.
class WatchlistTabs extends StatelessWidget {
  /// Creates tabs for [watchlists] and the currently [selectedId] list.
  const WatchlistTabs({
    required this.watchlists,
    required this.selectedId,
    required this.onSelected,
    super.key,
  });

  /// Watchlists shown in tab order.
  final List<Watchlist> watchlists;

  /// Identifier of the active tab.
  final String? selectedId;

  /// Callback invoked with a selected watchlist identifier.
  final ValueChanged<String> onSelected;

  /// Builds the neutral capsule and its intrinsic-width tabs.
  ///
  /// [context] supplies inherited Material behavior. Returns a horizontally
  /// scrollable selector that retains the reference geometry on compact width.
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Material(
        color: AppColors.surface,
        shape: StadiumBorder(side: BorderSide(color: AppColors.border)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: watchlists
                .map((Watchlist watchlist) {
                  final bool selected = watchlist.id == selectedId;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: watchlist == watchlists.last
                          ? 0
                          : AppSpacing.space1,
                    ),
                    child: Semantics(
                      button: true,
                      selected: selected,
                      child: InkWell(
                        onTap: () => onSelected(watchlist.id),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: AnimatedContainer(
                          duration: AppMotion.stateChange,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space3,
                            vertical: AppSpacing.space1,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.background
                                : Colors.transparent,
                            border: selected
                                ? Border.all(color: AppColors.primary)
                                : null,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                          child: Text(
                            watchlist.name,
                            maxLines: 1,
                            style: AppTypography.labelMedium.copyWith(
                              color: selected
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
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
      ),
    );
  }
}
