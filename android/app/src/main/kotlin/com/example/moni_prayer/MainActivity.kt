package com.example.moni_prayer

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.net.Uri
import android.os.Environment
import android.provider.Settings
import android.provider.MediaStore
import com.ryanheise.audioservice.AudioServiceFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

// audio_service requires the Activity to extend one of its own base classes
// (AudioServiceActivity / AudioServiceFragmentActivity) — not a plain
// FlutterFragmentActivity — so it can correctly bind to the shared
// FlutterEngine used by the background media session.
class MainActivity: AudioServiceFragmentActivity() {

    private val BACKUP_CHANNEL = "com.example.moni_prayer/backup"
    private val ALERT_CHANNEL = "com.example.moni_prayer/alerts"

    private val tickReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val ids = appWidgetManager.getAppWidgetIds(
                ComponentName(context, PrayerWidgetProvider::class.java)
            )
            if (ids.isNotEmpty()) {
                val updateIntent = Intent(context, PrayerWidgetProvider::class.java)
                updateIntent.action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                updateIntent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                context.sendBroadcast(updateIntent)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        registerAlertChannel(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKUP_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                // Saves a text file into the public Download folder.
                // Uses MediaStore on Android 10+ (required by scoped storage,
                // and avoids the raw-path write issues some MIUI/Xiaomi
                // devices hit with older approaches). Falls back to a direct
                // file write on Android 9 and below.
                "saveToDownloads" -> {
                    try {
                        val fileName = call.argument<String>("fileName")!!
                        val content = call.argument<String>("content")!!
                        val savedPath = saveTextToDownloads(fileName, content)
                        result.success(savedPath)
                    } catch (e: Exception) {
                        result.error("SAVE_FAILED", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun registerAlertChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALERT_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                // Flutter থেকে অ্যালার্টের তালিকা (JSON) নিয়ে native alarm বসায়
                "schedule" -> {
                    val json = call.argument<String>("json") ?: "{}"
                    result.success(AlertScheduler.save(applicationContext, json))
                }
                "cancel" -> {
                    AlertScheduler.clear(applicationContext)
                    result.success(true)
                }
                // seconds সেকেন্ড পরে (০ = এখনই) একটা টেস্ট অ্যালার্ট
                "test" -> {
                    val seconds = call.argument<Int>("seconds") ?: 10
                    val data = HashMap<String, String>()
                    for (key in listOf("heading", "message", "kind", "ok", "hint")) {
                        call.argument<String>(key)?.let { data[key] = it }
                    }
                    AlertScheduler.scheduleTest(applicationContext, seconds, data)
                    result.success(true)
                }
                "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this))
                "requestOverlay" -> {
                    try {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:" + packageName)
                            )
                        )
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }
                // Xiaomi/MIUI/HyperOS-এর অ্যাপ-অনুমতির পাতা (ব্যাকগ্রাউন্ডে পপ-আপ, লক স্ক্রিনে দেখান)
                "openMiuiPermissions" -> {
                    try {
                        val i = Intent("miui.intent.action.APP_PERM_EDITOR")
                        i.setClassName(
                            "com.miui.securitycenter",
                            "com.miui.permcenter.permissions.PermissionsEditorActivity"
                        )
                        i.putExtra("extra_pkgname", packageName)
                        startActivity(i)
                        result.success(true)
                    } catch (e: Exception) {
                        try {
                            startActivity(
                                Intent(
                                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                    Uri.parse("package:" + packageName)
                                )
                            )
                        } catch (e2: Exception) {
                        }
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun saveTextToDownloads(fileName: String, content: String): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                put(MediaStore.MediaColumns.MIME_TYPE, "application/json")
                put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
            }
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw Exception("MediaStore insert returned null")
            resolver.openOutputStream(uri)?.use { it.write(content.toByteArray()) }
                ?: throw Exception("Could not open output stream")
            return "Download/$fileName"
        } else {
            val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            if (!downloadsDir.exists()) downloadsDir.mkdirs()
            val file = File(downloadsDir, fileName)
            file.writeText(content)
            return file.absolutePath
        }
    }

    override fun onStart() {
        super.onStart()
        registerReceiver(tickReceiver, IntentFilter(Intent.ACTION_TIME_TICK))
        // অ্যাপ খোলামাত্র উইজেট রিফ্রেশ + অ্যালার্ম চেইন পুনরুজ্জীবিত
        tickReceiver.onReceive(this, Intent())
    }

    override fun onStop() {
        super.onStop()
        try {
            unregisterReceiver(tickReceiver)
        } catch (e: Exception) {
        }
    }
}
