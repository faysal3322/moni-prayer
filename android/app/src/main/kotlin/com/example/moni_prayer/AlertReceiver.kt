package com.example.moni_prayer

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** alarm বাজা, ফোন রিস্টার্ট, অ্যাপ আপডেট, সময়/টাইমজোন বদল — সবকিছুর প্রবেশপথ। */
class AlertReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        try {
            when (intent?.action) {
                AlertScheduler.ACTION_FIRE -> AlertScheduler.fireDue(context)
                AlertScheduler.ACTION_TEST -> AlertScheduler.fireTest(context, intent)
                else -> AlertScheduler.armNext(context) // boot, package replaced, time changed
            }
        } catch (e: Exception) {
        }
    }
}
