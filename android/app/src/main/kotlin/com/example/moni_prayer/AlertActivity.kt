package com.example.moni_prayer

import android.app.Activity
import android.app.KeyguardManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView

/**
 * পূর্ণ-পর্দা অ্যালার্ট:
 *  • লক স্ক্রিন/স্ক্রিন বন্ধ থাকলে → পুরো পৃষ্ঠা জুড়ে (লোগো, বড় শিরোনাম, বার্তা);
 *    উপরের দিকে টেনে বা বাটনে চেপে বন্ধ করা যায়।
 *  • ফোন চালু থাকলে → অন্য অ্যাপের উপরে রঙিন পপ-আপ কার্ড + বাটন।
 */
class AlertActivity : Activity() {

    private val handler = Handler(Looper.getMainLooper())
    private var downY = 0f

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showOverLockScreen()
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        render(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        render(intent)
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    @Suppress("DEPRECATION")
    private fun showOverLockScreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
    }

    private fun dp(v: Int): Int =
        TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), resources.displayMetrics
        ).toInt()

    private fun accentFor(kind: String): Int = when (kind) {
        "fard" -> Color.parseColor("#2E7D32")
        "nafl" -> Color.parseColor("#00897B")
        "forbidden" -> Color.parseColor("#C62828")
        "roza" -> Color.parseColor("#EF6C00")
        else -> Color.parseColor("#1565C0")
    }

    private fun dismiss() {
        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .cancel(AlertScheduler.NOTIF_ID)
        } catch (e: Exception) {
        }
        finish()
    }

    private fun render(src: Intent) {
        val heading = src.getStringExtra("heading") ?: ""
        val message = src.getStringExtra("message") ?: ""
        val kind = src.getStringExtra("kind") ?: ""
        val ok = src.getStringExtra("ok") ?: "OK"
        val hint = src.getStringExtra("hint") ?: ""

        // এই অ্যালার্টের জন্য পোস্ট করা full-screen notification আর লাগবে না
        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .cancel(AlertScheduler.NOTIF_ID)
        } catch (e: Exception) {
        }

        val km = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        val fullPage = km.isKeyguardLocked || !pm.isInteractive
        val accent = accentFor(kind)

        setContentView(
            if (fullPage) buildFullPage(heading, message, ok, hint, accent)
            else buildPopup(heading, message, ok, accent)
        )

        handler.removeCallbacksAndMessages(null)
        handler.postDelayed({ finish() }, 10 * 60 * 1000L)
    }

    private fun pillButton(label: String, bg: Int, fg: Int): Button {
        val b = Button(this)
        b.text = label
        b.isAllCaps = false
        b.setTextColor(fg)
        b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18f)
        b.setTypeface(null, Typeface.BOLD)
        val d = GradientDrawable()
        d.cornerRadius = dp(40).toFloat()
        d.setColor(bg)
        b.background = d
        b.setOnClickListener { dismiss() }
        return b
    }

    private fun centeredText(text: String, sp: Float, color: Int, bold: Boolean): TextView {
        val t = TextView(this)
        t.text = text
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp)
        t.setTextColor(color)
        t.gravity = Gravity.CENTER
        if (bold) t.setTypeface(null, Typeface.BOLD)
        return t
    }

    // ── পুরো পৃষ্ঠা (লক স্ক্রিন) ─────────────────────────────────────────
    private fun buildFullPage(
        heading: String, message: String, ok: String, hint: String, accent: Int
    ): View {
        val root = FrameLayout(this)
        root.setBackgroundColor(Color.parseColor("#121A1C"))

        val col = LinearLayout(this)
        col.orientation = LinearLayout.VERTICAL
        col.gravity = Gravity.CENTER
        col.setPadding(dp(28), dp(28), dp(28), dp(140))

        val icon = ImageView(this)
        icon.setImageResource(R.mipmap.ic_launcher)
        col.addView(icon, LinearLayout.LayoutParams(dp(130), dp(130)))

        val h = centeredText(heading, 40f, Color.parseColor("#EAF4FF"), true)
        val hp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        )
        hp.topMargin = dp(36)
        col.addView(h, hp)

        val m = centeredText(message, 20f, Color.parseColor("#A9B4B9"), false)
        m.setLineSpacing(0f, 1.2f)
        val mp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        )
        mp.topMargin = dp(16)
        col.addView(m, mp)

        root.addView(
            col,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT
            )
        )

        val bottom = LinearLayout(this)
        bottom.orientation = LinearLayout.VERTICAL
        bottom.gravity = Gravity.CENTER_HORIZONTAL
        bottom.setPadding(dp(28), 0, dp(28), dp(36))
        if (hint.isNotEmpty()) {
            val hv = centeredText(hint, 14f, Color.parseColor("#7C8A90"), false)
            bottom.addView(
                hv,
                LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
                )
            )
        }
        val btn = pillButton(ok, accent, Color.WHITE)
        val bp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, dp(54)
        )
        bp.topMargin = dp(14)
        bottom.addView(btn, bp)
        root.addView(
            bottom,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM
            )
        )

        // উপরের দিকে টানলে বন্ধ
        root.setOnTouchListener { _, ev ->
            if (ev.action == MotionEvent.ACTION_DOWN) {
                downY = ev.rawY
            } else if (ev.action == MotionEvent.ACTION_UP) {
                if (downY - ev.rawY > dp(100)) dismiss()
            }
            true
        }
        return root
    }

    // ── পপ-আপ কার্ড (ফোন চালু) ─────────────────────────────────────────
    private fun buildPopup(heading: String, message: String, ok: String, accent: Int): View {
        val root = FrameLayout(this)
        root.setBackgroundColor(Color.parseColor("#B3000000"))

        val card = LinearLayout(this)
        card.orientation = LinearLayout.VERTICAL
        card.gravity = Gravity.CENTER_HORIZONTAL
        card.setPadding(dp(24), dp(28), dp(24), dp(24))
        val bg = GradientDrawable()
        bg.cornerRadius = dp(28).toFloat()
        bg.setColor(accent)
        card.background = bg

        val icon = ImageView(this)
        icon.setImageResource(R.mipmap.ic_launcher)
        card.addView(icon, LinearLayout.LayoutParams(dp(76), dp(76)))

        val h = centeredText(heading, 26f, Color.WHITE, true)
        val hp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        )
        hp.topMargin = dp(18)
        card.addView(h, hp)

        val m = centeredText(message, 17f, Color.parseColor("#F2FFFFFF"), false)
        m.setLineSpacing(0f, 1.2f)
        val mp = LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT
        )
        mp.topMargin = dp(12)
        card.addView(m, mp)

        val btn = pillButton(ok, Color.WHITE, accent)
        val bp = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(54))
        bp.topMargin = dp(24)
        card.addView(btn, bp)

        val lp = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.WRAP_CONTENT,
            Gravity.CENTER
        )
        lp.setMargins(dp(24), 0, dp(24), 0)
        root.addView(card, lp)
        return root
    }
}
