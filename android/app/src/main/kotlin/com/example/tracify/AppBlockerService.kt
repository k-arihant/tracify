package com.example.tracify

import android.accessibilityservice.AccessibilityService
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.os.Handler
import android.os.Looper
import java.util.Calendar

class AppBlockerService : AccessibilityService() {

    private val handler = Handler(Looper.getMainLooper())
    private var currentForegroundApp: String? = null

    private val checkRunnable = object : Runnable {
        override fun run() {
            currentForegroundApp?.let { pkg ->
                if (pkg != packageName && !pkg.contains("launcher", ignoreCase = true)) {
                    checkAppLimitAndBlock(pkg)
                }
            }
            handler.postDelayed(this, 5000) // Re-check every 5 seconds
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        handler.postDelayed(checkRunnable, 5000)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString() ?: return
            currentForegroundApp = packageName

            if (packageName == this.packageName) return
            if (packageName.contains("launcher", ignoreCase = true)) return

            checkAppLimitAndBlock(packageName)
        }
    }

    private fun checkAppLimitAndBlock(packageName: String) {
        val prefs = getSharedPreferences("TracifyLimits", Context.MODE_PRIVATE)
        val isPomodoroActive = prefs.getBoolean("isPomodoroActive", false)
        
        if (isPomodoroActive) {
            val intent = Intent(this, BlockerActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
            }
            startActivity(intent)
            return
        }

        val limitSeconds = prefs.getInt(packageName, -1)
        if (limitSeconds < 0) return // Ignore -1 (no limit). 0 means block instantly.

        val usageSeconds = getDailyUsageSeconds(packageName)
        if (usageSeconds >= limitSeconds) {
            val intent = Intent(this, BlockerActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
            }
            startActivity(intent)
        }
    }

    private fun getDailyUsageSeconds(packageName: String): Int {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        val endTime = System.currentTimeMillis()

        val events = usageStatsManager.queryEvents(startTime, endTime)
        val event = android.app.usage.UsageEvents.Event()
        var totalTimeMs = 0L
        var lastResumed = 0L

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.packageName == packageName) {
                if (event.eventType == android.app.usage.UsageEvents.Event.ACTIVITY_RESUMED) {
                    lastResumed = event.timeStamp
                } else if (event.eventType == android.app.usage.UsageEvents.Event.ACTIVITY_PAUSED || event.eventType == android.app.usage.UsageEvents.Event.ACTIVITY_STOPPED) {
                    if (lastResumed > 0) {
                        totalTimeMs += (event.timeStamp - lastResumed)
                        lastResumed = 0L
                    }
                }
            }
        }
        
        // Add currently running session
        if (lastResumed > 0) {
            totalTimeMs += (endTime - lastResumed)
        }

        return (totalTimeMs / 1000).toInt()
    }

    override fun onInterrupt() {}
    
    override fun onDestroy() {
        handler.removeCallbacks(checkRunnable)
        super.onDestroy()
    }
}
