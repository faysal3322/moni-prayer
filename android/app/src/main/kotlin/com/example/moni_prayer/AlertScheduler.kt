package com.example.moni_prayer

import android.app.AlarmManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import org.json.JSONObject

/**
 * পূর্ণ-পর্দা অ্যালার্টের নিজস্ব (native) শিডিউলার।
 *
 * Flutter থেকে অ্যালার্টের তালিকা (JSON) আসে → SharedPreferences-এ রাখা হয় →
 * সবচেয়ে কাছের অ্যালার্টের জন্য একটা exact AlarmManager alarm বসে। alarm বাজলে
 * [AlertReceiver] → [fireDue] → [show]; তারপর পরেরটার জন্য আবার alarm বসে।
 * ফোন রিস্টার্ট/সময় বদল হলেও [AlertReceiver] আবার alarm বসায়।
 *
 * কীভাবে দেখায় ([show]):
 *  • স্ক্রিন বন্ধ/লক: full-screen-intent notification (স্ক্রিন জ্বালায়) +
 *    সরাসরি activity চালু (SYSTEM_ALERT_WINDOW অনুমতি থাকলে)।
 *  • ফোন চালু: সরাসরি activity চালু — অন্য অ্যাপের উপরে পপ-আপ কার্ড।
 *    (Android-এ ব্যাকগ্রাউন্ড থেকে activity চালাতে "অন্য অ্যাপের উপর দেখানো"
 *    অনুমতি লাগে; Xiaomi-তে অতিরিক্ত "ব্যাকগ্রাউন্ডে পপ-আপ" অনুমতিও লাগে।)
 */
object AlertScheduler {
    private const val PREFS = "moni_alerts"
    private const val KEY_DATA = "data"
    private const val KEY_FIRED_UPTO = "fired_upto"

    const val ACTION_FIRE = "com.example.moni_prayer.ALERT_FIRE"
    const val ACTION_TEST = "com.example.moni_prayer.ALERT_TEST"
    const val CHANNEL_ID = "moni_alert_v1"
    const val NOTIF_ID = 8801

    private const val REQ_FIRE = 7001
    private const val REQ_TEST = 7002

    // alarm দেরিতে বাজলে (বা ফোন বন্ধ ছিল) ২ মিনিটের বেশি পুরনো অ্যালার্ট আর দেখানো হয় না
    private const val GRACE_MS = 2 * 60 * 1000L

    class Alert(
        val id: Int,
        val at: Long,
        val heading: String,
        val message: String,
        val kind: String,
        val ok: String,
        val hint: String
    )

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Flutter থেকে পাওয়া তালিকা সংরক্ষণ করে alarm বসায়। কয়টা অ্যালার্ট আছে তা ফেরত দেয়। */
    fun save(context: Context, json: String): Int {
        val count = try {
            JSONObject(json).optJSONArray("alerts")?.length() ?: 0
        } catch (e: Exception) {
            return 0
        }
        prefs(context).edit().putString(KEY_DATA, json).apply()
        armNext(context)
        return count
    }

    fun clear(context: Context) {
        prefs(context).edit().remove(KEY_DATA).apply()
        try {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            am.cancel(firePendingIntent(context))
        } catch (e: Exception) {
        }
    }

