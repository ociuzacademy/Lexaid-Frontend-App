import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/theme/app_theme.dart';

extension PumpApp on WidgetTester {
  /// Pumps [widget] inside a themed MaterialApp, like the real app.
  Future<void> pumpApp(Widget widget) async {
    await pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: widget,
      ),
    );
  }
}
