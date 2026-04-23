package com.example.tracify

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.provider.Settings
import android.os.Process
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.Calendar

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.tracify/usage_stats"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "checkPermission" -> {
                    result.success(checkUsagePermission())
                }
                "requestPermission" -> {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    startActivity(intent)
                    result.success(true)
                }
                "getUsageStats" -> {
                    if (checkUsagePermission()) {
                        val daysAgo = call.arguments as? Int ?: 0
                        val stats = getUsageStatsData(daysAgo)
                        result.success(stats)
                    } else {
                        result.error("PERMISSION_DENIED", "Usage access permission not granted", null)
                    }
                }
                "syncLimits" -> {
                    val limitsMap = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                    val prefs = getSharedPreferences("TracifyLimits", Context.MODE_PRIVATE)
                    val editor = prefs.edit()
                    
                    // Remove old limits that are no longer in the map, but KEEP global states
                    val keysToRemove = prefs.all.keys.filter { it != "isPomodoroActive" && it != "isBedtimeActive" && !limitsMap.containsKey(it) }
                    for (key in keysToRemove) {
                        editor.remove(key)
                    }
                    
                    for ((pkg, limit) in limitsMap) {
                        val limitVal = (limit as? Number)?.toInt()
                        if (pkg is String && limitVal != null) {
                            editor.putInt(pkg, limitVal)
                        }
                    }
                    editor.apply()
                    result.success(true)
                }
                "checkAccessibilityPermission" -> {
                    result.success(isAccessibilityServiceEnabled(this))
                }
                "requestAccessibilityPermission" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    startActivity(intent)
                    result.success(true)
                }
                "setPomodoroMode" -> {
                    val active = call.arguments as? Boolean ?: false
                    println("TRACIFY_DEBUG: Setting Pomodoro Mode to $active")
                    val prefs = getSharedPreferences("TracifyLimits", Context.MODE_PRIVATE)
                    prefs.edit().putBoolean("isPomodoroActive", active).commit()
                    result.success(null)
                }
                "setBedtimeMode" -> {
                    val active = call.arguments as? Boolean ?: false
                    println("TRACIFY_DEBUG: Setting Bedtime Mode to $active")
                    val prefs = getSharedPreferences("TracifyLimits", Context.MODE_PRIVATE)
                    prefs.edit().putBoolean("isBedtimeActive", active).commit()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun checkUsagePermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isAccessibilityServiceEnabled(context: Context): Boolean {
        val enabledServices = Settings.Secure.getString(context.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES)
        if (enabledServices == null) return false
        return enabledServices.contains(context.packageName)
    }

    private fun getLauncherPackages(): List<String> {
        val intent = Intent(Intent.ACTION_MAIN)
        intent.addCategory(Intent.CATEGORY_HOME)
        val resolveInfos = packageManager.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
        return resolveInfos.map { it.activityInfo.packageName }
    }

    private fun getUsageStatsData(daysAgo: Int): Map<String, Any> {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val calendar = Calendar.getInstance()
        calendar.add(Calendar.DAY_OF_YEAR, -daysAgo)
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis
        
        val endTime: Long
        if (daysAgo == 0) {
            endTime = System.currentTimeMillis()
        } else {
            calendar.set(Calendar.HOUR_OF_DAY, 23)
            calendar.set(Calendar.MINUTE, 59)
            calendar.set(Calendar.SECOND, 59)
            calendar.set(Calendar.MILLISECOND, 999)
            endTime = calendar.timeInMillis
        }

        val pm = packageManager
        val resultList = mutableListOf<Map<String, Any>>()
        val usageMap = mutableMapOf<String, Long>()
        val hourlyUsage = IntArray(24) { 0 }
        val lastEventTime = mutableMapOf<String, Long>()

        val events = usageStatsManager.queryEvents(startTime, endTime)
        val event = android.app.usage.UsageEvents.Event()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName
            val time = event.timeStamp
            
            val calendarEvent = Calendar.getInstance()
            calendarEvent.timeInMillis = time
            val hour = calendarEvent.get(Calendar.HOUR_OF_DAY)

            if (event.eventType == android.app.usage.UsageEvents.Event.ACTIVITY_RESUMED) {
                lastEventTime[pkg] = time
            } else if (event.eventType == android.app.usage.UsageEvents.Event.ACTIVITY_PAUSED) {
                val start = lastEventTime[pkg]
                if (start != null) {
                    val duration = time - start
                    usageMap[pkg] = (usageMap[pkg] ?: 0L) + duration
                    
                    // Add to hourly bucket (simplified to the hour it ended)
                    hourlyUsage[hour] += (duration / 1000 / 60).toInt()
                    lastEventTime.remove(pkg)
                }
            }
        }

        // Handle apps still in foreground (Active Session)
        // Only if we are querying today (daysAgo == 0), otherwise it's just the exact events that happened that day.
        if (daysAgo == 0) {
            val currentHour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
            for ((pkg, start) in lastEventTime) {
                val duration = endTime - start
                usageMap[pkg] = (usageMap[pkg] ?: 0L) + duration
                hourlyUsage[currentHour] += (duration / 1000 / 60).toInt()
            }
        }

        var totalScreenTimeMs = 0L
        val launcherPackages = getLauncherPackages()

        for ((pkgName, totalTime) in usageMap) {
            // Must be > 0, not our app, and NOT the Android launcher (e.g. One UI Home)
            if (totalTime > 0 && pkgName != packageName && !launcherPackages.contains(pkgName)) {
                try {
                    // It MUST be a launchable user app (filters out hidden background system services)
                    val launchIntent = pm.getLaunchIntentForPackage(pkgName)
                    if (launchIntent != null) {
                        val appInfo = pm.getApplicationInfo(pkgName, PackageManager.GET_META_DATA)
                        val usageSeconds = (totalTime / 1000).toInt()
                        
                        if (usageSeconds > 0) {
                            totalScreenTimeMs += totalTime
                        val appName = pm.getApplicationLabel(appInfo).toString()
                        val iconDrawable = pm.getApplicationIcon(appInfo)
                        val iconBytes = drawableToByteArray(iconDrawable)

                        resultList.add(mapOf(
                            "packageName" to pkgName,
                            "appName" to appName,
                            "usageMinutes" to (usageSeconds / 60),
                            "usageSeconds" to usageSeconds,
                            "iconBytes" to iconBytes
                        ))
                        }
                    }
                } catch (e: Exception) {}
            }
        }

        val sortedList = resultList.sortedByDescending { (it["usageSeconds"] as? Int) ?: 0 }
        
        return mapOf(
            "totalUsageMinutes" to (totalScreenTimeMs / 1000 / 60).toInt(),
            "totalUsageSeconds" to (totalScreenTimeMs / 1000).toInt(),
            "hourlyUsage" to hourlyUsage.toList(),
            "apps" to sortedList
        )
    }

    private fun drawableToByteArray(drawable: Drawable): ByteArray {
        val bitmap = if (drawable is BitmapDrawable) {
            drawable.bitmap
        } else {
            val width = drawable.intrinsicWidth.coerceAtLeast(1)
            val height = drawable.intrinsicHeight.coerceAtLeast(1)
            val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        return stream.toByteArray()
    }
}
