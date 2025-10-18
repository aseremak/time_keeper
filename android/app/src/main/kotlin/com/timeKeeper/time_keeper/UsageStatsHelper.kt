package com.timeKeeper.time_keeper

import android.app.AppOpsManager
import android.app.usage.UsageStats
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Process
import android.provider.Settings
import java.io.ByteArrayOutputStream
import java.util.*

class UsageStatsHelper(private val context: Context) {

    private val usageStatsManager = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
    private val packageManager = context.packageManager

    // Sprawdź czy mamy uprawnienia do Usage Stats
    fun hasUsageStatsPermission(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    // Otwórz ustawienia Usage Stats
    fun openUsageStatsSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        context.startActivity(intent)
    }

    // Pobierz listę zainstalowanych aplikacji (które mają launcher)
    fun getInstalledApps(): List<Map<String, String>> {
        val apps = mutableListOf<Map<String, String>>()

        // Pobierz wszystkie aplikacje z ikoną launchera
        val mainIntent = Intent(Intent.ACTION_MAIN, null)
        mainIntent.addCategory(Intent.CATEGORY_LAUNCHER)
        val launcherApps = packageManager.queryIntentActivities(mainIntent, 0)

        for (resolveInfo in launcherApps) {
            val packageName = resolveInfo.activityInfo.packageName

            // Pomijamy naszą aplikację
            if (packageName != context.packageName) {
                try {
                    val appInfo = packageManager.getApplicationInfo(packageName, 0)
                    val appName = packageManager.getApplicationLabel(appInfo).toString()
                    apps.add(mapOf(
                        "packageName" to packageName,
                        "appName" to appName
                    ))
                } catch (e: Exception) {
                    // Ignoruj aplikacje, których nie możemy odczytać
                }
            }
        }

        // Usuń duplikaty (niektóre aplikacje mogą mieć wiele activity z LAUNCHER)
        return apps.distinctBy { it["packageName"] }.sortedBy { it["appName"] }
    }

    // Pobierz statystyki użycia dla dzisiaj
    fun getTodayUsageStats(): Map<String, Int> {
        if (!hasUsageStatsPermission()) {
            return emptyMap()
        }

        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()

        val usageStats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        val statsMap = mutableMapOf<String, Int>()

        for (stat in usageStats) {
            // Pomijamy tylko naszą aplikację
            if (stat.packageName != context.packageName) {
                val totalTimeInMinutes = (stat.totalTimeInForeground / 1000 / 60).toInt()
                if (totalTimeInMinutes > 0) {
                    statsMap[stat.packageName] = totalTimeInMinutes
                }
            }
        }

        return statsMap
    }

    // Pobierz ikonę aplikacji jako bajty
    fun getAppIcon(packageName: String): ByteArray? {
        return try {
            val icon = packageManager.getApplicationIcon(packageName)
            val bitmap = drawableToBitmap(icon)
            val stream = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
            stream.toByteArray()
        } catch (e: Exception) {
            null
        }
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable) {
            return drawable.bitmap
        }

        val bitmap = Bitmap.createBitmap(
            drawable.intrinsicWidth,
            drawable.intrinsicHeight,
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }
}
