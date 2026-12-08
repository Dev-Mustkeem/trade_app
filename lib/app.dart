import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/config/app_config.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/core/theme/app_theme.dart';

/// Configures the root navigation, locale, and visual theme for 021 Trade.
class TradeApplication extends StatelessWidget {
  /// Creates the root application widget.
  const TradeApplication({super.key});

  /// Builds the GetX-enabled application shell.
  ///
  /// [context] supplies the inherited Flutter configuration.
  /// Returns the root [GetMaterialApp].
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConfig.applicationName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: AppConfig.locale,
      fallbackLocale: AppConfig.locale,
      defaultTransition: Transition.cupertino,
      transitionDuration: AppMotion.surfaceEnter,
      home: const Scaffold(body: SizedBox.shrink()),
    );
  }
}