    private fun load(context: Context): List<Alert> {
        val raw = prefs(context).getString(KEY_DATA, null) ?: return emptyList()
        return try {
            val root = JSONObject(raw)
            val ok = root.optString("ok", "OK")
            val hint = root.optString("hint", "")
            val arr = root.optJSONArray("alerts") ?: return emptyList()
            val out = ArrayList<Alert>()
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                out.add(
                    Alert(
                        o.optInt("id"),
                        o.optLong("at"),
                        o.optString("heading"),
                        o.optString("message"),
                        o.optString("kind"),
                        ok,
                        hint
                    )
                )
            }
            out
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun firePendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, AlertReceiver::class.java).setAction(ACTION_FIRE)
        return PendingIntent.getBroadcast(
            context, REQ_FIRE, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun setAlarm(am: AlarmManager, at: Long, pi: PendingIntent) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !am.canScheduleExactAlarms()) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            } else {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
            }
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pi)
        }
    }

    /** পরের (এখনো না-দেখানো) অ্যালার্টের জন্য alarm বসায়। */
    fun armNext(context: Context) {
        try {
            val now = System.currentTimeMillis()
            val fired = prefs(context).getLong(KEY_FIRED_UPTO, 0L)
            val next = load(context)
                .filter { it.at > fired && it.at > now - GRACE_MS }
                .minByOrNull { it.at }
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = firePendingIntent(context)
            if (next == null) {
                am.cancel(pi)
                return
            }
            setAlarm(am, maxOf(next.at, now + 1000L), pi)
        } catch (e: Exception) {
        }
    }

    private fun priority(kind: String): Int = when (kind) {
        "fard" -> 5
        "forbidden" -> 3
        "nafl" -> 2
        "roza" -> 1
        else -> 0
    }

    /** alarm বাজলে: যেসব অ্যালার্টের সময় হয়েছে সেগুলোর মধ্যে সবচেয়ে গুরুত্বপূর্ণটা দেখায়। */
    fun fireDue(context: Context) {
        try {
            val now = System.currentTimeMillis()
            val fired = prefs(context).getLong(KEY_FIRED_UPTO, 0L)
            val all = load(context)
            val passed = all.filter { it.at > fired && it.at <= now + 5000L }
            if (passed.isNotEmpty()) {
                val newest = passed.maxOf { it.at }
                prefs(context).edit().putLong(KEY_FIRED_UPTO, maxOf(fired, newest)).apply()
                val due = passed.filter { it.at >= now - GRACE_MS }
                val pick = due.maxWithOrNull(compareBy<Alert>({ priority(it.kind) }, { it.at }))
                if (pick != null) show(context, pick)
            }
        } catch (e: Exception) {
        }
        armNext(context)
    }

    // ── টেস্ট ──────────────────────────────────────────────────────────

    private fun alertFromMap(data: Map<String, String>): Alert = Alert(
        0,
        System.currentTimeMillis(),
        data["heading"] ?: "",
        data["message"] ?: "",
        data["kind"] ?: "",
        data["ok"] ?: "OK",
        data["hint"] ?: ""
    )

    /** [seconds] সেকেন্ড পরে একটা টেস্ট অ্যালার্ট (০ হলে এখনই)। */
    fun scheduleTest(context: Context, seconds: Int, data: Map<String, String>) {
        if (seconds <= 0) {
            show(context, alertFromMap(data))
            return
        }
        val intent = Intent(context, AlertReceiver::class.java).setAction(ACTION_TEST)
        for ((k, v) in data) intent.putExtra(k, v)
        val pi = PendingIntent.getBroadcast(
            context, REQ_TEST, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        setAlarm(am, System.currentTimeMillis() + seconds * 1000L, pi)
    }

    fun fireTest(context: Context, src: Intent) {
        val data = HashMap<String, String>()
        for (key in listOf("heading", "message", "kind", "ok", "hint")) {
            src.getStringExtra(key)?.let { data[key] = it }
        }
        show(context, alertFromMap(data))
    }

    // ── দেখানো ─────────────────────────────────────────────────────────

    private fun alertIntent(context: Context, a: Alert): Intent {
        val i = Intent(context, AlertActivity::class.java)
        i.addFlags(
            Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
        )
        i.putExtra("heading", a.heading)
        i.putExtra("message", a.message)
        i.putExtra("kind", a.kind)
        i.putExtra("ok", a.ok)
        i.putExtra("hint", a.hint)
        return i
    }

    fun show(context: Context, a: Alert) {
        val intent = alertIntent(context, a)
        val power = context.getSystemService(Context.POWER_SERVICE) as PowerManager
        val keyguard = context.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        val inactive = !power.isInteractive || keyguard.isKeyguardLocked

        // স্ক্রিন বন্ধ/লক: full-screen-intent notification স্ক্রিন জ্বালিয়ে activity খোলে
        if (inactive) postFullScreenNotification(context, a, intent)

        // সরাসরি চালু করার চেষ্টা — "অন্য অ্যাপের উপর দেখানো" অনুমতি (বা অ্যাপ নিজে
        // সামনে) থাকলে কাজ করে; না থাকলে সিস্টেম চুপচাপ আটকে দেয়, কোনো ক্ষতি নেই।
        try {
            context.startActivity(intent)
        } catch (e: Exception) {
        }
    }

    private fun ensureChannel(context: Context) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val ch = NotificationChannel(
            CHANNEL_ID, "পূর্ণ-পর্দা অ্যালার্ট (Full-screen alert)",
            NotificationManager.IMPORTANCE_HIGH
        )
        ch.description = "লক স্ক্রিনে পূর্ণ পর্দা জুড়ে নামাজ ও রোজার অ্যালার্ট"
        ch.setSound(null, null) // আওয়াজ দেয় সাধারণ নোটিফিকেশন — দুইবার বাজবে না
        ch.enableVibration(false)
        ch.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        nm.createNotificationChannel(ch)
    }

    private fun postFullScreenNotification(context: Context, a: Alert, intent: Intent) {
        try {
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (Build.VERSION.SDK_INT >= 34 && !nm.canUseFullScreenIntent()) return
            ensureChannel(context)
            val pi = PendingIntent.getActivity(
                context, NOTIF_ID, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val n = Notification.Builder(context, CHANNEL_ID)
                .setSmallIcon(R.drawable.ic_stat_prayer)
                .setContentTitle(a.heading)
                .setContentText(a.message.replace('\n', ' '))
                .setCategory(Notification.CATEGORY_ALARM)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setAutoCancel(true)
                .setContentIntent(pi)
                .setFullScreenIntent(pi, true)
                .setTimeoutAfter(60_000L)
                .build()
            nm.notify(NOTIF_ID, n)
        } catch (e: Exception) {
        }
    }
}
