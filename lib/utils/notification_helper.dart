import 'dart:ui' show Color;

import 'package:adhan/adhan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'alert_bridge.dart';
import 'app_language.dart';
import 'date_helper.dart';
import 'notification_prefs.dart';
import 'prayer_time_helper.dart';
import 'time_format_prefs.dart';

// ════════════════════════════════════════════════════════════════════════
//  MONI PRAYER — Notification system
// ════════════════════════════════════════════════════════════════════════
//
//  কী কী notification আসে (প্রতিটার চালু/বন্ধ Settings → নোটিফিকেশন থেকে):
//
//  ১. ফরজ নামাজ (NotificationPrefs.fard)
//     ফজর, যুহর (শুক্রবারে যুহর/জুমআ), আসর, মাগরিব, ইশা — প্রতিটা ওয়াক্তের
//     শুরুতে। বডিতে "শুরু - শেষ" সময় থাকে।
//
//  ২. নফল নামাজ (NotificationPrefs.nafl)
//     ইশরাক, দুহা/চাশত, আওওয়াবিন, তাহাজ্জুদ, আর শুক্রবারে জুমআর প্রস্তুতি।
//
//  ৩. নিষিদ্ধ সময় (NotificationPrefs.forbidden)
//     সূর্যোদয়, ইস্তিওয়া/যাওয়াল (দুপুর), সূর্যাস্তের আগের সময় — শুরুতে।
//
//  ৪. রোজা (NotificationPrefs.roza) — হিজরি দিন মাগরিবে বদলায়, তাই
//     মাগরিবের ৩০ মিনিট পর "আগামীকাল …" অনুস্মারক আসে:
//        • আইয়ামে বীজ: ১৩, ১৪, ১৫ তারিখ শুরু হলে (তিন দিনই)
//        • প্রতি সোমবার ও বৃহস্পতিবার (নফল রোজা)
//        • আরাফার রোজা (৯ জুলহিজ্জাহ), আশুরা (৯, ১০ মুহাররম)
//        • রমজানের প্রতিটা দিন
//
//  ৫. সেহরি/ইফতার (NotificationPrefs.sehriIftar) — শুধু রোজার দিনে:
//     সেহরি শেষ হতে ৩০ মিনিট বাকি, সেহরি শেষ, ইফতারের সময়।
//
//  কীভাবে ফোনের উপর থেকে নেমে আসে / lock screen-এ দেখায়:
//   • প্রতিটা ক্যাটাগরির আলাদা channel, importance = max/high → heads-up
//     (উপর থেকে নেমে আসা ব্যানার)।
//   • visibility = public → lock screen-এ পুরো লেখা দেখায়।
//   • fullScreenIntent (NotificationPrefs.wakeScreen) → স্ক্রিন বন্ধ বা
//     লক থাকলে স্ক্রিন জ্বলে উঠে lock screen-এ notification দেখায়।
//
//  নির্ভরযোগ্যতা:
//   • এখন থেকে ১৪ দিন আগে পর্যন্ত schedule থাকে (প্রতিবার অ্যাপ খুললে/
//     ফিরে এলে নতুন করে বসে), তাই কয়েকদিন অ্যাপ না খুললেও চলে।
//   • ফোন রিস্টার্ট হলে plugin-এর boot receiver আবার চালু করে।
//   • ১৪তম দিনে একটা "অ্যাপটা একবার খুলুন" রিমাইন্ডারও থাকে।
// ════════════════════════════════════════════════════════════════════════

class _ChannelDef {
  final String id;
  final String name;
  final String description;
  final Importance importance;
  final Priority priority;
  const _ChannelDef(
      this.id, this.name, this.description, this.importance, this.priority);
}

class _Notif {
  final String channel;
  final String title;

  /// পূর্ণ-পর্দা অ্যালার্টের বড় শিরোনাম (না দিলে [title])।
  final String? heading;

  /// lock screen/ভাঁজ-করা অবস্থায় দেখানো ছোট লেখা (এক লাইনে ধরে এমন)।
  final String body;

  /// ভাঁজ খুললে দেখানো পূর্ণ লেখা (না দিলে [body]-ই)।
  final String? detail;
  final DateTime at;

  /// true হলে "alarm" category (Do Not Disturb-এও ফরজ নামাজ পৌঁছাতে পারে)।
  final bool alarmCategory;

  /// true হলে (এবং wakeScreen চালু থাকলে) full-screen intent দিয়ে স্ক্রিন জাগায়।
  final bool wake;

  const _Notif({
    required this.channel,
    required this.title,
    this.heading,
    required this.body,
    this.detail,
    required this.at,
    this.alarmCategory = false,
    this.wake = true,
  });
}

