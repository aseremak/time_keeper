// ignore_for_file: avoid_print

import 'package:flutter/services.dart';
import '../models/app_info.dart';

class AppMonitorService {
  static const MethodChannel _channel = MethodChannel('com.timeKeeper.time_keeper/app_monitor');

  /// Ogólna metoda do wywoływania metod zwracających bool
  Future<bool> _invokeBoolMethod(String method, String errorContext) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } catch (e) {
      print('Error $errorContext: $e');
      return false;
    }
  }

  /// Ogólna metoda do wywoływania metod void
  Future<void> _invokeVoidMethod(String method, String errorContext) async {
    try {
      await _channel.invokeMethod<void>(method);
    } catch (e) {
      print('Error $errorContext: $e');
    }
  }

  // Sprawdź czy mamy uprawnienia do Usage Stats
  Future<bool> hasUsageStatsPermission() =>
      _invokeBoolMethod('hasUsageStatsPermission', 'checking usage stats permission');

  // Otwórz ustawienia Usage Stats
  Future<void> requestUsageStatsPermission() =>
      _invokeVoidMethod('requestUsageStatsPermission', 'requesting usage stats permission');

  // Sprawdź czy mamy uprawnienia do Accessibility Service
  Future<bool> hasAccessibilityPermission() =>
      _invokeBoolMethod('hasAccessibilityPermission', 'checking accessibility permission');

  // Otwórz ustawienia Accessibility
  Future<void> requestAccessibilityPermission() =>
      _invokeVoidMethod('requestAccessibilityPermission', 'requesting accessibility permission');

  // Sprawdź czy mamy uprawnienia do overlay
  Future<bool> hasOverlayPermission() =>
      _invokeBoolMethod('hasOverlayPermission', 'checking overlay permission');

  // Otwórz ustawienia overlay
  Future<void> requestOverlayPermission() =>
      _invokeVoidMethod('requestOverlayPermission', 'requesting overlay permission');

  // Pobierz listę zainstalowanych aplikacji
  Future<List<AppInfo>> getInstalledApps() async {
    try {
      final List<dynamic> apps = await _channel.invokeMethod('getInstalledApps');
      return apps
          .map((app) => AppInfo(
                packageName: app['packageName'] as String,
                appName: app['appName'] as String,
              ))
          .toList();
    } catch (e) {
      print('Error getting installed apps: $e');
      return [];
    }
  }

  // Pobierz statystyki użycia aplikacji (dzisiaj)
  Future<Map<String, int>> getTodayUsageStats() async {
    try {
      final stats = await _channel.invokeMethod<Map<dynamic, dynamic>>('getTodayUsageStats');
      if (stats == null) return {};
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

  // Uruchom monitoring
  Future<void> startMonitoring() =>
      _invokeVoidMethod('startMonitoring', 'starting monitoring');

  // Zatrzymaj monitoring
  Future<void> stopMonitoring() =>
      _invokeVoidMethod('stopMonitoring', 'stopping monitoring');

  // Pobierz ikonę aplikacji
  Future<Uint8List?> getAppIcon(String packageName) async {
    try {
      return await _channel.invokeMethod<Uint8List>(
        'getAppIcon',
        {'packageName': packageName},
      );
    } catch (e) {
      print('Error getting app icon: $e');
      return null;
    }
  }
}
