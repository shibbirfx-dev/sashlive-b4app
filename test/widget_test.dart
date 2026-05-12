import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sashlive/core/theme/app_colors.dart';

void main() {
  testWidgets('smoke — basic scaffold renders with app palette', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorSchemeSeed: AppColors.primary,
          useMaterial3: true,
          brightness: Brightness.dark,
        ),
        home: const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: Text('SashLive'),
          ),
        ),
      ),
    );

    expect(find.text('SashLive'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
