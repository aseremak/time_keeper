import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/models/app_info.dart';
import 'package:time_keeper/widgets/app_icon.dart';
import 'dart:typed_data';

void main() {
  group('AppIcon', () {
    testWidgets('should display icon from iconData when available',
        (WidgetTester tester) async {
      // Create a minimal valid 1x1 PNG image
      final iconData = Uint8List.fromList([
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

      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
      );

      final appWithIcon = app.copyWith(iconData: iconData);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppIcon(app: appWithIcon),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(ClipOval), findsOneWidget);
    });

    testWidgets('should display default icon when iconData is null',
        (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      expect(find.byIcon(Icons.apps), findsOneWidget);
      expect(find.byType(Container), findsNWidgets(2)); // Outer + inner container
    });

    testWidgets('should show red border when app is blocked',
        (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
        usageTimeInMinutes: 120,
        limitInMinutes: 60,
        isBlocked: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppIcon),
          matching: find.byType(Container),
        ).first,
      );

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      final border = decoration.border as Border;
      expect(border.top.color, Colors.red);
      expect(border.top.width, 2);
    });

    testWidgets('should not show border when app is not blocked',
        (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
        usageTimeInMinutes: 30,
        limitInMinutes: 60,
        isBlocked: false,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(AppIcon),
          matching: find.byType(Container),
        ).first,
      );

      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNull);
    });

    testWidgets('should use red background color when blocked and no icon',
        (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
        isBlocked: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      final innerContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(ClipOval),
          matching: find.byType(Container),
        ),
      );

      expect(innerContainer.color, Colors.red);
    });

    testWidgets('should use blue background color when not blocked and no icon',
        (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
        isBlocked: false,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      final innerContainer = tester.widget<Container>(
        find.descendant(
          of: find.byType(ClipOval),
          matching: find.byType(Container),
        ),
      );

      expect(innerContainer.color, Colors.blue);
    });

    testWidgets('should have correct size', (WidgetTester tester) async {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Test App',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppIcon(app: app),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.byType(Container).first,
      );

      expect(container.constraints?.maxWidth, 48);
      expect(container.constraints?.maxHeight, 48);
    });
  });
}
