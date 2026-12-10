import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trade_app/core/config/app_config.dart';
import 'package:trade_app/core/theme/app_motion.dart';
import 'package:trade_app/core/theme/app_theme.dart';
import 'package:trade_app/features/app_shell/bindings/app_shell_binding.dart';
import 'package:trade_app/features/app_shell/views/app_shell_view.dart';

/// Configures the root navigation, locale, and visual theme for 021 Trade.
class TradeApplication extends StatelessWidget {
  /// Creates the root application widget.
  const TradeApplication({this.home = const AppShellView(), super.key});

  /// Root content displayed by the application.
  ///
  /// Production uses [AppShellView]. Tests may inject isolated content without
  /// initializing feature services that are unrelated to the subject under test.
  final Widget home;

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
      initialBinding: AppShellBinding(),
      home: home,
    );
  }
}
