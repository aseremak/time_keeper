// ignore_for_file: avoid_print

import 'package:flutter/services.dart';
import '../models/app_info.dart';

class AppMonitorService {
  static const MethodChannel _channel = MethodChannel('com.timeKeeper.time_keeper/app_monitor');

  // Sprawdź czy mamy uprawnienia do Usage Stats
  Future<bool> hasUsageStatsPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasUsageStatsPermission');
      return result;
    } catch (e) {
      print('Error checking usage stats permission: $e');
      return false;
    }
  }

  // Otwórz ustawienia Usage Stats
  Future<void> requestUsageStatsPermission() async {
    try {
      await _channel.invokeMethod('requestUsageStatsPermission');
    } catch (e) {
      print('Error requesting usage stats permission: $e');
    }
  }

  // Sprawdź czy mamy uprawnienia do Accessibility Service
  Future<bool> hasAccessibilityPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasAccessibilityPermission');
      return result;
    } catch (e) {
      print('Error checking accessibility permission: $e');
      return false;
    }
  }

  // Otwórz ustawienia Accessibility
  Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } catch (e) {
      print('Error requesting accessibility permission: $e');
    }
  }

  // Sprawdź czy mamy uprawnienia do overlay
  Future<bool> hasOverlayPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasOverlayPermission');
      return result;
    } catch (e) {
      print('Error checking overlay permission: $e');
      return false;
    }
  }

  // Otwórz ustawienia overlay
  Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      print('Error requesting overlay permission: $e');
    }
  }

  // Pobierz listę zainstalowanych aplikacji
  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final List<dynamic> apps = await _channel.invokeMethod('getInstalledApps');
      return apps.map((app) => AppInfo(
        packageName: app['packageName'],
        appName: app['appName'],
      )).toList();
    } catch (e) {
      print('Error getting installed apps: $e');
      return [];
    }
  }

  // Pobierz statystyki użycia aplikacji (dzisiaj)
  Future<Map<String, int>> getTodayUsageStats() async {
    try {
      final Map<dynamic, dynamic> stats = await _channel.invokeMethod('getTodayUsageStats');
      // Konwertuj do Map<String, int> (package name -> minutes)
      return stats.map((key, value) => MapEntry(key.toString(), value as int));
    } catch (e) {
      print('Error getting usage stats: $e');
      return {};
    }
  }

  // Ustaw limity dla aplikacji
  Future<void> setAppLimits(Map<String, int> limits) async {
    try {
      await _channel.invokeMethod('setAppLimits', {'limits': limits});
    } catch (e) {
      print('Error setting app limits: $e');
    }
  }

  // Uruchom/zatrzymaj monitoring
  Future<void> startMonitoring() async {
    try {
      await _channel.invokeMethod('startMonitoring');
    } catch (e) {
      print('Error starting monitoring: $e');
    }
  }

  Future<void> stopMonitoring() async {
    try {
      await _channel.invokeMethod('stopMonitoring');
    } catch (e) {
      print('Error stopping monitoring: $e');
    }
  }

  // Pobierz ikonę aplikacji
  Future<Uint8List?> getAppIcon(String packageName) async {
    try {
      final result = await _channel.invokeMethod('getAppIcon', {'packageName': packageName});
      return result as Uint8List?;
    } catch (e) {
      print('Error getting app icon: $e');
      return null;
    }
  }
}
