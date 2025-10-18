package com.timeKeeper.time_keeper

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.timeKeeper.time_keeper/app_monitor"
    private lateinit var usageStatsHelper: UsageStatsHelper

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        usageStatsHelper = UsageStatsHelper(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasUsageStatsPermission" -> {
                    result.success(usageStatsHelper.hasUsageStatsPermission())
                }
                "requestUsageStatsPermission" -> {
                    usageStatsHelper.openUsageStatsSettings()
                    result.success(null)
                }
                "hasAccessibilityPermission" -> {
                    result.success(isAccessibilityServiceEnabled())
                }
                "requestAccessibilityPermission" -> {
                    openAccessibilitySettings()
                    result.success(null)
                }
                "hasOverlayPermission" -> {
                    result.success(BlockOverlayService.hasOverlayPermission(this))
                }
                "requestOverlayPermission" -> {
                    BlockOverlayService.requestOverlayPermission(this)
                    result.success(null)
                }
                "getInstalledApps" -> {
                    val apps = usageStatsHelper.getInstalledApps()
                    result.success(apps)
                }
                "getTodayUsageStats" -> {
                    val stats = usageStatsHelper.getTodayUsageStats()
                    result.success(stats)
                }
                "setAppLimits" -> {
                    val limits = call.argument<Map<String, Int>>("limits")
                    if (limits != null) {
                        // Zapisz limity do SharedPreferences
                        val prefs = getSharedPreferences("app_limits", MODE_PRIVATE)
                        val limitsString = limits.entries.joinToString(",") { "${it.key}:${it.value}" }
                        prefs.edit().putString("limits", limitsString).apply()

                        // Zaktualizuj w AccessibilityService jeśli działa
                        AppMonitorAccessibilityService.updateLimits(limits)

                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "Limits map is required", null)
                    }
                }
                "startMonitoring" -> {
                    // Monitoring jest automatyczny przez AccessibilityService
                    result.success(null)
                }
                "stopMonitoring" -> {
                    // Zatrzymanie wymagałoby wyłączenia AccessibilityService
                    result.success(null)
                }
                "getAppIcon" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        val iconBytes = usageStatsHelper.getAppIcon(packageName)
                        result.success(iconBytes)
                    } else {
                        result.error("INVALID_ARGUMENT", "Package name is required", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val service = "${packageName}/${AppMonitorAccessibilityService::class.java.canonicalName}"
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        )
        return enabledServices?.contains(service) == true
    }

    private fun openAccessibilitySettings() {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        startActivity(intent)
    }
}
