package com.timeKeeper.time_keeper

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.util.Log
import android.os.Handler
import android.os.Looper

class AppMonitorAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "AppMonitorService"
        private const val PREFS_NAME = "app_limits"
        private const val CHECK_INTERVAL = 30000L // Sprawdzaj co 30 sekund
        private var instance: AppMonitorAccessibilityService? = null

        fun isRunning(): Boolean {
            return instance != null
        }

        fun updateLimits(limits: Map<String, Int>) {
            instance?.updateAppLimits(limits)
        }
    }

    private var currentPackage: String? = null
    private var appLimits: Map<String, Int> = emptyMap()
    private val handler = Handler(Looper.getMainLooper())
    private var isPeriodicCheckRunning = false

    // Śledzenie czasu w czasie rzeczywistym
    private var sessionStartTime: Long = 0
    private var initialUsageMinutes: Int = 0

    override fun onCreate() {
        super.onCreate()
        instance = this
        loadAppLimits()
        Log.d(TAG, "AccessibilityService created")
    }

    override fun onDestroy() {
        super.onDestroy()
        stopPeriodicCheck()
        instance = null
        Log.d(TAG, "AccessibilityService destroyed")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString() ?: return

            // Ignoruj naszą aplikację i overlay
            if (packageName == applicationContext.packageName ||
                packageName == "android" ||
                packageName == "com.android.systemui") {
                return
            }

            // Jeśli aplikacja się zmieniła
            if (packageName != currentPackage) {
                currentPackage = packageName
                Log.d(TAG, "App changed to: $packageName")

                // Pierwsze sprawdzenie - pobierz początkowy usage z UsageStats
                checkIfAppShouldBeBlocked(packageName, isInitialCheck = true)

                // Rozpocznij okresowe sprawdzanie jeśli aplikacja ma limit
                if (appLimits.containsKey(packageName)) {
                    startPeriodicCheck()
                } else {
                    stopPeriodicCheck()
                }
            }
        }
    }

    override fun onInterrupt() {
        Log.d(TAG, "AccessibilityService interrupted")
    }

    private fun loadAppLimits() {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val limitsString = prefs.getString("limits", "") ?: ""

        if (limitsString.isNotEmpty()) {
            try {
                appLimits = limitsString.split(",").associate {
                    val (pkg, limit) = it.split(":")
                    pkg to limit.toInt()
                }
                Log.d(TAG, "Loaded limits: $appLimits")
            } catch (e: Exception) {
                Log.e(TAG, "Error loading limits: ${e.message}")
            }
        }
    }

    fun updateAppLimits(limits: Map<String, Int>) {
        appLimits = limits

        // Zapisz do SharedPreferences
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val limitsString = limits.entries.joinToString(",") { "${it.key}:${it.value}" }
        prefs.edit().putString("limits", limitsString).apply()

        Log.d(TAG, "Updated limits: $appLimits")
    }

    private fun checkIfAppShouldBeBlocked(packageName: String, isInitialCheck: Boolean = false) {
        Log.d(TAG, "Checking package: $packageName, available limits: $appLimits")

        val limit = appLimits[packageName]
        if (limit == null) {
            Log.d(TAG, "No limit set for $packageName")
            return
        }

        // Oblicz całkowity czas użycia
        val currentUsage = if (isInitialCheck) {
            // Przy pierwszym sprawdzeniu pobierz z UsageStats
            val usageStatsHelper = UsageStatsHelper(applicationContext)
            val usageStats = usageStatsHelper.getTodayUsageStats()
            val usage = usageStats[packageName] ?: 0

            // Zapisz początkowy czas sesji
            sessionStartTime = System.currentTimeMillis()
            initialUsageMinutes = usage

            Log.d(TAG, "Initial check - Usage from stats: $usage min")
            usage
        } else {
            // Podczas okresowego sprawdzania: początkowy usage + czas od rozpoczęcia sesji
            val sessionDurationMinutes = ((System.currentTimeMillis() - sessionStartTime) / 1000 / 60).toInt()
            val totalUsage = initialUsageMinutes + sessionDurationMinutes

            Log.d(TAG, "Periodic check - Initial: $initialUsageMinutes min, Session: $sessionDurationMinutes min, Total: $totalUsage min")
            totalUsage
        }

        Log.d(TAG, "App: $packageName | Usage: $currentUsage min | Limit: $limit min")

        // Jeśli przekroczono limit, pokaż overlay
        if (currentUsage >= limit) {
            Log.w(TAG, "⚠️ LIMIT EXCEEDED for $packageName! Showing overlay...")
            showBlockOverlay(packageName)
        } else {
            Log.d(TAG, "✓ App $packageName within limit (${limit - currentUsage} min remaining)")
        }
    }

    private fun showBlockOverlay(packageName: String) {
        val intent = Intent(this, BlockOverlayService::class.java)
        intent.putExtra("blocked_package", packageName)
        startService(intent)
    }

    private val periodicCheckRunnable = object : Runnable {
        override fun run() {
            currentPackage?.let { packageName ->
                Log.d(TAG, "Periodic check for: $packageName")
                checkIfAppShouldBeBlocked(packageName)

                // Zaplanuj następne sprawdzenie
                if (isPeriodicCheckRunning) {
                    handler.postDelayed(this, CHECK_INTERVAL)
                }
            }
        }
    }

    private fun startPeriodicCheck() {
        if (!isPeriodicCheckRunning) {
            isPeriodicCheckRunning = true
            handler.postDelayed(periodicCheckRunnable, CHECK_INTERVAL)
            Log.d(TAG, "Started periodic checking (every ${CHECK_INTERVAL/1000}s)")
        }
    }

    private fun stopPeriodicCheck() {
        if (isPeriodicCheckRunning) {
            isPeriodicCheckRunning = false
            handler.removeCallbacks(periodicCheckRunnable)
            Log.d(TAG, "Stopped periodic checking")
        }
    }
}
