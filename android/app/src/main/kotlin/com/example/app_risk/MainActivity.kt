package com.example.app_risk

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.provider.Settings
import android.util.Base64
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.app_risk/native"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call,
                result ->
            when (call.method) {
                "scanInstalledApps" -> {
                    thread {
                        val data = getInstalledApps()
                        runOnUiThread { result.success(data) }
                    }
                }
                "openUsageAccessSettings" -> {
                    openUsageAccessSettings()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    // 🔹 Open Usage Access Settings
    private fun openUsageAccessSettings() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        startActivity(intent)
    }

    // 🔹 Collect Installed Apps + Permissions + Usage Stats
    private fun getInstalledApps(): List<Map<String, Any>> {
        val pm = packageManager
        val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        val usageMap = getUsageStats()

        val result = mutableListOf<Map<String, Any>>()

        for (app in apps) {
            val appName = pm.getApplicationLabel(app).toString()
            val packageName = app.packageName

            val iconDrawable = pm.getApplicationIcon(app)
            val iconBase64 = drawableToBase64(iconDrawable)

            val pkgInfo =
                    try {
                        pm.getPackageInfo(packageName, PackageManager.GET_PERMISSIONS)
                    } catch (e: Exception) {
                        null
                    }

            val permissions = pkgInfo?.requestedPermissions ?: emptyArray()

            fun hasPerm(p: String) = permissions.contains(p)

            val foregroundTime = usageMap[packageName] ?: 0L

            val appData =
                    mapOf(
                            "app_name" to appName,
                            "package_name" to packageName,
                            "app_icon" to iconBase64,

                            // Permissions
                            "perm_camera" to hasPerm(android.Manifest.permission.CAMERA),
                            "perm_mic" to hasPerm(android.Manifest.permission.RECORD_AUDIO),
                            "perm_sms" to
                                    (hasPerm(android.Manifest.permission.SEND_SMS) ||
                                            hasPerm(android.Manifest.permission.READ_SMS)),
                            "perm_contacts" to hasPerm(android.Manifest.permission.READ_CONTACTS),
                            "perm_location" to
                                    hasPerm(android.Manifest.permission.ACCESS_FINE_LOCATION),
                            "perm_storage" to
                                    hasPerm(android.Manifest.permission.READ_EXTERNAL_STORAGE),
                            "internet_access" to hasPerm(android.Manifest.permission.INTERNET),
                            "perm_overlay" to
                                    hasPerm(android.Manifest.permission.SYSTEM_ALERT_WINDOW),

                            // Behavior
                            "foreground_time_ms" to foregroundTime
                    )

            result.add(appData)
        }

        return result
    }

    // 🔹 Usage Stats (last 24 hours)
    private fun getUsageStats(): Map<String, Long> {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        val endTime = System.currentTimeMillis()
        val startTime = endTime - (24 * 60 * 60 * 1000)

        val stats =
                usageStatsManager.queryUsageStats(
                        UsageStatsManager.INTERVAL_DAILY,
                        startTime,
                        endTime
                )

        val usageMap = mutableMapOf<String, Long>()

        for (usage in stats) {
            usageMap[usage.packageName] = usage.totalTimeInForeground
        }

        return usageMap
    }

    private fun drawableToBase64(drawable: android.graphics.drawable.Drawable): String {
        val bitmap =
                if (drawable is BitmapDrawable) {
                    drawable.bitmap
                } else {
                    val bmp =
                            Bitmap.createBitmap(
                                    drawable.intrinsicWidth,
                                    drawable.intrinsicHeight,
                                    Bitmap.Config.ARGB_8888
                            )
                    val canvas = Canvas(bmp)
                    drawable.setBounds(0, 0, canvas.width, canvas.height)
                    drawable.draw(canvas)
                    bmp
                }

        val outputStream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, outputStream)
        val byteArray = outputStream.toByteArray()

        return Base64.encodeToString(byteArray, Base64.NO_WRAP)
    }
}
