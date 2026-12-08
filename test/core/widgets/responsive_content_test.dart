import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/config/app_config.dart';
import 'package:trade_app/core/widgets/responsive_content.dart';

void main() {
  const Key contentKey = Key('responsive-content-child');

  testWidgets('uses available width on compact screens', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 320,
            child: ResponsiveContent(
              padding: EdgeInsets.zero,
              child: SizedBox(key: contentKey),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(contentKey)).width, 320);
  });

  testWidgets('bounds and centers content on large screens', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 700,
            child: ResponsiveContent(
              padding: EdgeInsets.zero,
              child: SizedBox(key: contentKey),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(contentKey)).width,
      AppConfig.maxContentWidth,
    );
    expect(tester.getTopLeft(find.byKey(contentKey)).dx, (700 - 430) / 2);
  });
}
