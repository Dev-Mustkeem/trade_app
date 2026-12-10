import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/app.dart';
import 'package:trade_app/core/config/app_config.dart';
import 'package:trade_app/core/theme/app_colors.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/core/theme/app_radii.dart';
import 'package:trade_app/core/theme/app_spacing.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/core/theme/app_typography.dart';
import 'package:trade_app/core/theme/trade_semantic_colors.dart';

void main() {
  testWidgets('application starts with the canonical light theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TradeApplication(home: Scaffold(body: SizedBox.shrink())),
    );

    final BuildContext context = tester.element(find.byType(Scaffold));
    final ThemeData theme = Theme.of(context);

    expect(theme.brightness, Brightness.light);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTypography.fontFamily);
    expect(theme.extension<TradeSemanticColors>(), TradeSemanticColors.light);
    expect(find.text(AppConfig.applicationName), findsNothing);
  });

  test('design tokens match the supplied specification', () {
    expect(AppColors.primary, const Color(0xFFB18A3D));
    expect(AppColors.primaryDeep, const Color(0xFF7A590D));
    expect(AppColors.gain, const Color(0xFF006E2D));
    expect(AppColors.loss, const Color(0xFFBF0715));
    expect(AppSpacing.space4, 16);
    expect(AppRadii.medium, 14);
    expect(AppMotion.priceFlash, const Duration(milliseconds: 300));
  });

  test('theme exposes exact typography metrics', () {
    expect(AppTheme.light.textTheme.titleMedium?.fontSize, 16);
    expect(AppTheme.light.textTheme.titleMedium?.fontWeight, FontWeight.w600);
    expect(AppTheme.light.textTheme.bodyMedium?.height, 20 / 14);
    expect(AppTheme.light.textTheme.labelMedium?.letterSpacing, 0.2);
  });
}
