import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';
import 'package:trade_app/features/watchlist/controllers/manage_watchlists_controller.dart';
import 'package:trade_app/features/watchlist/models/watchlist.dart';

/// Routed screen for creating, renaming, and deleting local watchlists.
class ManageWatchlistsView extends GetView<ManageWatchlistsController> {
  /// Creates the route-scoped Manage Watchlists screen.
  const ManageWatchlistsView({super.key});

  /// Builds the contextual header, create form, and saved-watchlist collection.
  ///
  /// [context] supplies safe-area and Material configuration. Returns the
  /// complete Manage Watchlists task screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveContent(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              _ManageHeader(controller: controller),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space4,
                    AppSpacing.space4,
                    AppSpacing.space4,
                    AppSpacing.space8,
                  ),
                  child: Column(
                    children: <Widget>[
                      _CreateWatchlistCard(controller: controller),
                      const SizedBox(height: AppSpacing.space6),
                      _SavedWatchlistsSection(controller: controller),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Contextual Manage Watchlists header.
class _ManageHeader extends StatelessWidget {
  /// Creates the header using reactive list counts from [controller].
  const _ManageHeader({required this.controller});

  /// Manage screen state coordinator.
  final ManageWatchlistsController controller;

  /// Builds the back action, title, and pluralized list count.
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          SizedBox.square(
            dimension: 36,
            child: IconButton(
              onPressed: Get.back<void>,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                backgroundColor: AppColors.background,
                side: const BorderSide(color: AppColors.border),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              tooltip: 'Back to Watchlist',
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          const Expanded(
            child: Text(
              'Manage Watchlists',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleLarge,
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Obx(() {
            final int count = controller.watchlists.length;
            return Text(
              '$count ${count == 1 ? 'List' : 'Lists'}',
              style: AppTypography.financial(
                AppTypography.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Outlined create-watchlist form card.
class _CreateWatchlistCard extends StatelessWidget {
  /// Creates the form using [controller].
  const _CreateWatchlistCard({required this.controller});

  /// Manage screen state coordinator.
  final ManageWatchlistsController controller;

  /// Builds the title, bounded text input, primary action, and error copy.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Create Watchlist', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.space3),
          Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    controller: controller.createNameController,
                    maxLength: 24,
                    onSubmitted: (_) => controller.createWatchlist(),
                    style: AppTypography.bodyMedium,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'e.g. Momentum Picks',
                      hintStyle: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space3,
                        vertical: AppSpacing.space2,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              FilledButton(
                onPressed: controller.createWatchlist,
                style: FilledButton.styleFrom(
                  foregroundColor: AppColors.onPrimaryDeep,
                  backgroundColor: AppColors.primaryDeep,
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space4,
                    vertical: AppSpacing.space2,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: AppTypography.labelLarge,
                ),
                child: const Text('Create'),
              ),
            ],
          ),
          Obx(() {
            final String? error = controller.errorMessage;
            if (error == null) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space2),
              child: Text(
                error,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.loss,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Saved watchlist heading, rows, empty state, and safety note.
class _SavedWatchlistsSection extends StatelessWidget {
  /// Creates the section using [controller].
  const _SavedWatchlistsSection({required this.controller});

  /// Manage screen state coordinator.
  final ManageWatchlistsController controller;

  /// Builds the reactive persisted collection.
  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1),
          child: Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  'Saved Watchlists',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleMedium,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                'Stored locally',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Obx(() {
          final List<Watchlist> watchlists = controller.watchlists;
          final String? editingId = controller.editingId;
          if (watchlists.isEmpty) {
            return const _NoWatchlistsCard();
          }
          return Column(
            children: List<Widget>.generate(watchlists.length, (int index) {
              final Watchlist watchlist = watchlists[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == watchlists.length - 1
                      ? 0
                      : AppSpacing.space2,
                ),
                child: _WatchlistManagementRow(
                  watchlist: watchlist,
                  controller: controller,
                  editing: editingId == watchlist.id,
                ),
              );
            }),
          );
        }),
        const SizedBox(height: AppSpacing.space3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1),
          child: Text(
            'Deleting a watchlist removes the list only; your holdings and order history are unaffected.',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
    );
  }
}

/// One saved-watchlist row with inline rename and delete actions.
class _WatchlistManagementRow extends StatelessWidget {
  /// Creates a row for [watchlist].
  const _WatchlistManagementRow({
    required this.watchlist,
    required this.controller,
    required this.editing,
  });

  /// Watchlist represented by this row.
  final Watchlist watchlist;

  /// Manage screen state coordinator.
  final ManageWatchlistsController controller;

  /// Whether this row currently displays its inline rename field.
  final bool editing;

  /// Builds the reference row or its compact inline rename state.
  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('manage-watchlist-${watchlist.id}'),
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.medium),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: editing
                ? SizedBox(
                    height: 36,
                    child: TextField(
                      controller: controller.renameController,
                      focusNode: controller.renameFocusNode,
                      maxLength: 24,
                      onSubmitted: (_) => controller.confirmRename(),
                      style: AppTypography.bodyMedium,
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space3,
                          vertical: AppSpacing.space2,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.small),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.small),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        watchlist.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                      Text(
                        '${watchlist.stockSymbols.length} stocks',
                        style: AppTypography.financial(
                          AppTypography.labelMedium.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: AppSpacing.space3),
          if (editing) ...<Widget>[
            _CircularActionButton(
              tooltip: 'Save ${watchlist.name}',
              icon: Icons.check_rounded,
              color: AppColors.gain,
              onPressed: controller.confirmRename,
            ),
            const SizedBox(width: AppSpacing.space2),
            _CircularActionButton(
              tooltip: 'Cancel rename',
              icon: Icons.close_rounded,
              color: AppColors.textSecondary,
              onPressed: controller.cancelRename,
            ),
          ] else ...<Widget>[
            _CircularActionButton(
              tooltip: 'Rename ${watchlist.name}',
              icon: Icons.edit_rounded,
              color: AppColors.textPrimary,
              onPressed: () => controller.beginRename(watchlist),
            ),
            const SizedBox(width: AppSpacing.space2),
            _CircularActionButton(
              tooltip: 'Delete ${watchlist.name}',
              icon: Icons.delete_outline_rounded,
              color: AppColors.loss,
              onPressed: () => controller.deleteWatchlist(watchlist),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shared 36-pixel row action matching the supplied circular icon buttons.
class _CircularActionButton extends StatelessWidget {
  /// Creates an action with [tooltip], [icon], [color], and [onPressed].
  const _CircularActionButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  /// Accessibility label displayed on long press.
  final String tooltip;

  /// Material icon glyph.
  final IconData icon;

  /// Foreground icon color.
  final Color color;

  /// Callback invoked by the action.
  final VoidCallback onPressed;

  /// Builds the circular neutral-surface icon button.
  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 36,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        style: IconButton.styleFrom(
          foregroundColor: color,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
        ),
        icon: Icon(icon, size: 18),
      ),
    );
  }
}

/// Empty state shown when the final watchlist is deleted.
class _NoWatchlistsCard extends StatelessWidget {
  /// Creates the saved-watchlist empty state.
  const _NoWatchlistsCard();

  /// Builds the neutral reference action card.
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
        children: <Widget>[
          const Text('No watchlists yet', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.space1),
          Text(
            'Create a watchlist above to organize stocks.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
