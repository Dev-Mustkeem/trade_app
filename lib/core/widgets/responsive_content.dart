import 'package:flutter/material.dart';
import 'package:trade_app/core/config/app_config.dart';
import 'package:trade_app/core/theme/app_spacing.dart';

/// Constrains application content without changing the mobile component design.
class ResponsiveContent extends StatelessWidget {
  /// Creates a centered responsive content column.
  ///
  /// [child] is the feature content. [padding] defaults to the design-system
  /// page gutter and can be replaced by screens that own their outer spacing.
  const ResponsiveContent({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
    super.key,
  });

  /// Content rendered inside the responsive column.
  final Widget child;

  /// Insets applied inside the bounded content width.
  final EdgeInsetsGeometry padding;

  /// Builds a full-width mobile layout and a bounded centered wide layout.
  ///
  /// [context] supplies inherited layout and theme information.
  /// Returns the constrained content widget tree.
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConfig.maxContentWidth),
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
