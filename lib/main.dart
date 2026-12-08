import 'package:flutter/material.dart';
import 'package:trade_app/app.dart';

/// Initializes Flutter and starts the 021 Trade application.
///
/// Returns a future that completes after the root widget is attached. Any
/// future startup service failure will propagate to the platform error handler.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TradeApplication());
}
