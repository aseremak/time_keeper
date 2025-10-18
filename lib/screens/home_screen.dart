import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../services/app_monitor_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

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

    // Pobierz zainstalowane aplikacje
    final installedApps = await _appMonitorService.getInstalledApps();

    // Pobierz statystyki użycia
    final usageStats = await _appMonitorService.getTodayUsageStats();

    // Pobierz zapisane limity
    final prefs = await SharedPreferences.getInstance();
    final limitsJson = prefs.getString('app_limits') ?? '{}';
    final limits = Map<String, int>.from(json.decode(limitsJson));

    // Pobierz ikony i połącz dane
    final apps = <AppInfo>[];
    for (var app in installedApps) {
      final usageMinutes = usageStats[app.packageName] ?? 0;
      final limitMinutes = limits[app.packageName];
      final isBlocked = limitMinutes != null && usageMinutes >= limitMinutes;

      // Pobierz ikonę aplikacji
      final iconData = await _appMonitorService.getAppIcon(app.packageName);

      apps.add(app.copyWith(
        usageTimeInMinutes: usageMinutes,
        limitInMinutes: limitMinutes,
        isBlocked: isBlocked,
        iconData: iconData,
      ));
    }

    // Sortuj: najpierw z limitami, potem po użyciu
    apps.sort((a, b) {
      if (a.hasLimit && !b.hasLimit) return -1;
      if (!a.hasLimit && b.hasLimit) return 1;
      return b.usageTimeInMinutes.compareTo(a.usageTimeInMinutes);
    });

    setState(() {
      _apps = apps;
      _isLoading = false;
    });
  }

  Future<void> _setLimit(AppInfo app) async {
    final controller = TextEditingController(
      text: app.limitInMinutes?.toString() ?? '',
    );

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ustaw limit dla ${app.appName}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Limit w minutach',
            hintText: 'np. 60',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () async {
              // Usuń limit
              final prefs = await SharedPreferences.getInstance();
              final limitsJson = prefs.getString('app_limits') ?? '{}';
              final limits = Map<String, int>.from(json.decode(limitsJson));
              limits.remove(app.packageName);
              await prefs.setString('app_limits', json.encode(limits));
              await _appMonitorService.setAppLimits(limits);
              // ignore: use_build_context_synchronously
              Navigator.pop(context, -1);
            },
            child: const Text('Usuń limit'),
          ),
          TextButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text);
              if (minutes != null && minutes > 0) {
                Navigator.pop(context, minutes);
              }
            },
            child: const Text('Zapisz'),
          ),
        ],
      ),
    );

    if (result != null) {
      final prefs = await SharedPreferences.getInstance();
      final limitsJson = prefs.getString('app_limits') ?? '{}';
      final limits = Map<String, int>.from(json.decode(limitsJson));

      if (result == -1) {
        limits.remove(app.packageName);
      } else {
        limits[app.packageName] = result;
      }

      await prefs.setString('app_limits', json.encode(limits));
      await _appMonitorService.setAppLimits(limits);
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
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _hasPermissions ? _loadApps : null,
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
                            ? const Icon(Icons.block, color: Colors.red)
                            : IconButton(
                                icon: Icon(
                                  app.hasLimit
                                      ? Icons.edit
                                      : Icons.add_circle_outline,
                                ),
                                onPressed: () => _setLimit(app),
                              ),
                        leading: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: app.isBlocked
                                ? Border.all(color: Colors.red, width: 2)
                                : null,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: app.iconData != null
                                ? Image.memory(
                                    app.iconData!,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    color: app.isBlocked ? Colors.red : Colors.blue,
                                    child: const Icon(Icons.apps, color: Colors.white),
                                  ),
                          ),
                        ),
                        onTap: () => _setLimit(app),
                      ),
                    );
                  },
                ),
    );
  }
}
