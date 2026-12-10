import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../utils/alert_bridge.dart';
import '../utils/app_language.dart';
import '../utils/app_theme.dart';
import '../utils/notification_helper.dart';
import '../utils/notification_prefs.dart';

/// Settings → নোটিফিকেশন: কোন কোন notification আসবে তা বেছে নেওয়া, টেস্ট করা,
/// আর অনুমতি/ব্যাটারি সেটিংস ঠিক করার জায়গা।
class NotificationSettingsScreen extends StatefulWidget {
  final AppLanguage lang;
  const NotificationSettingsScreen({super.key, required this.lang});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> with WidgetsBindingObserver {
  bool _loaded = false;
  bool _overlayOk = false;

  Future<void> _refreshOverlay() async {
    final ok = await AlertBridge.canDrawOverlays();
    if (mounted) setState(() => _overlayOk = ok);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // অনুমতির সেটিংস থেকে ফিরে এলে অবস্থা আবার দেখে নেওয়া
    if (state == AppLifecycleState.resumed) _refreshOverlay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshOverlay();
    NotificationPrefs.load().then((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  Future<void> _toggle(Future<void> Function(bool) setter, bool v) async {
    await setter(v);
    if (mounted) setState(() {});
    // চালু/বন্ধ বদলালে সাথে সাথে নতুন করে schedule
    await NotificationHelper.schedulePrayerNotifications();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppTheme.completed,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'নোটিফিকেশন' : 'Notifications')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _title(isBn ? 'কোন নোটিফিকেশন আসবে' : 'Which notifications'),
                const SizedBox(height: 8),
                _switch(
                  isBn ? 'ফরজ নামাজের ওয়াক্ত' : 'Prayer times',
                  isBn
                      ? 'ফজর, যুহর, আসর, মাগরিব, ইশা — ওয়াক্ত শুরুতে'
                      : 'Fajr, Dhuhr, Asr, Maghrib, Isha — when each starts',
                  NotificationPrefs.fard,
                  (v) => _toggle(NotificationPrefs.setFard, v),
                ),
                _switch(
                  isBn ? 'নফল নামাজ' : 'Nafl prayers',
                  isBn
                      ? 'ইশরাক, দুহা/চাশত, আওওয়াবিন, তাহাজ্জুদ, জুমআর প্রস্তুতি'
                      : 'Ishraq, Duha/Chasht, Awwabin, Tahajjud, Jumu\'ah prep',
                  NotificationPrefs.nafl,
                  (v) => _toggle(NotificationPrefs.setNafl, v),
                ),
                _switch(
                  isBn ? 'নিষিদ্ধ সময়' : 'Forbidden times',
                  isBn
                      ? 'সূর্যোদয়, দুপুর (ইস্তিওয়া), সূর্যাস্তের আগে'
                      : 'Sunrise, zenith, just before sunset',
                  NotificationPrefs.forbidden,
                  (v) => _toggle(NotificationPrefs.setForbidden, v),
                ),
                _switch(
                  isBn ? 'রোজার অনুস্মারক' : 'Fasting reminders',
                  isBn
                      ? 'আইয়ামে বীজ (১৩-১৪-১৫), সোম-বৃহস্পতিবার, আরাফা, আশুরা, রমজান — আগের সন্ধ্যায় (মাগরিবের পর)'
                      : 'Ayyam al-Bid (13-14-15), Mon/Thu, Arafah, Ashura, Ramadan — the evening before (after Maghrib)',
                  NotificationPrefs.roza,
                  (v) => _toggle(NotificationPrefs.setRoza, v),
                ),
                _switch(
                  isBn ? 'সেহরি ও ইফতার' : 'Sehri & Iftar',
                  isBn
                      ? 'শুধু রোজার দিনে — সেহরি শেষ হতে ৩০ মিনিট বাকি, সেহরি শেষ, ইফতার'
                      : 'Only on fasting days — 30 min warning, Sehri end, Iftar',
                  NotificationPrefs.sehriIftar,
                  (v) => _toggle(NotificationPrefs.setSehriIftar, v),
                ),
                const SizedBox(height: 20),
                _title(isBn ? 'স্ক্রিন বন্ধ থাকলে' : 'When screen is off'),
                const SizedBox(height: 8),
                _switch(
                  isBn ? 'পূর্ণ-পর্দা অ্যালার্ট' : 'Full-screen alerts',
                  isBn
                      ? 'লক/বন্ধ স্ক্রিনে পুরো পৃষ্ঠা জুড়ে (টান দিলে চলে যায়), ফোন চালু থাকলে পপ-আপ কার্ড — প্রতিটা নামাজ, নিষিদ্ধ সময়, রোজা ও সেহরি-ইফতারে'
                      : 'Full page on the lock screen (swipe up to dismiss), pop-up card when the phone is on — for every prayer, forbidden time, fast, sehri & iftar',
                  NotificationPrefs.wakeScreen,
                  (v) async {
                    await _toggle(NotificationPrefs.setWakeScreen, v);
                    if (v) await NotificationHelper.requestAllPermissions();
                  },
                ),
                _button(
                  _overlayOk ? Icons.check_circle : Icons.layers,
                  _overlayOk
                      ? (isBn ? '"অন্য অ্যাপের উপর দেখানো" অনুমতি দেওয়া আছে' : '"Display over other apps" is allowed')
                      : (isBn ? '"অন্য অ্যাপের উপর দেখানো" অনুমতি দিন (ফোন চালু থাকলে পপ-আপের জন্য)' : 'Allow "Display over other apps" (for pop-ups while the phone is on)'),
                  () async {
                    await AlertBridge.requestOverlay();
                  },
                ),
                _button(
                  Icons.phone_android,
                  isBn ? 'Xiaomi: "ব্যাকগ্রাউন্ডে পপ-আপ" ও "লক স্ক্রিনে দেখান" অনুমতি খুলুন' : 'Xiaomi: open "pop-up in background" & "lock screen" permissions',
                  () async {
                    await AlertBridge.openMiuiPermissions();
                  },
                ),
                _button(
                  Icons.fullscreen,
                  isBn ? 'পূর্ণ-পর্দা অ্যালার্ট টেস্ট (১০ সেকেন্ড পরে)' : 'Test full-screen alert (in 10 seconds)',
                  () async {
                    final ok = await AlertBridge.test(
                      seconds: 10,
                      heading: isBn ? 'আসর' : 'Asr',
                      message: isBn
                          ? 'আসর এর ওয়াক্ত শুরু হয়েছে\n০৩:৩৪ PM - ০৫:১০ PM'
                          : 'Asr time has started\n03:34 PM - 05:10 PM',
                      kind: 'fard',
                      ok: isBn ? 'ঠিক আছে' : 'OK',
                      hint: isBn ? 'বন্ধ করতে উপরের দিকে টানুন' : 'Swipe up to dismiss',
                    );
                    _snack(ok
                        ? (isBn ? '১০ সেকেন্ডে আসবে — এখন ফোন লক করুন, অথবা অন্য অ্যাপে চলে যান' : 'Arrives in 10 seconds — lock the phone or switch to another app')
                        : (isBn ? 'এই ফোনে পূর্ণ-পর্দা অ্যালার্ট চালু করা যায়নি' : 'Full-screen alerts are unavailable on this device'));
                  },
                ),
                const SizedBox(height: 20),
                _title(isBn ? 'পরীক্ষা ও অনুমতি' : 'Test & permissions'),
                const SizedBox(height: 8),
                _button(
                  Icons.notifications_active,
                  isBn
                      ? 'টেস্ট নোটিফিকেশন (১৫ সেকেন্ড পরে)'
                      : 'Test notification (in 15 seconds)',
                  () async {
                    final err = await NotificationHelper.showNow();
                    await NotificationHelper.scheduleTest(seconds: 15);
                    _snack(err == null
                        ? (isBn
                            ? 'একটা নোটিফিকেশন এখনই দেখানো হয়েছে। আরেকটা ১৫ সেকেন্ডে আসবে — ফোন লক করে অপেক্ষা করুন'
                            : 'One shown now; another arrives in 15 seconds — lock the phone and wait')
                        : (isBn ? 'ত্রুটি: $err' : 'Error: $err'));
                  },
                ),
                _button(
                  Icons.verified_user,
                  isBn ? 'নোটিফিকেশনের অনুমতি দিন' : 'Grant notification permissions',
                  () async {
                    await NotificationHelper.requestAllPermissions();
                    await NotificationHelper.schedulePrayerNotifications();
                    _snack(isBn ? 'নোটিফিকেশন আবার সাজানো হয়েছে' : 'Notifications re-scheduled');
                  },
                ),
                _button(
                  Icons.battery_saver,
                  isBn ? 'ব্যাটারি সীমাবদ্ধতা বন্ধ করুন' : 'Disable battery restrictions',
                  () async {
                    await Permission.ignoreBatteryOptimizations.request();
                  },
                ),
                _button(
                  Icons.refresh,
                  isBn ? 'এখনই নোটিফিকেশন নতুন করে সাজান' : 'Re-schedule notifications now',
                  () async {
                    await NotificationHelper.schedulePrayerNotifications();
                    final c = await NotificationHelper.pendingCount();
                    final e = NotificationHelper.lastError;
                    _snack(isBn
                        ? 'বসানো হয়েছে: $c টি${e == null ? '' : '\nত্রুটি: $e'}'
                        : 'Scheduled: $c${e == null ? '' : '\nError: $e'}');
                  },
                ),
                const SizedBox(height: 20),
                _title(isBn ? 'Xiaomi / Redmi / POCO ফোনে' : 'On Xiaomi / Redmi / POCO phones'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Text(
                    isBn
                        ? 'MIUI/HyperOS ফোনে নোটিফিকেশন ঠিকমতো আসতে এগুলো চালু করুন:\n\n'
                            '১. সেটিংস → অ্যাপস → অ্যাপ ম্যানেজ → MONI PRAYER → অটোস্টার্ট: চালু\n'
                            '২. একই পেজে ব্যাটারি সেভার → "কোনো সীমাবদ্ধতা নেই" (No restrictions)\n'
                            '৩. নোটিফিকেশন → MONI PRAYER → প্রতিটা ক্যাটাগরিতে "লক স্ক্রিনে দেখান" ও "ফ্লোটিং/পপ-আপ নোটিফিকেশন" চালু\n'
                            '৪. অন্যান্য অনুমতি → "লক স্ক্রিনে দেখান" ও "ব্যাকগ্রাউন্ডে পপ-আপ উইন্ডো দেখান": অনুমতি দিন\n'
                            '৫. রিসেন্ট অ্যাপসে MONI PRAYER-কে লক (🔒) করে রাখুন'
                        : 'To get reliable notifications on MIUI/HyperOS:\n\n'
                            '1. Settings → Apps → Manage apps → MONI PRAYER → Autostart: On\n'
                            '2. Battery saver → "No restrictions"\n'
                            '3. Notifications → MONI PRAYER → for each category enable "Show on lock screen" and "Floating notifications"\n'
                            '4. Other permissions → allow "Show on lock screen" and "Display pop-up windows while running in the background"\n'
                            '5. Lock MONI PRAYER (🔒) in the recent apps screen',
                    style: TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _title(String t) => Text(t,
      style: TextStyle(
          color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 15));

  Widget _switch(String title, String subtitle, bool value,
      Future<void> Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: SwitchListTile(
        value: value,
        onChanged: (v) => onChanged(v),
        activeColor: AppTheme.accent,
        title: Text(title,
            style: TextStyle(
                color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5)),
      ),
    );
  }

  Widget _button(IconData icon, String label, Future<void> Function() onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(label, textAlign: TextAlign.center),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