class _RozaPick {
  final String kind; // ramadan | arafah | ashura | beed | monday | thursday
  final int n; // ramadan দিন / আশুরার তারিখ / বীজের ক্রম
  final String? extra; // monday | thursday — মূল রোজার সাথে সোম/বৃহস্পতিও হলে
  const _RozaPick(this.kind, this.n, [this.extra]);
}

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ── Channels ────────────────────────────────────────────────────────────
  // Android 8+ এ channel-এর importance একবার তৈরি হলে অ্যাপ থেকে বদলানো যায়
  // না। আগের 'moni_prayer_channel' পুরনো সেটিংসে তৈরি ছিল, তাই নতুন id (_v2)
  // দিয়ে সঠিক importance সহ আবার তৈরি করা হয়েছে এবং পুরনোটা মুছে ফেলা হয়।
  static const String _chWaqt = 'moni_waqt_v2';
  static const String _chNafl = 'moni_nafl_v2';
  static const String _chForbidden = 'moni_forbidden_v2';
  static const String _chRoza = 'moni_roza_v2';
  static const String _chGeneral = 'moni_general_v2';
  static const String _legacyChannel = 'moni_prayer_channel';

  static const Map<String, _ChannelDef> _channels = {
    _chWaqt: _ChannelDef(_chWaqt, 'নামাজের ওয়াক্ত (Prayer time)',
        'ফজর, যুহর, আসর, মাগরিব ও ইশার ওয়াক্ত শুরুর নোটিফিকেশন',
        Importance.max, Priority.max),
    _chNafl: _ChannelDef(_chNafl, 'নফল নামাজ (Nafl prayers)',
        'ইশরাক, দুহা, আওওয়াবিন, তাহাজ্জুদ ও জুমআর অনুস্মারক',
        Importance.high, Priority.high),
    _chForbidden: _ChannelDef(_chForbidden, 'নিষিদ্ধ সময় (Forbidden times)',
        'নামাজের নিষিদ্ধ সময় শুরুর সতর্কতা',
        Importance.high, Priority.high),
    _chRoza: _ChannelDef(_chRoza, 'রোজা, সেহরি ও ইফতার (Fasting)',
        'আইয়ামে বীজ, সোম-বৃহস্পতিবার, আরাফা, আশুরা, রমজান, সেহরি ও ইফতার',
        Importance.high, Priority.high),
    _chGeneral: _ChannelDef(_chGeneral, 'সাধারণ (General)',
        'অ্যাপ সংক্রান্ত সাধারণ অনুস্মারক',
        Importance.defaultImportance, Priority.defaultPriority),
  };

  static const String _smallIcon = 'ic_stat_prayer';
  static const Color _brandColor = Color(0xFF2E7D32);

  /// কত দিন আগে থেকে schedule করা হবে। প্রতিদিন গড়ে ১৪-১৬টা notification →
  /// ১৪ দিনে ~২২০টা; Android-এর সীমা (৫০০ alarm) এর অনেক নিচে।
  static const int _daysAhead = 14;
  static const int _maxScheduled = 450;

  static const int _testId = 999001;
  static const String _kLastScheduleMs = 'notif_last_schedule_ms';
  static const String _kFsiAsked = 'notif_fsi_asked';

  /// শেষ schedule-এ প্রথম যে ত্রুটি হয়েছিল (Settings-এ দেখানোর জন্য)।
  static String? lastError;

  static Future<void>? _initFuture;
  /// native পূর্ণ-পর্দা অ্যালার্ট চালু থাকলে প্লাগিনের নিজের full-screen intent বন্ধ
  /// (নইলে একই সময়ে দুটো পূর্ণ-পর্দা খুলত)।
  static bool _nativeAlerts = false;

  static bool _busy = false;
  static bool _rerun = false;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  // ════════════════════════════════════════════════════════════════════
  //  Init / permissions
  // ════════════════════════════════════════════════════════════════════

  static Future<void> init() => _initFuture ??= _doInit();

  static Future<void> _doInit() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    } catch (_) {
      // সময় নির্ভুল থাকে কারণ নিচে সবসময় absolute instant দিয়ে schedule হয়।
    }

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(initSettings);

    final android = _android;
    if (android == null) return;

    try {
      await android.deleteNotificationChannel(_legacyChannel);
    } catch (_) {}

    for (final c in _channels.values) {
      await android.createNotificationChannel(AndroidNotificationChannel(
        c.id,
        c.name,
        description: c.description,
        importance: c.importance,
        playSound: true,
        enableVibration: true,
        enableLights: true,
      ));
    }
  }

  /// অ্যাপ চালুর সময় একবার: notification + exact alarm অনুমতি, আর (প্রথমবার
  /// মাত্র) Android 14+ এর full-screen intent অনুমতি। বারবার বিরক্ত করে না।
  static Future<void> requestPermission() async {
    await init();
    final android = _android;
    if (android == null) return;
    await android.requestNotificationsPermission();
    await android.requestExactAlarmsPermission();

    await NotificationPrefs.load();
    final prefs = await SharedPreferences.getInstance();
    final asked = prefs.getBool(_kFsiAsked) ?? false;
    if (NotificationPrefs.wakeScreen && !asked) {
      await prefs.setBool(_kFsiAsked, true);
      try {
        await android.requestFullScreenIntentPermission();
      } catch (_) {}
    }
  }

  /// Settings-এর "অনুমতি দিন" বাটন — সবগুলো অনুমতি আবার চায়।
  static Future<void> requestAllPermissions() async {
    await init();
    final android = _android;
    if (android == null) return;
    await android.requestNotificationsPermission();
    await android.requestExactAlarmsPermission();
    try {
      await android.requestFullScreenIntentPermission();
    } catch (_) {}
  }

  // ════════════════════════════════════════════════════════════════════
  //  Public scheduling API
  // ════════════════════════════════════════════════════════════════════

  /// সব notification নতুন করে schedule করে (আগেরগুলো বাতিল করে)।
  /// একসাথে দুবার চললে দ্বিতীয়টা অপেক্ষা করে — duplicate হয় না।
  static Future<void> schedulePrayerNotifications() async {
    if (_busy) {
      _rerun = true;
      return;
    }
    _busy = true;
    try {
      do {
        _rerun = false;
        await _scheduleAll();
      } while (_rerun);
    } finally {
      _busy = false;
    }
  }

  /// অ্যাপ ব্যাকগ্রাউন্ড থেকে ফিরলে কল করুন — শেষ schedule ৬ ঘণ্টার বেশি
  /// আগের হলে নতুন করে বসায় (সময়/লোকেশন বদলালেও ঠিক থাকে)।
  static Future<void> ensureFresh() async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_kLastScheduleMs) ?? 0;
    final age = DateTime.now().millisecondsSinceEpoch - last;
    if (age > const Duration(hours: 6).inMilliseconds) {
      await schedulePrayerNotifications();
    }
  }

  /// টেস্ট: [seconds] সেকেন্ড পরে একটা notification। ফোন লক করে স্ক্রিন বন্ধ
  /// রেখে অপেক্ষা করলে lock screen-এ আসা ও স্ক্রিন জ্বলে ওঠা যাচাই করা যায়।
  static Future<void> scheduleTest({int seconds = 15}) async {
    await init();
    await NotificationPrefs.load();
    await TimeFormatPrefs.load();
    final isBn = await _isBangla();
    final at = DateTime.now().add(Duration(seconds: seconds));
    final n = _Notif(
      channel: _chWaqt,
      title: isBn ? 'টেস্ট নোটিফিকেশন' : 'Test notification',
      body: isBn ? 'ঠিকমতো কাজ করছে' : 'Working correctly',
      detail: isBn
          ? 'নোটিফিকেশন ঠিকমতো কাজ করছে। সময়: ${_fmt(at, true)}'
          : 'Notifications are working. Time: ${_fmt(at, false)}',
      at: at,
      alarmCategory: true,
    );
    await _scheduleOne(_testId, n, AndroidScheduleMode.exactAllowWhileIdle);
  }

  /// এখন সিস্টেমে কয়টা notification schedule হয়ে আছে।
  static Future<int> pendingCount() async {
    try {
      await init();
      return (await _plugin.pendingNotificationRequests()).length;
    } catch (e) {
      lastError = e.toString();
      return -1;
    }
  }

  /// এখনই একটা notification দেখায় (schedule ছাড়া) — channel/আইকন/অনুমতি
  /// ঠিক আছে কি না যাচাইয়ের জন্য। ত্রুটি হলে তার লেখা ফেরত দেয়, নইলে null।
  static Future<String?> showNow() async {
    try {
      await init();
      await NotificationPrefs.load();
      final isBn = await _isBangla();
      final n = _Notif(
        channel: _chWaqt,
        title: isBn ? 'এখনই টেস্ট' : 'Instant test',
        body: isBn ? 'এই নোটিফিকেশন সরাসরি দেখানো হয়েছে।' : 'Shown directly.',
        at: DateTime.now(),
        alarmCategory: true,
      );
      await _plugin.show(
          _testId + 1, n.title, n.body, NotificationDetails(android: _details(n)));
      return null;
    } catch (e) {
      lastError = e.toString();
      return e.toString();
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ════════════════════════════════════════════════════════════════════
  //  Building the list
  // ════════════════════════════════════════════════════════════════════

  static Future<bool> _isBangla() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('language') ?? 'bn') == 'bn';
  }

  static Future<void> _scheduleAll() async {
    lastError = null;
    await init();
    await NotificationPrefs.load();
    await TimeFormatPrefs.load();

    final prefs = await SharedPreferences.getInstance();
    final isBn = await _isBangla();
    final adjust = prefs.getInt('hijri_adjust') ?? 0;

    // GPS একবার ডেকে cache আপডেট করা হয়; এরপর সব দিনের হিসাব ঐ cache থেকে।
    try {
      await PrayerTimeHelper.getPrayerTimes();
    } catch (_) {}
    final List<PrayerTimes> all;
    try {
      // index 0 = গতকাল, 1 = আজ ... (তাহাজ্জুদ ও "গতকাল সন্ধ্যার রোজা-হিসাব"
      // এর জন্য গতকালও লাগে; শেষে +১ দিন লাগে "পরের ফজর" এর জন্য)
      all = await PrayerTimeHelper.getPrayerTimesRange(
          days: _daysAhead + 2, startOffset: -1);
    } catch (e) {
      lastError = 'prayer times: $e';
      return; // সময়ই বের করা গেল না — আগের schedule যেমন আছে থাকুক
    }

    final items = _buildAll(all, isBn, adjust);

    // এই পর্যন্ত সব ঠিক — এবার পুরনো সব বাতিল করে নতুন বসাই।
    await _plugin.cancelAll();

    final android = _android;
    bool canExact = false;
    try {
      canExact = await android?.canScheduleExactNotifications() ?? false;
    } catch (_) {}
    final mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    final now = DateTime.now();
    final upcoming = items.where((n) => n.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));

    final capped = upcoming.take(_maxScheduled).toList();

    // পূর্ণ-পর্দা অ্যালার্ট (native) — আগে এটা বসে, যাতে নিচের সাধারণ
    // নোটিফিকেশনে প্লাগিনের নিজের full-screen intent বন্ধ রাখা যায়।
    await _syncNativeAlerts(capped, isBn);

    int id = 1;
    for (final n in capped) {
      await _scheduleOne(id++, n, mode);
    }

    await prefs.setInt(_kLastScheduleMs, DateTime.now().millisecondsSinceEpoch);
  }

  static String _kindOf(String channel) {
    switch (channel) {
      case _chWaqt:
        return 'fard';
      case _chNafl:
        return 'nafl';
      case _chForbidden:
        return 'forbidden';
      case _chRoza:
        return 'roza';
      default:
        return 'general';
    }
  }

  /// সময় হলে লক স্ক্রিনে পুরো পৃষ্ঠা / ফোন চালু থাকলে পপ-আপ কার্ড দেখানোর
  /// জন্য অ্যালার্টের তালিকা native (Kotlin) অংশে পাঠায়।
  static Future<void> _syncNativeAlerts(List<_Notif> list, bool isBn) async {
    if (!NotificationPrefs.wakeScreen) {
      await AlertBridge.cancel();
      _nativeAlerts = false;
      return;
    }
    final alerts = <Map<String, dynamic>>[];
    int i = 1;
    for (final n in list) {
      if (!n.wake) continue;
      final detail = n.detail ?? n.body;
      alerts.add({
        'id': i++,
        'at': n.at.millisecondsSinceEpoch,
        'heading': n.heading ?? n.title,
        'message': n.heading != null ? '${n.title}\n$detail' : detail,
        'kind': _kindOf(n.channel),
      });
    }
    final count = await AlertBridge.schedule(
      alerts,
      ok: isBn ? 'ঠিক আছে' : 'OK',
      hint: isBn ? 'বন্ধ করতে উপরের দিকে টানুন' : 'Swipe up to dismiss',
    );
    _nativeAlerts = count != null;
    if (count == null) {
      lastError ??= 'native alert unavailable';
    }
  }

  static List<_Notif> _buildAll(
      List<PrayerTimes> all, bool isBn, int adjust) {
    final out = <_Notif>[];
    final now = DateTime.now();

    // all[0] = গতকাল (offset -1) ... all[k+1] = offset k
    PrayerTimes t(int offset) => all[offset + 1];
    DateTime dayOf(int offset) =>
        DateTime(now.year, now.month, now.day + offset);

    final lang = AppLanguage(isBn ? 'bn' : 'en');

    // ── রোজার হিসাব: প্রতিটা সন্ধ্যার (মাগরিবের পরের) জন্য "আগামীকাল"-এর তথ্য ──
    final picks = <String, _RozaPick>{}; // fastDate(yyyy-MM-dd) → pick
    final infos = <int, RozaCardInfo>{}; // evening offset → info
    for (int e = -1; e < _daysAhead; e++) {
      final pt = t(e);
      final info = DateHelper.rozaCardInfo(
        now: pt.maghrib.add(const Duration(minutes: 1)),
        maghrib: pt.maghrib,
        fajr: pt.fajr,
        adjust: adjust,
      );
      infos[e] = info;
      final pick = _pickRoza(info);
      if (pick != null) picks[DateHelper.dateKey(info.fastDate)] = pick;
    }

    for (int d = -1; d < _daysAhead; d++) {
      final pt = t(d);
      final nextFajr = t(d + 1).fajr;
      final date = dayOf(d);
      final isFriday = date.weekday == DateTime.friday;

      // ── তাহাজ্জুদ (রাতের শেষ তৃতীয়াংশ; মাগরিব → পরের ফজরের ২/৩ পার হলে) ──
      if (NotificationPrefs.nafl) {
        final nightMs = nextFajr.difference(pt.maghrib).inMilliseconds;
        final tahajjudStart =
            pt.maghrib.add(Duration(milliseconds: (nightMs * 2 / 3).round()));
        out.add(_Notif(
          channel: _chNafl,
          heading: isBn ? 'তাহাজ্জুদ' : 'Tahajjud',
          title: isBn
              ? 'তাহাজ্জুদ : ওয়াক্ত শুরু @ ${_fmt(tahajjudStart, true)}'
              : 'Tahajjud : time starts @ ${_fmt(tahajjudStart, false)}',
          body: isBn
              ? 'ওয়াক্ত শেষ: ${_fmt(nextFajr, true)}'
              : 'Ends: ${_fmt(nextFajr, false)}',
          detail: isBn
              ? 'এখন তাহাজ্জুদের সময় — অযু করে তাহাজ্জুদের সালাত আদায় করে নিন। রাসূলুল্লাহ ﷺ দুই রাকাত দুই রাকাত করে আদায় করতেন — কখনো ৪, কখনো ৮, কখনো ১২ রাকাত। এটাই দোয়া কবুলের সর্বোত্তম সময়।\nওয়াক্ত শেষ: ${_fmt(nextFajr, true)}'
              : 'Tahajjud time has started — make wudu and pray. The Prophet ﷺ prayed in sets of 2 rakats — sometimes 4, 8 or 12. This is the best time for dua to be accepted.\nEnds: ${_fmt(nextFajr, false)}',
          at: tahajjudStart,
        ));
      }

      // ── সন্ধ্যার রোজা-অনুস্মারক (আগামীকালের জন্য) ──
      if (d >= 0 && NotificationPrefs.roza) {
        final info = infos[d]!;
        final pick = _pickRoza(info);
        if (pick != null) {
          final text = _rozaText(pick, info.fastDate, isBn, lang);
          out.add(_Notif(
            channel: _chRoza,
            title: text[0],
            body: text[1],
            detail: text[2],
            at: pt.maghrib.add(const Duration(minutes: 30)),
          ));
        }
      }

      // আজকের বাকি সব শুধু d >= 0 এর জন্য
      if (d < 0) continue;

      // ── ফরজ ওয়াক্ত ──
      if (NotificationPrefs.fard) {
        void fard(String key, DateTime start, DateTime end) {
          final name = _waqtName(key, isBn, isFriday);
          out.add(_Notif(
            channel: _chWaqt,
            heading: name,
            title: isBn
                ? '$name এর ওয়াক্ত শুরু হয়েছে'
                : '$name time has started',
            body: '${_fmt(start, isBn)} - ${_fmt(end, isBn)}',
            at: start,
            alarmCategory: true,
          ));
        }

        fard('fajr', pt.fajr, pt.sunrise);
        fard('dhuhr', pt.dhuhr, pt.asr);
        fard('asr', pt.asr, pt.maghrib);
        fard('maghrib', pt.maghrib, pt.isha);
        fard('isha', pt.isha, nextFajr);
      }

      // সময়ের কাঠামো (home screen-এর হিসাবের সাথে হুবহু এক)
      final sunriseForbiddenEnd = pt.sunrise.add(const Duration(minutes: 15));
      final ishraqStart = sunriseForbiddenEnd;
      final ishraqEnd = pt.sunrise.add(const Duration(minutes: 45));
      final duhaStart = ishraqEnd;
      final zawalStart = pt.dhuhr.subtract(const Duration(minutes: 5));
      final sunsetForbiddenStart =
          pt.maghrib.subtract(const Duration(minutes: 15));

      // ── নিষিদ্ধ সময় (শুধু শুরুতে; শেষ হওয়ার সময় বডিতে লেখা থাকে) ──
      if (NotificationPrefs.forbidden) {
        void forbidden(DateTime start, DateTime end, String reasonBn,
            String reasonEn) {
          out.add(_Notif(
            channel: _chForbidden,
            heading: isBn ? 'নিষিদ্ধ সময়' : 'Forbidden time',
            title: isBn
                ? 'সালাতের নিষিদ্ধ সময় : শুরু @ ${_fmt(start, true)}'
                : 'Forbidden prayer time : starts @ ${_fmt(start, false)}',
            body: isBn
                ? 'এ সময়ে সালাত আদায় করা নিষিদ্ধ'
                : 'Praying is forbidden now',
            detail: isBn
                ? '$reasonBn এ সময়ে সালাত আদায় করা নিষিদ্ধ।\nশেষ হবে: ${_fmt(end, true)}'
                : '$reasonEn Praying is forbidden at this time.\nEnds: ${_fmt(end, false)}',
            at: start,
          ));
        }

        forbidden(pt.sunrise, sunriseForbiddenEnd, 'সূর্যোদয়ের সময়।',
            'Sunrise.');
        forbidden(zawalStart, pt.dhuhr, 'সূর্য ঠিক মাথার উপরে (ইস্তিওয়া)।',
            'The sun is at its zenith.');
        forbidden(sunsetForbiddenStart, pt.maghrib,
            'সূর্যাস্তের আগের সময়।', 'Just before sunset.');
      }

      // ── নফল নামাজ ──
      if (NotificationPrefs.nafl) {
        final prep = isBn
            ? 'মিসওয়াক করে অযু করুন। নামাজের প্রস্তুতি নিন।'
            : 'Use miswak and make wudu. Get ready for prayer.';

        // ইশরাক
        out.add(_Notif(
          channel: _chNafl,
          heading: isBn ? 'ইশরাক' : 'Ishraq',
          title: isBn
              ? 'ইশরাক : ওয়াক্ত শুরু @ ${_fmt(ishraqStart, true)}'
              : 'Ishraq : time starts @ ${_fmt(ishraqStart, false)}',
          body: isBn
              ? 'ওয়াক্ত শেষ: ${_fmt(ishraqEnd, true)}'
              : 'Ends: ${_fmt(ishraqEnd, false)}',
          detail: isBn
              ? '$prep\nফজরের পর জিকিরে বসে থেকে সূর্যোদয়ের পর ২ রাকাত পড়লে পূর্ণ হজ্জ ও উমরার সওয়াব (তিরমিযী)।\nওয়াক্ত শেষ: ${_fmt(ishraqEnd, true)}'
              : '$prep\nSitting in dhikr after Fajr, then praying 2 rakats after sunrise earns the reward of a complete Hajj and Umrah (Tirmidhi).\nEnds: ${_fmt(ishraqEnd, false)}',
          at: ishraqStart,
        ));

        // দুহা / চাশত
        out.add(_Notif(
          channel: _chNafl,
          heading: isBn ? 'দুহা/চাশত' : 'Duha/Chasht',
          title: isBn
              ? 'দুহা/চাশত : ওয়াক্ত শুরু @ ${_fmt(duhaStart, true)}'
              : 'Duha/Chasht : time starts @ ${_fmt(duhaStart, false)}',
          body: isBn
              ? 'ওয়াক্ত শেষ: ${_fmt(zawalStart, true)}'
              : 'Ends: ${_fmt(zawalStart, false)}',
          detail: isBn
              ? '$prep\n২ থেকে ৮ রাকাত দুহা/চাশতের নামাজ।\nওয়াক্ত শেষ: ${_fmt(zawalStart, true)}'
              : '$prep\nPray 2 to 8 rakats of Duha/Chasht.\nEnds: ${_fmt(zawalStart, false)}',
          at: duhaStart,
        ));

        // আওওয়াবিন — মাগরিবের ফরজ-সুন্নতের পর
        final awwabinAt = pt.maghrib.add(const Duration(minutes: 15));
        out.add(_Notif(
          channel: _chNafl,
          heading: isBn ? 'আওওয়াবিন' : 'Awwabin',
          title: isBn
              ? 'আওওয়াবিন : ওয়াক্ত শুরু @ ${_fmt(awwabinAt, true)}'
              : 'Awwabin : time starts @ ${_fmt(awwabinAt, false)}',
          body: isBn
              ? 'ওয়াক্ত শেষ: ${_fmt(pt.isha, true)}'
              : 'Ends: ${_fmt(pt.isha, false)}',
          detail: isBn
              ? 'মাগরিবের সুন্নতের পর ৬ থেকে ২০ রাকাত আওওয়াবিন পড়ুন।\nওয়াক্ত শেষ: ${_fmt(pt.isha, true)}'
              : 'After the Maghrib sunnah, pray 6 to 20 rakats of Awwabin.\nEnds: ${_fmt(pt.isha, false)}',
          at: awwabinAt,
        ));

        // জুমআর প্রস্তুতি
        if (isFriday) {
          final jumuahPrep = pt.dhuhr.subtract(const Duration(minutes: 60));
          out.add(_Notif(
            channel: _chNafl,
            title: isBn ? 'জুমআর প্রস্তুতি' : "Jumu'ah preparation",
            body: isBn
                ? 'গোসল, সূরা কাহফ, আগেভাগে মসজিদে'
                : 'Ghusl, Al-Kahf, go early',
            detail: isBn
                ? 'আজ জুমআর দিন। গোসল করুন, পরিষ্কার পোশাক পরুন, সূরা কাহফ পড়ুন, দরূদ বেশি পড়ুন এবং আগেভাগে মসজিদে যান।'
                : "It's Friday. Take a bath, wear clean clothes, read Surah Al-Kahf, send abundant salawat and go to the mosque early.",
            at: jumuahPrep,
          ));
        }
      }

      // ── সেহরি / ইফতার (শুধু রোজার দিনে) ──
      if (NotificationPrefs.sehriIftar &&
          picks.containsKey(DateHelper.dateKey(date))) {
        out.add(_Notif(
          channel: _chRoza,
          title: isBn
              ? 'সেহরির সময় শেষ হতে ৩০ মিনিট বাকি'
              : '30 minutes left for Sehri',
          body: isBn
              ? 'শেষ সময়: ${_fmt(pt.fajr, true)}'
              : 'Ends at ${_fmt(pt.fajr, false)}',
          detail: isBn
              ? 'সেহরির শেষ সময়: ${_fmt(pt.fajr, true)}। তাড়াতাড়ি সেহরি করুন।'
              : 'Sehri ends at ${_fmt(pt.fajr, false)}. Please hurry.',
          at: pt.fajr.subtract(const Duration(minutes: 30)),
        ));
        out.add(_Notif(
          channel: _chRoza,
          title: isBn ? 'সেহরির সময় শেষ' : 'Sehri time has ended',
          body: isBn ? 'রোজার নিয়ত করে নিন' : 'Make your intention',
          detail: isBn
              ? 'এখন রোজার নিয়ত করে নিন। ফজরের ওয়াক্ত শুরু হয়েছে।'
              : 'Make your intention for the fast. Fajr time has started.',
          at: pt.fajr,
        ));
        out.add(_Notif(
          channel: _chRoza,
          title: isBn ? 'ইফতারের সময়' : 'Iftar time',
          body: isBn ? 'ইফতার করুন' : 'Break your fast',
          detail: isBn
              ? 'মাগরিবের ওয়াক্ত হয়েছে। ইফতার করুন।'
              : 'It is now Maghrib time. Please break your fast.',
          at: pt.maghrib,
        ));
      }
    }

    // ── শেষ দিনে: "অ্যাপটা একবার খুলুন" রিমাইন্ডার (অ্যাপ খুললেই বাতিল) ──
    final end = dayOf(_daysAhead - 1);
    out.add(_Notif(
      channel: _chGeneral,
      title: isBn ? 'নোটিফিকেশন চালু রাখুন' : 'Keep notifications running',
      body: isBn ? 'অ্যাপটি একবার খুলুন' : 'Open the app once',
      detail: isBn
          ? 'নামাজের সময়ের নোটিফিকেশন নিয়মিত পেতে অ্যাপটি একবার খুলুন।'
          : 'Open the app once to keep receiving prayer time notifications.',
      at: DateTime(end.year, end.month, end.day, 12),
      wake: false,
    ));

    return out;
  }

  // ════════════════════════════════════════════════════════════════════
  //  Roza helpers
  // ════════════════════════════════════════════════════════════════════

  static _RozaPick? _pickRoza(RozaCardInfo info) {
    if (info.ramadanDay != null) return _RozaPick('ramadan', info.ramadanDay!);

    final kinds = <String, int>{for (final l in info.labels) l.kind: l.n};
    final extra = kinds.containsKey('monday')
        ? 'monday'
        : (kinds.containsKey('thursday') ? 'thursday' : null);

    if (kinds.containsKey('arafah')) return _RozaPick('arafah', 0, extra);
    if (kinds.containsKey('ashura') &&
        (info.hijriDay == 9 || info.hijriDay == 10)) {
      return _RozaPick('ashura', info.hijriDay, extra);
    }
    if (kinds.containsKey('beed')) {
      return _RozaPick('beed', kinds['beed']!, extra);
    }
    if (extra != null) return _RozaPick(extra, 0);
    return null;
  }

  /// [title, ছোট body, পূর্ণ detail]
  static List<String> _rozaText(
      _RozaPick p, DateTime fastDate, bool isBn, AppLanguage lang) {
    final wd = lang.dayName(fastDate.weekday);
    final monThuLine = p.extra == null
        ? ''
        : (isBn
            ? '\nআগামীকাল $wd — নফল রোজার দিনও।'
            : '\nTomorrow is also a $wd — a day of voluntary fasting.');

    switch (p.kind) {
      case 'beed':
        const bnOrd = ['১ম', '২য়', '৩য়'];
        const enOrd = ['1st', '2nd', '3rd'];
        final i = (p.n - 1).clamp(0, 2).toInt();
        return [
          isBn ? 'আইয়ামে বীজের রোজা' : 'Ayyam al-Bid fast',
          isBn ? 'আগামীকাল ${bnOrd[i]} রোজা' : 'Tomorrow: ${enOrd[i]} fast',
          isBn
              ? 'নবীজি ﷺ-এর সুন্নাহ পালনে আগামীকাল আইয়ামে বীজের ${bnOrd[i]} রোজা রাখতে ভুলবেন না যেন! (প্রতি চান্দ্র মাসের ১৩, ১৪ ও ১৫ তারিখ)$monThuLine'
              : "To follow the Sunnah of the Prophet ﷺ, don't forget the ${enOrd[i]} fast of Ayyam al-Bid tomorrow (13th, 14th & 15th of each lunar month).$monThuLine",
        ];
      case 'monday':
      case 'thursday':
        return [
          isBn ? 'আগামীকাল নফল রোজা' : 'Voluntary fast tomorrow',
          isBn ? 'আগামীকাল $wd' : 'Tomorrow is $wd',
          isBn
              ? 'আগামীকাল $wd, নফল রোজার দিন। প্রতি সপ্তাহের সোমবার ও বৃহস্পতিবার রোজা রাখা মুস্তাহাব।'
              : 'Tomorrow is $wd, a day of voluntary fasting. Fasting on Mondays and Thursdays is recommended.',
        ];
      case 'arafah':
        return [
          isBn ? 'আরাফার দিনের রোজা' : "Day of 'Arafah fast",
          isBn ? 'আগামীকাল ৯ জুলহিজ্জাহ' : 'Tomorrow: 9 Dhul Hijjah',
          isBn
              ? 'আগামীকাল ৯ জুলহিজ্জাহ — আরাফার রোজা। আল্লাহর কাছে আশা করা যায়, এটি আগের ও পরের এক বছরের গুনাহের কাফফারা হবে (সহীহ মুসলিম)।$monThuLine'
              : "Tomorrow is the 9th of Dhul Hijjah — the fast of 'Arafah. It is hoped to expiate the sins of the previous and coming year (Sahih Muslim).$monThuLine",
        ];
      case 'ashura':
        return [
          isBn ? 'আশুরার রোজা' : "Ashura' fast",
          isBn ? 'আগামীকাল ${_bn('${p.n}')} মুহাররম' : 'Tomorrow: ${p.n} Muharram',
          isBn
              ? 'আগামীকাল ${_bn('${p.n}')} মুহাররম। আশুরার রোজা আগের এক বছরের গুনাহের কাফফারা (সহীহ মুসলিম)। ৯ ও ১০ (অথবা ১০ ও ১১) তারিখে রাখা উত্তম।$monThuLine'
              : "Tomorrow is the ${p.n}th of Muharram. The fast of Ashura' expiates the sins of the previous year (Sahih Muslim). It is best to fast the 9th & 10th (or 10th & 11th).$monThuLine",
        ];
      default: // ramadan
        return [
          isBn ? 'আগামীকাল রমজানের রোজা' : 'Ramadan fast tomorrow',
          isBn ? 'আগামীকাল ${_bn('${p.n}')} রমজান' : 'Tomorrow: ${p.n} Ramadan',
          isBn
              ? 'আগামীকাল ${_bn('${p.n}')} রমজান (চাঁদ দেখা সাপেক্ষে)। নিয়ত করে সেহরি খেয়ে নিন।'
              : 'Tomorrow is ${p.n} Ramadan (subject to moon sighting). Make your intention and have Sehri.',
        ];
    }
  }

  // ════════════════════════════════════════════════════════════════════
  //  Low-level scheduling
  // ════════════════════════════════════════════════════════════════════

  static AndroidNotificationDetails _details(_Notif n) {
    final ch = _channels[n.channel]!;
    return AndroidNotificationDetails(
      ch.id,
      ch.name,
      channelDescription: ch.description,
      importance: ch.importance,
      priority: ch.priority,
      icon: _smallIcon,
      color: _brandColor,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      showWhen: true,
      autoCancel: true,
      ticker: n.title,
      category: n.alarmCategory
          ? AndroidNotificationCategory.alarm
          : AndroidNotificationCategory.reminder,
      // lock screen-এ পুরো লেখা দেখানোর জন্য
      visibility: NotificationVisibility.public,
      // স্ক্রিন বন্ধ/লক থাকলে স্ক্রিন জ্বালিয়ে lock screen-এ দেখানোর জন্য
      fullScreenIntent: n.wake && NotificationPrefs.wakeScreen && !_nativeAlerts,
      // লম্বা লেখা ভাঁজ খুলে পুরোটা দেখা যায়
      styleInformation: BigTextStyleInformation(n.detail ?? n.body, contentTitle: n.title),
    );
  }

  static Future<void> _scheduleOne(
      int id, _Notif n, AndroidScheduleMode mode) async {
    final when = tz.TZDateTime.from(n.at, tz.local);
    final details = NotificationDetails(android: _details(n));
    try {
      await _plugin.zonedSchedule(
        id,
        n.title,
        n.body,
        when,
        details,
        androidScheduleMode: mode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      // exact alarm অনুমতি না থাকলে exact মোড exception ছোড়ে — তখন সাধারণ
      // (inexact) মোডে আবার চেষ্টা; তাতেও না হলে এটা বাদ দিয়ে বাকিগুলো চলুক।
      lastError ??= e.toString();
      if (mode == AndroidScheduleMode.inexactAllowWhileIdle) return;
      try {
        await _plugin.zonedSchedule(
          id,
          n.title,
          n.body,
          when,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e2) {
        lastError = e2.toString();
      }
    }
  }

  // ════════════════════════════════════════════════════════════════════
  //  Text helpers
  // ════════════════════════════════════════════════════════════════════

  static String _waqtName(String key, bool isBn, bool isFriday) {
    switch (key) {
      case 'fajr':
        return isBn ? 'ফজর' : 'Fajr';
      case 'dhuhr':
        if (isFriday) return isBn ? 'যুহর (জুমআ)' : "Dhuhr (Jumu'ah)";
        return isBn ? 'যুহর' : 'Dhuhr';
      case 'asr':
        return isBn ? 'আসর' : 'Asr';
      case 'maghrib':
        return isBn ? 'মাগরিব' : 'Maghrib';
      default:
        return isBn ? 'ইশা' : 'Isha';
    }
  }

  /// "০৬:২৮ PM" (বাংলা) / "06:28 PM" (ইংরেজি); ২৪ ঘণ্টা সেটিং থাকলে "১৮:২৮"।
  static String _fmt(DateTime time, bool isBn) {
    final mm = time.minute.toString().padLeft(2, '0');
    String s;
    if (TimeFormatPrefs.use24Hour) {
      s = '${time.hour.toString().padLeft(2, '0')}:$mm';
    } else {
      final h = time.hour % 12 == 0 ? 12 : time.hour % 12;
      s = '${h.toString().padLeft(2, '0')}:$mm ${time.hour < 12 ? 'AM' : 'PM'}';
    }
    return isBn ? _bn(s) : s;
  }

  static String _bn(String s) {
    const digits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final code = ch.codeUnitAt(0) - 48;
      b.write((code >= 0 && code <= 9) ? digits[code] : ch);
    }
    return b.toString();
  }
}
