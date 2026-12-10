import 'package:flutter/material.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/widgets/primary_app_header.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';
import 'package:trade_app/core/widgets/trade_bottom_navigation.dart';

/// Shared responsive frame for the four persistent primary features.
class PrimaryScaffold extends StatelessWidget {
  /// Creates a primary feature scaffold.
  const PrimaryScaffold({
    required this.title,
    required this.subtitle,
    required this.balancePaise,
    required this.selectedIndex,
    required this.onControlsPressed,
    this.controlsTooltip = 'Feed & Controls',
    required this.onDestinationSelected,
    required this.body,
    super.key,
  });

  /// Active feature title displayed in the header.
  final String title;

  /// Production-facing subtitle displayed below the title.
  final String subtitle;

  /// Available wallet balance represented as integer paise.
  final int balancePaise;

  /// Active bottom-navigation index.
  final int selectedIndex;

  /// Callback for the Feed & Controls header action.
  final VoidCallback? onControlsPressed;

  /// Accessibility label for the contextual header action.
  final String controlsTooltip;

  /// Callback for primary destination changes.
  final ValueChanged<int> onDestinationSelected;

  /// Active feature content.
  final Widget body;

  /// Builds a safe-area frame with bounded wide-screen content.
  ///
  /// [context] supplies the platform safe-area information.
  /// Returns the shared header, body, and primary navigation composition.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            ResponsiveContent(
              padding: EdgeInsets.zero,
              child: PrimaryAppHeader(
                title: title,
                subtitle: subtitle,
                balancePaise: balancePaise,
                onControlsPressed: onControlsPressed,
                controlsTooltip: controlsTooltip,
              ),
            ),
            Expanded(
              child: ResponsiveContent(padding: EdgeInsets.zero, child: body),
            ),
            ResponsiveContent(
              padding: EdgeInsets.zero,
              child: TradeBottomNavigation(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
