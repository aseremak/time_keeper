import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeScreen', () {
    late List<MethodCall> methodCalls;

    setUp(() {
      methodCalls = [];
      SharedPreferences.setMockInitialValues({});

      // Mock MethodChannel
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.timeKeeper.time_keeper/app_monitor'),
        (MethodCall methodCall) async {
          methodCalls.add(methodCall);

          switch (methodCall.method) {
            case 'hasUsageStatsPermission':
              return false;
            case 'hasAccessibilityPermission':
              return false;
            case 'hasOverlayPermission':
              return false;
            case 'requestUsageStatsPermission':
              return null;
            case 'requestAccessibilityPermission':
              return null;
            case 'requestOverlayPermission':
              return null;
            default:
              return null;
          }
        },
      );
    });

    tearDown(() {
      methodCalls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.timeKeeper.time_keeper/app_monitor'),
        null,
      );
    });

    testWidgets('should display app bar with title',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      expect(find.text('Time Keeper'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('should display refresh button in app bar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('should show permissions screen when permissions not granted',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Wymagane uprawnienia'), findsOneWidget);
      expect(find.text('Statystyki użycia'), findsOneWidget);
      expect(find.text('Dostępność'), findsOneWidget);
      expect(find.text('Wyświetlanie na wierzchu'), findsOneWidget);
    });

    testWidgets('should display permission request buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Do monitorowania czasu używania aplikacji'),
          findsOneWidget);
      expect(find.text('Do wykrywania aktywnej aplikacji'), findsOneWidget);
      expect(find.text('Do blokowania aplikacji'), findsOneWidget);
    });

    testWidgets('should have check permissions button',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Sprawdź uprawnienia ponownie'), findsOneWidget);
    });

    testWidgets('should call requestUsageStatsPermission when button is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Statystyki użycia'));
      await tester.pump();

      expect(
        methodCalls.any((call) => call.method == 'requestUsageStatsPermission'),
        true,
      );
    });

    testWidgets('should call requestAccessibilityPermission when button is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Dostępność'));
      await tester.pump();

      expect(
        methodCalls
            .any((call) => call.method == 'requestAccessibilityPermission'),
        true,
      );
    });

    testWidgets('should call requestOverlayPermission when button is tapped',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Wyświetlanie na wierzchu'));
      await tester.pump();

      expect(
        methodCalls.any((call) => call.method == 'requestOverlayPermission'),
        true,
      );
    });

    testWidgets('should check permissions on startup',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify that permission methods were called
      expect(
        methodCalls.any((call) => call.method == 'hasUsageStatsPermission'),
        true,
      );
      expect(
        methodCalls.any((call) => call.method == 'hasAccessibilityPermission'),
        true,
      );
      expect(
        methodCalls.any((call) => call.method == 'hasOverlayPermission'),
        true,
      );
    });

    testWidgets('should refresh disabled when no permissions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Find the IconButton that contains the refresh icon
      final iconButtonFinder = find.ancestor(
        of: find.byIcon(Icons.refresh),
        matching: find.byType(IconButton),
      );

      final refreshButton = tester.widget<IconButton>(iconButtonFinder);

      expect(refreshButton.onPressed, isNull);
    });

    testWidgets('should display app list when permissions granted',
        (WidgetTester tester) async {
      // Mock all permissions granted
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.timeKeeper.time_keeper/app_monitor'),
        (MethodCall methodCall) async {
          switch (methodCall.method) {
            case 'hasUsageStatsPermission':
              return true;
            case 'hasAccessibilityPermission':
              return true;
            case 'hasOverlayPermission':
              return true;
            case 'getInstalledApps':
              return [
                {
                  'packageName': 'com.example.app1',
                  'appName': 'App 1',
                },
              ];
            case 'getTodayUsageStats':
              return {
                'com.example.app1': 60,
              };
            case 'getAppIcon':
              // Return a valid 1x1 PNG image
              return Uint8List.fromList([
                0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
                0x00, 0x00, 0x00, 0x0D, // IHDR chunk length
                0x49, 0x48, 0x44, 0x52, // IHDR
                0x00, 0x00, 0x00, 0x01, // width = 1
                0x00, 0x00, 0x00, 0x01, // height = 1
                0x08, 0x02, 0x00, 0x00, 0x00, // bit depth, color type, etc.
                0x90, 0x77, 0x53, 0xDE, // CRC
                0x00, 0x00, 0x00, 0x0C, // IDAT chunk length
                0x49, 0x44, 0x41, 0x54, // IDAT
                0x08, 0xD7, 0x63, 0xF8, 0xCF, 0xC0, 0x00, 0x00,
                0x03, 0x01, 0x01, 0x00,
                0x18, 0xDD, 0x8D, 0xB4, // CRC
                0x00, 0x00, 0x00, 0x00, // IEND chunk length
                0x49, 0x45, 0x4E, 0x44, // IEND
                0xAE, 0x42, 0x60, 0x82, // CRC
              ]);
            case 'startMonitoring':
              return null;
            default:
              return null;
          }
        },
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should display security icon in permissions screen',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.security), findsOneWidget);
    });
  });
}
