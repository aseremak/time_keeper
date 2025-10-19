import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_keeper/services/app_monitor_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppMonitorService', () {
    late AppMonitorService service;
    late List<MethodCall> methodCalls;

    setUp(() {
      service = AppMonitorService();
      methodCalls = [];

      // Mock MethodChannel
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.timeKeeper.time_keeper/app_monitor'),
        (MethodCall methodCall) async {
          methodCalls.add(methodCall);

          // Return mock responses based on method name
          switch (methodCall.method) {
            case 'hasUsageStatsPermission':
              return true;
            case 'hasAccessibilityPermission':
              return true;
            case 'hasOverlayPermission':
              return true;
            case 'requestUsageStatsPermission':
              return null;
            case 'requestAccessibilityPermission':
              return null;
            case 'requestOverlayPermission':
              return null;
            case 'getInstalledApps':
              return [
                {
                  'packageName': 'com.example.app1',
                  'appName': 'App 1',
                },
                {
                  'packageName': 'com.example.app2',
                  'appName': 'App 2',
                },
              ];
            case 'getTodayUsageStats':
              return {
                'com.example.app1': 60,
                'com.example.app2': 120,
              };
            case 'getAppIcon':
              return Uint8List.fromList([1, 2, 3, 4]);
            case 'setAppLimits':
              return null;
            case 'startMonitoring':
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

    test('hasUsageStatsPermission should call native method', () async {
      final result = await service.hasUsageStatsPermission();

      expect(result, true);
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'hasUsageStatsPermission');
    });

    test('hasAccessibilityPermission should call native method', () async {
      final result = await service.hasAccessibilityPermission();

      expect(result, true);
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'hasAccessibilityPermission');
    });

    test('hasOverlayPermission should call native method', () async {
      final result = await service.hasOverlayPermission();

      expect(result, true);
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'hasOverlayPermission');
    });

    test('requestUsageStatsPermission should call native method', () async {
      await service.requestUsageStatsPermission();

      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'requestUsageStatsPermission');
    });

    test('requestAccessibilityPermission should call native method', () async {
      await service.requestAccessibilityPermission();

      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'requestAccessibilityPermission');
    });

    test('requestOverlayPermission should call native method', () async {
      await service.requestOverlayPermission();

      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'requestOverlayPermission');
    });

    test('getInstalledApps should return list of AppInfo', () async {
      final apps = await service.getInstalledApps();

      expect(apps.length, 2);
      expect(apps[0].packageName, 'com.example.app1');
      expect(apps[0].appName, 'App 1');
      expect(apps[1].packageName, 'com.example.app2');
      expect(apps[1].appName, 'App 2');
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'getInstalledApps');
    });

    test('getTodayUsageStats should return usage map', () async {
      final stats = await service.getTodayUsageStats();

      expect(stats['com.example.app1'], 60);
      expect(stats['com.example.app2'], 120);
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'getTodayUsageStats');
    });

    test('getAppIcon should return icon bytes', () async {
      final icon = await service.getAppIcon('com.example.app1');

      expect(icon, isNotNull);
      expect(icon!.length, 4);
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'getAppIcon');
      expect(methodCalls[0].arguments, {'packageName': 'com.example.app1'});
    });

    test('setAppLimits should send limits to native', () async {
      final limits = {
        'com.example.app1': 60,
        'com.example.app2': 120,
      };

      await service.setAppLimits(limits);

      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'setAppLimits');
      expect(methodCalls[0].arguments, {'limits': limits});
    });

    test('startMonitoring should call native method', () async {
      await service.startMonitoring();

      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'startMonitoring');
    });
  });
}
