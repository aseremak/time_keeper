import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/models/app_info.dart';
import 'dart:typed_data';

void main() {
  group('AppInfo', () {
    test('should create AppInfo with required fields', () {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
      );

      expect(app.packageName, 'com.example.app');
      expect(app.appName, 'Example App');
      expect(app.usageTimeInMinutes, 0);
      expect(app.limitInMinutes, null);
      expect(app.isBlocked, false);
      expect(app.iconData, null);
    });

    test('should create AppInfo with all fields', () {
      final iconData = Uint8List.fromList([1, 2, 3]);
      final app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
        usageTimeInMinutes: 60,
        limitInMinutes: 120,
        isBlocked: true,
        iconData: iconData,
      );

      expect(app.packageName, 'com.example.app');
      expect(app.appName, 'Example App');
      expect(app.usageTimeInMinutes, 60);
      expect(app.limitInMinutes, 120);
      expect(app.isBlocked, true);
      expect(app.iconData, iconData);
    });

    test('hasLimit should return true when limitInMinutes is set', () {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
        limitInMinutes: 60,
      );

      expect(app.hasLimit, true);
    });

    test('hasLimit should return false when limitInMinutes is null', () {
      const app = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
      );

      expect(app.hasLimit, false);
    });

    test('copyWith should create new instance with updated fields', () {
      const original = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
        usageTimeInMinutes: 30,
      );

      final updated = original.copyWith(
        usageTimeInMinutes: 60,
        limitInMinutes: 120,
        isBlocked: true,
      );

      expect(updated.packageName, 'com.example.app');
      expect(updated.appName, 'Example App');
      expect(updated.usageTimeInMinutes, 60);
      expect(updated.limitInMinutes, 120);
      expect(updated.isBlocked, true);
    });

    test('copyWith should preserve original fields when not specified', () {
      final iconData = Uint8List.fromList([1, 2, 3]);
      final original = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
        usageTimeInMinutes: 30,
        limitInMinutes: 60,
        iconData: iconData,
      );

      final updated = original.copyWith(
        isBlocked: true,
      );

      expect(updated.packageName, 'com.example.app');
      expect(updated.appName, 'Example App');
      expect(updated.usageTimeInMinutes, 30);
      expect(updated.limitInMinutes, 60);
      expect(updated.isBlocked, true);
      expect(updated.iconData, iconData);
    });

    test('isBlocked should correctly indicate when app is blocked', () {
      const blockedApp = AppInfo(
        packageName: 'com.example.app',
        appName: 'Example App',
        usageTimeInMinutes: 120,
        limitInMinutes: 60,
        isBlocked: true,
      );

      const normalApp = AppInfo(
        packageName: 'com.example.other',
        appName: 'Other App',
        usageTimeInMinutes: 30,
        limitInMinutes: 60,
        isBlocked: false,
      );

      expect(blockedApp.isBlocked, true);
      expect(normalApp.isBlocked, false);
    });
  });
}
