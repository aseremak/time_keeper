package com.timeKeeper.time_keeper

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView

class BlockOverlayService : Service() {

    companion object {
        private const val TAG = "BlockOverlayService"
        private const val CHECK_INTERVAL = 500L // sprawdzaj co 500ms

        fun hasOverlayPermission(context: Context): Boolean {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Settings.canDrawOverlays(context)
            } else {
                true
            }
        }

        fun requestOverlayPermission(context: Context) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val intent = Intent(
                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    android.net.Uri.parse("package:${context.packageName}")
                )
                intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                context.startActivity(intent)
            }
        }
    }

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var blockedPackage: String? = null
    private val handler = Handler(Looper.getMainLooper())
    private var isShowing = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        blockedPackage = intent?.getStringExtra("blocked_package")

        Log.d(TAG, "onStartCommand called for package: $blockedPackage")

        if (blockedPackage != null && hasOverlayPermission(this)) {
            Log.d(TAG, "Permission granted, showing overlay for $blockedPackage")
            showOverlay()
            startMonitoring()
        } else {
            Log.e(TAG, "Cannot show overlay: permission=${hasOverlayPermission(this)}, package=$blockedPackage")
            stopSelf()
        }

        return START_NOT_STICKY
    }

    private fun showOverlay() {
        if (isShowing) return

        try {
            windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager

            // Utwórz layout dla overlay
            overlayView = createOverlayView()

            // Parametry okna
            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                } else {
                    @Suppress("DEPRECATION")
                    WindowManager.LayoutParams.TYPE_PHONE
                },
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                        WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                        WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED,
                PixelFormat.TRANSLUCENT
            )

            params.gravity = Gravity.CENTER

            windowManager?.addView(overlayView, params)
            isShowing = true
            Log.d(TAG, "Overlay shown for $blockedPackage")

        } catch (e: Exception) {
            Log.e(TAG, "Error showing overlay: ${e.message}")
            stopSelf()
        }
    }

    private fun createOverlayView(): View {
        val inflater = getSystemService(Context.LAYOUT_INFLATER_SERVICE) as LayoutInflater

        // Tworzymy prosty layout programowo, ponieważ nie mamy pliku XML
        val layout = android.widget.LinearLayout(this).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#CC000000")) // Semi-transparent black
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
        }

        // Ikona
        val icon = TextView(this).apply {
            text = "🚫"
            textSize = 72f
            gravity = Gravity.CENTER
        }

        // Tytuł
        val title = TextView(this).apply {
            text = "Limit czasu przekroczony"
            textSize = 24f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, 24, 0, 12)
        }

        // Opis
        val appName = try {
            val pm = packageManager
            val appInfo = pm.getApplicationInfo(blockedPackage!!, 0)
            pm.getApplicationLabel(appInfo).toString()
        } catch (e: Exception) {
            blockedPackage
        }

        val description = TextView(this).apply {
            text = "Wykorzystałeś dzienny limit czasu dla aplikacji:\n$appName"
            textSize = 16f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 24)
        }

        // Przycisk OK
        val button = Button(this).apply {
            text = "OK, wracam do ekranu głównego"
            setOnClickListener {
                goToHomeScreen()
            }
        }

        layout.addView(icon)
        layout.addView(title)
        layout.addView(description)
        layout.addView(button)

        return layout
    }

    private fun startMonitoring() {
        handler.postDelayed(object : Runnable {
            override fun run() {
                // Sprawdź czy użytkownik nadal jest w zablokowanej aplikacji
                if (isUserInBlockedApp()) {
                    // Jeśli tak, upewnij się że overlay jest widoczny
                    if (!isShowing) {
                        showOverlay()
                    }
                    handler.postDelayed(this, CHECK_INTERVAL)
                } else {
                    // Jeśli użytkownik wyszedł z aplikacji, zatrzymaj monitoring
                    Log.d(TAG, "User left blocked app, stopping service")
                    stopSelf()
                }
            }
        }, CHECK_INTERVAL)
    }

    private fun isUserInBlockedApp(): Boolean {
        // W prawdziwej implementacji trzeba by sprawdzić aktualną aplikację
        // Dla uproszczenia zakładamy że użytkownik pozostaje w aplikacji przez chwilę
        return true
    }

    private fun goToHomeScreen() {
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(intent)
        stopSelf()
    }

    override fun onDestroy() {
        super.onDestroy()
        handler.removeCallbacksAndMessages(null)

        if (isShowing && overlayView != null) {
            try {
                windowManager?.removeView(overlayView)
                isShowing = false
                Log.d(TAG, "Overlay removed")
            } catch (e: Exception) {
                Log.e(TAG, "Error removing overlay: ${e.message}")
            }
        }
    }
}
