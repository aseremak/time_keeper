// TimeKeeper App Tests
//
// This file contains basic smoke tests for the TimeKeeper application.
// More detailed tests can be found in:
// - test/models/app_info_test.dart - Tests for AppInfo model
// - test/services/app_monitor_service_test.dart - Tests for AppMonitorService
// - test/widgets/app_icon_test.dart - Tests for AppIcon widget
// - test/widgets/limit_dialog_test.dart - Tests for LimitDialog widget
// - test/widgets/pin_dialog_test.dart - Tests for PinDialog widget
// - test/screens/home_screen_test.dart - Tests for HomeScreen widget

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App starts and displays HomeScreen', (WidgetTester tester) async {
    // Mock MethodChannel for permissions
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.timeKeeper.time_keeper/app_monitor'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'hasUsageStatsPermission':
          case 'hasAccessibilityPermission':
          case 'hasOverlayPermission':
            return false;
          default:
            return null;
        }
      },
    );

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the app bar shows correct title
    expect(find.text('Time Keeper'), findsOneWidget);

    // Verify that permissions screen is shown
    expect(find.text('Wymagane uprawnienia'), findsOneWidget);
  });
}
