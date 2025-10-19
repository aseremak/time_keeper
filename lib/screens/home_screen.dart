import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../services/app_monitor_service.dart';
import '../widgets/app_icon.dart';
import '../widgets/limit_dialog.dart';
import '../widgets/pin_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

const String pin = '90000';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppMonitorService _appMonitorService = AppMonitorService();
  List<AppInfo> _apps = [];
  bool _isLoading = true;
  bool _hasPermissions = false;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndLoadApps();
  }

  Future<void> _checkPermissionsAndLoadApps() async {
    final hasUsageStats = await _appMonitorService.hasUsageStatsPermission();
    final hasAccessibility =
        await _appMonitorService.hasAccessibilityPermission();
    final hasOverlay = await _appMonitorService.hasOverlayPermission();

    setState(() {
      _hasPermissions = hasUsageStats && hasAccessibility && hasOverlay;
    });

    if (_hasPermissions) {
      await _loadApps();
      await _appMonitorService.startMonitoring();
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadApps() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Równoległe pobieranie danych
      final results = await Future.wait([
        _appMonitorService.getInstalledApps(),
        _appMonitorService.getTodayUsageStats(),
        SharedPreferences.getInstance(),
      ]);

      final installedApps = results[0] as List<AppInfo>;
      final usageStats = results[1] as Map<String, int>;
      final prefs = results[2] as SharedPreferences;

      final limitsJson = prefs.getString('app_limits') ?? '{}';
      final limits = Map<String, int>.from(json.decode(limitsJson));

      // Równoległe pobieranie ikon
      final apps = await Future.wait(
        installedApps.map((app) async {
          final usageMinutes = usageStats[app.packageName] ?? 0;
          final limitMinutes = limits[app.packageName];
          final isBlocked =
              limitMinutes != null && usageMinutes >= limitMinutes;
          final iconData = await _appMonitorService.getAppIcon(app.packageName);

          return app.copyWith(
            usageTimeInMinutes: usageMinutes,
            limitInMinutes: limitMinutes,
            isBlocked: isBlocked,
            iconData: iconData,
          );
        }),
      );

      // Sortuj: najpierw z limitami, potem po użyciu
      apps.sort((a, b) {
        if (a.hasLimit && !b.hasLimit) return -1;
        if (!a.hasLimit && b.hasLimit) return 1;
        return b.usageTimeInMinutes.compareTo(a.usageTimeInMinutes);
      });

      if (mounted) {
        setState(() {
          _apps = apps;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _showPinDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const PinDialog(correctPin: pin),
    );

    return result ?? false;
  }

  Future<void> _saveLimits(Map<String, int> limits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_limits', json.encode(limits));
    await _appMonitorService.setAppLimits(limits);
  }

  Future<Map<String, int>> _loadLimits() async {
    final prefs = await SharedPreferences.getInstance();
    final limitsJson = prefs.getString('app_limits') ?? '{}';
    return Map<String, int>.from(json.decode(limitsJson));
  }

  Future<void> _setLimit(AppInfo app) async {
    // Najpierw wymagaj PIN-u
    final isPinCorrect = await _showPinDialog();

    if (!isPinCorrect || !mounted) return;

    final result = await showDialog<int>(
      context: context,
      builder: (context) => LimitDialog(
        appName: app.appName,
        initialLimit: app.limitInMinutes,
        onRemoveLimit: () async {
          final limits = await _loadLimits();
          limits.remove(app.packageName);
          await _saveLimits(limits);
        },
      ),
    );

    if (result != null && mounted) {
      final limits = await _loadLimits();

      if (result == -1) {
        limits.remove(app.packageName);
      } else {
        limits[app.packageName] = result;
      }

      await _saveLimits(limits);
      await _loadApps();
    }
  }

  Widget _buildPermissionsScreen() {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 64, color: Colors.blue),
              const SizedBox(height: 24),
              const Text(
                'Wymagane uprawnienia',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Aplikacja wymaga następujących uprawnień do prawidłowego działania:',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _buildPermissionButton(
                'Statystyki użycia',
                'Do monitorowania czasu używania aplikacji',
                () => _appMonitorService.requestUsageStatsPermission(),
              ),
              const SizedBox(height: 12),
              _buildPermissionButton(
                'Dostępność',
                'Do wykrywania aktywnej aplikacji',
                () => _appMonitorService.requestAccessibilityPermission(),
              ),
              const SizedBox(height: 12),
              _buildPermissionButton(
                'Wyświetlanie na wierzchu',
                'Do blokowania aplikacji',
                () => _appMonitorService.requestOverlayPermission(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _checkPermissionsAndLoadApps,
                child: const Text('Sprawdź uprawnienia ponownie'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionButton(
      String title, String description, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.arrow_forward),
        title: Text(title),
        subtitle: Text(description),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Keeper'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 33),
            child: IconButton(
              icon: const Icon(
                Icons.refresh,
                size: 32,
              ),
              onPressed: _hasPermissions ? _loadApps : null,
            ),
          ),
        ],
      ),
      body: !_hasPermissions
          ? _buildPermissionsScreen()
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: _apps.length,
                  itemBuilder: (context, index) {
                    final app = _apps[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(app.appName),
                        subtitle: Text(
                          app.hasLimit
                              ? '${app.usageTimeInMinutes} / ${app.limitInMinutes} min'
                              : '${app.usageTimeInMinutes} min (brak limitu)',
                        ),
                        trailing: app.isBlocked
                            ? const Padding(
                                padding: EdgeInsets.only(right: 11.0),
                                child: Icon(Icons.block,
                                    color: Colors.red, size: 28),
                              )
                            : IconButton(
                                icon: Icon(
                                  app.hasLimit
                                      ? Icons.edit
                                      : Icons.add_circle_outline,
                                ),
                                onPressed: () => _setLimit(app),
                              ),
                        leading: AppIcon(app: app),
                        onTap: () => _setLimit(app),
                      ),
                    );
                  },
                ),
    );
  }
}
