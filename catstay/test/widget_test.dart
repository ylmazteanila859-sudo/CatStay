import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catstay/core/theme.dart';

void main() {
  testWidgets('CatStay theme renders widgets with the configured colors',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(
          body: Text('CatStay'),
        ),
      ),
    );

    expect(find.text('CatStay'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('CatStay'))).scaffoldBackgroundColor,
      AppColors.mist,
    );
  });
}
