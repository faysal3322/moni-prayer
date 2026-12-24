import 'hifz_screen.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/date_helper.dart';
import '../utils/time_format_prefs.dart';
import '../utils/database_helper.dart';
import '../utils/prayer_time_helper.dart';
import '../utils/notification_helper.dart';
import 'calendar_screen.dart';
import 'settings_screen.dart';
import 'missed_list_screen.dart';
import 'names_screen.dart';
import 'nafl_screen.dart';
import 'roza_screen.dart';
import 'dua_screen.dart';
import 'quran_screen.dart';
import 'daily_amal_screen.dart';
import 'zakat_screen.dart';
import 'hajj_type_screen.dart';
import 'umrah_screen.dart';
import 'hadith_screen.dart';
import '../widgets/category_section.dart';
import '../widgets/qibla_compass.dart';
import 'qibla_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();
  int _currentIndex = 0;
  String _lang = 'bn';
  String _userName = 'FAYSAL';
  int _namazPending = 0;
  int _rozaPending = 0;
  DateTime? _lastBackPress;

  final Map<int, ScrollController> _scrollControllers = {
    0: ScrollController(),
    1: ScrollController(),
    2: ScrollController(),
    3: ScrollController(),
    4: ScrollController(),
  };

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _loadCounts();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lang = prefs.getString('language') ?? 'bn';
      _userName = prefs.getString('user_name') ?? 'FAYSAL';
    });
  }

  Future<void> _loadCounts() async {
    final namazData = await DatabaseHelper.getPrayerPendingCount();
    final rozaData = await DatabaseHelper.getRozaPendingCount();
    if (mounted) {
      setState(() {
        _namazPending = namazData['pending'] ?? 0;
        _rozaPending = rozaData['pending'] ?? 0;
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    for (final c in _scrollControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isScrolledDown() {
    final controller = _scrollControllers[_currentIndex];
    if (controller == null || !controller.hasClients) return false;
    return controller.offset > 50;
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_isScrolledDown()) {
      _scrollControllers[_currentIndex]?.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      return false;
    }
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return false;
    }
    if (_lastBackPress == null ||
        now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          AppLanguage(_lang).isBn
              ? 'আবার চাপুন অ্যাপ বন্ধ করতে'
              : 'Press again to exit',
          style: const TextStyle(fontSize: 14),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.primary,
      ));
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppLanguage(_lang);
    final isBn = lang.isBn;
    // নিচের ফিক্সড বার: ০ = হোম, ১ = কোরআন, ২ = হাদিস, ৩ = দৈনিক আমল, ৪ = ৯৯ নাম, ৫ = সেটিংস।
    // বাকি সব অপশন (ক্যালেন্ডার, নামাজ, দোয়া, যাকাত ইত্যাদি) হোমের
    // "ক্যাটাগরি" গ্রিড থেকে খোলে।
    final screens = [
      _HomeTab(
        lang: lang,
        now: _now,
        userName: _userName,
        namazPending: _namazPending,
        rozaPending: _rozaPending,
        onRefresh: _loadCounts,
        scrollController: _scrollControllers[0]!,
        onSelectTab: (i) => setState(() => _currentIndex = i),
      ),
      QuranScreen(lang: lang),
      HadithScreen(lang: lang),
      DailyAmalScreen(lang: lang),
      NamesScreen(lang: lang),
      SettingsScreen(
        lang: lang,
        onChanged: () {
          _loadPrefs();
          _loadCounts();
        },
      ),
    ];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: ValueListenableBuilder<bool>(
          valueListenable: namesNavHidden,
          builder: (context, hidden, child) {
            // ৯৯ নাম ট্যাবে নিচে স্ক্রল করলে বার লুকিয়ে জায়গা বাড়ে
            final hide = hidden && _currentIndex == 4;
            return AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: hide
                  ? const SizedBox(width: double.infinity, height: 0)
                  : child,
            );
          },
          child: NavigationBar(
          backgroundColor: AppTheme.surface,
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          indicatorColor: AppTheme.isDark ? AppTheme.primary : const Color(0xFFC8E6C9),
          destinations: [
            NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: lang.home),
            NavigationDestination(
                icon: const Icon(Icons.menu_book_outlined),
                selectedIcon: const Icon(Icons.menu_book),
                label: isBn ? 'কোরআন' : 'Quran'),
            NavigationDestination(
                icon: const Icon(Icons.auto_stories_outlined),
                selectedIcon: const Icon(Icons.auto_stories),
                label: isBn ? 'হাদিস' : 'Hadith'),
            NavigationDestination(
                icon: const Icon(Icons.task_alt_outlined),
                selectedIcon: const Icon(Icons.task_alt),
                label: isBn ? 'দৈনিক আমল' : 'Daily Amal'),
            NavigationDestination(
                icon: const Icon(Icons.star_outline),
                selectedIcon: const Icon(Icons.star),
                label: isBn ? '৯৯ নাম' : '99 Names'),
            NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: lang.settings),
          ],
        ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
class _HomeTab extends StatefulWidget {
  final AppLanguage lang;
  final DateTime now;
  final String userName;
  final int namazPending;
  final int rozaPending;
  final VoidCallback onRefresh;
  final ScrollController scrollController;
  /// নিচের নেভিগেশন বারের ট্যাব বদলায় (০ হোম, ১ কোরআন, ২ হাদিস, ৩ ৯৯ নাম, ৪ সেটিংস)
  final void Function(int index) onSelectTab;

  const _HomeTab({
    required this.lang,
    required this.now,
    required this.userName,
    required this.namazPending,
    required this.rozaPending,
    required this.onRefresh,
    required this.scrollController,
    required this.onSelectTab,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> with WidgetsBindingObserver {
  Map<String, String> _todayPrayers = {};
  String? _todayRoza;
  PrayerTimes? _prayerTimes;
  // ফিক্স: মধ্যরাতের পর থেকে ফজরের আগ পর্যন্ত সময়ে (যেমন রাত ২টা),
  // _prayerTimes (আজকের তারিখের PrayerTimes) এ maghrib/isha হলো
  // *আজ সন্ধ্যার* — যেটা তখনও ভবিষ্যতে, এখনও ঘটেইনি। ফলে
  // "now.isAfter(pt.isha)" শর্ত তখন false থেকে যেত এবং তাহাজ্জুদের
  // এলার্ট কখনোই দেখাতো না। _yesterdayPrayerTimes দিয়ে গতকালের সঠিক
  // মাগরিব/এশা/ফজর রাখা হচ্ছে, যা থেকে ভোররাতে তাহাজ্জুদের সময় ঠিকভাবে
  // হিসাব করা যায়।
  PrayerTimes? _yesterdayPrayerTimes;
  SunnahTimes? _sunnahTimes;
  String _hijriDate = '';
  int _hijriMonthNum = 0; // DateHelper (hijri package + user adjust) থেকে সঠিক হিজরি মাস
  int _hijriDayNum = 0; // DateHelper (hijri package + user adjust) থেকে সঠিক হিজরি দিন
  // "আজকের রোজা" কার্ডের (রমজান/শবে বরাত/শবে কদর/নফল রোজা) হিসাব। শাওয়াল ও
  // আশুরার জন্য ডাটাবেস দেখতে হয় বলে হিসাবটা async; চাবি (তারিখ, মাগরিব/ফজর
  // পার হওয়া, হিজরি অ্যাডজাস্ট, আজকের রোজার টিক) না বদলালে আবার হিসাব হয় না।
  int _hijriAdjust = 0;
  String? _rozaInfoKey;
  RozaCardInfo? _rozaInfo;
  Timer? _autoQazaTimer;
  Timer? _weatherTimer;
  int _alertRotationIndex = 0;
  // widget-এর আগাম ৯০ দিনের ডেটা কখন শেষবার তৈরি হয়েছিল তার চাবি — চাবি না
  // বদলালে (নতুন দিন/লোকেশন-মেথড বদল/ভাষা বা হিজরি অ্যাডজাস্ট বদল না হলে)
  // প্রতি ৩০ সেকেন্ডে এই ভারী কাজ আর করা হয় না।
  String? _widgetMultiDayKey;
  bool _widgetMultiDayBusy = false;

  // ══ লোকেশন ও আবহাওয়া ══
  String _locationName = '';
  String _weatherText = '';
  String _weatherIcon = '🌤️';
  int? _weatherTemp;
  int? _weatherFeels;
  String _weatherDesc = '';
  int? _windKmh;
  int? _humidity;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadToday();
    _loadHijri();
    _fetchLocationAndWeather();
    _autoQazaTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) _checkAndAutoMarkQaza();
      if (mounted) _updateHomeWidget();
      if (mounted) setState(() { _alertRotationIndex++; });
    });
    // আবহাওয়া প্রতি ১৫ মিনিটে আপডেট
    _weatherTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (mounted) _fetchLocationAndWeather();
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) _checkAndAutoMarkQaza();
      if (mounted) _updateHomeWidget();
    });
  }

  // widget-এর জন্য বর্তমান সক্রিয় ওয়াক্তের নাম ও সময়সীমা বের করে —
  // ClockCard-এর মূল লজিকের সরলীকৃত সংস্করণ (ফরজ ওয়াক্তগুলো + ইশরাক/দুহা/
  // যাওয়াল/তাহাজ্জুদ), যাতে widget-ও ক্লক কার্ডের সাথে সামঞ্জস্যপূর্ণ থাকে।
  // widget-এর জন্য am/pm ছাড়া শুধু সময় (যেমন "5:49" বা 24-ঘণ্টা হলে "17:49"),
  // যেহেতু widget-এর লেবেল/আইকন থেকেই সকাল-সন্ধ্যা বোঝা যায়
  String _widgetTimeNoAmPm(DateTime time) {
    if (TimeFormatPrefs.use24Hour) {
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Map<String, dynamic>? _currentWidgetWaqt(bool isBn, PrayerTimes pt, DateTime now) {
    final yesterday = _yesterdayPrayerTimes;
    final isPastMidnightBeforeFajr = now.isBefore(pt.fajr);
    final nightMaghrib = (isPastMidnightBeforeFajr && yesterday != null) ? yesterday.maghrib : pt.maghrib;
    final nightIsha = (isPastMidnightBeforeFajr && yesterday != null) ? yesterday.isha : pt.isha;

    final nextFajr = pt.fajr.isAfter(nightMaghrib) ? pt.fajr : pt.fajr.add(const Duration(days: 1));
    final nightDuration = nextFajr.difference(nightMaghrib);
    final lastThird = nightMaghrib.add(Duration(milliseconds: (nightDuration.inMilliseconds * 2 / 3).round()));

    final ishraqStart = pt.sunrise.add(const Duration(minutes: 15));
    final ishraqEnd = pt.sunrise.add(const Duration(minutes: 45));
    final chashtStart = pt.sunrise.add(const Duration(minutes: 45));
    final zawalStart = pt.dhuhr.subtract(const Duration(minutes: 5));
    final zawalEnd = pt.dhuhr;
    final ishaaEnd = lastThird;

    String range(DateTime s, DateTime e) =>
        '${_widgetTimeNoAmPm(s)} - ${_widgetTimeNoAmPm(e)}';

    if (now.isAfter(pt.fajr) && now.isBefore(pt.sunrise)) {
      return {'name': isBn ? 'ফজর' : 'Fajr', 'range': range(pt.fajr, pt.sunrise), 'end': pt.sunrise};
    }
    if (!now.isBefore(pt.sunrise) && now.isBefore(ishraqStart)) {
      return {'name': isBn ? 'সূর্যোদয়' : 'Sunrise', 'range': range(pt.sunrise, ishraqStart), 'end': ishraqStart};
    }
    if (now.isAfter(ishraqStart) && now.isBefore(ishraqEnd)) {
      return {'name': isBn ? 'ইশরাক' : 'Ishraq', 'range': range(ishraqStart, ishraqEnd), 'end': ishraqEnd};
    }
    if (now.isAfter(chashtStart) && now.isBefore(zawalStart)) {
      return {'name': isBn ? 'দুহা/চাশত' : 'Duha/Chasht', 'range': range(chashtStart, zawalStart), 'end': zawalStart};
    }
    if (now.isAfter(zawalStart) && now.isBefore(zawalEnd)) {
      return {'name': isBn ? 'যাওয়াল' : 'Zawal', 'range': range(zawalStart, zawalEnd), 'end': zawalEnd};
    }
    if (now.isAfter(pt.dhuhr) && now.isBefore(pt.asr)) {
      return {'name': now.weekday == DateTime.friday ? (isBn ? "জুম'আ" : "Jumu'ah") : (isBn ? 'যুহর' : 'Dhuhr'), 'range': range(pt.dhuhr, pt.asr), 'end': pt.asr};
    }
    if (now.isAfter(pt.asr) && now.isBefore(pt.maghrib)) {
      return {'name': isBn ? 'আসর' : 'Asr', 'range': range(pt.asr, pt.maghrib), 'end': pt.maghrib};
    }
    if (now.isAfter(pt.maghrib) && now.isBefore(pt.isha)) {
      return {'name': isBn ? 'মাগরিব' : 'Maghrib', 'range': range(pt.maghrib, pt.isha), 'end': pt.isha};
    }
    if (now.isAfter(pt.isha) && now.isBefore(ishaaEnd)) {
      return {'name': isBn ? 'ইশা' : 'Isha', 'range': range(pt.isha, ishaaEnd), 'end': ishaaEnd};
    }
    if (now.isAfter(nightIsha) && !now.isBefore(lastThird) && now.isBefore(nextFajr)) {
      // ফিক্স: ClockCard-এর _currentWaqt-এর মতোই এখানেও pt.fajr upper
      // bound ছাড়া তাহাজ্জুদ ফজরের পরেও widget-এ দেখাতে থাকত।
      return {'name': isBn ? 'তাহাজ্জুদ' : 'Tahajjud', 'range': range(lastThird, pt.fajr), 'end': nextFajr};
    }
    if (now.isAfter(nightIsha) && now.isBefore(nextFajr)) {
      return {'name': isBn ? 'ইশা' : 'Isha', 'range': range(nightIsha, lastThird), 'end': lastThird};
    }
    return null;
  }

  // ══ Home Screen Widget এ data পাঠানো (হোমস্ক্রিনের widget আপডেট) ══
  Future<void> _updateHomeWidget() async {
    final pt = _prayerTimes;
    if (pt == null) {
      debugPrint('WIDGET: prayerTimes null, skip');
      return;
    }
    final isBn = widget.lang.isBn;
    final now = DateTime.now();

    // প্রতিটা ফিল্ড আলাদা try-catch এ, যাতে একটাতে সমস্যা হলেও
    // বাকি ফিল্ডগুলো ঠিকভাবে সেভ হয় এবং widget পুরোপুরি খালি না থাকে
    try {
      // widget-এর সময় সবসময় ইংরেজি (আরবি) সংখ্যায় দেখানো হয়, মূল অ্যাপের ভাষা সেটিং যাই হোক না কেন
      await HomeWidget.saveWidgetData('widget_time', DateHelper.formatTime12(now, bangla: false));
    } catch (e) { debugPrint('WIDGET ERROR (time): $e'); }

    try {
      // ব্যবহারকারীর ১২/২৪ ঘণ্টা পছন্দ widget-এও প্রতিফলিত হবে
      await HomeWidget.saveWidgetData('widget_24hr', TimeFormatPrefs.use24Hour);
    } catch (e) { debugPrint('WIDGET ERROR (24hr): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_day', widget.lang.dayName(now.weekday));
    } catch (e) { debugPrint('WIDGET ERROR (day): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_gregorian', DateHelper.formatGregorian(now, bangla: isBn));
    } catch (e) { debugPrint('WIDGET ERROR (gregorian): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_hijri',
          _hijriDate.isEmpty ? DateHelper.toHijri(now, bangla: isBn) : _hijriDate);
    } catch (e) { debugPrint('WIDGET ERROR (hijri): $e'); }

    try {
      // "বর্ষাকাল, ৩১ শ্রাবণ ১৪৩৩" — ঋতু ও বাংলা তারিখ একসাথে, কমা দিয়ে, ফাঁকা ছাড়া
      await HomeWidget.saveWidgetData('widget_bangla_date', DateHelper.toBanglaWithSeason(now));
    } catch (e) { debugPrint('WIDGET ERROR (bangla_date): $e'); }

    try {
      // widget-এ শুধু সময়টুকু (am/pm ছাড়া) পাঠানো হয়, আইকন/লেবেল layout XML-এ ফিক্সড থাকে
      await HomeWidget.saveWidgetData('widget_sunrise', _widgetTimeNoAmPm(pt.sunrise));
    } catch (e) { debugPrint('WIDGET ERROR (sunrise): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_sunset', _widgetTimeNoAmPm(pt.maghrib));
    } catch (e) { debugPrint('WIDGET ERROR (sunset): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_sehri', _widgetTimeNoAmPm(pt.fajr));
    } catch (e) { debugPrint('WIDGET ERROR (sehri): $e'); }

    try {
      await HomeWidget.saveWidgetData('widget_iftar', _widgetTimeNoAmPm(pt.maghrib));
    } catch (e) { debugPrint('WIDGET ERROR (iftar): $e'); }

    try {
      // নামাজের নিষিদ্ধ সময় (দিনে ৩ বার): সূর্যোদয়-পরবর্তী ১৫ মিনিট,
      // দ্বিপ্রহর/যাওয়াল (যোহরের ৫ মিনিট আগে থেকে যোহর শুরু পর্যন্ত), আর সূর্যাস্তের ঠিক
      // আগের ১৫ মিনিট — ঠিক একই হিসাব যা prayer_time_screen.dart-এর
      // "সালাতের নিষিদ্ধ সময়" কার্ডে দেখানো হয়। এই সময়গুলোতে widget-এর
      // ব্যাকগ্রাউন্ড সম্পূর্ণ লাল হয়ে যাবে (অন্য একটা ইসলামিক অ্যাপের
      // widget-এর মতো), যাতে এক নজরেই বোঝা যায় এখন নামাজ পড়া নিষিদ্ধ।
      final fajrForbiddenEnd = pt.sunrise.add(const Duration(minutes: 15));
      final zawalStart = pt.dhuhr.subtract(const Duration(minutes: 5));
      final zawalEnd = pt.dhuhr; // যোহরের ওয়াক্ত শুরু হলেই নিষিদ্ধ সময় শেষ
      final asrForbiddenStart = pt.maghrib.subtract(const Duration(minutes: 15));
      final isForbidden =
          (now.isAfter(pt.sunrise) && now.isBefore(fajrForbiddenEnd)) ||
          (now.isAfter(zawalStart) && now.isBefore(zawalEnd)) ||
          (now.isAfter(asrForbiddenStart) && now.isBefore(pt.maghrib));
      await HomeWidget.saveWidgetData('widget_is_forbidden', isForbidden);
    } catch (e) { debugPrint('WIDGET ERROR (forbidden): $e'); }

    try {
      // ══ মূল ফিক্স: Flutter অ্যাপ বন্ধ/kill থাকলেও widget প্রতি মিনিটে
      // সঠিক ওয়াক্ত/বাকি-সময়/নিষিদ্ধ-সময় দেখাতে পারার জন্য ══
      //
      // আগে widget_waqt_name ইত্যাদি "মুহূর্তের হিসাব করা ফলাফল" (যেমন
      // "ইশা", "০১:২০") হিসেবে সেভ হতো — Dart-এই (_currentWidgetWaqt)
      // হিসাব করে স্ট্রিং বানিয়ে পাঠানো হতো। সমস্যা হলো, এই হিসাব শুধু
      // তখনই আপডেট হতো যখন Flutter অ্যাপের UI/isolate সচল থাকত (প্রতি
      // ৩০ সেকেন্ডে _autoQazaTimer দিয়ে)। অ্যাপ বন্ধ করে দিলে Android
      // এই Dart isolate-কে kill করে দেয়, এই টাইমার আর চলে না, ফলে
      // prefs-এ পুরনো ("ইশা") স্ট্রিংই আটকে থাকত — অথচ নেটিভ
      // PrayerWidgetProvider.kt প্রতি মিনিটে (AlarmManager দিয়ে, Android
      // নিজেই জাগায়, Dart প্রয়োজন হয় না) ঠিকই জেগে উঠত এবং widget
      // রিফ্রেশ করত, কিন্তু prefs থেকে সেই বাসি স্ট্রিংটাই আবার দেখাত।
      //
      // এখন থেকে (এখানে) শুধু আজ ও গতকালের ওয়াক্তগুলোর প্রকৃত
      // millisecondsSinceEpoch (fajr/sunrise/dhuhr/asr/maghrib/isha,
      // দুই দিনের) prefs-এ পাঠানো হচ্ছে — এই সংখ্যাগুলো সারাদিনে একবারই
      // বদলায়, তাই Flutter দিনে অন্তত একবার চালু হলেই এগুলো টাটকা থাকে।
      // "কোন ওয়াক্ত এখন চলছে", "কত বাকি", "নিষিদ্ধ সময় কিনা" — এই
      // মিনিট-ভিত্তিক হিসাবগুলো এখন PrayerWidgetProvider.kt নিজেই করে
      // (computeWaqtInfo দেখুন), যা প্রতি মিনিটে Android-এর AlarmManager
      // দিয়ে জাগে — Flutter চালু থাকুক বা বন্ধ থাকুক, এই হিসাব সবসময়
      // বর্তমান ঘড়ির সময় অনুযায়ীই তাজা থাকবে, কখনো পিছিয়ে/আটকে থাকবে না।
      final yesterday = _yesterdayPrayerTimes;
      await HomeWidget.saveWidgetData('widget_fajr_ms', pt.fajr.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData('widget_sunrise_ms', pt.sunrise.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData('widget_dhuhr_ms', pt.dhuhr.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData('widget_asr_ms', pt.asr.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData('widget_maghrib_ms', pt.maghrib.millisecondsSinceEpoch);
      await HomeWidget.saveWidgetData('widget_isha_ms', pt.isha.millisecondsSinceEpoch);
      if (yesterday != null) {
        await HomeWidget.saveWidgetData('widget_y_maghrib_ms', yesterday.maghrib.millisecondsSinceEpoch);
        await HomeWidget.saveWidgetData('widget_y_isha_ms', yesterday.isha.millisecondsSinceEpoch);
      }
      // পরের দিনের ফজরও লাগবে (তাহাজ্জুদ/রাতের হিসাবের upper bound হিসেবে)।
      try {
        final tomorrow = await PrayerTimeHelper.getPrayerTimes(
          date: DateTime.now().add(const Duration(days: 1)),
        );
        await HomeWidget.saveWidgetData('widget_tomorrow_fajr_ms', tomorrow.fajr.millisecondsSinceEpoch);
      } catch (_) {}
      await HomeWidget.saveWidgetData('widget_is_bn', isBn);
    } catch (e) { debugPrint('WIDGET ERROR (waqt timestamps): $e'); }

    // ══ ফিক্স: অ্যাপ এক-দুই মাস না খুললেও উইজেট ঠিক থাকা ══
    // নামাজের সময় হিসাব (adhan) কেবল Dart-এ আছে, তাই আজ থেকে পরবর্তী ৯০
    // দিনের প্রতিদিনের ৬টা সময় (widget_dN_..._ms) এবং বার/ইংরেজি তারিখ/
    // হিজরি/বাংলা তারিখ (widget_dN_day, _gregorian, _hijri, _bangla_date)
    // আগাম হিসাব করে সেভ রাখা হয় (N = আজ থেকে কত দিন পরে, সাথে
    // widget_dN_date = "yyyy-MM-dd")। উইজেট (Kotlin) নিজেই ফোনের আজকের
    // তারিখ মিলিয়ে সঠিক দিনের সেট বেছে নেয় — অ্যাপ বন্ধ থাকলেও ৯০ দিন
    // পর্যন্ত সব ঠিক থাকে, আর অ্যাপ খুললেই আবার নতুন ৯০ দিন রিফ্রেশ হয়।
    //
    // আগে এই কাজ (৭ দিনের জন্য, প্রতিদিনের জন্য আলাদা GPS-সহ) প্রতি ৩০
    // সেকেন্ডে বারবার চলত। এখন শুধু তখনই চলে যখন চাবি (তারিখ + আজকের
    // ফজর/মাগরিব + ভাষা + হিজরি লেখা) বদলায়।
    const int daysAhead = 90;
    final multiDayKey =
        '${DateHelper.dateKey(now)}|${pt.fajr.millisecondsSinceEpoch}|'
        '${pt.maghrib.millisecondsSinceEpoch}|$isBn|$_hijriDate';
    if (_widgetMultiDayKey != multiDayKey && !_widgetMultiDayBusy) {
      _widgetMultiDayBusy = true;
      var multiDayOk = true;
      try {
        try {
          final range = await PrayerTimeHelper.getPrayerTimesRange(days: daysAhead);
          for (var i = 0; i < daysAhead; i++) {
            final day = DateTime(now.year, now.month, now.day + i, 12);
            final dayTimes = i == 0 ? pt : range[i];
            await HomeWidget.saveWidgetData('widget_d${i}_date', DateHelper.dateKey(day));
            await HomeWidget.saveWidgetData('widget_d${i}_fajr_ms', dayTimes.fajr.millisecondsSinceEpoch);
            await HomeWidget.saveWidgetData('widget_d${i}_sunrise_ms', dayTimes.sunrise.millisecondsSinceEpoch);
            await HomeWidget.saveWidgetData('widget_d${i}_dhuhr_ms', dayTimes.dhuhr.millisecondsSinceEpoch);
            await HomeWidget.saveWidgetData('widget_d${i}_asr_ms', dayTimes.asr.millisecondsSinceEpoch);
            await HomeWidget.saveWidgetData('widget_d${i}_maghrib_ms', dayTimes.maghrib.millisecondsSinceEpoch);
            await HomeWidget.saveWidgetData('widget_d${i}_isha_ms', dayTimes.isha.millisecondsSinceEpoch);
          }
          await HomeWidget.saveWidgetData('widget_days_ahead', daysAhead);
        } catch (e) {
          multiDayOk = false;
          debugPrint('WIDGET ERROR (multi-day timestamps): $e');
        }

        try {
          for (var i = 0; i < daysAhead; i++) {
            final day = DateTime(now.year, now.month, now.day + i, 12);
            await HomeWidget.saveWidgetData('widget_d${i}_day', widget.lang.dayName(day.weekday));
            await HomeWidget.saveWidgetData(
                'widget_d${i}_gregorian', DateHelper.formatGregorian(day, bangla: isBn));
            await HomeWidget.saveWidgetData('widget_d${i}_hijri',
                await DateHelper.toHijriWithUserAdjust(day, bangla: isBn));
            // মাগরিবের পর নতুন হিজরি দিন শুরু — উইজেট মাগরিবের পর এটা দেখায়
            await HomeWidget.saveWidgetData('widget_d${i}_hijri_next',
                await DateHelper.toHijriWithUserAdjust(
                    DateTime(now.year, now.month, now.day + i + 1, 12), bangla: isBn));
            await HomeWidget.saveWidgetData(
                'widget_d${i}_bangla_date', DateHelper.toBanglaWithSeason(day));
          }
        } catch (e) {
          multiDayOk = false;
          debugPrint('WIDGET ERROR (multi-day dates): $e');
        }

        if (multiDayOk) _widgetMultiDayKey = multiDayKey;
      } finally {
        _widgetMultiDayBusy = false;
      }
    }

    try {
      // বর্তমানে সক্রিয় নামাজের ওয়াক্তের নাম, সময়সীমা ও শেষ হতে বাকি সময়
      // (widget প্রতি মিনিটে আপডেট হয় বলে সেকেন্ড না দেখিয়ে HH:MM আকারে দেখানো হচ্ছে)
      // লেবেল ("ওয়াক্ত বাকি") ও সময় (HH:MM) আলাদা key-তে পাঠানো হয়, যাতে
      // widget-এ এই দুটো আলাদা লাইনে (লেবেল উপরে, বড় সময় নিচে) দেখানো যায়।
      final waqt = _currentWidgetWaqt(isBn, pt, now);
      if (waqt != null) {
        await HomeWidget.saveWidgetData('widget_waqt_name', waqt['name'] as String);
        await HomeWidget.saveWidgetData('widget_waqt_range', waqt['range'] as String);
        final end = waqt['end'] as DateTime;
        final diff = end.difference(now);
        String remainingValue = '';
        if (!diff.isNegative) {
          final hh = diff.inHours.toString().padLeft(2, '0');
          final mm = (diff.inMinutes % 60).toString().padLeft(2, '0');
          remainingValue = '$hh:$mm';
        }
        await HomeWidget.saveWidgetData(
            'widget_waqt_remaining_label', isBn ? 'ওয়াক্ত বাকি' : 'Time left');
        await HomeWidget.saveWidgetData('widget_waqt_remaining_value', remainingValue);
      } else {
        await HomeWidget.saveWidgetData('widget_waqt_name', '');
        await HomeWidget.saveWidgetData('widget_waqt_range', '');
        await HomeWidget.saveWidgetData('widget_waqt_remaining_label', '');
        await HomeWidget.saveWidgetData('widget_waqt_remaining_value', '');
      }
    } catch (e) { debugPrint('WIDGET ERROR (waqt): $e'); }

    try {
      // লোকেশন
      await HomeWidget.saveWidgetData('widget_location', _locationName);
    } catch (e) { debugPrint('WIDGET ERROR (location): $e'); }

    try {
      // ══ নেটিভ ইঞ্জিনের ইনপুট ══
      // উইজেট (Kotlin: NativePrayerEngine) এই lat/lng দিয়ে অ্যাপ বন্ধ থাকলেও নিজে
      // নামাজের সময় হিসাব করে — তাই ৯০ দিনের সেভ-করা ডেটা ফুরিয়ে গেলেও উইজেট ঠিক থাকে।
      // হিজরি adjust-ও লাগে, যাতে হিজরি তারিখ অ্যাপের সাথে মেলে।
      final sp = await SharedPreferences.getInstance();
      final lat = sp.getDouble('lat');
      final lng = sp.getDouble('lng');
      if (lat != null && lng != null) {
        await HomeWidget.saveWidgetData<String>('widget_lat', lat.toString());
        await HomeWidget.saveWidgetData<String>('widget_lng', lng.toString());
      }
      await HomeWidget.saveWidgetData<int>(
          'widget_hijri_adjust', await DateHelper.getHijriAdjustValue());
    } catch (e) { debugPrint('WIDGET ERROR (native inputs): $e'); }

    try {
      // weather: icon + temp + short description
      // উইজেটে "অনুভব/feels" অংশ বাদ — জায়গা কম বলে ভেঙে যেত। মূল অ্যাপে (_weatherText) আগের মতোই থাকছে।
      final shortWeather = (_weatherText.isEmpty || _weatherTemp == null)
          ? ''
          : '$_weatherIcon $_weatherTemp°C $_weatherDesc';
      await HomeWidget.saveWidgetData('widget_weather', shortWeather);
      // কখন সেভ হলো — উইজেট ৬ ঘণ্টার বেশি পুরনো আবহাওয়া লুকিয়ে রাখে।
      await HomeWidget.saveWidgetData<int>(
          'widget_weather_ts', DateTime.now().millisecondsSinceEpoch);
    } catch (e) { debugPrint('WIDGET ERROR (weather): $e'); }

    try {
      // alert: সূর্যোদয় ও দ্বিপ্রহরের নিষিদ্ধ সময়ে শুধু সতর্কবার্তা
      final alertList = _getLiveAlerts(widget.lang);
      final strictForbidden = alertList.where((a) {
        final txt = (a['text'] as String);
        return txt.contains('সূর্যোদয়কালীন') ||
               txt.contains('দ্বিপ্রহর') ||
               txt.contains('Sunrise forbidden') ||
               txt.contains('Noon forbidden');
      }).toList();

      // ═══ নামাজ-সংক্রান্ত জরুরি তথ্য (widget-এর ১ম লাইনে সবসময় ফিক্সড থাকবে) ═══
      // "নামাজের সময় হতে বাকি", "ওয়াক্ত শেষ হতে বাকি", "নিষিদ্ধ সময়",
      // "তাহাজ্জুদের সময়... বাকি", "সেহরি/ইফতার... বাকি" ইত্যাদি countdown/timing alert চিহ্নিত করা।
      // শুধু headline (প্রথম লাইন) দেখে বিচার করা হয়, যাতে বিস্তারিত নফল ব্লকের
      // ভেতরের কোনো bullet-এ কাকতালীয়ভাবে এই শব্দ থাকলে ভুল ধরা না পড়ে।
      bool isPrayerTimingAlert(String txt) {
        final headline = txt.split('\n').first;
        return headline.contains('বাকি') ||
               headline.contains('নিষিদ্ধ সময়') ||
               headline.contains('পরবর্তী নামাজ') ||
               headline.contains('সূর্যাস্ত — ইফতারের সময় শুরু') ||
               headline.contains('remaining') ||
               headline.contains('starts in') ||
               headline.contains('ends in') ||
               headline.contains('Forbidden');
      }

      String prayerLine = '';
      List<String> prayerLinesForRotation = [];
      if (strictForbidden.isNotEmpty) {
        final txt = (strictForbidden.first['text'] as String).split('\n').first;
        prayerLine = '${strictForbidden.first['icon']} $txt';
        prayerLinesForRotation = [prayerLine];
      } else {
        final prayerAlerts = alertList.where((a) => isPrayerTimingAlert(a['text'] as String)).toList();
        if (prayerAlerts.isNotEmpty) {
          // বাগ ফিক্স: আগে শুধু prayerAlerts.first (যেমন সেহরি) স্থায়ীভাবে
          // ১ম লাইনে বসানো হতো, ফলে তাহাজ্জুদের মতো একই সময়ে সক্রিয় থাকা
          // অন্য গুরুত্বপূর্ণ countdown alert widget-এ কখনো দেখানোই হতো না
          // (রাত ৪টায় সেহরি ও তাহাজ্জুদ দুটোই সক্রিয় থাকলে শুধু সেহরিই
          // দেখা যেত)। এখন সব সক্রিয় প্রাইমারি টাইমিং অ্যালার্ট (তাহাজ্জুদ,
          // সেহরি, নামাজের ওয়াক্ত ইত্যাদি) rotation-এ পালাক্রমে দেখানো
          // হচ্ছে, যাতে widget একটার জন্য অন্যটাকে চাপা না দেয়।
          prayerLinesForRotation =
              prayerAlerts.map((a) => '${a['icon']} ${(a['text'] as String).split('\n').first}').toList();
          prayerLine = prayerLinesForRotation.first;
        }
      }

      // ═══ বাকি (নফল আমল) — ২য় লাইন থেকে rotation-এ ঘুরবে ═══
      // পুরো alert text (headline + সব bullet) কে প্রতি লাইনে ভাগ করে
      // একাধিক "পাতা"-য় পরিণত করা, যাতে widget-এর ফাঁকা জায়গায় ধাপে ধাপে
      // (rotation-এ) পুরো content দেখানো যায়। প্রথম লাইন prayerLine-এর জন্য
      // বরাদ্দ থাকায় নফল অংশের জন্য ৬ লাইন (৭ - ১) বরাদ্দ।
      const int totalLines = 10;
      final int linesPerPage = (prayerLine.isNotEmpty ? (totalLines - 1) : totalLines)
          .clamp(1, totalLines);
      List<String> chunkIntoPages(String icon, String fullText) {
        final lines = fullText.split('\n');
        final pages = <String>[];
        for (var i = 0; i < lines.length; i += linesPerPage) {
          final end = (i + linesPerPage < lines.length) ? i + linesPerPage : lines.length;
          final pageLines = lines.sublist(i, end);
          // প্রথম পাতায় আইকন বসবে, পরের পাতাগুলোতেও ধারাবাহিকতার জন্য একই আইকন থাকবে
          pages.add('$icon ${pageLines.join('\n')}');
        }
        return pages.isEmpty ? ['$icon $fullText'] : pages;
      }

      final naflAlerts = alertList.where((a) {
        final txt = a['text'] as String;
        final headline = txt.split('\n').first;
        return !headline.contains('নিষিদ্ধ') &&
               !headline.contains('Forbidden') &&
               !isPrayerTimingAlert(txt);
      }).toList();

      final naflPages = <String>[];
      for (final a in naflAlerts) {
        naflPages.addAll(chunkIntoPages(a['icon'] as String, a['text'] as String));
      }

      // প্রতিটা rotation-page এর শুরুতে prayerLine জুড়ে দেওয়া হচ্ছে (fixed প্রথম লাইন)।
      // বাগ ফিক্স: prayerLinesForRotation-এ একাধিক সক্রিয় টাইমিং অ্যালার্ট
      // (যেমন তাহাজ্জুদ + সেহরি একসাথে সক্রিয়) থাকলে, প্রতিটাকেই নিজস্ব
      // rotation page হিসেবে দেখানো হচ্ছে (শুধু .first-টাই স্থায়ীভাবে না)।
      final String alertText;
      if (naflPages.isEmpty) {
        alertText = prayerLinesForRotation.isEmpty
            ? prayerLine
            : prayerLinesForRotation.join('\u0001');
      } else if (prayerLinesForRotation.length <= 1) {
        alertText = naflPages.map((page) => '$prayerLine\n$page').join('\u0001');
      } else {
        // একাধিক primary timing line + একাধিক নফল page — দুটোকেই rotation-এ
        // পালাক্রমে (round-robin) মিলিয়ে দেখানো হচ্ছে, যাতে প্রতিটা
        // গুরুত্বপূর্ণ তথ্যই একটা না একটা সময় widget-এ দেখা যায়।
        final combined = <String>[];
        final maxLen = naflPages.length > prayerLinesForRotation.length
            ? naflPages.length
            : prayerLinesForRotation.length;
        for (var i = 0; i < maxLen; i++) {
          final line = prayerLinesForRotation[i % prayerLinesForRotation.length];
          final page = naflPages[i % naflPages.length];
          combined.add('$line\n$page');
        }
        alertText = combined.join('\u0001');
      }
      await HomeWidget.saveWidgetData('widget_alert', alertText);
    } catch (e) { debugPrint('WIDGET ERROR (alert): $e'); }

    try {
      await HomeWidget.updateWidget(
        name: 'PrayerWidgetProvider',
        androidName: 'com.example.moni_prayer.PrayerWidgetProvider',
      );
      debugPrint('WIDGET: update success');
    } catch (e) {
      debugPrint('WIDGET ERROR (updateWidget): $e');
    }
  }

  // ══ লোকেশন ও আবহাওয়া fetch ══
  Future<void> _fetchLocationAndWeather() async {
    try {
      // লোকেশন সার্ভিস বন্ধ থাকলে বা অনুমতি না থাকলে কোনো জোরাজুরি নেই —
      // চুপচাপ ফিরে যাওয়া হয়, আগের cache করা লোকেশন দিয়েই অ্যাপ চলে।
      // পারমিশন ডায়ালগ পুরো ইনস্টলে সর্বোচ্চ একবার দেখানো হয় (দেখুন
      // PrayerTimeHelper.ensureLocationPermissionAskedOnce-এর কমেন্ট)।
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      final permission = await PrayerTimeHelper.ensureLocationPermissionAskedOnce();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever ||
          permission == LocationPermission.unableToDetermine) {
        return;
      }

      // ফিক্স: Google Play Services-এর "লোকেশন চালু করুন / No thanks" সিস্টেম
      // ডায়ালগ এড়াতে forceAndroidLocationManager:true (বিস্তারিত
      // PrayerTimeHelper._getCoordinates-এর কমেন্টে)।
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        forceAndroidLocationManager: true,
        timeLimit: const Duration(seconds: 10),
      );

      // ফিক্স: ব্যবহারকারী উড়োজাহাজে ভিন্ন দেশে/টাইমজোনে চলে গেলে (যেমন
      // বাংলাদেশ → ভারত), অ্যাপ যদি চালু বা ব্যাকগ্রাউন্ডে থাকে, GPS
      // কোঅর্ডিনেট এখানে প্রতি ১৫ মিনিটে রিফ্রেশ হতো ঠিকই কিন্তু
      // নামাজের সময় (_prayerTimes) ও শিডিউল করা নোটিফিকেশন পুরনো
      // লোকেশন অনুযায়ীই থেকে যেত — নতুন করে হিসাব হতো না। এখন আগের ও
      // নতুন কোঅর্ডিনেটের মধ্যে দূরত্ব মাপা হচ্ছে; ৫০ কিমি-র বেশি হলে
      // (শহর/দেশ বদলের নির্ভরযোগ্য সংকেত — সাধারণ GPS ড্রিফট এর চেয়ে
      // অনেক বেশি) নামাজের সময় নতুন করে হিসাব করা হয় এবং নোটিফিকেশন
      // নতুন লোকেশন অনুযায়ী re-schedule করা হয়।
      final previousLat = _lat;
      final previousLng = _lng;
      final locationChangedSignificantly = previousLat != null &&
          previousLng != null &&
          Geolocator.distanceBetween(previousLat, previousLng, pos.latitude, pos.longitude) > 50000;

      _lat = pos.latitude;
      _lng = pos.longitude;

      // এখানকার সফল GPS ফলাফল prayer_time_helper-এর cache-এও সেভ করা
      // হচ্ছে, যাতে PrayerTimeHelper.getPrayerTimes()-এর নিজস্ব GPS lookup
      // কখনো ব্যর্থ হলেও (দুর্বল সিগন্যাল, timeout) এটা এখানকার সাম্প্রতিক
      // সফল লোকেশনই ব্যবহার করে — দূরের কোনো ডিফল্ট শহরে fallback না করে।
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('lat', pos.latitude);
        await prefs.setDouble('lng', pos.longitude);
      } catch (_) {}

      if (locationChangedSignificantly) {
        final newTimes = await PrayerTimeHelper.getPrayerTimes();
        final newYesterdayTimes = await PrayerTimeHelper.getPrayerTimes(
          date: DateTime.now().subtract(const Duration(days: 1)),
        );
        if (mounted) {
          setState(() {
            _prayerTimes = newTimes;
            _yesterdayPrayerTimes = newYesterdayTimes;
            _sunnahTimes = SunnahTimes(newTimes);
          });
        }
        // পুরনো লোকেশনের ওপর ভিত্তি করে শিডিউল করা সব নোটিফিকেশন বাতিল
        // করে নতুন লোকেশন অনুযায়ী আবার শিডিউল করা হচ্ছে।
        await NotificationHelper.schedulePrayerNotifications();
      }

      // Reverse geocode via nominatim (free, no API key)
      final geoUrl = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${pos.latitude}&lon=${pos.longitude}&format=json&accept-language=bn',
      );
      final geoRes = await http.get(geoUrl, headers: {'User-Agent': 'MoniPrayerApp/1.0'});
      if (geoRes.statusCode == 200) {
        final geoData = jsonDecode(geoRes.body);
        final addr = geoData['address'] as Map<String, dynamic>? ?? {};
        final sub = addr['suburb'] ?? addr['village'] ?? addr['town'] ?? addr['city_district'] ?? addr['neighbourhood'] ?? '';
        final district = addr['county'] ?? addr['state_district'] ?? addr['city'] ?? '';
        final locationStr = [sub, district].where((s) => s.toString().isNotEmpty).join(', ');
        if (mounted && locationStr.isNotEmpty) {
          setState(() => _locationName = locationStr);
        }
      }

      // আবহাওয়া: Open-Meteo (free, no API key, caiyunapp এর মতো ডাটা)
      final wUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=${pos.latitude}&longitude=${pos.longitude}'
        '&current=temperature_2m,apparent_temperature,weathercode,windspeed_10m,relative_humidity_2m'
        '&timezone=auto',
      );
      final wRes = await http.get(wUrl);
      if (wRes.statusCode == 200) {
        final wData = jsonDecode(wRes.body);
        final current = wData['current'] as Map<String, dynamic>? ?? {};
        final temp = (current['temperature_2m'] ?? 0).round();
        final feelsLike = (current['apparent_temperature'] ?? 0).round();
        final wcode = current['weathercode'] ?? 0;
        final windNum = current['windspeed_10m'];
        final humNum = current['relative_humidity_2m'];
        final isBn = widget.lang.isBn;
        final icon = _weatherCodeIcon(wcode);
        final desc = _weatherCodeDesc(wcode, isBn);
        if (mounted) {
          setState(() {
            _weatherIcon = icon;
            _weatherTemp = temp;
            _weatherFeels = feelsLike;
            _weatherDesc = desc;
            _windKmh = windNum is num ? windNum.round() : null;
            _humidity = humNum is num ? humNum.round() : null;
            _weatherText = isBn
                ? '$temp°C (অনুভব ${feelsLike}°C) $desc'
                : '${temp}°C (feels ${feelsLike}°C) $desc';
          });
        }
      }
    } catch (e) {
      debugPrint('Location/Weather error: $e');
    }
  }

  String _weatherCodeIcon(int code) {
    if (code == 0) return '☀️';
    if (code <= 2) return '⛅';
    if (code == 3) return '☁️';
    if (code <= 49) return '🌫️';
    if (code <= 67) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌦️';
    if (code <= 86) return '🌨️';
    if (code <= 99) return '⛈️';
    return '🌤️';
  }

  String _weatherCodeDesc(int code, bool isBn) {
    if (code == 0) return isBn ? 'পরিষ্কার আকাশ' : 'Clear sky';
    if (code == 1) return isBn ? 'প্রায় পরিষ্কার' : 'Mainly clear';
    if (code == 2) return isBn ? 'আংশিক মেঘলা' : 'Partly cloudy';
    if (code == 3) return isBn ? 'মেঘলা' : 'Overcast';
    if (code <= 49) return isBn ? 'কুয়াশা' : 'Foggy';
    if (code <= 55) return isBn ? 'গুঁড়ি বৃষ্টি' : 'Drizzle';
    if (code <= 65) return isBn ? 'বৃষ্টি' : 'Rain';
    if (code <= 67) return isBn ? 'ঠান্ডা বৃষ্টি' : 'Freezing rain';
    if (code <= 77) return isBn ? 'তুষারপাত' : 'Snowfall';
    if (code <= 82) return isBn ? 'বৃষ্টি ঝরছে' : 'Rain showers';
    if (code <= 86) return isBn ? 'তুষার ঝড়' : 'Snow showers';
    if (code <= 99) return isBn ? 'বজ্রঝড়' : 'Thunderstorm';
    return '';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoQazaTimer?.cancel();
    _weatherTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // অ্যাপ ব্যাকগ্রাউন্ড থেকে আবার সামনে এলে (যেমন ফ্লাইট মোড বন্ধ করে
    // ফোন আনলক করার পর) সাথে সাথেই লোকেশন চেক করা হচ্ছে — ১৫ মিনিটের
    // periodic timer-এর জন্য অপেক্ষা করতে হয় না। এতে টাইমজোন/দেশ বদলের
    // পর নামাজের সময় দ্রুত সঠিক হয়ে যায়।
    if (state == AppLifecycleState.resumed) {
      _fetchLocationAndWeather();
      // অ্যাপ ব্যাকগ্রাউন্ডে থাকা অবস্থায় Timer.periodic থেমে থাকে, তাই
      // widget-এর ওয়াক্ত/তথ্য ততক্ষণে পুরনো হয়ে যেতে পারে — অ্যাপ আবার
      // সামনে এলেই সাথে সাথে widget নতুন করে আপডেট করা হচ্ছে, যাতে
      // হোমস্ক্রিনে ফিরে গেলে সঠিক ওয়াক্ত/সময় দেখা যায়।
      _updateHomeWidget();
      // নামাজের সময়/লোকেশন/তারিখ বদলে থাকতে পারে — শেষ schedule ৬ ঘণ্টার
      // বেশি পুরনো হলে নোটিফিকেশন নতুন করে বসানো হচ্ছে।
      NotificationHelper.ensureFresh();
    }
  }

  @override
  void didUpdateWidget(_HomeTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadHijri();
  }

  Future<void> _loadHijri() async {
    // হিজরি দিন শুরু হয় সূর্যাস্তে (মাগরিবে): মাগরিবের পর থেকে পরের হিজরি
    // তারিখ দেখানো হয়। (_hijriMonthNum/_hijriDayNum আগের মতো রাত ১২টায় বদলায় —
    // কারণ নিচের এলার্টগুলোর শর্তে মাগরিবের পরের হিসাব আলাদাভাবে ধরা আছে।)
    final nowH = DateTime.now();
    final ptH = _prayerTimes;
    final afterMaghribH = ptH != null && nowH.isAfter(ptH.maghrib);
    final dispH = afterMaghribH
        ? DateTime(nowH.year, nowH.month, nowH.day + 1, nowH.hour, nowH.minute)
        : nowH;
    final h = await DateHelper.toHijriWithUserAdjust(dispH, bangla: widget.lang.isBn);
    final md = await DateHelper.getHijriMonthDayWithUserAdjust(DateTime.now());
    final adj = await DateHelper.getHijriAdjustValue();
    if (mounted) {
      setState(() {
        _hijriAdjust = adj;
        _hijriDate = h;
        _hijriMonthNum = md['month'] ?? 0;
        _hijriDayNum = md['day'] ?? 0;
      });
    }
  }

  Future<void> _loadToday() async {
    final dateKey = DateHelper.dateKey(DateTime.now());
    final statuses = await DatabaseHelper.getDayPrayerStatuses(dateKey);
    final roza = await DatabaseHelper.getRozaStatus(dateKey);
    if (mounted) {
      setState(() {
        _todayPrayers = statuses;
        _todayRoza = roza;
      });
    }
    if (_prayerTimes == null) {
      final times = await PrayerTimeHelper.getPrayerTimes();
      final yesterdayTimes = await PrayerTimeHelper.getPrayerTimes(
        date: DateTime.now().subtract(const Duration(days: 1)),
      );
      final sunnah = SunnahTimes(times);
      if (mounted) {
        setState(() {
          _prayerTimes = times;
          _yesterdayPrayerTimes = yesterdayTimes;
          _sunnahTimes = sunnah;
        });
      }
    }
  }

  Future<void> _refreshStatusOnly() async {
    final dateKey = DateHelper.dateKey(DateTime.now());
    final statuses = await DatabaseHelper.getDayPrayerStatuses(dateKey);
    final roza = await DatabaseHelper.getRozaStatus(dateKey);
    if (mounted) {
      setState(() {
        _todayPrayers = statuses;
        _todayRoza = roza;
      });
    }
  }

  Future<void> _checkAndAutoMarkQaza() async {
    final pt = _prayerTimes;
    if (pt == null) return;
    final now = DateTime.now();
    final dateKey = DateHelper.dateKey(now);
    final statuses = await DatabaseHelper.getDayPrayerStatuses(dateKey);
    bool changed = false;

    final entries = <String, Map<String, DateTime>>{
      'fajr': {'start': pt.fajr, 'end': pt.sunrise},
      'dhuhr': {'start': pt.dhuhr, 'end': pt.asr},
      'asr': {'start': pt.asr, 'end': pt.maghrib},
      'maghrib': {'start': pt.maghrib, 'end': pt.isha},
    };

    for (final entry in entries.entries) {
      final prayer = entry.key;
      final start = entry.value['start']!;
      final end = entry.value['end']!;
      final currentStatus = statuses[prayer];
      final startIsToday = DateHelper.dateKey(start) == dateKey;
      if (startIsToday && now.isAfter(start) && now.isAfter(end) && currentStatus == null) {
        await DatabaseHelper.setPrayerStatus(dateKey, prayer, 'missed');
        changed = true;
      }
    }

    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayKey = DateHelper.dateKey(yesterday);
    final yesterdayStatuses = await DatabaseHelper.getDayPrayerStatuses(yesterdayKey);
    if (yesterdayStatuses['isha'] == null && now.isAfter(pt.fajr)) {
      await DatabaseHelper.setPrayerStatus(yesterdayKey, 'isha', 'missed');
      changed = true;
    }

    final ishaStatus = statuses['isha'];
    final ishaStart = pt.isha;
    final ishaStartIsToday = DateHelper.dateKey(ishaStart) == dateKey;
    final midNight = DateTime(now.year, now.month, now.day, 23, 59);
    if (ishaStartIsToday && now.isAfter(ishaStart) && now.isAfter(midNight) && ishaStatus == null) {
      await DatabaseHelper.setPrayerStatus(dateKey, 'isha', 'missed');
      changed = true;
    }

    // ── রমজানের রোজা: দিন শেষে (মাগরিবের পর) চাপা না হলে অটো লাল ক্রস ──
    // এবং গতকাল রমজান ছিল ও কিছু চাপা হয়নি এমন হলেও ক্রস। এতে "রোজা বাকি"
    // নিজে নিজে বাড়ে। রমজানের বাইরে কিছুই অটো বদলায় না।
    try {
      final todayMd = await DateHelper.getHijriMonthDayWithUserAdjust(now);
      if (todayMd['month'] == 9 && DateHelper.dateKey(pt.maghrib) == dateKey &&
          now.isAfter(pt.maghrib) &&
          await DatabaseHelper.getRozaStatus(dateKey) == null) {
        await DatabaseHelper.setRozaStatus(dateKey, 'missed');
        changed = true;
      }
      final yMd = await DateHelper.getHijriMonthDayWithUserAdjust(yesterday);
      if (yMd['month'] == 9 &&
          await DatabaseHelper.getRozaStatus(yesterdayKey) == null) {
        await DatabaseHelper.setRozaStatus(yesterdayKey, 'missed');
        changed = true;
      }
    } catch (_) {}

    if (changed) {
      await _refreshStatusOnly();
      widget.onRefresh();
    }
  }

  Future<void> _setPrayer(String prayer, String status) async {
    final dateKey = DateHelper.dateKey(DateTime.now());
    setState(() => _todayPrayers = {..._todayPrayers, prayer: status});
    await DatabaseHelper.setPrayerStatus(dateKey, prayer, status);
    widget.onRefresh();
  }

  // নামাজের সময়ের কার্ডের গোল বাটনে ট্যাপ করলে:
  //  • ওয়াক্ত এখনও শুরু না হলে (ভবিষ্যতের আমল) ওয়ার্নিং দেখাবে
  //  • আদায় হয়ে থাকলে আবার ট্যাপে টিক উঠে যাবে (ভুল সংশোধন)
  //  • অন্যথায় (ফাঁকা বা অটো লাল ক্রস) টিক চিহ্ন বসবে
  Future<void> _onPrayerCircleTap(String prayer, DateTime start) async {
    final isBn = widget.lang.isBn;
    if (DateTime.now().isBefore(start)) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(
          isBn ? 'ভবিষ্যতের আ\'মল ট্র্যাক করা সম্ভব নয়' : 'Future deeds cannot be tracked yet',
          style: const TextStyle(color: Colors.black87, fontSize: 16),
        ),
        backgroundColor: const Color(0xFFE0E0DC),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ));
      return;
    }
    final dateKey = DateHelper.dateKey(DateTime.now());
    if (_todayPrayers[prayer] == 'prayed') {
      setState(() {
        final m = Map<String, String>.from(_todayPrayers);
        m.remove(prayer);
        _todayPrayers = m;
      });
      await DatabaseHelper.clearPrayerStatus(dateKey, prayer);
      widget.onRefresh();
      // সময় পার হয়ে গেলে অটো-কাযা আবার লাল ক্রস বসাবে
      _checkAndAutoMarkQaza();
    } else {
      await _setPrayer(prayer, 'prayed');
    }
  }

  void _ensureRozaInfo(DateTime now) {
    final pt = _prayerTimes;
    final afterMaghrib = pt != null && now.isAfter(pt.maghrib);
    final beforeFajr = pt != null && now.isBefore(pt.fajr);
    final key = '${DateHelper.dateKey(now)}|${pt != null}|$afterMaghrib|$beforeFajr|'
        '$_hijriAdjust|$_todayRoza';
    if (_rozaInfoKey == key) return;
    _rozaInfoKey = key;
    Future.microtask(() => _computeRozaInfo(now, key));
  }

  Future<void> _computeRozaInfo(DateTime now, String key) async {
    final pt = _prayerTimes;
    var info = DateHelper.rozaCardInfo(
      now: now, maghrib: pt?.maghrib, fajr: pt?.fajr, adjust: _hijriAdjust,
    );
    try {
      int shawwalDone = 0;
      int ashuraDone = 0;
      if (info.hijriMonth == 10 && info.hijriDay >= 2) {
        shawwalDone = await DatabaseHelper.countRozaPrayed(
          DateHelper.hijriMonthDateKeys(info.fastDate,
              adjust: _hijriAdjust, fromDay: 2, toDay: 30),
        );
      } else if (info.hijriMonth == 1 && info.hijriDay >= 9 && info.hijriDay <= 11) {
        ashuraDone = await DatabaseHelper.countRozaPrayed(
          DateHelper.hijriMonthDateKeys(info.fastDate,
              adjust: _hijriAdjust, fromDay: 9, toDay: 11),
        );
      }
      if (shawwalDone > 0 || ashuraDone > 0) {
        info = DateHelper.rozaCardInfo(
          now: now, maghrib: pt?.maghrib, fajr: pt?.fajr, adjust: _hijriAdjust,
          shawwalDone: shawwalDone, ashuraDone: ashuraDone,
        );
      }
    } catch (_) {}
    if (mounted && _rozaInfoKey == key) {
      setState(() => _rozaInfo = info);
    }
  }

  Future<void> _setRoza(String status) async {
    final dateKey = DateHelper.dateKey(DateTime.now());
    if (status == 'clear') {
      // টিক তুলে ফেলা (ভুল সংশোধন) — রেকর্ড মুছে ফাঁকা করা হয়।
      setState(() => _todayRoza = null);
      await DatabaseHelper.clearRozaStatus(dateKey);
      widget.onRefresh();
      // রমজান হলে ও দিন শেষ হয়ে থাকলে অটো-ক্রস আবার বসবে
      _checkAndAutoMarkQaza();
      return;
    }
    setState(() => _todayRoza = status);
    await DatabaseHelper.setRozaStatus(dateKey, status);
    widget.onRefresh();
  }

  String _fmtTime(DateTime t) => PrayerTimeHelper.formatTime(t);

  String _countdown(DateTime end) {
    final diff = end.difference(DateTime.now());
    if (diff.isNegative) return '';
    final hr = diff.inHours.toString().padLeft(2, '0');
    final mn = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final sc = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hr:$mn:$sc';
  }

  List<Map<String, dynamic>> _getLiveAlerts(AppLanguage lang) {
    final isBn = lang.isBn;
    final now = DateTime.now();
    final pt = _prayerTimes;
    final alerts = <Map<String, dynamic>>[];
    if (pt == null) return alerts;

    // ফিক্স: এখন যদি মধ্যরাতের পর থেকে আজকের ফজরের আগ পর্যন্ত সময় হয়
    // (যেমন রাত ২টা), তাহলে "রাত" শুরু হয়েছিল *গতকাল* সন্ধ্যার মাগরিব/এশা
    // থেকে — আজকের pt.maghrib/pt.isha তখনও ভবিষ্যতে (আজ সন্ধ্যায়)।
    // তাই এক্ষেত্রে গতকালের PrayerTimes থেকে maghrib/isha নিয়ে
    // তাহাজ্জুদ/আওওয়াবিনের হিসাব করা হচ্ছে, আর ফজর হিসেবে আজকেরটাই
    // ব্যবহার হচ্ছে (যেটা প্রকৃতপক্ষে আসন্ন)।
    final isPastMidnightBeforeFajr = now.isBefore(pt.fajr);
    final nightMaghrib = (isPastMidnightBeforeFajr && _yesterdayPrayerTimes != null)
        ? _yesterdayPrayerTimes!.maghrib
        : pt.maghrib;
    final nightIsha = (isPastMidnightBeforeFajr && _yesterdayPrayerTimes != null)
        ? _yesterdayPrayerTimes!.isha
        : pt.isha;

    final lastThird = _sunnahTimes?.lastThirdOfTheNight;
    // রাতের সঠিক ১/৩ অংশ ম্যানুয়ালি হিসাব — মাগরিব থেকে পরের দিনের ফজর পর্যন্ত
    // (adhan package এর lastThirdOfTheNight কখনো ভুল asymmetric রাত ধরতে পারে, তাই নিজে হিসাব করছি)
    final nextFajr = pt.fajr.isAfter(nightMaghrib)
        ? pt.fajr
        : pt.fajr.add(const Duration(days: 1));
    final nightDuration = nextFajr.difference(nightMaghrib);
    final manualLastThird = nightMaghrib.add(
      Duration(milliseconds: (nightDuration.inMilliseconds * 2 / 3).round()),
    );
    // হোম স্ক্রিনে দেখানো হিজরি তারিখের সাথে মিলিয়ে (DateHelper থেকে, user adjust সহ)
    // — আগে এখানে _HijriSimple ব্যবহার হতো যা ভিন্ন হিসাব দিত এবং মাস পরিবর্তনের পরও
    // পুরনো মাসের এলার্ট দেখাত। এখন সবখানে একই হিজরি সোর্স ব্যবহার হচ্ছে।
    final h = _hijriDayNum;
    final hijriMonth = _hijriMonthNum;

    final ishraqStart = pt.sunrise.add(const Duration(minutes: 15));
    final ishraqEnd = pt.sunrise.add(const Duration(minutes: 45));
    final chashtStart = pt.sunrise.add(const Duration(minutes: 45));
    final chashtEnd = pt.dhuhr.subtract(const Duration(minutes: 10));
    final sunriseForbiddenEnd = pt.sunrise.add(const Duration(minutes: 15));
    final zawalStart = pt.dhuhr.subtract(const Duration(minutes: 5));
    final zawalEnd = pt.dhuhr;
    final sunsetForbiddenStart = pt.maghrib.subtract(const Duration(minutes: 15));

    // ══ ফজর ও মাগরিবের ওয়াক্তে বিশেষ দোয়া ও সূরা — খুবই গুরুত্বপূর্ণ ══
    final isFajrWaqt = now.isAfter(pt.fajr) && now.isBefore(pt.sunrise);
    final isMaghribWaqt = now.isAfter(pt.maghrib) && now.isBefore(pt.isha);
    if (isFajrWaqt || isMaghribWaqt) {
      final waqtName = isBn
          ? (isFajrWaqt ? 'ফজরের ওয়াক্ত' : 'মাগরিবের ওয়াক্ত')
          : (isFajrWaqt ? 'Fajr time' : 'Maghrib time');
      alerts.add({'icon': '⭐', 'text': isBn
          ? '($waqtName) এখনই পড়ুন — ওয়াক্ত শেষে চলে যাবে!\n\n'
            '৩ বার পড়ুন:\nআউযু বিল্লাহিস সামীঈল আলীমি মিনাশ শাইত্বোয়ানির রাজীম\n\n'
            '━ সূরা হাশর (শেষ ৩ আয়াত) ━\n'
            'হুওয়াল্লা হুল্লাযী লা- ইলাহা ইল্লা হুওয়া আলিমুল গাইবি ওয়াশ শাহাদাহ। হুওয়ার রহমানুর রহীম।\n\n'
            'হুওয়াল্লা হুল্লাযী লা- ইলাহা ইল্লা হুওয়াল মালিকুল কুদ্দুসুস সালামুল মুমিনুল মুহাইমিনুল আযীযুল জাব্বারুল মুতাকাব্বির। সুবহানাল্লাহি আম্মা ইউশরিকুন।\n\n'
            'হুওয়াল্লাহুল খলিকুল বারিউল মুসাওবিরু লাহুল আসমাউল হুসনা। ইউসাব্বিহু লাহু মা ফিস সামাওয়াতি ওয়াল আরদি, ওয়া হুওয়াল আযীযুল হাকীম।\n\n'
            '━ আয়তুল কুরসি ━\n'
            'আল্লাহু লা-ইলাহা ইল্লা হু-ওয়াল হাই-য়্যুল ক্বাই-য়্যুম। লা তা-খুযুহু সিনাতুঁ ওয়ালা না-উম। লাহূ মা ফিস-সামা-ওয়াতি ওয়ামা ফিল আর-দ্ব। মান যাল্লা-যী ইয়াশ-ফাউ ই-ন্দাহূ ইল্লা বিইজ-নিহ। ইয়া-লামু মা-বাইনা আইদি-হিম ওয়ামা খালফাহুম। ওয়ালা ইউহি-তূনা বিশাইয়্যিম্ মিন ইলমিহি ইল্লা বিমা শাআ\'। ওয়াসি-আ\' কুরসিইয়্যুহুস সামা-ওয়াতি ওয়াল আরদ্ব। ওয়ালা ইয়াউ-দুহূ হিফযুহুমা ওয়া হুওয়াল আলিই-য়্যুল আ-জিম।\n\n'
            '━ সূরা কাফিরুন ━\n'
            'কুল ইয়া আইয়ুহাল কাফিরুন। লা আবুদু মা তাবুদুন। ওয়ালা আনতুম আবিদুনা মা আবুদ। ওয়ালা আনা আবিদুম মা আবাত্তুম। ওয়ালা আনতুম আবিদুনা মা আবুদ। লাকুম দীনুকুম ওয়ালিয়া দীন।\n\n'
            '━ সূরা ইখলাস ━\n'
            'কুল হুওয়াল্লাহু আহাদ। আল্লাহুস সামাদ। লাম ইয়ালিদ ওয়ালাম ইউলাদ। ওয়ালাম ইয়াকুল্লাহু কুফুওয়ান আহাদ।\n\n'
            '━ সূরা ফালাক ━\n'
            'কুল আউযু বিরব্বিল ফালাক। মিন শাররি মা খালাক। ওয়া মিন শাররি গাসিকিন ইযা ওয়াকাব। ওয়া মিন শাররিন নাফ্ফাসাতি ফিল উকাদ। ওয়া মিন শাররি হাসিদিন ইযা হাসাদ।\n\n'
            '━ সূরা নাস ━\n'
            'কুল আউযু বিরব্বিন নাস। মালিকিন নাস। ইলাহিন নাস। মিন শাররিল ওয়াসওয়াসিল খান্নাস। আল্লাযী ইউওয়াসবিসু ফী সুদুরিন নাস। মিনাল জিন্নাতি ওয়ান নাস।'
          : '($waqtName) Read now — disappears after waqt!\n\n'
            'Read 3 times:\nAuzubillahis Sami\'il Alimi minash Shaitanir Rajim\n\n'
            '━ Surah Hashr (last 3 verses) ━\n'
            'Huwallahullazi la ilaha illa Huwa Alimul ghaibi wash shahadah. Huwar Rahmanur Rahim.\n'
            'Huwallahullazi la ilaha illa Huwal Malikul Quddusus Salamul Muminul Muhaiminul Azizul Jabbarul Mutakabbir. Subhanallahi amma yushrikun.\n'
            'Huwallahul Khaliqul Bari\'ul Musawwiru lahul asmaul husna. Yusabbihu lahu ma fis samawati wal ardi wa Huwal Azizul Hakim.\n\n'
            '━ Surah Kafirun ━\n'
            'Qul ya ayyuhal kafirun. La abudu ma tabudun. Wa la antum abiduna ma abud. Wa la ana abidum ma abattum. Wa la antum abiduna ma abud. Lakum dinukum wa liya din.\n\n'
            '━ Surah Ikhlas ━\n'
            'Qul Huwallahu Ahad. Allahus Samad. Lam yalid wa lam yulad. Wa lam yakul lahu kufuwan ahad.\n\n'
            '━ Surah Falaq ━\n'
            'Qul auzu bi rabbil falaq. Min sharri ma khalaq. Wa min sharri ghasiqin iza waqab. Wa min sharrin naffathati fil uqad. Wa min sharri hasidin iza hasad.\n\n'
            '━ Surah Nas ━\n'
            'Qul auzu bi rabbin nas. Malikin nas. Ilahin nas. Min sharril waswasil khannas. Allazi yuwaswisu fi sudurin nas. Minal jinnati wan nas.',
          'color': const Color(0xFFFFC107)});
    }
    final ishaaEnd = manualLastThird;

    // ══ ফরজ নামাজের ওয়াক্ত countdown ══
    if (now.isAfter(pt.fajr) && now.isBefore(pt.sunrise)) {
      final cd = _countdown(pt.sunrise);
      if (cd.isNotEmpty) alerts.add({'icon': '🕌', 'text': isBn ? 'ফজর নামাজের ওয়াক্ত শেষ হতে বাকি $cd' : 'Fajr ends in $cd', 'color': AppTheme.gold});
    }
    if (now.isAfter(pt.dhuhr) && now.isBefore(pt.asr)) {
      final cd = _countdown(pt.asr);
      if (cd.isNotEmpty) alerts.add({'icon': '🕌', 'text': isBn ? 'যোহর নামাজের ওয়াক্ত শেষ হতে বাকি $cd' : 'Dhuhr ends in $cd', 'color': AppTheme.gold});
    }
    if (now.isAfter(pt.asr) && now.isBefore(pt.maghrib)) {
      final cd = _countdown(pt.maghrib);
      if (cd.isNotEmpty) alerts.add({'icon': '🕌', 'text': isBn ? 'আসর নামাজের ওয়াক্ত শেষ হতে বাকি $cd' : 'Asr ends in $cd', 'color': AppTheme.gold});
    }
    if (now.isAfter(pt.maghrib) && now.isBefore(pt.isha)) {
      final cd = _countdown(pt.isha);
      if (cd.isNotEmpty) alerts.add({'icon': '🕌', 'text': isBn ? 'মাগরিব নামাজের ওয়াক্ত শেষ হতে বাকি $cd' : 'Maghrib ends in $cd', 'color': AppTheme.gold});
    }
    if (now.isAfter(pt.isha) && now.isBefore(ishaaEnd)) {
      final cd = _countdown(ishaaEnd);
      if (cd.isNotEmpty) alerts.add({'icon': '🕌', 'text': isBn ? 'এশা নামাজের ওয়াক্ত শেষ হতে বাকি $cd' : 'Isha ends in $cd', 'color': AppTheme.gold});
    }

    // ══ নফল নামাজের ওয়াক্ত ══
    if (now.isAfter(ishraqStart) && now.isBefore(ishraqEnd)) {
      final cd = _countdown(ishraqEnd);
      alerts.add({'icon': '⭐', 'text': isBn ? 'ইশরাকের ওয়াক্ত শেষ হতে বাকি $cd — হজ্জ-উমরার সওয়াব!' : 'Ishraq ends in $cd — Hajj & Umrah reward!', 'color': const Color(0xFFFF8F00)});
    }
    if (now.isAfter(chashtStart) && now.isBefore(chashtEnd)) {
      final cd = _countdown(chashtEnd);
      alerts.add({'icon': '☀️', 'text': isBn ? 'দুহা/চাশতের ওয়াক্ত শেষ হতে বাকি $cd' : 'Duha/Chasht ends in $cd', 'color': const Color(0xFFFDD835)});
    }
    if (now.isAfter(pt.maghrib) && now.isBefore(pt.isha)) {
      final cd = _countdown(pt.isha);
      alerts.add({'icon': '⭐', 'text': isBn ? 'আওওয়াবিনের ওয়াক্ত শেষ হতে বাকি $cd (৬-২০ রাকাত)' : 'Awwabin ends in $cd (6-20 rakats)', 'color': const Color(0xFF26A69A)});
    }
    // ══ তাহাজ্জুদ — সময় বাকি + ফজিলত + নির্দেশনা (এশার পর থেকে ফজরের আগ পর্যন্ত) ══
    final tahajjudStart = manualLastThird;
    if (now.isAfter(nightIsha) && now.isBefore(tahajjudStart)) {
      // তাহাজ্জুদের উত্তম সময় শুরু হতে বাকি
      final cd = _countdown(tahajjudStart);
      alerts.add({'icon': '🌙', 'text': isBn ? 'তাহাজ্জুদের সর্বোত্তম সময় শুরু হতে বাকি $cd' : 'Best Tahajjud time starts in $cd', 'color': const Color(0xFF7C4DFF)});
    } else if (now.isAfter(tahajjudStart) && now.isBefore(nextFajr)) {
      // তাহাজ্জুদের সময় চলছে — ফজর শুরু হওয়া পর্যন্ত বাকি সময়
      //
      // ফিক্স: আগে এখানে ভুলবশত pt.fajr (আজকের/অতীতের ফজর) ব্যবহার
      // হচ্ছিল, nextFajr (পরের দিনের সঠিক ফজর) নয়। যেহেতু pt.fajr
      // মধ্যরাতের অনেক আগেই পার হয়ে যায়, "now.isBefore(pt.fajr)"
      // শর্তটা রাতে কখনোই true হতো না — ফলে তাহাজ্জুদের সময় প্রকৃতপক্ষে
      // চললেও হোম স্ক্রিনে "তাহাজ্জুদের সময় চলছে" কার্ডটা কখনো
      // দেখাতোই না। এখন nextFajr (উপরে ইতিমধ্যে সঠিকভাবে হিসাব করা
      // পরের দিনের ফজর) ব্যবহার করা হচ্ছে।
      final cd = _countdown(nextFajr);
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'তাহাজ্জুদের সময় বাকি আছে — $cd (ফজরের আগ পর্যন্ত)'
          : 'Tahajjud time remaining — $cd (until Fajr)', 'color': const Color(0xFF7C4DFF)});
      alerts.add({'icon': '✨', 'text': isBn
          ? 'তাহাজ্জুদের ফজিলত:\n◆ আল্লাহ এ সময় নিচের আকাশে নেমে আসেন: "কে দোয়া করছে? আমি কবুল করব" (বুখারি: ১১৪৫)\n◆ এটি ফরজ ছাড়া সর্বোত্তম নামাজ (মুসলিম: ১১৬৩)\n◆ তাহাজ্জুদ আদায়কারীদের জন্য জান্নাতে বিশেষ মর্যাদা (সূরা সাজদাহ: ১৬-১৭)\n◆ দোয়া কবুলের সবচেয়ে উপযুক্ত সময়'
          : 'Tahajjud Virtues:\n◆ Allah descends to the lowest heaven now: "Who is asking? I will grant" (Bukhari: 1145)\n◆ Best prayer after the obligatory ones (Muslim: 1163)\n◆ Special rank in Jannah for those who pray it (Surah Sajdah: 16-17)\n◆ Most suitable time for dua acceptance', 'color': const Color(0xFF7C4DFF)});
      alerts.add({'icon': '📋', 'text': isBn
          ? 'তাহাজ্জুদ পড়ার নির্দেশনা:\n◆ কমপক্ষে ২ রাকাত, সামর্থ্য অনুযায়ী বেশি পড়তে পারেন\n◆ রাসূলুল্লাহ ﷺ দুই রাকাত দুই রাকাত করে আদায় করতেন — কখনো ৪, কখনো ৮, কখনো ১২ রাকাত পড়েছেন\n◆ প্রতি ২ রাকাত পর সালাম দিন\n◆ দীর্ঘ কিরাত ও ধীরে ধীরে পড়ুন\n◆ সিজদায় বেশি বেশি দোয়া করুন\n◆ "রাতের কিছু অংশে তাহাজ্জুদ পড়বে" (সূরা বনি ইসরাঈল: ৭৯)'
          : 'How to pray Tahajjud:\n◆ At least 2 rakats, more if able\n◆ The Prophet ﷺ prayed in sets of 2 rakats — sometimes 4, sometimes 8, sometimes 12 rakats\n◆ Give Salam after every 2 rakats\n◆ Recite slowly with long Qiraat\n◆ Make abundant dua in Sujood\n◆ "Pray Tahajjud at night" (Surah Bani Isra\'il: 79)', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ সেহরি / ইফতার countdown ══
    if (now.isBefore(pt.fajr) && pt.fajr.difference(now).inMinutes <= 90) {
      final cd = _countdown(pt.fajr);
      alerts.add({'icon': '🍽️', 'text': isBn ? 'সেহরি শেষ হতে বাকি $cd (শেষ সময়: ${_fmtTime(pt.fajr)})' : 'Sehri ends in $cd (${_fmtTime(pt.fajr)})', 'color': const Color(0xFF81C784)});
    }
    if (now.isAfter(pt.fajr) && now.isBefore(pt.maghrib) && pt.maghrib.difference(now).inMinutes <= 120) {
      final cd = _countdown(pt.maghrib);
      alerts.add({'icon': '🌙', 'text': isBn ? 'ইফতার শুরু হতে বাকি $cd (${_fmtTime(pt.maghrib)})' : 'Iftar in $cd (${_fmtTime(pt.maghrib)})', 'color': const Color(0xFF64B5F6)});
    }

    // ══ সূর্যোদয় / সূর্যাস্ত ══
    if (now.isAfter(pt.sunrise.subtract(const Duration(minutes: 5))) && now.isBefore(pt.sunrise.add(const Duration(minutes: 5)))) {
      alerts.add({'icon': '🌅', 'text': isBn ? 'এখন সূর্যোদয় হচ্ছে (${_fmtTime(pt.sunrise)})' : 'Sunrise now (${_fmtTime(pt.sunrise)})', 'color': const Color(0xFFFFB300)});
    }
    if (now.isAfter(pt.maghrib.subtract(const Duration(minutes: 5))) && now.isBefore(pt.maghrib.add(const Duration(minutes: 5)))) {
      alerts.add({'icon': '🌇', 'text': isBn ? 'সূর্যাস্ত — ইফতারের সময় শুরু! (${_fmtTime(pt.maghrib)})' : 'Sunset — Iftar time! (${_fmtTime(pt.maghrib)})', 'color': const Color(0xFFFF7043)});
    }

    // ══ নামাজের নিষিদ্ধ সময় ══
    if (now.isAfter(pt.fajr) && now.isBefore(pt.sunrise)) {
      alerts.add({'icon': '⛔', 'text': isBn ? 'নামাজের নিষিদ্ধ সময় — ফজর ব্যতীত (${_fmtTime(pt.fajr)} - ${_fmtTime(pt.sunrise)})' : 'Forbidden — Except Fajr', 'color': AppTheme.missed});
    } else if (now.isAfter(pt.sunrise) && now.isBefore(sunriseForbiddenEnd)) {
      final cd = _countdown(sunriseForbiddenEnd);
      alerts.add({'icon': '⛔', 'text': isBn ? 'নামাজের নিষিদ্ধ সময় — সূর্যোদয়কালীন — শেষ হতে বাকি $cd' : 'Forbidden — Sunrise — ends in $cd', 'color': AppTheme.missed});
    } else if (now.isAfter(zawalStart) && now.isBefore(zawalEnd)) {
      final cd = _countdown(zawalEnd);
      alerts.add({'icon': '⛔', 'text': isBn ? 'নামাজের নিষিদ্ধ সময় — দ্বিপ্রহর — শেষ হতে বাকি $cd' : 'Forbidden — Noon — ends in $cd', 'color': AppTheme.missed});
    } else if (now.isAfter(pt.asr) && now.isBefore(sunsetForbiddenStart)) {
      alerts.add({'icon': '⛔', 'text': isBn ? 'নামাজের নিষিদ্ধ সময় — আসর ব্যতীত (${_fmtTime(pt.asr)} - ${_fmtTime(pt.maghrib)})' : 'Forbidden — Except Asr', 'color': AppTheme.missed});
    } else if (now.isAfter(sunsetForbiddenStart) && now.isBefore(pt.maghrib)) {
      final cd = _countdown(pt.maghrib);
      alerts.add({'icon': '⛔', 'text': isBn ? 'নামাজের নিষিদ্ধ সময় — সূর্যাস্তকালীন — শেষ হতে বাকি $cd' : 'Forbidden — Sunset — ends in $cd', 'color': AppTheme.missed});
    }

    // ══ পরবর্তী নামাজ ১৫ মিনিটের মধ্যে ══
    final next = PrayerTimeHelper.getNextPrayer(pt);
    final remaining = PrayerTimeHelper.getTimeToNextPrayer(pt);
    if (next != null && remaining != null && remaining.inMinutes <= 15) {
      final names = {'fajr': isBn ? 'ফজর' : 'Fajr', 'dhuhr': isBn ? 'যুহর' : 'Dhuhr', 'asr': isBn ? 'আসর' : 'Asr', 'maghrib': isBn ? 'মাগরিব' : 'Maghrib', 'isha': isBn ? 'ইশা' : 'Isha'};
      final nextTime = PrayerTimeHelper.getPrayerTimesMap(pt)[next];
      final cd = nextTime != null ? _countdown(nextTime) : '';
      alerts.add({'icon': '🕌', 'text': isBn ? '${names[next]} নামাজের সময় হতে বাকি $cd ${nextTime != null ? "(${_fmtTime(nextTime)})" : ""}' : '${names[next]} in $cd', 'color': AppTheme.accent});
    }

    // ══ জামাতের reminder — প্রতিটি ওয়াক্তের ১৫ মিনিট আগে ══
    if (next != null && remaining != null && remaining.inMinutes <= 15 && remaining.inMinutes > 0) {
      alerts.add({'icon': '🏛️', 'text': isBn ? 'জামাতে নামাজ পড়লে একাকী পড়ার চেয়ে ২৭ গুণ বেশি সওয়াব — মসজিদে যান!' : 'Pray in congregation — 27x more reward! Go to mosque!', 'color': const Color(0xFF26A69A)});
      alerts.add({'icon': '🥇', 'text': isBn ? 'রাসূল ﷺ প্রথম সারির জন্য ৩ বার দোয়া করতেন — প্রথম সারিতে দাঁড়ানোর চেষ্টা করুন!' : 'Prophet ﷺ made dua 3 times for first row — try to stand in first row!', 'color': const Color(0xFFFF8F00)});
    }

    // ══ রাতের reminder — শুধু এশার পর থেকে ঘুমানো পর্যন্ত ══
    if (now.isAfter(pt.isha)) {
      alerts.add({'icon': '📖', 'text': isBn ? 'ঘুমানোর আগে সূরা মুলক পড়তে ভুলবেন না — কবরের আযাব থেকে রক্ষা করবে।' : 'Don\'t forget Surah Mulk before sleep — protection from grave punishment.', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ সন্ধ্যার reminder (মাগরিবের পর) ══
    if (now.isAfter(pt.maghrib) && now.isBefore(pt.isha)) {
      alerts.add({'icon': '🏠', 'text': isBn
          ? 'ঘরে ফেরার সুন্নত:\n◆ ডান পা দিয়ে প্রবেশ করুন\n◆ "বিসমিল্লা-হি ওয়ালাজনা, ওয়াবিসমিল্লা-হি খারাজনা, ওয়া আলাল্লা-হি রাব্বিনা তাওয়াক্কালনা" পড়ুন\n◆ পরিবারকে সালাম দিন'
          : 'Sunnah of returning home: Enter with right foot, say Bismillah, give Salam.', 'color': const Color(0xFF26A69A)});
    }

    // ══ আইয়ামে বিজ (১৩, ১৪, ১৫ হিজরি রোজা) ══
    if (h >= 13 && h <= 15) {
      alerts.add({'icon': '🌙', 'text': isBn ? 'আজ আইয়ামে বিজের রোজার দিন (হিজরি $h তারিখ)! রোজা রাখুন — ১৩,১৪,১৫ হিজরিতে রোজা সারা বছর রোজার সমান (আমল ৪২, ৪৩)।' : 'Today is Ayyam al-Beed (Hijri day $h)! Fasting 13,14,15 Hijri = full year fasting (Amal 42, 43).', 'color': AppTheme.gold});
    } else if (h == 12 && now.isAfter(pt.maghrib)) {
      alerts.add({'icon': '🌙', 'text': isBn ? 'আগামীকাল থেকে আইয়ামে বিজের রোজা (১৩-১৫ তারিখ)! সেহরির প্রস্তুতি নিন। এই রোজা সারা বছর রোজার সমান (আমল ৪২, ৪৩)।' : 'Ayyam al-Beed starts tomorrow (13th-15th)! Prepare for Sehri — equals full year fasting (Amal 42, 43).', 'color': AppTheme.gold});
    }

    // ══ সোম/বৃহস্পতি রোজা ══
    final isFastDay = now.weekday == DateTime.monday || now.weekday == DateTime.thursday;
    final prevDayIsSunday = now.weekday == DateTime.sunday;
    final prevDayIsWed = now.weekday == DateTime.wednesday;

    if (isFastDay && now.isBefore(pt.fajr)) {
      alerts.add({'icon': '🌿', 'text': isBn ? 'আজ ${now.weekday == DateTime.monday ? "সোমবার" : "বৃহস্পতিবার"} — নফল রোজার দিন! সেহরি খেতে ভুলবেন না।' : 'Today is ${now.weekday == DateTime.monday ? "Monday" : "Thursday"} — Nafl fast day!', 'color': const Color(0xFF7C4DFF)});
    }
    if (prevDayIsSunday && now.isAfter(pt.maghrib)) {
      alerts.add({'icon': '🌿', 'text': isBn ? 'আগামীকাল সোমবার — নফল রোজার দিন! সেহরির প্রস্তুতি নিন। প্রতি সোম ও বৃহস্পতিবার নফল রোজা রাখা সুন্নত।' : 'Tomorrow is Monday — Nafl fast day! Prepare for Sehri.', 'color': const Color(0xFF7C4DFF)});
    }
    if (prevDayIsWed && now.isAfter(pt.maghrib)) {
      alerts.add({'icon': '🌿', 'text': isBn ? 'আগামীকাল বৃহস্পতিবার — নফল রোজার দিন! সেহরির প্রস্তুতি নিন। প্রতি সোম ও বৃহস্পতিবার নফল রোজা রাখা সুন্নত।' : 'Tomorrow is Thursday — Nafl fast day! Prepare for Sehri.', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ জুমার দিন ══
    if (now.weekday == DateTime.friday) {
      final jummaCutoff = pt.dhuhr.add(const Duration(hours: 1, minutes: 30));

      // সকাল ৮টা থেকে দুপুর ১:৩০ — জুমার প্রস্তুতি
      if (now.hour >= 8 && now.isBefore(jummaCutoff)) {
        alerts.add({'icon': '🕌', 'text': isBn
            ? 'জুমার নামাজ আদায়ের প্রস্তুতি নিন:\n◆ গোসল করুন (বুখারি: ৮৭৭)\n◆ সুগন্ধি ও পরিষ্কার পোশাক পরুন\n◆ হেঁটে আগে আগে মসজিদে যান\n◆ খুতবার আগে পৌঁছান ও নফল নামাজ পড়ুন\n◆ সামনের কাতারে বসুন'
            : 'Prepare for Jumu\'ah:\n◆ Take a bath (Bukhari: 877)\n◆ Apply perfume & wear clean clothes\n◆ Walk early to the mosque\n◆ Arrive before khutbah & pray nafl\n◆ Sit in front rows', 'color': AppTheme.accent});

        alerts.add({'icon': '🚶', 'text': isBn
            ? 'জুমায় আগে গেলে সওয়াব (বুখারি: ৮৮১):\n◆ ১ম ঘণ্টায় — উট কুরবানির সওয়াব\n◆ ২য় ঘণ্টায় — গরু কুরবানির সওয়াব\n◆ ৩য় ঘণ্টায় — ছাগল কুরবানির সওয়াব\n◆ ৪র্থ ঘণ্টায় — মুরগি সদকার সওয়াব\n◆ ৫ম ঘণ্টায় — ডিম সদকার সওয়াব'
            : 'Reward for going early (Bukhari: 881):\n◆ 1st hour — sacrificing a camel\n◆ 2nd hour — sacrificing a cow\n◆ 3rd hour — sacrificing a goat\n◆ 4th hour — giving a chicken\n◆ 5th hour — giving an egg', 'color': AppTheme.accent});

        alerts.add({'icon': '📿', 'text': isBn
            ? 'জুমার নামাজে করণীয়:\n◆ ইমামের খুতবা মনোযোগ দিয়ে শুনুন\n◆ খুতবার সময় কথা বলবেন না — সওয়াব নষ্ট হয়\n◆ জুমার পরে ৪ রাকাত সুন্নত পড়ুন\n◆ বেশি বেশি দরুদ পড়ুন (আবু দাউদ: ১০৪৭)'
            : 'During Jumu\'ah:\n◆ Listen to khutbah attentively\n◆ Don\'t talk during khutbah — reward is lost\n◆ Pray 4 sunnah after Jumu\'ah\n◆ Send lots of Salawat (Abu Dawud: 1047)', 'color': AppTheme.accent});
      }

      // দুপুর ১:৩০ থেকে মাগরিব
      if (!now.isBefore(jummaCutoff) && now.isBefore(pt.maghrib)) {
        alerts.add({'icon': '🕌', 'text': isBn
            ? 'জুমার দিন — দরূদ ও দোয়া করুন:\n◆ আসর থেকে মাগরিব — দোয়া কবুলের বিশেষ সময়!\n◆ বেশি বেশি দরুদ ও ইস্তিগফার করুন\n◆ সূরা কাহাফ তেলাওয়াত করুন — কিয়ামতে নূরের আলো হবে'
            : 'Friday — Salawat & dua:\n◆ Asr to Maghrib — special time for accepted dua!\n◆ Send lots of Salawat & Istighfar\n◆ Recite Surah Kahaf — light on Judgment Day', 'color': AppTheme.accent});
      }

      // সারাদিন ফজর থেকে মাগরিব
      if (now.isBefore(pt.maghrib)) {
        alerts.add({'icon': '⭐', 'text': isBn
            ? 'জুমার দিনের ফজিলত:\n◆ সপ্তাহের শ্রেষ্ঠ দিন (মুসলিম: ৮৫৪)\n◆ জুমার নামাজ দুই জুমার মাঝের গুনাহ মাফ করে (মুসলিম: ২৩৩)\n◆ এই দিনে একটি বিশেষ মুহূর্তে সব দোয়া কবুল হয়\n◆ বেশি বেশি দরুদ পড়ুন'
            : 'Friday Virtues:\n◆ Best day of the week (Muslim: 854)\n◆ Expiates sins between two Fridays (Muslim: 233)\n◆ Special moment when all duas are accepted\n◆ Send lots of Salawat', 'color': AppTheme.accent});

        alerts.add({'icon': '📖', 'text': isBn
            ? 'আজ জুমার দিন — সূরা কাহাফ তেলাওয়াত করুন! কিয়ামতে নূরের আলো হবে।'
            : 'Friday — Recite Surah Kahaf! Light on Judgment Day.', 'color': const Color(0xFF7C4DFF)});

        alerts.add({'icon': '🕋', 'text': isBn
            ? 'সুযোগ হলে মক্কা-মদিনায় নামাজের ফজিলত মনে রাখুন:\n◆ মক্কায় ১ নামাজ = ১ লক্ষ গুণ নামাজের সমান (আমল ৩০)\n◆ মদিনায় ১ নামাজ = ১ হাজার গুণ নামাজের সমান (আমল ৩০)\n◆ মদিনায় মসজিদুল কুবায় নামাজ = ১ ওমরাহর সওয়াবের সমান (আমল ৪০)'
            : 'Remember prayer virtues in the two Harams:\n◆ Makkah = 100,000x reward (Amal 30)\n◆ Madinah = 1,000x reward (Amal 30)\n◆ Masjid Quba in Madinah = 1 Umrah reward (Amal 40)', 'color': const Color(0xFF26A69A)});
      }
    }

    // ══ শাওয়াল মাস — ৬টি নফল রোজা (২ শাওয়াল থেকে মাস শেষ পর্যন্ত) ══
    if (hijriMonth == 10 && h >= 2) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'শাওয়াল মাস চলছে — এই মাসে ৬টি নফল রোজা রাখুন! রমাদানের পর এই ৬ রোজা রাখলে সারা বছর রোজার সওয়াব পাবেন (মুসলিম, আমল ৪৩)।'
          : 'It is Shawwal — keep 6 nafl fasts this month! Equals fasting the whole year (Muslim, Amal 43).', 'color': const Color(0xFF81C784)});
    }

    // ══ জুলক্বা’দাহ শেষ হচ্ছে (২৫-২৯ জুলক্বা’দাহ) ══
    if (hijriMonth == 11 && h >= 25) {
      alerts.add({'icon': '🕋', 'text': isBn ? 'জুলক্বা’দাহ শেষ হচ্ছে — জুলহিজ্জাহ শুরু হলে কোরবানিদাতারা নখ, চুল ও গোঁফ কাটবেন না!' : 'Dhul Qa\'dah ending — When Dhul Hijjah starts, don\'t cut nails or hair if sacrificing!', 'color': AppTheme.gold});
    }

    // ══ জুলহিজ্জাহ মাসের বিশেষ আমল ══
    if (hijriMonth == 12) {
      // ১-৯ জুলহিজ্জাহ: সার্বক্ষণিক ফজিলতের reminder
      if (h >= 1 && h <= 9) {
        alerts.add({'icon': '🕋', 'text': isBn ? 'আজ $h জুলহিজ্জাহ — বছরের শ্রেষ্ঠ দিন! বেশি বেশি ইবাদত করুন। এই দিনের আমল জিহাদের চেয়েও উত্তম!' : 'Today $h Dhul Hijjah — Best days of the year! Worship is better than Jihad!', 'color': AppTheme.gold});
        // জিকিরের reminder
        alerts.add({'icon': '📿', 'text': isBn ? 'জুলহিজ্জাহর আমল: বেশি বেশি পড়ুন — সুবহানাল্লাহ, আলহামদুলিল্লাহ, আল্লাহু আকবার, লা ইলাহা ইল্লাল্লাহ!' : 'Dhul Hijjah Dhikr: Subhanallah, Alhamdulillah, Allahu Akbar, La ilaha illallah!', 'color': const Color(0xFF7C4DFF)});
        // জুলহিজ্জাহর প্রথম ৯ দিন সবচেয়ে প্রিয় আমল
        alerts.add({'icon': '💎', 'text': isBn ? 'জুলহিজ্জাহর প্রথম ৯ দিনের নেক আমল আল্লাহর কাছে সবচেয়ে প্রিয় (আমল ৪৮) — বেশি বেশি ইবাদত করুন।' : 'Good deeds in first 9 days of Dhul Hijjah are most beloved to Allah (Amal 48).', 'color': AppTheme.gold});
      }

      // ১-৮ জুলহিজ্জাহ সেহরির আগে: রোজার reminder
      if (h >= 1 && h <= 8 && now.isBefore(pt.fajr)) {
        alerts.add({'icon': '🌙', 'text': isBn ? '$h জুলহিজ্জাহ — আজ রোজা রাখুন! রাসূল ﷺ জুলহিজ্জাহর প্রথম ৯ দিন রোজা রাখতেন।' : '$h Dhul Hijjah — Keep fast! Prophet ﷺ fasted first 9 days.', 'color': const Color(0xFF81C784)});
      }

      // ১-১০ জুলহিজ্জাহ: চুল-নখ না কাটার reminder
      if (h >= 1 && h <= 10) {
        alerts.add({'icon': '✂️', 'text': isBn ? 'জুলহিজ্জাহর সুন্নত: কুরবানি সম্পন্ন না হওয়া পর্যন্ত চুল, নখ ও গোঁফ কাটবেন না। এতে কুরবানির সওয়াব পাবেন।' : 'Dhul Hijjah Sunnah: Don\'t cut hair/nails until Qurbani.', 'color': const Color(0xFF26A69A)});
      }

      // ৯ আসরের পর থেকে ১৩ পর্যন্ত: তাকবিরে তাশরিক
      if ((h == 9 && now.isAfter(pt.asr)) || (h >= 10 && h <= 13)) {
        alerts.add({'icon': '📢', 'text': isBn ? 'তাকবিরে তাশরিক: প্রতি ফরজ নামাজের পর পড়ুন —\nআল্লাহু আকবর, আল্লাহু আকবর, লা ইলাহা ইল্লাল্লাহু, ওয়াল্লাহু আকবর, আল্লাহু আকবর, ওয়ালিল্লাহিল হামদ।' : 'Takbeer al-Tashriq after every Fard: Allahu Akbar, Allahu Akbar...', 'color': const Color(0xFFFF8F00)});
      }

      // ১০ জুলহিজ্জাহ: ঈদুল আযহা
      if (h == 10) {
        alerts.add({'icon': '🎉', 'text': isBn ? 'আজ ১০ জুলহিজ্জাহ — ঈদুল আযহা মোবারক! ঈদের নামাজ আদায় করুন। সামর্থ্য থাকলে কুরবানি করুন।' : 'Today 10 Dhul Hijjah — Eid al-Adha Mubarak! Pray Eid & sacrifice if able.', 'color': AppTheme.gold});
      }
    }

    // ══ রমাদানের reminder (শা’বান মাসে ২৫-২৯ তারিখ) ══
    if (hijriMonth == 8 && h >= 25) {
      alerts.add({'icon': '🌙', 'text': isBn ? 'রমাদান আসছে — এখনই নিয়ত ও প্রস্তুতি নিন। রমাদানে উমরাহর সওয়াব হজের সমান!' : 'Ramadan is coming — Prepare now. Umrah in Ramadan equals Hajj in reward!', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ Default: পরবর্তী নামাজ ══
    if (alerts.isEmpty) {
      if (next != null && remaining != null) {
        final names = {'fajr': isBn ? 'ফজর' : 'Fajr', 'dhuhr': isBn ? 'যুহর' : 'Dhuhr', 'asr': isBn ? 'আসর' : 'Asr', 'maghrib': isBn ? 'মাগরিব' : 'Maghrib', 'isha': isBn ? 'ইশা' : 'Isha'};
        final nextTime = PrayerTimeHelper.getPrayerTimesMap(pt)[next];
        final cd = nextTime != null ? _countdown(nextTime) : '';
        alerts.add({'icon': '🕌', 'text': isBn ? 'পরবর্তী নামাজ: ${names[next]} ${nextTime != null ? "(${_fmtTime(nextTime)})" : ""} — বাকি $cd' : 'Next: ${names[next]} — in $cd', 'color': AppTheme.accent});
      }
    }

    // ══ বিশেষ নফল নামাজ — সকাল ৯টা থেকে দুপুর ১২:৩০ ══
    if (now.hour >= 9 && (now.hour < 12 || (now.hour == 12 && now.minute <= 30))) {
      alerts.add({'icon': '🙏', 'text': isBn
          ? 'সালাতুত তাসবীহ — জীবনে অবশ্যই পড়ুন:\n◆ ৪ রাকাত নামাজে ৩০০ বার তাসবীহ পড়ুন\n◆ তাসবীহ: "সুবহানাল্লাহ ওয়াল হামদুলিল্লাহ ওয়ালা ইলাহা ইল্লাল্লাহু ওয়াল্লাহু আকবার"\n◆ ফজিলত: আগের ও পরের সব গুনাহ মাফ হয়\n◆ (আবু দাউদ: ১২৯৭, ইবনে মাজাহ: ১৩৮৭)\n◆ প্রতিদিন, সপ্তাহে বা মাসে একবার পড়া উত্তম'
          : 'Salat al-Tasbih — Must pray in lifetime:\n◆ 4 rakats with 300 tasbeeh\n◆ "SubhanAllah walhamdulillah wala ilaha illallahu wallahu akbar"\n◆ Virtue: All sins forgiven\n◆ (Abu Dawud: 1297, Ibn Majah: 1387)', 'color': const Color(0xFF7C4DFF)});

      alerts.add({'icon': '🤲', 'text': isBn
          ? 'সালাতুল ইস্তিখারা — সিদ্ধান্তে পড়ুন:\n◆ যেকোনো গুরুত্বপূর্ণ সিদ্ধান্তে ২ রাকাত পড়ুন\n◆ আল্লাহ যা ভালো মনে করেন তাই করার তাওফিক দেন\n◆ নামাজের পর নির্দিষ্ট দোয়া পড়ুন (বুখারি: ১১৬৬)\n◆ সালাতুল হাজত: যেকোনো প্রয়োজনে ২ রাকাত পড়ুন (তিরমিজি: ৪৭৯)'
          : 'Salat al-Istikhara — For decisions:\n◆ 2 rakats before any important decision\n◆ Allah guides you to what is best\n◆ Recite specific dua after (Bukhari: 1166)\n◆ Salat al-Hajat: 2 rakats for any need (Tirmidhi: 479)', 'color': const Color(0xFF7C4DFF)});

      alerts.add({'icon': '💧', 'text': isBn
          ? 'তাহিয়্যাতুল ওযু ও মসজিদ:\n◆ তাহিয়্যাতুল ওযু: ওযুর পর ২ রাকাত — জান্নাতে পথ খোলে (মুসলিম: ৪৪১)\n◆ তাহিয়্যাতুল মসজিদ: মসজিদে ঢুকে বসার আগে ২ রাকাত পড়ুন (বুখারি: ১১৬৭)\n◆ সালাতুত তাওবা: গুনাহের পর ২ রাকাত পড়ে ক্ষমা চান (ইবনে মাজাহ: ১৩৯৫)\n◆ নফল ঘরে পড়ুন — ঘরে পড়া ২৫ গুণ বেশি সওয়াব'
          : 'Tahiyyatul Wudhu & Masjid:\n◆ Tahiyyatul Wudhu: 2 rakats after wudu — path to Jannah (Muslim: 441)\n◆ Tahiyyatul Masjid: 2 rakats before sitting (Bukhari: 1167)\n◆ Salat al-Tawbah: 2 rakats after sin, seek forgiveness (Ibn Majah: 1395)\n◆ Nafl at home — 25x more reward', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ দান-সদকার reminder — সকাল ৬টা থেকে দুপুর ১২টা ══
    if (now.hour >= 6 && now.hour < 12) {
      alerts.add({'icon': '💝', 'text': isBn
          ? 'আজকের দানের অনুপ্রেরণা:\n◆ আল্লাহ বলেন: যে আল্লাহর পথে ব্যয় করে — প্রতিটি বীজ থেকে ৭০০ গুণ সওয়াব (বাকারা: ২৬১)\n◆ রাসূল ﷺ: সদকা করলে সম্পদ কমে না — বরং আল্লাহ বরকত দেন (সহীহ মুসলিম)\n◆ প্রতিদিন ফেরেশতা দোয়া করেন: "হে আল্লাহ! দানকারীকে আরও দান করুন" (বুখারী ও মুসলিম)\n◆ অর্ধেক খেজুর দান করেও জাহান্নাম থেকে বাঁচার চেষ্টা করুন (বুখারী)'
          : 'Today\'s Sadaqah Inspiration:\n◆ Allah says: Spend in His path — each seed grows 700 fold (Baqarah: 261)\n◆ Prophet ﷺ: Sadaqah does not decrease wealth (Sahih Muslim)\n◆ Angels make dua: "O Allah! Give more to the one who gives" (Bukhari & Muslim)\n◆ Save yourself from Hellfire even with half a date (Bukhari)', 'color': const Color(0xFFFF8F00)});
    }

    // ══ মুহাররম মাসের বিশেষ আমল ══
    if (hijriMonth == 1) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'মুহাররম — আল্লাহর মাস:\n◆ ইসলামের ৪টি সম্মানিত মাসের একটি\n◆ রাসূল ﷺ এ মাসকে "আল্লাহর মাস" বলেছেন\n◆ রমাদানের পর সর্বোত্তম নফল রোজা মুহাররমের (সহীহ মুসলিম)\n◆ এ মাসে গুনাহ থেকে বিশেষভাবে বিরত থাকুন\n◆ বেশি বেশি তাওবা, ইস্তিগফার ও নফল ইবাদত করুন'
          : 'Muharram — Month of Allah:\n◆ One of the 4 sacred months in Islam\n◆ Prophet ﷺ called it "Month of Allah"\n◆ Best nafl fast after Ramadan (Sahih Muslim)\n◆ Especially avoid sins this month', 'color': AppTheme.gold});

      if (h >= 1 && h <= 11) {
        alerts.add({'icon': '⭐', 'text': isBn
            ? 'আশুরার রোজার ফজিলত (১০ মুহাররম):\n◆ আশুরার রোজা পূর্ববর্তী ১ বছরের গুনাহ মাফ (সহীহ মুসলিম)\n◆ উত্তম: ৯ ও ১০ অথবা ১০ ও ১১ মুহাররম একসাথে রোজা রাখা\n◆ মুসনাদে আহমাদ: ২৪১ | তিরমিযী: ৭৪১'
            : 'Ashura Fast (10 Muharram):\n◆ Expiates 1 year of sins (Sahih Muslim)\n◆ Best: Fast 9 & 10 OR 10 & 11 together\n◆ Musnad Ahmad: 241 | Tirmidhi: 741', 'color': AppTheme.gold});
      }

      if (h == 8 && now.isAfter(pt.maghrib)) {
        alerts.add({'icon': '🌙', 'text': isBn
            ? 'আগামীকাল ৯ মুহাররম — আশুরার আগের রোজা!\n◆ ৯ ও ১০ মুহাররম একসাথে রোজা রাখা উত্তম\n◆ আজ রাতেই সেহরির নিয়ত করুন\n◆ ফজিলত: ১ বছরের গুনাহ মাফ (সহীহ মুসলিম)'
            : 'Tomorrow 9 Muharram — Fast before Ashura!\n◆ Best to fast 9 & 10 together\n◆ Make Sehri intention tonight\n◆ Reward: 1 year of sins forgiven', 'color': AppTheme.gold});
      }

      if (h == 9 && now.isAfter(pt.maghrib)) {
        alerts.add({'icon': '⭐', 'text': isBn
            ? 'আগামীকাল ১০ মুহাররম — পবিত্র আশুরার দিন!\n◆ আশুরার রোজা রাখুন — ১ বছরের গুনাহ মাফ\n◆ আজ রাতেই সেহরির প্রস্তুতি নিন\n◆ ৯ ও ১০ একসাথে রোজা রাখা সর্বোত্তম (সহীহ মুসলিম: ১১৬২)'
            : 'Tomorrow 10 Muharram — Sacred Ashura!\n◆ Fast on Ashura — 1 year of sins forgiven\n◆ Prepare for Sehri tonight\n◆ Fasting 9 & 10 together is best (Muslim: 1162)', 'color': const Color(0xFFFFD700)});
      }

      if (h == 10 && now.isAfter(pt.maghrib)) {
        alerts.add({'icon': '🌙', 'text': isBn
            ? 'আগামীকাল ১১ মুহাররম — আশুরার পরের রোজা!\n◆ ১০ ও ১১ মুহাররম একসাথে রোজা রাখা উত্তম\n◆ আজ রাতেই সেহরির নিয়ত করুন\n◆ বেশি বেশি দোয়া, জিকির ও ইস্তিগফার করুন'
            : 'Tomorrow 11 Muharram — Fast after Ashura!\n◆ Best to fast 10 & 11 together\n◆ Make Sehri intention tonight\n◆ Increase dua, dhikr & istighfar', 'color': AppTheme.gold});
      }
    }

    // ══ শা’বান মাসের বিশেষ আমল — বেশি বেশি রোজা ══
    if (hijriMonth == 8 && h < 25) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'শা’বান মাস চলছে — রাসূল ﷺ শা’বান মাসে সবচেয়ে বেশি নফল রোজা রাখতেন। এই মাসে বেশি বেশি রোজা রাখার চেষ্টা করুন।'
          : 'It is the month of Shaban — the Prophet ﷺ fasted most in this month. Try to fast more this month.', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ তাহাজ্জুদের সময় (এশা শেষ থেকে ফজরের আগ পর্যন্ত পুরো রাত) ══
    if (now.isAfter(pt.isha) && now.isBefore(pt.fajr)) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'তাহাজ্জুদের সময়:\n◆ ঘুম থেকে জেগে জাগরণের দোয়া পড়ুন\n◆ প্রয়োজনে ওয়াশরুম ব্যবহার করুন\n◆ মিসওয়াক/দাঁতন করুন\n◆ প্রয়োজনে গোসল, নইলে অজু করুন\n◆ তাহিয়্যাতুল অজুর নামাজ পড়ুন\n◆ তাহাজ্জুদ নামাজ পড়ুন (সামর্থ্য অনুযায়ী)\n◆ রাতে উঠার নিয়তে ঘুমালেও সওয়াব — ঘুম হলে সদকাস্বরূপ (আমল ৬১)\n◆ দুঃস্বপ্ন দেখলে বাম দিকে ৩ বার থুথু ফেলে আউযুবিল্লাহ পড়ুন (আমল ২৮)\n◆ রমাদানের শেষ দশকের বেজোড় রাতে লাইলাতুল কদরের ইবাদতে জাগুন (আমল ৪৫)\n◆ (প্রাসঙ্গিক) রাত জেগে সীমান্ত পাহারা — এক মাসের ইবাদতের চেয়ে উত্তম (আমল ৪৭)'
          : 'Tahajjud time:\n◆ Recite waking dua\n◆ Use washroom if needed\n◆ Use miswak\n◆ Ghusl if needed, otherwise wudhu\n◆ Pray Tahiyyatul Wudhu\n◆ Pray Tahajjud (as able)\n◆ Intending to wake earns reward — sleep is sadaqah (Amal 61)\n◆ Bad dream: spit left 3x & say Audhu billah (Amal 28)\n◆ Last 10 Ramadan odd nights: worship seeking Laylatul Qadr (Amal 45)\n◆ Night guard duty = better than 1 month worship (Amal 47)', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ ফজরের সময় ══
    if (now.isAfter(pt.fajr.subtract(const Duration(minutes: 30))) && now.isBefore(pt.sunrise)) {
      alerts.add({'icon': '🌅', 'text': isBn
          ? 'ফজরের সময়:\n◆ আযান শুনে জবাব দিন, আযানের পর দোয়া পড়ুন (আমল ৪১)\n◆ আযানের পর ফজরের সুন্নাত নামাজ পড়ুন\n◆ ইকামত হলে সুন্নাত ছেড়ে ফরজে শামিল হন\n◆ মসজিদে গিয়ে জামাআতে ফজর পড়ুন; মসজিদের আদব মেনে চলুন\n◆ ডান পা দিয়ে দরুদ পড়ে মসজিদে প্রবেশ, বাম পা দিয়ে বের (আমল ২০)\n◆ প্রথম সারিতে দাঁড়ানোর চেষ্টা করুন (আমল ৩৯)\n◆ ইমামের প্রথম তাকবিরে ৪০ দিন = জাহান্নাম থেকে মুক্তি (আমল ১১)\n◆ ফরজ শেষে আয়াতুল কুরসি পড়ুন — মৃত্যু পর্যন্ত জান্নাতে যাওয়ার পথ খোলা থাকবে (আমল ২, নাসাই: ৯৭২)\n◆ ৩৩ সুবহানাল্লাহ + ৩৩ আলহামদুলিল্লাহ + ৩৩ আল্লাহু আকবার + কালিমা (আমল ৩)\n◆ ফজরের পর সূরা হাশরের শেষ ৩ আয়াত ও তিন কুল পড়ে দম করুন (আমল ২২)\n◆ ফজরের পর সাধারণ নফল নামাজ নেই (নিষিদ্ধ সময়)\n◆ ফজরের পর ডান কাতে কিছুক্ষণ বিশ্রাম নিন (ঘুমিয়ে পড়বেন না)'
          : 'Fajr time:\n◆ Answer adhan & recite post-adhan dua (Amal 41)\n◆ Pray Fajr sunnah after adhan\n◆ If iqamah called, join fard immediately\n◆ Pray Fajr in congregation; follow mosque etiquette\n◆ Enter mosque right foot with salawat, exit left (Amal 20)\n◆ Try first row (Amal 39)\n◆ 40 days with first takbeer = freed from Hell (Amal 11)\n◆ Ayatul Kursi after fard (Amal 2)\n◆ 33x SubhanAllah + 33x Alhamdulillah + 33x AllahuAkbar + Kalimah (Amal 3)\n◆ Last 3 verses Surah Hashr & 3 Quls after Fajr (Amal 22)\n◆ No general nafl prayers after Fajr (forbidden time)\n◆ Rest briefly on right side after Fajr (do not sleep)', 'color': const Color(0xFFFF8F00)});
    }

    // ══ সকাল — সূর্যোদয় থেকে যোহরের আগে ══
    if (now.isAfter(pt.sunrise) && now.isBefore(pt.dhuhr)) {
      alerts.add({'icon': '☀️', 'text': isBn
          ? 'সকালের আমল:\n◆ সূর্যোদয় পর্যন্ত মুসাল্লায় তিলাওয়াত ও জিকির — পূর্ণ হজ-উমরার সওয়াব\n◆ সকালের আযকার পড়ুন\n◆ ইশরাকের নামাজ (সূর্যোদয়ের ১৫-৪৫ মিনিট পর, ২ রাকাত) — পূর্ণ হজ-উমরার সওয়াব\n◆ সকালে ১০ বার দরুদ পড়ুন (আমল ৫)\n◆ ১০০ বার সুবহানাল্লাহিল আজিম ওয়া বিহামদিহি — জান্নাতে খেজুরগাছ (আমল ৬)\n◆ ১০০ বার সুবহানাল্লাহি ওয়া বিহামদিহি — কিয়ামতে সর্বোচ্চ সওয়াব (আমল ৭)\n◆ ১০০ বার সুবহানাল্লাহ+আলহামদুলিল্লাহ+আল্লাহু আকবার+কালিমা (আমল ৮)\n◆ পোশাক পরিধানের আদব মেনে চলুন\n◆ ঘর থেকে বের হওয়ার দোয়া পড়ুন, ডান পা দিয়ে বের হন (আমল ১৯)\n◆ ভালো কাজ ডান দিক দিয়ে বিসমিল্লাহ বলে শুরু করুন (আমল ১৫)\n◆ সফর, সাক্ষাৎ ও দাওয়াতের আদব মেনে চলুন\n◆ সবাইকে সালাম দিন, সালাম দিয়ে কথা শুরু করুন (আমল ২৩)\n◆ রাস্তার ডান পাশ দিয়ে চলুন (আমল ২১)\n◆ বাজারে নির্দিষ্ট দোয়া পড়ুন — ১০ লক্ষ সওয়াব, ১০ লক্ষ গুনাহ মাফ (আমল ৯)\n◆ যেকোনো কাজে ইসলামি বিধান মনে রাখুন\n◆ ঘরে থাকলে চাশতের নামাজ পড়ুন'
          : 'Morning deeds:\n◆ Stay in musalla till sunrise — full Hajj & Umrah reward\n◆ Recite morning adhkar\n◆ Pray Ishraq (15-45 min after sunrise) — full Hajj & Umrah reward\n◆ Send 10x Salawat (Amal 5)\n◆ 100x SubhanAllahil Azim wa bihamdih — tree in Jannah (Amal 6)\n◆ 100x SubhanAllahi wa bihamdih — greatest reward (Amal 7)\n◆ 100x SubhanAllah+Alhamdulillah+AllahuAkbar+Kalimah (Amal 8)\n◆ Follow dressing etiquette\n◆ Recite going-out dua, step out with right foot (Amal 19)\n◆ Start good deeds right side with Bismillah (Amal 15)\n◆ Follow travel, meeting & invitation etiquette\n◆ Give salam to everyone, start speech with salam (Amal 23)\n◆ Walk right side of road (Amal 21)\n◆ Recite market dua — 1 million rewards, 1 million sins forgiven (Amal 9)\n◆ Remember Islamic rulings in every matter\n◆ Pray Chasht/Duha if at home', 'color': const Color(0xFFFF8F00)});
    }

    // ══ দুপুর — যোহরের সময় ══
    if (now.isAfter(pt.dhuhr.subtract(const Duration(minutes: 20))) && now.isBefore(pt.asr)) {
      alerts.add({'icon': '🕌', 'text': isBn
          ? 'যোহরের সময়:\n◆ যাওয়ালের আগে ও পরে নফল নামাজ পড়ুন (পরে ৪ রাকাত)\n◆ মসজিদে জামাআতে যোহর পড়ুন\n◆ খাবারের আদব — দস্তরখানা বিছিয়ে, বিসমিল্লাহ বলে শুরু, পড়ে গেলে তুলে খান, আলহামদুলিল্লাহ বলে শেষ (আমল ২৬)\n◆ পানি পানের ৬টি সুন্নত মেনে চলুন (আমল ২৫)\n◆ খাওয়ার পর কাইলুলা নিন — মন-মস্তিষ্ক চাঙা হয়, তাহাজ্জুদ সহজ হয়'
          : 'Dhuhr time:\n◆ Pray nafl before & 4 rakats after Dhuhr\n◆ Pray Dhuhr in congregation\n◆ Eating etiquette — tablecloth, Bismillah to start, pick up fallen food, Alhamdulillah to end (Amal 26)\n◆ Follow 6 sunnahs of drinking water (Amal 25)\n◆ Take qaylula — refreshes mind & makes Tahajjud easier', 'color': const Color(0xFFFF8F00)});
    }

    // ══ বিকেল — আসরের সময় ══
    if (now.isAfter(pt.asr.subtract(const Duration(minutes: 20))) && now.isBefore(pt.maghrib)) {
      alerts.add({'icon': '🌤️', 'text': isBn
          ? 'আসরের সময়:\n◆ আসরের আগে ৪ রাকাত সুন্নাত পড়ুন\n◆ মসজিদে জামাআতে আসর পড়ুন\n◆ আসরের পর প্রয়োজন-ঘটিত নামাজ ছাড়া কোনো নফল নামাজ নেই (নিয়ম)\n◆ বিকালে ১০০ বার সুবহানাল্লাহিল আজিম ওয়া বিহামদিহি (আমল ৬)\n◆ ১০০ বার সুবহানাল্লাহ+আলহামদুলিল্লাহ+আল্লাহু আকবার+কালিমা (আমল ৮)\n◆ আসরের পর তিলাওয়াত, জিকির ও ইলমি মজলিসে বসুন'
          : 'Asr time:\n◆ Pray 4 sunnah rakats before Asr\n◆ Pray Asr in congregation\n◆ No nafl (except for specific need) after Asr\n◆ 100x SubhanAllahil Azim wa bihamdih (Amal 6)\n◆ 100x SubhanAllah+Alhamdulillah+AllahuAkbar+Kalimah (Amal 8)\n◆ Recite Quran, dhikr & attend Islamic gatherings after Asr', 'color': const Color(0xFFFF8F00)});
    }

    // ══ সন্ধ্যা — মাগরিবের সময় ══
    if (now.isAfter(pt.maghrib.subtract(const Duration(minutes: 15))) && now.isBefore(pt.isha)) {
      alerts.add({'icon': '🌇', 'text': isBn
          ? 'মাগরিবের সময়:\n◆ ইচ্ছা ও সময় থাকলে মাগরিবের আগে ২ রাকাত নফল পড়ুন\n◆ মসজিদে জামাআতে মাগরিব পড়ুন\n◆ মাগরিবের পরও সূরা হাশরের শেষ ৩ আয়াত ও তিন কুল পড়ে দম করুন (আমল ২২)\n◆ আয়াতুল কুরসি পড়ুন — মৃত্যু পর্যন্ত জান্নাতে যাওয়ার পথ খোলা থাকবে (নাসাই: ৯৭২)\n◆ সন্ধ্যার আযকার পড়ুন\n◆ ১০ বার দরুদ পড়ুন (আমল ৫)\n◆ ১০০ বার সুবহানাল্লাহি ওয়া বিহামদিহি পড়ুন (আমল ৭)\n◆ সুন্নাত-নফল নামাজ ঘরে পড়ার চেষ্টা করুন'
          : 'Maghrib time:\n◆ Optionally pray 2 nafl before Maghrib if time allows\n◆ Pray Maghrib in congregation\n◆ Last 3 verses Surah Hashr & 3 Quls, blow on body (Amal 22)\n◆ Recite Ayatul Kursi — path to Jannah stays open until death (Nasai: 972)\n◆ Recite evening adhkar\n◆ Send 10x Salawat (Amal 5)\n◆ 100x SubhanAllahi wa bihamdih (Amal 7)\n◆ Try to pray sunnah/nafl at home', 'color': const Color(0xFFFF8F00)});
    }

    // ══ রাত — এশার সময় ══
    if (now.isAfter(pt.isha.subtract(const Duration(minutes: 15))) && now.isBefore(pt.isha.add(const Duration(hours: 2)))) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'এশার সময়:\n◆ জামাআতে এশা পড়ুন — অর্ধেক রাত ইবাদতের সওয়াব\n◆ এশা+ফজর জামাআতে = পুরো রাত ইবাদতের সওয়াব (আমল ৩২)\n◆ এশার আগে ঘুমানো ও পরে অনর্থক কথা থেকে বিরত থাকুন\n◆ সুন্নাত পড়ে রাতের খাবার খেয়ে দ্রুত ঘুমান\n◆ উঠতে না পারার আশঙ্কায় এশার পরই বিতর পড়ুন\n◆ বৈধ কারণে রাত হলে অজু করে ২/৪ রাকাত ও বিতর পড়ে শুন\n◆ দ্বিধায় সালাতুল ইস্তিখারা, বিপদে সালাতুল হাজত, পাপে সালাতুত তাওবা পড়ুন\n◆ নিজের ও সব মুমিনের জন্য ইস্তিগফার করুন (আমল ৫০)'
          : 'Isha time:\n◆ Pray Isha in congregation — half night worship reward\n◆ Isha + Fajr in congregation = full night worship (Amal 32)\n◆ Avoid sleeping before Isha & idle talk after\n◆ Pray sunnah, eat dinner, sleep early\n◆ Pray Witr after Isha if worried about missing it\n◆ If delayed: wudhu, pray 2/4 rakats & Witr before sleeping\n◆ Istikhara for doubt, Hajat for need, Tawbah for sin\n◆ Make istighfar for yourself & all believers (Amal 50)', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ ঘুমানোর আগে — রাত ৯টার পর ══
    if (now.hour >= 21 || now.hour < 3) {
      alerts.add({'icon': '📖', 'text': isBn
          ? 'ঘুমানোর আগের আমল:\n◆ সূরা মুলক তিলাওয়াত করুন — কবরের শাস্তি থেকে মুক্তি (আমল ৪)\n◆ তিন কুল পড়ে শরীরে ৩ বার দম করুন\n◆ আয়াতুল কুরসি পড়ুন\n◆ সূরা কাফিরুন পড়ে ডান কাতে শুয়ে পড়ুন\n◆ ঘুমের দোয়া পড়ুন (আমল ১৬)\n◆ বেশি রাত না জেগে দ্রুত ঘুমান\n◆ কাল ভালো কাজের নিয়ত করে ঘুমান'
          : 'Before sleep:\n◆ Recite Surah Mulk — protection from grave (Amal 4)\n◆ Recite 3 Quls & blow on body 3x\n◆ Recite Ayatul Kursi\n◆ Recite Surah Kafirun & sleep on right side\n◆ Recite sleeping dua (Amal 16)\n◆ Do not stay up late\n◆ Sleep with good intentions for tomorrow', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ প্রতি ওয়াক্ত নামাজের সময় শুরু হওয়ার থেকে ১০ মিনিট — অজু/বাথরুম-সংক্রান্ত আমল ══
    // "বিশেষ মুহূর্তের আমল" — এই হেডলাইন সরিয়ে ফেলা হয়েছে (ব্যবহারকারীর
    // অনুরোধ অনুযায়ী), তবে নিচের প্রতিটা আমলের বিষয়বস্তু অক্ষত রাখা হয়েছে,
    // শুধু যার যার নির্দিষ্ট সময় অনুযায়ী আলাদা করে দেখানো হচ্ছে।
    {
      final prayerStarts = [pt.fajr, pt.dhuhr, pt.asr, pt.maghrib, pt.isha];
      final withinTenMinOfPrayerStart = prayerStarts.any(
        (t) => !now.isBefore(t) && now.isBefore(t.add(const Duration(minutes: 10))),
      );
      if (withinTenMinOfPrayerStart) {
        alerts.add({'icon': '💫', 'text': isBn
            ? '◆ প্রতি অজুর পর কালেমা — জান্নাতের ৮ দরজার যেকোনোটি খোলে (আমল ১)\n◆ অজুর আগে মিসওয়াক, শুরু-শেষে দোয়া (আমল ১৮)\n◆ বাথরুমে বাম পা দিয়ে ঢুকুন, ডান পা দিয়ে বের হন (আমল ১৭)'
            : '◆ Shahada after each wudhu — opens all 8 Jannah gates (Amal 1)\n◆ Miswak before wudhu, dua at start & end (Amal 18)\n◆ Left foot in bathroom, right foot out (Amal 17)', 'color': const Color(0xFF26A69A)});
      }
    }

    // ══ প্রতিদিন দুপুর ৩টা - ৫টা — বাড়িতে প্রবেশের আমল ══
    if (now.hour >= 15 && now.hour < 17) {
      alerts.add({'icon': '💫', 'text': isBn
          ? '◆ বাড়িতে সালাম দিয়ে প্রবেশ করুন (আমল ১০)'
          : '◆ Salam entering home (Amal 10)', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতিদিন সকাল ৭টা - ৯টা — পোশাক পরিধানের আমল ══
    if (now.hour >= 7 && now.hour < 9) {
      alerts.add({'icon': '💫', 'text': isBn
          ? '◆ জামা-জুতা পরায় ডান দিক আগে, খোলায় বাম দিক আগে (আমল ২৪)'
          : '◆ Right side first when dressing, left when undressing (Amal 24)', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতি শনিবার সকাল ১০টা - দুপুর ১২টা — কুসুফ/খুসুফ ও ইস্তিসকা ══
    if (now.weekday == DateTime.saturday && now.hour >= 10 && now.hour < 12) {
      alerts.add({'icon': '💫', 'text': isBn
          ? '◆ চন্দ্র/সূর্যগ্রহণে কুসুফ/খুসুফের নামাজ পড়ুন\n◆ অনাবৃষ্টিতে সালাতুল ইস্তিসকা পড়ুন'
          : '◆ Pray kusoof/khusoof during eclipse\n◆ Pray Istiqa during drought', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতিদিন সকাল ১০টা - দুপুর ১টা — চরিত্র সংশোধন ও আশ্রয়ের দোয়া ══
    if (now.hour >= 10 && now.hour < 13) {
      alerts.add({'icon': '💫', 'text': isBn
          ? '◆ মন্দ কাজের পর ভালো কাজ করুন (আমল ৭০)\n◆ লোকদেখানো ইবাদত পরিহার করুন (আমল ৫৯)\n◆ হে আল্লাহ! কঠিন দুরবস্থা, দুর্ভাগ্যের নাগাল, মন্দ ভাগ্য ও দুশমনের হাসি থেকে আশ্রয় চাই (আমল ৫৫)'
          : '◆ Follow bad with good (Amal 70)\n◆ Avoid showing off in worship (Amal 59)\n◆ O Allah! Refuge from hardship, bad fate, evil destiny & enemy gloating (Amal 55)', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতিদিন সকাল ১০টা - দুপুর ১২টা — চরিত্র, ইলম ও সমাজ-সংক্রান্ত আমল ══
    // "চরিত্র, ইলম ও সমাজ:" — এই হেডলাইন সরিয়ে ফেলা হয়েছে (ব্যবহারকারীর
    // অনুরোধ অনুযায়ী), তবে নিচের প্রতিটা আমলের বিষয়বস্তু অক্ষত রাখা হয়েছে,
    // শুধু নির্দিষ্ট সময়ে (গভীর রাতে নয়) দেখানো হচ্ছে।
    if (now.hour >= 10 && now.hour < 12) {
      alerts.add({'icon': '🌿', 'text': isBn
          ? '◆ হাসিমুখে সবার সাথে দেখা করুন — এটাও সদকা (আমল ৬৫)\n◆ অসুস্থ মুসলিমকে দেখতে যান — ৭০ হাজার ফেরেশতা দোয়া করবে (আমল ৬২)\n◆ নিজের ও সব মুমিনের জন্য ইস্তিগফার করুন (আমল ৫০)\n◆ সামর্থ্য অনুযায়ী প্রতিদিন দান করুন, এতিম-বিধবার খোঁজ রাখুন (আমল ১২)\n◆ জানাজায় অংশ নিন, সৎকাজে আদেশ, মন্দে বাধা দিন\n◆ আত্মীয়তার সম্পর্ক রক্ষা করুন — রিজিক বৃদ্ধি ও আয়ু দীর্ঘ হয় (আমল ২৯)\n◆ পিতামাতা, স্ত্রী-সন্তান, আত্মীয়, প্রতিবেশীর হক আদায় করুন\n◆ সংসারের কাজে সহযোগিতা করুন\n◆ বড়দের সম্মান করুন, আলেমদের শ্রদ্ধা করুন\n◆ বিশ্বের মুসলিমদের জন্য দোয়া করুন\n◆ উত্তম চরিত্র বজায় রাখুন — যা মনে সংকোচ তৈরি করে তা এড়িয়ে চলুন (আমল ৬৬)\n◆ প্রতিদিন কিছু কুরআন-হাদিস শিখুন; বিদআত থেকে দূরে থাকুন\n◆ দ্বীনি ইলম শেখা/শেখাতে মসজিদে যান = পূর্ণ হজ্জের সমান (আমল ৩৬)\n◆ বিপদে ধৈর্য ধরুন, হৃদয়কে মসজিদের সাথে সংযুক্ত রাখুন\n◆ খরচে কৃপণতা ও অপচয় — দুটোই এড়িয়ে চলুন'
          : '◆ Meet everyone with a smile — it is sadaqah (Amal 65)\n◆ Visit sick Muslim — 70,000 angels make dua (Amal 62)\n◆ Make istighfar for yourself & all believers (Amal 50)\n◆ Give charity daily; care for orphans & widows (Amal 12)\n◆ Attend funerals, enjoin good, forbid evil\n◆ Maintain family ties — increases rizq & lifespan (Amal 29)\n◆ Fulfill rights of parents, spouse, children, relatives & neighbors\n◆ Help with household duties\n◆ Respect elders, honor scholars\n◆ Make dua for Muslims worldwide\n◆ Maintain good character — avoid what causes shame (Amal 66)\n◆ Learn some Quran & hadith daily; keep away from bidah\n◆ Go to mosque to learn/teach deen = full Hajj reward (Amal 36)\n◆ Be patient in hardship; keep heart connected to mosque\n◆ Avoid both miserliness & extravagance', 'color': const Color(0xFF26A69A)});
    }

    // "মহৎ ফজিলতপূর্ণ আমল:" — এই হেডলাইন সরিয়ে ফেলা হয়েছে (ব্যবহারকারীর
    // অনুরোধ অনুযায়ী), নিচের প্রতিটা আমলের বিষয়বস্তু অক্ষত রেখে
    // যার যার নির্দিষ্ট সময় অনুযায়ী আলাদা করে দেখানো হচ্ছে।

    // ══ ফজরের পর থেকে সকাল ৮টা, এবং মাগরিবের পর থেকে এশা পর্যন্ত ══
    if ((now.isAfter(pt.fajr) && now.hour < 8) ||
        (now.isAfter(pt.maghrib) && now.isBefore(pt.isha))) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আজিম — বলা সহজ, মিজানে ভারী (আমল ৫৬)'
          : '◆ SubhanAllahi wa bihamdih, SubhanAllahil Azim — easy, heavy in scales (Amal 56)', 'color': const Color(0xFF26A69A)});
    }

    // ══ সকাল ১০টা থেকে দুপুর ১২টা ══
    if (now.hour >= 10 && now.hour < 12) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ লা ইলাহা ইল্লাল্লাহ ইখলাসের সাথে পড়ুন — আসমানের দরজা খোলে (আমল ৬৯)'
          : '◆ Say La ilaha illallah sincerely — heavens open (Amal 69)', 'color': const Color(0xFF26A69A)});
    }

    // ══ দুপুর ২টা থেকে বিকাল ৫টা ══
    if (now.hour >= 14 && now.hour < 17) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ সূরা ইখলাস — কুরআনের এক-তৃতীয়াংশের সমান (আমল ৪৯, ৫৮)'
          : '◆ Surah Ikhlas = 1/3 of Quran (Amal 49, 58)', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতি ওয়াক্ত নামাজের সময় শুরু হওয়ার থেকে ১০ মিনিট ══
    {
      final prayerStartsFor31_33 = [pt.fajr, pt.dhuhr, pt.asr, pt.maghrib, pt.isha];
      final withinTenMinOfPrayerStart31_33 = prayerStartsFor31_33.any(
        (t) => !now.isBefore(t) && now.isBefore(t.add(const Duration(minutes: 10))),
      );
      if (withinTenMinOfPrayerStart31_33) {
        alerts.add({'icon': '🏆', 'text': isBn
            ? '◆ জামাআতে নামাজ — একাকীর চেয়ে ২৭ গুণ বেশি (আমল ৩১)\n◆ নফল নামাজ ঘরে পড়ুন — বেশি সওয়াব (আমল ৩৩)'
            : '◆ Pray in congregation — 27x more than alone (Amal 31)\n◆ Pray nafl at home — more reward (Amal 33)', 'color': const Color(0xFF26A69A)});
      }
    }

    // ══ প্রতিদিন সকাল ৯টা থেকে সকাল ১১টা ══
    if (now.hour >= 9 && now.hour < 11) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ সর্বশ্রেষ্ঠ দ্বীন হলো পরহেজগারী ও যা সহজে পালন করা যায়'
          : '◆ Best religion is piety & what is easy to maintain', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতিদিন সকাল ৯টা থেকে সকাল ১১:৪৫টা ══
    if (now.hour >= 9 && (now.hour < 11 || (now.hour == 11 && now.minute < 45))) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ আমলে বাড়াবাড়ি বা অবহেলা — দুটোই এড়িয়ে মধ্যপন্থা মেনে চলুন\n◆ নিয়ত ঠিক না হলে আমল মূল্যহীন (আমল ৬৩)'
          : '◆ Avoid extremes in worship — follow the middle path\n◆ Without sincere intention deeds are worthless (Amal 63)', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতি সপ্তাহের শনিবার, ফজরের ওয়াক্ত থেকে দুপুর ১২টা পর্যন্ত ══
    if (now.weekday == DateTime.saturday && now.isAfter(pt.fajr) && now.hour < 12) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ যৌন-পীড়ায় আক্রান্ত হলে রোজা রাখার মাধ্যমে উপশম খুঁজুন'
          : '◆ Struggling with desire: seek relief through fasting', 'color': const Color(0xFF26A69A)});
    }

    // ══ প্রতিদিন সকাল ১০টা থেকে দুপুর ১২টা ══
    if (now.hour >= 10 && now.hour < 12) {
      alerts.add({'icon': '🏆', 'text': isBn
          ? '◆ খুব বেশি শক্তি-সামর্থ্য থাকলে দাউদী রোজা রাখুন (একদিন পর একদিন)'
          : '◆ Dawudi fasting (alternate days) — try if strong enough', 'color': const Color(0xFF26A69A)});
    }

    // ══════════════════════════════════════════════════
    // বাৎসরিক / হিজরি মাস-ভিত্তিক আমল — শুধু প্রাসঙ্গিক মাসে দেখাবে
    // ══════════════════════════════════════════════════

    // ══ রজব মাস ══
    if (hijriMonth == 7) {
      alerts.add({'icon': '📅', 'text': isBn
          ? 'রজব মাসের আমল (সম্মানিত মাস):\n◆ নফল রোজা রাখুন\n◆ নেক আমল বাড়িয়ে দিন\n◆ পাপ থেকে বিরত থাকুন — এ মাসে পাপের শাস্তি বেশি\n◆ রমাদানের প্রস্তুতি শুরু করুন'
          : 'Rajab deeds (sacred month):\n◆ Keep nafl fasts\n◆ Increase good deeds\n◆ Avoid sins — punishment is heavier this month\n◆ Start preparing for Ramadan', 'color': AppTheme.gold});
    }

    // ══ শবে বরাত (১৪ শা’বান রাত) ══
    if (hijriMonth == 8 && h == 14 && now.isAfter(pt.maghrib)) {
      alerts.add({'icon': '✨', 'text': isBn
          ? 'আজ রাত — শবে বরাত (১৫ শা’বানের রাত):\n◆ এ রাতে ইবাদত করুন — বিশেষ ফজিলত রয়েছে\n◆ নফল নামাজ, কুরআন তিলাওয়াত, জিকির করুন\n◆ দোয়া কবুলের রাত\n◆ কবরস্থানে গিয়ে মৃতদের জন্য দোয়া করুন'
          : 'Tonight — Shab-e-Barat (15th Shaban night):\n◆ Worship tonight — special virtue\n◆ Nafl prayers, Quran, dhikr\n◆ Night of acceptance of dua\n◆ Pray for the deceased', 'color': const Color(0xFF7C4DFF)});
    }


    // ══ ৫টি বিশেষ রাতের ইবাদত ══
    final isSpecialNight = (hijriMonth == 12 && (h == 8 || h == 9 || h == 10) && now.isAfter(pt.maghrib)) ||
        (hijriMonth == 10 && h == 1 && now.isAfter(pt.maghrib)) ||
        (hijriMonth == 8 && h == 15 && now.isAfter(pt.maghrib));
    if (isSpecialNight) {
      alerts.add({'icon': '🌟', 'text': isBn
          ? 'আজ রাত বিশেষ ইবাদতের রাত!\n◆ এই ৫টি রাতে ইবাদত করলে জান্নাত ওয়াজিব (আত-তারগিব)\n◆ রাতে ইবাদত করুন: নফল নামাজ, কুরআন, জিকির, দোয়া\n◆ এ রাতের দোয়া ফিরিয়ে দেওয়া হয় না'
          : 'Tonight is a special worship night!\n◆ Worship on these 5 nights — Jannah becomes guaranteed (At-Targhib)\n◆ Worship tonight: nafl prayers, Quran, dhikr, dua\n◆ No dua is rejected this night', 'color': AppTheme.gold});
    }

    // ══ লাইলাতুল কদর (রমাদানের শেষ ১০ রাত) ══
    if (hijriMonth == 9 && h >= 20 && now.isAfter(pt.maghrib)) {
      final isOddNight = (h == 21 || h == 23 || h == 25 || h == 27 || h == 29);
      if (isOddNight) {
        alerts.add({'icon': '⭐', 'text': isBn
            ? 'আজ রাত — লাইলাতুল কদর হতে পারে!\n◆ এই রাত হাজার মাসের চেয়ে উত্তম (সূরা কদর)\n◆ দোয়া: "আল্লাহুম্মা ইন্নাকা আফুউউন তুহিব্বুল আফওয়া ফাফু আন্নী"\n◆ নফল নামাজ, কুরআন, তওবা, ইস্তিগফার করুন\n◆ সকাল পর্যন্ত জেগে ইবাদত করুন'
            : 'Tonight could be Laylatul Qadr!\n◆ Better than 1000 months (Surah Qadr)\n◆ Dua: "Allahumma innaka Afuwwun tuhibbul afwa fa\'fu anni"\n◆ Nafl prayers, Quran, tawbah, istighfar\n◆ Stay awake till Fajr', 'color': AppTheme.gold});
      } else {
        alerts.add({'icon': '🌙', 'text': isBn
            ? 'রমাদানের শেষ দশক — লাইলাতুল কদর খুঁজুন!\n◆ বিজোড় রাতে (২১, ২৩, ২৫, ২৭, ২৯) বেশি ইবাদত করুন\n◆ ইতেকাফ করলে সবচেয়ে ভালো\n◆ দোয়া: "আল্লাহুম্মা ইন্নাকা আফুউউন তুহিব্বুল আফওয়া ফাফু আন্নী"'
            : 'Last 10 nights of Ramadan — seek Laylatul Qadr!\n◆ More worship on odd nights (21,23,25,27,29)\n◆ I\'tikaf is best\n◆ Dua: "Allahumma innaka Afuwwun..."', 'color': const Color(0xFF7C4DFF)});
      }
    }

    // ══ শাওয়াল মাস — ৬টি নফল রোজা ══
    if (hijriMonth == 10) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'শাওয়াল মাস — ৬টি নফল রোজা রাখুন!\n◆ সারা বছর রোজার সওয়াব পাবেন (মুসলিম)\n◆ রমাদানের পর এই ৬ রোজা = পূর্ণ বছর রোজার সমান'
          : 'Shawwal — Keep 6 nafl fasts!\n◆ Whole year reward (Muslim)\n◆ Ramadan + 6 Shawwal = Full year of fasting', 'color': const Color(0xFF64B5F6)});
    }


    // ══ জুলহিজ্জাহ মাসের বিশেষ আমল — দিনভিত্তিক ══
    if (hijriMonth == 12) {
      // ১-৯ জুলহিজ্জাহ: ফজিলত ও আমলের reminder
      if (h >= 1 && h <= 9) {
        alerts.add({'icon': '🕋', 'text': isBn
            ? 'আজ $h জুলহিজ্জাহ — বছরের শ্রেষ্ঠ দিন!\n◆ এই দিনের আমল জিহাদের চেয়েও উত্তম (বুখারি)\n◆ সূরা ফাজরে আল্লাহ এই ১০ রাতের শপথ করেছেন\n◆ প্রতিটি মুহূর্ত ইবাদতে কাজে লাগান'
            : 'Today $h Dhul Hijjah — Best days of the year!\n◆ Worship better than Jihad (Bukhari)\n◆ Allah swore by these 10 nights in Surah Fajr', 'color': AppTheme.gold});
        alerts.add({'icon': '📿', 'text': isBn
            ? 'জুলহিজ্জাহর জিকির বেশি বেশি পড়ুন:\n◆ তাহলিল: লা ইলাহা ইল্লাল্লাহ\n◆ তাকবির: আল্লাহু আকবার\n◆ তাহমিদ: আলহামদুলিল্লাহ\n◆ তাসবিহ: সুবহানাল্লাহ\n(মুসনাদে আহমাদ: ৫৪৪৬)'
            : 'Dhul Hijjah Dhikr:\n◆ Tahlil: La ilaha illallah\n◆ Takbeer: Allahu Akbar\n◆ Tahmeed: Alhamdulillah\n◆ Tasbeeh: Subhanallah (Ahmad: 5446)', 'color': const Color(0xFF7C4DFF)});
        alerts.add({'icon': '🤲', 'text': isBn
            ? 'জুলহিজ্জাহর বিশেষ আমলসমূহ:\n◆ তওবা ও ইস্তিগফার করুন\n◆ দান-সদকা বাড়িয়ে দিন (সওয়াব বহুগুণ)\n◆ আত্মীয়তার সম্পর্ক জোরদার করুন\n◆ পাপাচার থেকে সম্পূর্ণ বিরত থাকুন'
            : 'Dhul Hijjah special deeds:\n◆ Make Tawbah & Istighfar\n◆ Give Sadaqah (multiplied reward)\n◆ Strengthen family ties\n◆ Avoid all sins', 'color': const Color(0xFF26A69A)});
      }
      // ১-৮ জুলহিজ্জাহ সেহরির আগে: রোজার reminder
      if (h >= 1 && h <= 8 && now.isBefore(pt.fajr)) {
        alerts.add({'icon': '🌙', 'text': isBn
            ? '$h জুলহিজ্জাহ — আজ রোজা রাখুন!\n◆ রাসূল ﷺ প্রথম ৯ দিন রোজা রাখতেন\n◆ হাফসা (রা.) বর্ণিত: এই আমল তিনি কখনো ছাড়তেন না\n◆ (সুনানে আবু দাউদ: ২১০৬)'
            : '$h Dhul Hijjah — Keep fast!\n◆ Prophet ﷺ fasted first 9 days\n◆ Never missed this (Abu Dawud: 2106)', 'color': const Color(0xFF81C784)});
      }
      // ১-১০ জুলহিজ্জাহ: চুল-নখ না কাটার reminder
      if (h >= 1 && h <= 10) {
        alerts.add({'icon': '✂️', 'text': isBn
            ? 'জুলহিজ্জাহর সুন্নত (কুরবানিদাতার জন্য):\n◆ কুরবানি সম্পন্ন না হওয়া পর্যন্ত চুল, নখ ও গোঁফ কাটবেন না\n◆ এতে কুরবানির পূর্ণ সওয়াব পাবেন\n◆ (সহিহ মুসলিম, ইবনে হিব্বান)'
            : 'Dhul Hijjah Sunnah (for those sacrificing):\n◆ Don\'t cut hair, nails or mustache until Qurbani\n◆ Gain full Qurbani reward (Muslim, Ibn Hibban)', 'color': const Color(0xFF26A69A)});
      }
      // ৮ জুলহিজ্জাহ সন্ধ্যায়: আরাফার রোজার আগাম reminder
      if (h == 8 && now.isAfter(pt.maghrib)) {
        alerts.add({'icon': '🕋', 'text': isBn
            ? 'আগামীকাল ৯ জুলহিজ্জাহ — আরাফার দিন!\n◆ রোজা রাখলে আগের ও পরের ১ বছরের গুনাহ মাফ (মুসলিম)\n◆ এখনই সেহরির প্রস্তুতি নিন\n◆ বেশি বেশি দোয়া ও জিকির করুন'
            : 'Tomorrow 9 Dhul Hijjah — Day of Arafah!\n◆ Fasting forgives 2 years of sins (Muslim)\n◆ Prepare for Sehri now', 'color': AppTheme.gold});
      }
      // ৯ জুলহিজ্জাহ: আরাফার দিনের reminder — শুধু সেহরি শেষ হওয়া পর্যন্ত
      if (h == 9 && now.isBefore(pt.fajr)) {
        alerts.add({'icon': '🕋', 'text': isBn
            ? 'আজ ৯ জুলহিজ্জাহ — আরাফার দিন!\n◆ রোজা রাখুন — আগের ও পরের ১ বছরের গুনাহ মাফ ইনশাআল্লাহ (মুসলিম)\n◆ আরাফার রাত মুজদালিফায় অবস্থান — শবে কদরের মতো গুরুত্বপূর্ণ\n◆ বেশি বেশি দোয়া ও ইস্তিগফার করুন'
            : 'Today 9 Dhul Hijjah — Day of Arafah!\n◆ Fast — 2 years sins forgiven insha\'Allah (Muslim)\n◆ Night at Muzdalifah — like Laylatul Qadr in importance\n◆ Make lots of dua & Istighfar', 'color': AppTheme.gold});
        if (now.isAfter(pt.maghrib.subtract(const Duration(minutes: 30))) && now.isBefore(pt.maghrib)) {
          final cd = _countdown(pt.maghrib);
          alerts.add({'icon': '🤲', 'text': isBn ? 'আরাফার রোজার ইফতার হতে বাকি $cd — রোজাদার অবস্থায় এখন দোয়া করুন! এই মুহূর্তের দোয়া কবুল হয়।' : 'Arafah Iftar in $cd — Make dua now as a fasting person!', 'color': AppTheme.gold});
        }
      }
      // ৯ আসরের পর থেকে ১৩ পর্যন্ত: তাকবিরে তাশরিক
      if ((h == 9 && now.isAfter(pt.asr)) || (h >= 10 && h <= 13)) {
        alerts.add({'icon': '📢', 'text': isBn
            ? 'তাকবিরে তাশরিক (ওয়াজিব):\n◆ প্রতি ফরজ নামাজের পর পড়ুন\n◆ ৯ জুলহিজ্জাহ ফজর থেকে ১৩ জুলহিজ্জাহ আসর পর্যন্ত — মোট ২৩ ওয়াক্ত\n◆ পুরুষ: উচ্চ স্বরে | মহিলা: নিচু স্বরে\n◆ আল্লাহু আকবর, আল্লাহু আকবর, লা ইলাহা ইল্লাল্লাহু, ওয়াল্লাহু আকবর, আল্লাহু আকবর, ওয়ালিল্লাহিল হামদ।'
            : 'Takbeer al-Tashriq (Wajib):\n◆ After every Fard prayer\n◆ From 9 Dhul Hijjah Fajr to 13 Dhul Hijjah Asr (23 prayers)\n◆ Men: aloud | Women: softly\n◆ Allahu Akbar, Allahu Akbar, La ilaha illallahu wallahu Akbar, Allahu Akbar wa lillahil hamd', 'color': const Color(0xFFFF8F00)});
      }
      // ১০ জুলহিজ্জাহ: ঈদুল আযহা
      if (h == 10) {
        alerts.add({'icon': '🎉', 'text': isBn
            ? 'আজ ১০ জুলহিজ্জাহ — ঈদুল আযহা মোবারক!\n◆ ঈদের নামাজ জামাতে আদায় করুন (ওয়াজিব)\n◆ সামর্থ্য থাকলে কুরবানি করুন\n◆ কুরবানির গোশত আত্মীয়দের মাঝে বণ্টন করুন\n◆ ঈদের দিন কোনো নফল রোজা রাখবেন না'
            : 'Today 10 Dhul Hijjah — Eid al-Adha Mubarak!\n◆ Pray Eid Salah in congregation\n◆ Perform Qurbani if able\n◆ Distribute meat to relatives\n◆ No nafl fasting today', 'color': AppTheme.gold});
        alerts.add({'icon': '🐄', 'text': isBn
            ? 'কুরবানির ফজিলত:\n◆ কুরবানির রক্ত জমিনে পড়ার আগেই আল্লাহর কাছে কবুল হয়\n◆ কিয়ামতে শিং, পশম ও ক্ষুরসহ উপস্থিত করা হবে\n◆ সন্তুষ্টচিত্তে কুরবানি করুন\n◆ (জামে তিরমিজি: ১৪৯৩)'
            : 'Qurbani reward:\n◆ Accepted before blood touches ground\n◆ Presented with horns, hair & hooves on Qiyamah\n◆ Sacrifice with a content heart (Tirmidhi: 1493)', 'color': const Color(0xFFFF8F00)});
      }
      // ১১-১৩ জুলহিজ্জাহ: আইয়ামে তাশরিক
      if (h >= 11 && h <= 13) {
        alerts.add({'icon': '🕋', 'text': isBn
            ? 'আজ আইয়ামে তাশরিকের দিন ($h জুলহিজ্জাহ):\n◆ প্রতি ফরজ নামাজের পর তাকবিরে তাশরিক পড়ুন\n◆ এই তিন দিনে নফল রোজা রাখা নিষেধ\n◆ বেশি বেশি জিকির ও দোয়া করুন'
            : 'Today is Ayyam al-Tashriq ($h Dhul Hijjah):\n◆ Continue Takbeer al-Tashriq after every Fard\n◆ Nafl fasting forbidden these 3 days\n◆ Increase dhikr & dua', 'color': const Color(0xFFFF8F00)});
      }
      // সার্বক্ষণিক হজের reminder (১-১৩ জুলহিজ্জাহ)
      if (h >= 1 && h <= 13) {
        alerts.add({'icon': '🕌', 'text': isBn
            ? 'হজের ফজিলত:\n◆ মাবরুর হজের একমাত্র পুরস্কার জান্নাত (বুখারি: ১৭৭৩)\n◆ সামর্থ্যবান হলে জীবনে একবার হজ ফরজ\n◆ হজের মাধ্যমে সব পাপ মাফ হয়\n◆ সক্ষম হলে এখনই প্রস্তুতি নিন'
            : 'Hajj reward:\n◆ Only reward for Mabrur Hajj is Jannah (Bukhari: 1773)\n◆ Obligatory once for those able\n◆ All sins forgiven\n◆ Start preparing if able', 'color': const Color(0xFF7C4DFF)});
      }
    }

    // ══ রোজার বিস্তারিত reminder — সময়ভিত্তিক ══
    // ইফতার তাড়াতাড়ি করুন — ইফতারের ৩০ মিনিট আগে থেকে
    if (now.isAfter(pt.maghrib.subtract(const Duration(minutes: 30))) && now.isBefore(pt.maghrib)) {
      alerts.add({'icon': '🍽️', 'text': isBn
          ? 'ইফতার তাড়াতাড়ি করুন — নবুওয়তের আদর্শ!\n◆ মাগরিবের আযান হওয়ার সাথে সাথে ইফতার করুন\n◆ দেরি করা মাকরুহ'
          : 'Break fast quickly — Prophetic sunnah!\n◆ Break fast as soon as Maghrib Adhan\n◆ Delaying is makruh', 'color': const Color(0xFF64B5F6)});
    }
    // সেহরি দেরিতে করুন — ফজরের ৯০ মিনিট আগে থেকে
    if (now.isBefore(pt.fajr) && pt.fajr.difference(now).inMinutes <= 90) {
      alerts.add({'icon': '🌙', 'text': isBn
          ? 'সেহরি দেরিতে করুন — সুন্নত!\n◆ ফজরের কাছাকাছি সময়ে সেহরি খান\n◆ সেহরিতে বরকত আছে — ছেড়ে দেবেন না'
          : 'Delay Sehri — it\'s Sunnah!\n◆ Eat close to Fajr time\n◆ Sehri has barakah — don\'t skip it', 'color': const Color(0xFF81C784)});
    }
    // রোজাদারকে ইফতার করান — রমাদান মাসে
    if (hijriMonth == 9) {
      alerts.add({'icon': '🤲', 'text': isBn
          ? 'রোজাদারকে ইফতার করান!\n◆ তার সমান সওয়াব পাবেন — রোজার কিছু কমবে না\n◆ (তিরমিজি: ৮০৭)'
          : 'Feed a fasting person!\n◆ Same reward as the faster — their reward doesn\'t decrease\n◆ (Tirmidhi: 807)', 'color': const Color(0xFF26A69A)});
    }

    return alerts;
  }

  // ══ স্থায়ী রেফারেন্স আমল — সবসময় প্রাসঙ্গিক, সময়-নির্ভর নয় ══
  List<Map<String, dynamic>> _getPermanentNaflDeeds(AppLanguage lang) {
    final isBn = lang.isBn;
    final alerts = <Map<String, dynamic>>[];
    final now = DateTime.now();
    final pt = _prayerTimes;
    if (pt == null) return alerts;

    // প্রতি নামাজের ওয়াক্ত শুরুর ১৫ মিনিটের মধ্যে কিনা (ওযুর আমলের জন্য)
    final prayerStarts = [pt.fajr, pt.dhuhr, pt.asr, pt.maghrib, pt.isha];
    final within15MinOfPrayerStart = prayerStarts.any((p) =>
        now.isAfter(p) && now.isBefore(p.add(const Duration(minutes: 15))));
    // ওযুর আমলের ঠিক পরের ১৫ মিনিট, অর্থাৎ ওয়াক্ত শুরুর ১৫-৩০ মিনিট (মসজিদের আমলের জন্য)
    final within15to30MinOfPrayerStart = prayerStarts.any((p) =>
        now.isAfter(p.add(const Duration(minutes: 15))) &&
        now.isBefore(p.add(const Duration(minutes: 30))));
    // ফজর/মাগরিবের পর ১ ঘণ্টার মধ্যে কিনা (যিকর ও তিলাওয়াতের জন্য)
    final within1HourOfFajrOrMaghrib =
        (now.isAfter(pt.fajr) && now.isBefore(pt.fajr.add(const Duration(hours: 1)))) ||
        (now.isAfter(pt.maghrib) && now.isBefore(pt.maghrib.add(const Duration(hours: 1))));

    // ══ ওযুর পরের আমল ══
    if (within15MinOfPrayerStart) {
    alerts.add({'icon': '💧', 'text': isBn
        ? 'ওযুর পরের আমল:\n◆ কালেমা শাহাদত পড়ুন — জান্নাতের ৮টি দরজার যেকোনোটি দিয়ে প্রবেশ করতে পারবেন (মুসলিম: ২৩৪)\n◆ ওযুর আগে মিসওয়াক করুন — মুখের পবিত্রতা ও আল্লাহর সন্তুষ্টি\n◆ তাহিয়্যাতুল অযু ২ রাকাত পড়ুন — জান্নাতে যাওয়ার পথ খোলা (মুসলিম: ৪৪১)'
        : 'After Wudu:\n◆ Say Kalimah Shahadah — enter Jannah from any of 8 gates (Muslim: 234)\n◆ Use Miswak before wudu — mouth purity & Allah\'s pleasure\n◆ Pray 2 rakats Tahiyyatul Wudu — path to Jannah (Muslim: 441)', 'color': const Color(0xFF64B5F6)});
    }

    // ══ খাবারের আমল ══
    final h = now.hour, mi = now.minute;
    final inBreakfastWindow = (h == 7 && mi < 30);
    final inLunchWindow = (h == 13 && mi >= 30) || (h == 14 && mi == 0);
    final inDinnerWindow = (h == 19 && mi < 30);
    if (inBreakfastWindow || inLunchWindow || inDinnerWindow) {
    alerts.add({'icon': '🍽️', 'text': isBn
        ? 'খাবারের সুন্নত:\n◆ বিসমিল্লাহ বলে ডান হাতে খান\n◆ সামনে থেকে খান\n◆ তিন চুমুকে পানি পান করুন — পাত্রে শ্বাস ফেলবেন না\n◆ খাওয়া শেষে আলহামদুলিল্লাহ বলুন\n◆ পড়ে যাওয়া খাবার তুলে পরিষ্কার করে খান — বরকত নষ্ট হয়ে যায়\n◆ আঙুল চেটে খান — কোথায় বরকত আছে জানা নেই'
        : 'Eating Sunnah:\n◆ Say Bismillah, eat with right hand\n◆ Eat from in front of you\n◆ Sip water 3 times — don\'t breathe in vessel\n◆ Say Alhamdulillah after eating\n◆ Pick up fallen food — barakah may be in it\n◆ Lick fingers — barakah unknown', 'color': const Color(0xFFFF8F00)});
    }

    // ══ মসজিদের আমল ══
    if (within15to30MinOfPrayerStart) {
    alerts.add({'icon': '🕌', 'text': isBn
        ? 'মসজিদের আমল:\n◆ ডান পা দিয়ে দরুদ পড়ে প্রবেশ করুন\n◆ বাম পা দিয়ে দরুদ পড়ে বের হন\n◆ তাহিয়্যাতুল মসজিদ পড়ুন\n◆ প্রথম সারিতে দাঁড়ানোর চেষ্টা করুন — রাসূল ﷺ প্রথম সারির জন্য ৩ বার দোয়া করতেন\n◆ অন্ধকারে মসজিদে যাওয়া — কিয়ামতে পূর্ণ নূর!'
        : 'Mosque deeds:\n◆ Enter right foot, recite Salawat & dua\n◆ Exit left foot, recite Salawat & dua\n◆ Pray Tahiyyatul Masjid\n◆ Try first row — Prophet ﷺ made dua for it 3x\n◆ Walking to mosque in dark — full Noor on Qiyamah!', 'color': const Color(0xFF26A69A)});
    }

    // ══ বাজারে যাওয়ার আমল ══
    if (h >= 9 && h < 12) {
    alerts.add({'icon': '🛒', 'text': isBn
        ? 'বাজারে প্রবেশের দোয়া পড়ুন:\n◆ "লা ইলাহা ইল্লাল্লাহু ওয়াহদাহু লা শারিকালাহু, লাহুল মুলকু ওয়ালা হুল হামদু, ইয়ুহয়ি ওয়া ইয়ুমিতু, ওয়া হুয়া হাইয়ুন লা ইয়ামুতু, বিয়াদিহিল খাইর, ওয়া হুয়া আলা কুল্লি শাইয়িন কাদির।" পড়ুন\n◆ ১০ লক্ষ পুণ্য + ১০ লক্ষ পাপ মোচন + জান্নাতে ঘর নির্মাণ\n◆ (তিরমিজি: ৩৪২৮)\n◆ ব্যবসায় সততা রাখুন — মিথ্যা কসম করবেন না'
        : 'Market entry dua:\n◆ "La ilaha illallahu wahdahu la sharika lahu..."\n◆ 1 million good deeds + 1 million sins erased + house in Jannah\n◆ (Tirmidhi: 3428)\n◆ Be honest in trade — never false oath', 'color': const Color(0xFFFDD835)});
    }

    // ══ বিশেষ নফল নামাজের reminder ══
    if (h == 10 || h == 11 || (h == 12 && mi == 0)) {
    alerts.add({'icon': '🙏', 'text': isBn
        ? 'বিশেষ নফল নামাজ:\n◆ সালাতুত তওবা — গুনাহের পর ২ রাকাত পড়ে ক্ষমা চান (ইবনে মাজাহ: ১৩৯৫)\n◆ সিজদাতুস শুকুর — সুসংবাদ পেলে শুকরানার সিজদা দিন\n◆ সালাতুল হাজত — যেকোনো প্রয়োজনে ২ রাকাত পড়ুন\n◆ নফল ঘরে পড়ুন — ঘরে পড়া ২৫ গুণ বেশি সওয়াব'
        : 'Special Nafl prayers:\n◆ Salat al-Tawbah — 2 rakats after sin, seek forgiveness (Ibn Majah: 1395)\n◆ Sajda al-Shukr — prostrate in gratitude for good news\n◆ Salat al-Hajat — 2 rakats for any need\n◆ Nafl at home — 25x more reward', 'color': const Color(0xFF7C4DFF)});
    }

    // ══ দান-সদকার reminder ══
    if (h >= 6 && h < 12) {
    alerts.add({'icon': '💰', 'text': isBn
        ? 'দান সদকার ফজিলত:\n◆ প্রতিদিন ছোট হলেও কিছু সদকা করুন\n◆ সদকা গুনাহ মুছে দেয় — যেমন পানি আগুন নেভায় (আহমাদ: ২২০১৬)\n◆ মাসিক আয়ের অংশ এতিম, মসজিদ বা গরিবদের দিন — জিহাদের সওয়াব (বুখারি: ৬০০৭)\n◆ রোগীকে দেখতে যান — ৭০ হাজার ফেরেশতা সন্ধ্যা পর্যন্ত দোয়া করবে (আহমাদ: ৯৫৫)'
        : 'Sadaqah reward:\n◆ Give Sadaqah daily, even small\n◆ Sadaqah erases sins like water extinguishes fire (Ahmad: 22016)\n◆ Monthly donation to orphans/mosque — equals Jihad reward (Bukhari: 6007)\n◆ Visit the sick — 70,000 angels make dua till evening (Ahmad: 955)', 'color': const Color(0xFFFF8F00)});
    }

    // ══ সাদাকায়ে জারিয়াহ ══
    if (h == 10 || h == 11 || (h == 12 && mi == 0)) {
    alerts.add({'icon': '🌱', 'text': isBn
        ? 'সাদাকায়ে জারিয়াহ:\n◆ মৃত্যুর পরও তিনটি আমল বন্ধ হয় না:\n  ১. সাদাকায়ে জারিয়াহ\n  ২. উপকারী ইলম\n  ৩. সুসন্তান যে দোয়া করে\n◆ (তিরমিজি: ১৩৭৬)\n◆ এখনই অসিয়ত লিখুন — মুসলিমের উচিত অসিয়ত লিখে রাখা (বুখারি: ২৫৮৭)'
        : 'Sadaqah Jariyah:\n◆ 3 deeds continue after death:\n  1. Ongoing charity\n  2. Beneficial knowledge\n  3. Righteous child making dua\n◆ (Tirmidhi: 1376)\n◆ Write your wasiyyah now (Bukhari: 2587)', 'color': const Color(0xFF26A69A)});
    }

    // ══ আত্মীয়তা ও মানুষের সাথে ব্যবহার ══
    if (h == 15) {
    alerts.add({'icon': '🤝', 'text': isBn
        ? 'মানুষের সাথে ব্যবহার:\n◆ আত্মীয়তার সম্পর্ক রক্ষা করুন — রিজিক ও আয়ু বৃদ্ধি পায়\n◆ মুসলিম ভাইয়ের প্রয়োজনে সাহায্য করুন — ১ মাস ইতেকাফের চেয়ে বেশি সওয়াব (আল-মু\'জাম: ১৩৬৪৬)\n◆ সৎ কাজ ছোট মনে করবেন না — হাসিমুখে দেখা করাও সদকা (মুসলিম)\n◆ মানুষকে ভালোবাসলে জানান — "আমি আপনাকে আল্লাহর জন্য ভালোবাসি"'
        : 'Relations & character:\n◆ Maintain family ties — increases rizq & lifespan\n◆ Help a brother — better than 1 month i\'tikaf (Al-Mu\'jam: 13646)\n◆ No good deed is small — even smiling is Sadaqah (Muslim)\n◆ Tell those you love: "I love you for Allah\'s sake"', 'color': const Color(0xFF64B5F6)});
    }

    // ══ নারীদের বিশেষ আমল ══
    if (h == 14 || h == 15) {
    alerts.add({'icon': '👩', 'text': isBn
        ? 'মহিলাদের জন্য জান্নাতের চাবিকাঠি:\n◆ ৫ ওয়াক্ত সালাত আদায় করুন\n◆ রমাদানের সিয়াম পালন করুন\n◆ লজ্জাস্থানের হেফাজত করুন\n◆ স্বামীর আনুগত্য করুন — জান্নাতের যেকোনো দরজা দিয়ে প্রবেশ করবেন\n◆ (সহিহ ইবনে হিব্বান: ৪১৬৩)'
        : 'For women — keys to Jannah:\n◆ Pray 5 daily prayers\n◆ Keep Ramadan fasts\n◆ Guard chastity\n◆ Obey husband — enter Jannah from any gate\n◆ (Ibn Hibban: 4163)', 'color': const Color(0xFFE91E63)});
    }

    // ══ টয়লেট/বাথরুমের সুন্নত ══
    if (h == 10 || h == 11 || (h == 12 && mi == 0)) {
    alerts.add({'icon': '🚿', 'text': isBn
        ? 'টয়লেট/বাথরুমের সুন্নত:\n◆ প্রবেশের আগে দোয়া: "আল্লাহুম্মা ইন্নি আউযুবিকা মিনাল খুবুসি ওয়াল খাবায়িস"\n◆ বাম পা দিয়ে প্রবেশ করুন\n◆ বের হওয়ার সময় ডান পা দিয়ে বের হয়ে পড়ুন: "গুফরানাক"\n◆ কিবলামুখী হয়ে বা পিঠ দিয়ে বসবেন না'
        : 'Toilet/Bathroom Sunnah:\n◆ Dua before entering: "Allahumma inni auzubika minal khubuthi wal khaba\'ith"\n◆ Enter with left foot\n◆ Exit right foot & say: "Ghufranaka"\n◆ Don\'t face or turn back to Qiblah', 'color': const Color(0xFF78909C)});
    }

    // ══ যাকাত ══
    if (h == 10 || h == 11 || (h == 12 && mi == 0)) {
    alerts.add({'icon': '💵', 'text': isBn
        ? 'যাকাতের কথা মনে রাখুন:\n◆ নিসাব পরিমাণ সম্পদে যাকাত ফরজ\n◆ যাকাত না দিলে সম্পদ পবিত্র হয় না\n◆ যাকাত দিলে সম্পদে বরকত আসে\n◆ এতিম, বিধবা, গরিব, ঋণগ্রস্তদের দিন\n◆ প্রতি বছর হিসাব করুন ও সময়মতো আদায় করুন'
        : 'Zakat reminder:\n◆ Obligatory when wealth reaches Nisab\n◆ Wealth not purified without Zakat\n◆ Zakat brings barakah\n◆ Give to orphans, widows, poor, indebted\n◆ Calculate yearly & pay on time', 'color': const Color(0xFF26A69A)});
    }

    // ══ জিহাদ ══
    if (h == 14 || (h == 15 && mi == 0)) {
    alerts.add({'icon': '🛡️', 'text': isBn
        ? 'জিহাদের মর্যাদা:\n◆ আল্লাহর পথে জিহাদের সারিতে এক মুহূর্ত — ৬০ বছর ইবাদতের চেয়ে উত্তম\n◆ আজকের যুগে কলম, জ্ঞান ও দাওয়াতের মাধ্যমে জিহাদ করুন\n◆ পরিবারকে ইসলামে প্রতিষ্ঠিত রাখাও জিহাদ\n◆ নফসের বিরুদ্ধে জিহাদ — সবচেয়ে বড় জিহাদ\n◆ রিবাত: ১ দিন-রাত সীমান্ত পাহারা = ১ মাস রোজা ও রাতের ইবাদতের চেয়ে বেশি'
        : 'Jihad (striving):\n◆ Moment in Allah\'s path — better than 60 years worship\n◆ Today: Jihad through pen, knowledge & dawah\n◆ Keeping family on Islam is also Jihad\n◆ Jihad against nafs — the greatest Jihad\n◆ Ribat 1 day-night = more than 1 month fasting & worship', 'color': const Color(0xFF546E7A)});
    }

    // ══ কাজের শুরুতে ══
    if (h >= 8 && h < 11) {
    alerts.add({'icon': '✍️', 'text': isBn
        ? 'কাজের শুরুতে:\n◆ প্রতিটি ভালো কাজ ডান দিক দিয়ে বিসমিল্লাহ বলে শুরু করুন\n◆ যেকোনো কাজ পরামর্শ করে করুন (শুরা: ৩৮)\n◆ হালাল উপায়ে উপার্জন করুন\n◆ কাজে মনোযোগ দিন — আল্লাহ উৎকর্ষতা পছন্দ করেন'
        : 'Before starting work:\n◆ Start every good deed right side with Bismillah\n◆ Consult in all matters (Shura: 38)\n◆ Earn through halal means\n◆ Be focused — Allah loves excellence', 'color': const Color(0xFF8D6E63)});
    }

    // ══ যিকর ও তিলাওয়াত ══
    if (within1HourOfFajrOrMaghrib) {
    alerts.add({'icon': '📖', 'text': isBn
        ? 'যিকর ও তিলাওয়াত:\n◆ "সুবহানাল্লাহি ওয়া বিহামদিহি সুবহানাল্লাহিল আজিম" — বলায় সহজ, পাল্লায় ভারী (বুখারি: ৬৪০৬)\n◆ সূরা ইখলাস = কুরআনের ১/৩ ভাগ\n◆ সূরা কাফিরুন = কুরআনের ১/৪ ভাগ\n◆ লা ইলাহা ইল্লাল্লাহ ইখলাসের সাথে বললে আরশ পর্যন্ত পৌঁছায়\n◆ প্রতিদিন নিয়মিত কুরআন তিলাওয়াত করুন'
        : 'Dhikr & Tilawah:\n◆ "Subhanallahi wa bihamdih..." — easy, heavy in scale (Bukhari: 6406)\n◆ Surah Ikhlas = 1/3 Quran\n◆ Surah Kafirun = 1/4 Quran\n◆ La ilaha illallah with sincerity reaches the Arsh\n◆ Recite Quran daily', 'color': const Color(0xFF7C4DFF)});
    }

    return alerts;
  }

  void _openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page))
        .then((_) => widget.onRefresh());
  }

  /// হোমের ক্যাটাগরি গ্রিডের আইটেম। নতুন ক্যাটাগরি চাইলে এখানে একটা
  /// CategoryItem যোগ করুন। কোরআন, হাদিস ও ৯৯ নাম নিচের বারের ট্যাব খোলে,
  /// বাকিগুলো আলাদা পেজ হিসেবে খোলে (পেছনে তীর দিয়ে হোমে ফেরা যায়)।
  void _comingSoon(AppLanguage lang) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(lang.isBn ? 'শীঘ্রই আসছে' : 'Coming soon'),
        duration: const Duration(seconds: 1),
      ));
  }

  List<CategoryItem> _categoryItems(AppLanguage lang) {
    final isBn = lang.isBn;
    return [
      CategoryItem(
        label: isBn ? 'নামাজ' : 'Prayer',
        icon: Icons.mosque,
        gradient: const [Color(0xFF43A047), Color(0xFF1B5E20)],
        onTap: () => _openPage(NaflScreen(lang: lang)),
      ),
      CategoryItem(
        label: isBn ? 'রোজা' : 'Fasting',
        icon: Icons.nights_stay,
        gradient: const [Color(0xFF5C6BC0), Color(0xFF283593)],
        onTap: () => _openPage(RozaScreen(lang: lang)),
      ),
      CategoryItem(
        label: isBn ? 'হজ্ব' : 'Hajj',
        icon: Icons.account_balance,
        gradient: const [Color(0xFF8D6E63), Color(0xFF4E342E)],
        onTap: () => _openPage(HajjTypeScreen(lang: lang)),
      ),
      CategoryItem(
        label: isBn ? 'যাকাত' : 'Zakat',
        icon: Icons.volunteer_activism,
        gradient: const [Color(0xFFEC407A), Color(0xFFAD1457)],
        onTap: () => _openPage(ZakatScreen(lang: lang)),
      ),
      CategoryItem(
        label: isBn ? 'কোরআন' : 'Quran',
        icon: Icons.menu_book,
        gradient: const [Color(0xFF26A69A), Color(0xFF00695C)],
        onTap: () => widget.onSelectTab(1),
      ),
      CategoryItem(
        label: isBn ? 'হাদিস' : 'Hadith',
        icon: Icons.auto_stories,
        gradient: const [Color(0xFFFF8F00), Color(0xFFE65100)],
        onTap: () => widget.onSelectTab(2),
      ),
      CategoryItem(
        label: isBn ? 'দোয়া' : 'Dua',
        icon: Icons.front_hand,
        gradient: const [Color(0xFF7E57C2), Color(0xFF4527A0)],
        onTap: () => _openPage(DuaScreen(lang: lang)),
      ),
      CategoryItem(
        label: isBn ? 'দৈনিক আমল' : 'Daily Amal',
        icon: Icons.task_alt,
        gradient: const [Color(0xFFFF7043), Color(0xFFD84315)],
        onTap: () => widget.onSelectTab(3),
      ),
      CategoryItem(
        label: isBn ? '৯৯ নাম' : '99 Names',
        icon: Icons.star,
        gradient: const [Color(0xFFFFCA28), Color(0xFFF9A825)],
        onTap: () => widget.onSelectTab(4),
      ),
      CategoryItem(
        icon: Icons.mic_rounded,
        gradient: const [Color(0xFF29B6F6), Color(0xFF0277BD)],
        label: isBn ? 'হিফয' : 'Hifz',
        onTap: () => _openPage(const HifzScreen()),
      ),
      CategoryItem(
        label: isBn ? 'ক্যালেন্ডার' : 'Calendar',
        icon: Icons.calendar_month,
        gradient: const [Color(0xFF42A5F5), Color(0xFF1565C0)],
        onTap: () => _openPage(CalendarScreen(lang: lang, onDataChanged: widget.onRefresh)),
      ),
      CategoryItem(
        label: isBn ? 'কিবলা' : 'Qibla',
        icon: Icons.explore,
        gradient: const [Color(0xFF26C6DA), Color(0xFF00838F)],
        onTap: () => _openPage(QiblaScreen(lang: lang)),
      ),
      // TODO: মসজিদ (কাছের মসজিদ) পেজ তৈরি হলে এখানে সেটি খুলুন
      CategoryItem(
        label: isBn ? 'মসজিদ' : 'Mosque',
        icon: Icons.place,
        gradient: const [Color(0xFFEF5350), Color(0xFFC62828)],
        onTap: () => _comingSoon(lang),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final now = widget.now;
    final alerts = [..._getLiveAlerts(lang), ..._getPermanentNaflDeeds(lang)];

    return SafeArea(
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(lang.bismillah,
                style: TextStyle(fontSize: 28, color: AppTheme.gold, fontFamily: 'ScheherazadeNew', height: 1.8),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(lang.prayerCount(widget.userName),
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),

            _ClockCard(now: now, lang: lang, prayerTimes: _prayerTimes, yesterdayPrayerTimes: _yesterdayPrayerTimes, sunnahTimes: _sunnahTimes, hijriDate: _hijriDate, liveAlerts: _getLiveAlerts(lang), locationName: _locationName, weatherText: _weatherText, weatherIcon: _weatherIcon),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(child: _PendingCard(
                label: lang.namazBaki, count: widget.namazPending,
                suffix: lang.wakt, color: AppTheme.missed,
                icon: Icons.mosque, lang: lang,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => MissedListScreen(lang: lang, type: 'prayer'),
                )).then((_) => widget.onRefresh()),
              )),
              const SizedBox(width: 12),
              Expanded(child: _PendingCard(
                label: lang.rozaBaki, count: widget.rozaPending,
                suffix: '', color: AppTheme.pendingText,
                icon: Icons.brightness_3, lang: lang,
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => MissedListScreen(lang: lang, type: 'roza'),
                )).then((_) => widget.onRefresh()),
              )),
            ]),
            const SizedBox(height: 12),

            _PrayerTimesCard(
              lang: lang, prayerTimes: _prayerTimes, sunnahTimes: _sunnahTimes,
              todayPrayers: _todayPrayers, onCircleTap: _onPrayerCircleTap,
            ),
            const SizedBox(height: 12),

            // আজকের রোজা কার্ড (রমজান / বিশেষ নফল রোজা / শবে বরাত / শবে কদর)
            Builder(builder: (_) {
              _ensureRozaInfo(now);
              return Column(children: [
                _TodaySection(
                  lang: lang,
                  info: _rozaInfo,
                  status: _todayRoza,
                  onTap: () => _setRoza(_todayRoza == 'prayed' ? 'clear' : 'prayed'),
                ),
                if (_rozaInfo != null) ...[
                  const SizedBox(height: 12),
                  // পরবর্তী রমজানের কাউন্টডাউন (রমজান চলাকালে অগ্রগতি দেখায়)
                  _RamadanCard(lang: lang, adjust: _hijriAdjust, info: _rozaInfo!),
                ],
              ]);
            }),
            const SizedBox(height: 16),

            CategorySection(
              title: lang.isBn ? 'ক্যাটাগরি' : 'Categories',
              items: _categoryItems(lang),
            ),
            const SizedBox(height: 16),

            // কম্পাস (কিবলা) সেকশন — ক্যাটাগরির ঠিক নিচে
            QiblaHomeCard(
              lang: lang,
              onOpen: () => _openPage(QiblaScreen(lang: lang)),
            ),
            const SizedBox(height: 16),

            if (alerts.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: alerts.map((a) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a['icon'] as String, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(
                          a['text'] as String,
                          style: TextStyle(
                              color: AppTheme.readable(a['color'] as Color),
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        )),
                      ],
                    ),
                  )).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
class _ClockCard extends StatefulWidget {
  final DateTime now;
  final AppLanguage lang;
  final PrayerTimes? prayerTimes;
  final PrayerTimes? yesterdayPrayerTimes;
  final SunnahTimes? sunnahTimes;
  final String hijriDate;
  final List<Map<String, dynamic>> liveAlerts;
  final String locationName;
  final String weatherText;
  final String weatherIcon;

  const _ClockCard({
    required this.now,
    required this.lang,
    required this.prayerTimes,
    this.yesterdayPrayerTimes,
    this.sunnahTimes,
    required this.hijriDate,
    required this.liveAlerts,
    required this.locationName,
    required this.weatherText,
    required this.weatherIcon,
  });

  @override
  State<_ClockCard> createState() => _ClockCardState();
}

class _ClockCardState extends State<_ClockCard> with SingleTickerProviderStateMixin {
  late ScrollController _marqueeController;
  Timer? _marqueeTimer;

  @override
  void initState() {
    super.initState();
    _marqueeController = ScrollController();
    _startMarquee();
  }

  void _startMarquee() {
    _marqueeTimer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!_marqueeController.hasClients) return;
      final max = _marqueeController.position.maxScrollExtent;
      if (max <= 0) return;
      final current = _marqueeController.offset;
      if (current >= max) {
        _marqueeController.jumpTo(0);
      } else {
        _marqueeController.jumpTo(current + 1.0);
      }
    });
  }

  @override
  void dispose() {
    _marqueeTimer?.cancel();
    _marqueeController.dispose();
    super.dispose();
  }

  String _buildMarqueeText() {
    if (widget.liveAlerts.isEmpty) return '';
    return widget.liveAlerts
        .map((a) => '${a['icon']}  ${(a['text'] as String).replaceAll('\n', ' ')}')
        .join('          ✦          ');
  }

  // ছোট এলাকা (উপরে) / বড় এলাকা (নিচে) — locationName সাধারণত
  // "এলাকা, শহর" বা "এলাকা, জেলা" ফরম্যাটে আসে। কমা দিয়ে ভাগ করে
  // প্রথম অংশ ছোট জায়গা, বাকি অংশ বড় জায়গা হিসেবে দেখানো হচ্ছে।
  List<String> _splitLocation(String loc) {
    if (loc.isEmpty) return ['', ''];
    final parts = loc.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (parts.length <= 1) return [loc, ''];
    return [parts.first, parts.sublist(1).join(', ')];
  }

  String _countdown(DateTime end, DateTime now) {
    final diff = end.difference(now);
    if (diff.isNegative) return '';
    final hr = diff.inHours.toString().padLeft(2, '0');
    final mn = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final sc = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hr:$mn:$sc';
  }

  String _fmtRange(DateTime start, DateTime end) {
    return '${_fmtNoPeriod(start)} - ${_fmtNoPeriod(end)}';
  }

  // ফিক্স: ক্লক কার্ডের ওয়াক্ত-রেঞ্জ ও নিচের সূর্যোদয়/সূর্যাস্ত/সেহরি/ইফতার
  // সময়ে am/pm না দেখানোর জন্য — শুধু ঘণ্টা:মিনিট দেখায়। 24-ঘণ্টা ফরম্যাট
  // চালু থাকলে PrayerTimeHelper.formatTime এমনিতেই am/pm ছাড়া রিটার্ন করে,
  // তাই এখানে শুধু 12-ঘণ্টা ফরম্যাটের " am"/" pm" অংশটুকু বাদ দেওয়া হচ্ছে।
  String _fmtNoPeriod(DateTime t) {
    final full = PrayerTimeHelper.formatTime(t);
    return full.replaceAll(RegExp(r'\s*(am|pm|AM|PM)\s*$'), '');
  }

  // দিন/রাতের দৈর্ঘ্য "ঘণ্টা:মিনিট" আকারে (যেমন "13:40") — সবসময় ইংরেজি
  // সংখ্যায়, ভাষা নির্বিশেষে (ব্যবহারকারীর অনুরোধ অনুযায়ী)।
  String _fmtDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  // বর্তমানে সক্রিয় ওয়াক্ত (ফরজ বা নফল) নির্ণয় করে নাম, রেঞ্জ ও বাকি সময় ফেরত দেয়
  Map<String, dynamic>? _currentWaqt(bool isBn) {
    final pt = widget.prayerTimes;
    if (pt == null) return null;
    final now = widget.now;

    final yesterday = widget.yesterdayPrayerTimes;
    final isPastMidnightBeforeFajr = now.isBefore(pt.fajr);
    final nightMaghrib = (isPastMidnightBeforeFajr && yesterday != null) ? yesterday.maghrib : pt.maghrib;
    final nightIsha = (isPastMidnightBeforeFajr && yesterday != null) ? yesterday.isha : pt.isha;

    final nextFajr = pt.fajr.isAfter(nightMaghrib) ? pt.fajr : pt.fajr.add(const Duration(days: 1));
    final nightDuration = nextFajr.difference(nightMaghrib);
    final lastThird = nightMaghrib.add(Duration(milliseconds: (nightDuration.inMilliseconds * 2 / 3).round()));

    final ishraqStart = pt.sunrise.add(const Duration(minutes: 15));
    final ishraqEnd = pt.sunrise.add(const Duration(minutes: 45));
    final chashtStart = pt.sunrise.add(const Duration(minutes: 45));
    final zawalStart = pt.dhuhr.subtract(const Duration(minutes: 5));
    final zawalEnd = pt.dhuhr;
    final ishaaEnd = lastThird;

    // অগ্রাধিকার ক্রম: ফরজ ওয়াক্ত > যাওয়াল/নিষিদ্ধ সময় > নফল ওয়াক্ত > তাহাজ্জুদ
    if (now.isAfter(pt.fajr) && now.isBefore(pt.sunrise)) {
      return {'name': isBn ? 'ফজর' : 'Fajr', 'start': pt.fajr, 'end': pt.sunrise};
    }
    if (!now.isBefore(pt.sunrise) && now.isBefore(ishraqStart)) {
      return {'name': isBn ? 'সূর্যোদয়' : 'Sunrise', 'start': pt.sunrise, 'end': ishraqStart};
    }
    if (now.isAfter(ishraqStart) && now.isBefore(ishraqEnd)) {
      return {'name': isBn ? 'ইশরাক' : 'Ishraq', 'start': ishraqStart, 'end': ishraqEnd};
    }
    if (now.isAfter(chashtStart) && now.isBefore(zawalStart)) {
      return {'name': isBn ? 'দুহা/চাশত' : 'Duha/Chasht', 'start': chashtStart, 'end': zawalStart};
    }
    if (now.isAfter(zawalStart) && now.isBefore(zawalEnd)) {
      return {'name': isBn ? 'যাওয়াল (নিষিদ্ধ সময়)' : 'Zawal (Forbidden)', 'start': zawalStart, 'end': zawalEnd};
    }
    if (now.isAfter(pt.dhuhr) && now.isBefore(pt.asr)) {
      return {'name': now.weekday == DateTime.friday ? (isBn ? "জুম'আ" : "Jumu'ah") : (isBn ? 'যুহর' : 'Dhuhr'), 'start': pt.dhuhr, 'end': pt.asr};
    }
    if (now.isAfter(pt.asr) && now.isBefore(pt.maghrib)) {
      return {'name': isBn ? 'আসর' : 'Asr', 'start': pt.asr, 'end': pt.maghrib};
    }
    if (now.isAfter(pt.maghrib) && now.isBefore(pt.isha)) {
      return {'name': isBn ? 'মাগরিব / আওয়াবিন' : 'Maghrib / Awwabin', 'start': pt.maghrib, 'end': pt.isha};
    }
    if (now.isAfter(pt.isha) && now.isBefore(ishaaEnd)) {
      return {'name': isBn ? 'ইশা' : 'Isha', 'start': pt.isha, 'end': ishaaEnd};
    }
    if (now.isAfter(nightIsha) && !now.isBefore(lastThird) && now.isBefore(pt.fajr)) {
      // তাহাজ্জুদের সময় চলছে (রাতের শেষ ১/৩ অংশ, ফজরের আগ পর্যন্ত)
      // ফিক্স: এই শর্তে আগে pt.fajr-এর কোনো upper bound ছিল না
      // (শুধু now.isAfter(nightIsha) && !now.isBefore(lastThird))। ফজর
      // শুরু হয়ে যাওয়ার পরও (৪:৪৯-এর পরেও, যেমন ৪:৫০ বা ৪:৫৫-তে) এই
      // শর্ত true-ই থেকে যেত, কারণ nightIsha ও lastThird উভয় শর্তই তখনও
      // পূরণ হতো। ফলে সবার আগে (উপরে) থাকা "ফজর" শর্তটা যদি কোনো কারণে
      // এক ফ্রেমে মিস হয়ে যেত (বা এই শর্ত পর্যন্ত execution পৌঁছালে),
      // তাহাজ্জুদ কার্ডই দেখাতে থাকত ফজরের সময় পার হয়ে যাওয়ার পরেও, আর
      // pt.fajr অতীতের সময় হয়ে যাওয়ায় _countdown() ঋণাত্মক difference
      // পেয়ে খালি স্ট্রিং ('--:--:--') ফেরত দিত। এখন now.isBefore(pt.fajr)
      // স্পষ্টভাবে upper bound হিসেবে যোগ করা হলো, যাতে ফজর শুরু হওয়ার
      // সাথে সাথেই এই শর্ত false হয়ে যায় এবং ফজরের শর্তই (উপরে) দখল
      // নেয় — কোনো ওভারল্যাপ থাকে না।
      return {'name': isBn ? 'তাহাজ্জুদ' : 'Tahajjud', 'start': lastThird, 'end': pt.fajr};
    }
    // বাকি সময়টুকু (এশার পর, তাহাজ্জুদ শুরুর আগ পর্যন্ত) — নাম "ইশা"ই থাকবে
    if (now.isAfter(nightIsha)) {
      return {'name': isBn ? 'ইশা' : 'Isha', 'start': nightIsha, 'end': lastThird};
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;
    final now = widget.now;
    final pt = widget.prayerTimes;
    final sunrise = pt?.sunrise;
    final maghrib = pt?.maghrib;
    final fajr = pt?.fajr;
    const fastColor = Color(0xFF00E676);
    final isFriday = now.weekday == DateTime.friday;
    final locParts = _splitLocation(widget.locationName);
    final waqt = _currentWaqt(isBn);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D2B0D), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.6), width: 1.2),
      ),
      child: Column(
        children: [
          // ══ উপরের অংশ: সময় (বামে) + লোকেশন (ডানে) ══
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // সময় (সবসময় ইংরেজি/আরবি সংখ্যায় দেখানো হয়) — am/pm অংশ
                // ছোট আকারে দেখানো হচ্ছে, মূল সময়ের তুলনায়।
                Builder(builder: (context) {
                  final timeStr = DateHelper.formatTime12(now, bangla: false);
                  final match = RegExp(r'^(.*?)(\s*(am|pm|AM|PM))?$').firstMatch(timeStr);
                  final mainPart = match?.group(1) ?? timeStr;
                  final periodPart = match?.group(3) ?? '';
                  return RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: mainPart,
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.heroText,
                            letterSpacing: 1,
                          ),
                        ),
                        if (periodPart.isNotEmpty)
                          TextSpan(
                            text: ' $periodPart',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.heroText,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
                // লোকেশন — ছোট জায়গা উপরে, বড় জায়গা নিচে
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (widget.locationName.isEmpty)
                        Text(
                          isBn ? 'লোকেশন খোঁজা হচ্ছে...' : 'Getting location...',
                          style: const TextStyle(
                            color: Color(0xFF80DEEA),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.right,
                        )
                      else ...[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on, color: Color(0xFF80DEEA), size: 13),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                locParts[0],
                                style: const TextStyle(
                                  color: Color(0xFF80DEEA),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                        if (locParts[1].isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              locParts[1],
                              style: TextStyle(
                                color: AppTheme.heroText,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // ══ চিকন আবহাওয়া বার — সময় ও নামাজের ওয়াক্তের মাঝখানে ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withOpacity(0.35)),
              ),
              child: Row(
                children: [
                  Text(widget.weatherIcon, style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      widget.weatherText.isEmpty
                          ? (isBn ? 'আবহাওয়া লোড হচ্ছে...' : 'Loading weather...')
                          : widget.weatherText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 6),
          Divider(color: Colors.white.withOpacity(0.1), thickness: 1, indent: 16, endIndent: 16),
          const SizedBox(height: 6),

          // ══ মাঝের অংশ: নামাজের ওয়াক্ত (বাম) | দিন ও তারিখ (ডান) ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // বাম: বর্তমান নামাজের ওয়াক্ত
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // "দুহা/চাশত" (স্পেস ছাড়া '/'-যুক্ত নাম) যেন কখনো দুই লাইনে না ভাঙে:
                      // '/'-এর পর U+2060 (word joiner) বসিয়ে লাইন-ব্রেক বন্ধ, আর জায়গা কম হলে
                      // FittedBox লেখাটা সামান্য ছোট করে এক লাইনেই রাখে। অন্য নামের আচরণ আগের মতোই।
                      Builder(builder: (_) {
                        final rawName = waqt != null ? (waqt['name'] as String) : '—';
                        final keepOneLine = rawName.contains('/') && !rawName.contains(' ');
                        final nameText = Text(
                          keepOneLine ? rawName.replaceAll('/', '/\u2060') : rawName,
                          maxLines: keepOneLine ? 1 : null,
                          softWrap: !keepOneLine,
                          style: const TextStyle(
                            color: fastColor,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                          ),
                        );
                        if (!keepOneLine) return nameText;
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: nameText,
                        );
                      }),
                      const SizedBox(height: 4),
                      if (waqt != null)
                        Text(
                          _fmtRange(waqt['start'] as DateTime, waqt['end'] as DateTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      const SizedBox(height: 4),
                      if (waqt != null) ...[
                        Text(
                          isBn ? 'ওয়াক্ত বাকি' : 'Time remaining',
                          style: const TextStyle(
                            color: Color(0xFFFFEB3B),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _countdown(waqt['end'] as DateTime, now).isEmpty
                              ? '--:--:--'
                              : _countdown(waqt['end'] as DateTime, now),
                          style: const TextStyle(
                            color: Color(0xFFFF80AB),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // ডিভাইডার
                Container(
                  width: 1,
                  height: 110,
                  color: Colors.white.withOpacity(0.1),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),

                // ডান: দিনের নাম + তারিখসমূহ
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // বার
                      Text(
                        widget.lang.dayName(now.weekday),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 25,
                          color: isFriday ? AppTheme.accent : fastColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // ইংরেজি তারিখ
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          DateHelper.formatGregorian(now, bangla: isBn),
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: AppTheme.heroText,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      // হিজরি তারিখ
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          widget.hijriDate.isEmpty
                              ? DateHelper.toHijri(now, bangla: isBn)
                              : widget.hijriDate,
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFFFFEB3B),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      // বাংলা তারিখ + ঋতু
                      // স্ক্রিন ছোট হলে লেখা নিজে ছোট হয়ে এক লাইনে থাকবে, ভাঙবে না
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          DateHelper.toBanglaWithSeason(now),
                          maxLines: 1,
                          softWrap: false,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFFFF80AB),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),
          Divider(color: Colors.white.withOpacity(0.1), thickness: 1, indent: 16, endIndent: 16),
          const SizedBox(height: 6),

          // ══ একদম নিচে: সেহরি, সূর্যোদয়, সূর্যাস্ত, ইফতার, দিন, রাত ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bottomTimeCol(isBn ? 'সাহরি' : 'Sehri',
                    fajr != null ? _fmtNoPeriod(fajr) : '--', fastColor),
                _bottomTimeCol(isBn ? 'সূর্যোদয়' : 'Sunrise',
                    sunrise != null ? _fmtNoPeriod(sunrise) : '--', fastColor),
                _bottomTimeCol(isBn ? 'সূর্যাস্ত' : 'Sunset',
                    maghrib != null ? _fmtNoPeriod(maghrib) : '--', fastColor),
                _bottomTimeCol(isBn ? 'ইফতার' : 'Iftar',
                    maghrib != null ? _fmtNoPeriod(maghrib) : '--', fastColor),
                // দিন = সাহরি শেষ (ফজর) থেকে ইফতার (মাগরিব) পর্যন্ত সময়ের
                // ব্যবধান। রাত = বাকি ২৪ ঘণ্টা (দিন বাদ দিয়ে)।
                _bottomTimeCol(isBn ? 'দিন' : 'Day',
                    (fajr != null && maghrib != null)
                        ? _fmtDuration(maghrib.difference(fajr))
                        : '--', fastColor),
                _bottomTimeCol(isBn ? 'রাত' : 'Night',
                    (fajr != null && maghrib != null)
                        ? _fmtDuration(const Duration(hours: 24) - maghrib.difference(fajr))
                        : '--', fastColor),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ══ নিচে: Scrolling Marquee Text ══
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: widget.liveAlerts.isEmpty
                ? Center(
                    child: Text(
                      isBn ? '⏳ তথ্য লোড হচ্ছে...' : '⏳ Loading...',
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  )
                : SizedBox(
                    height: 20,
                    child: SingleChildScrollView(
                      controller: _marqueeController,
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          // দুইবার text রাখলে loop seamless হয়
                          Text(
                            '${_buildMarqueeText()}          ✦          ${_buildMarqueeText()}',
                            style: TextStyle(
                              color: AppTheme.heroGold,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _timeRow(String icon, String label, String time, Color color) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 4),
        Flexible(
          child: RichText(
            overflow: TextOverflow.ellipsis,
            text: TextSpan(children: [
              TextSpan(
                text: '$label ',
                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700),
              ),
              TextSpan(
                text: time,
                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _bottomTimeCol(String label, String time, Color color) {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(color: color, fontSize: 14.5, fontWeight: FontWeight.w700),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 2),
          Text(
            time,
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
class _PendingCard extends StatelessWidget {
  final String label, suffix;
  final int count;
  final Color color;
  final IconData icon;
  final AppLanguage lang;
  final VoidCallback onTap;

  const _PendingCard({
    required this.label, required this.count, required this.suffix,
    required this.color, required this.icon, required this.lang, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text(label,
                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 6),
          Text(lang.toLocalNum(count),
              style: TextStyle(color: color, fontSize: 30, fontWeight: FontWeight.bold)),
          if (suffix.isNotEmpty)
            Text(suffix, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════
class _PrayerTimesCard extends StatelessWidget {
  final AppLanguage lang;
  final PrayerTimes? prayerTimes;
  final SunnahTimes? sunnahTimes;
  final Map<String, String> todayPrayers;
  final void Function(String prayer, DateTime start) onCircleTap;

  const _PrayerTimesCard({
    required this.lang, required this.prayerTimes, required this.sunnahTimes,
    required this.todayPrayers, required this.onCircleTap,
  });

  // সময় দেখানোর নিয়ম: am/pm নেই, বাংলা অংক, ঘণ্টা দুই অংকের (০৪:৪০)
  String _fmt(DateTime t) {
    final is24 = TimeFormatPrefs.use24Hour;
    final h = is24 ? t.hour : (t.hour % 12 == 0 ? 12 : t.hour % 12);
    final s = '${h.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    if (!lang.isBn) return s;
    const bn = '০১২৩৪৫৬৭৮৯';
    return s.replaceAllMapped(RegExp(r'\d'), (m) => bn[int.parse(m[0]!)]);
  }

  // শুধু ফরজ ওয়াক্ত — চলমান ওয়াক্তের কী; বাকি সময় (সূর্যোদয় থেকে যোহর) কোনোটাই নয়
  String? _currentPrayerKey(PrayerTimes t) {
    final now = DateTime.now();
    if (now.isAfter(t.fajr) && now.isBefore(t.sunrise)) return 'fajr';
    if (now.isAfter(t.dhuhr) && now.isBefore(t.asr)) return 'dhuhr';
    if (now.isAfter(t.asr) && now.isBefore(t.maghrib)) return 'asr';
    if (now.isAfter(t.maghrib) && now.isBefore(t.isha)) return 'maghrib';
    if (now.isAfter(t.isha) || now.isBefore(t.fajr)) return 'isha';
    return null;
  }

  String _prayerName(String key) {
    switch (key) {
      case 'fajr': return lang.fajr;
      case 'dhuhr': return lang.dhuhr;
      case 'asr': return lang.asr;
      case 'maghrib': return lang.maghrib;
      case 'isha': return lang.isha;
      default: return key;
    }
  }

  String _prayerIcon(String key) {
    switch (key) {
      case 'fajr': return '🌅';
      case 'dhuhr': return '☀️';
      case 'asr': return '🌤️';
      case 'maghrib': return '🌇';
      case 'isha': return '🌙';
      default: return '🕌';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (prayerTimes == null) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.accent));
    }
    final pt = prayerTimes!;

    final prayers = [
      {'key': 'fajr', 'start': pt.fajr, 'end': pt.sunrise},
      {'key': 'dhuhr', 'start': pt.dhuhr, 'end': pt.asr},
      {'key': 'asr', 'start': pt.asr, 'end': pt.maghrib},
      {'key': 'maghrib', 'start': pt.maghrib, 'end': pt.isha},
      {'key': 'isha', 'start': pt.isha,
        'end': sunnahTimes?.lastThirdOfTheNight ?? pt.fajr},
    ];

    final currentKey = _currentPrayerKey(pt);

    return Column(children: prayers.map((p) {
      final key = p['key'] as String;
      return _GlowPrayerRow(
        isCurrent: currentKey == key,
        icon: _prayerIcon(key),
        name: _prayerName(key),
        range: '${_fmt(p['start'] as DateTime)} - ${_fmt(p['end'] as DateTime)}',
        trailing: _statusCircle(
          todayPrayers[key],
          () => onCircleTap(key, p['start'] as DateTime),
        ),
      );
    }).toList());
  }

  Widget _statusCircle(String? status, VoidCallback onTap) {
    final isPrayed = status == 'prayed';
    final isMissed = status == 'missed';
    final Color color = isPrayed
        ? AppTheme.completed
        : isMissed ? AppTheme.missed : AppTheme.textSecondary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 36, height: 28,
        child: Center(
          child: Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (isPrayed || isMissed) ? color : Colors.transparent,
              border: Border.all(
                color: (isPrayed || isMissed) ? color : color.withOpacity(0.6),
                width: 2,
              ),
            ),
            child: isPrayed
                ? const Icon(Icons.check, color: Colors.white, size: 17)
                : isMissed
                    ? const Icon(Icons.close, color: Colors.white, size: 17)
                    : null,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════
// ওয়াক্তের একটি সারি। চলমান ওয়াক্তে: নাম ও সময় হলুদ + মোটা, আর বর্ডারের
// চারদিকে ঘুরে ঘুরে চমকানো নিয়ন glow (উজ্জ্বল আলোর ঝলক বর্ডার ঘেঁষে ঘোরে,
// সাথে বাইরের আভা ধীরে ধীরে জ্বলে-নেভে)।
class _GlowPrayerRow extends StatefulWidget {
  final bool isCurrent;
  final String icon, name, range;
  final Widget trailing;

  const _GlowPrayerRow({
    required this.isCurrent, required this.icon, required this.name,
    required this.range, required this.trailing,
  });

  @override
  State<_GlowPrayerRow> createState() => _GlowPrayerRowState();
}

class _GlowPrayerRowState extends State<_GlowPrayerRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  static const Color _neon = Color(0xFF3DFF8F);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 6000));
    if (widget.isCurrent) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant _GlowPrayerRow old) {
    super.didUpdateWidget(old);
    if (widget.isCurrent && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.isCurrent && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _content(bool cur) {
    final yellow = AppTheme.pendingText;
    final nameColor = cur ? yellow : AppTheme.textPrimary;
    return Row(children: [
      Expanded(
        child: Text(widget.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: nameColor,
              fontWeight: cur ? FontWeight.w900 : FontWeight.w400,
              fontSize: cur ? 21 : 18,
            )),
      ),
      SizedBox(
        width: 150,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(widget.range,
              maxLines: 1,
              style: TextStyle(
                color: cur ? yellow : AppTheme.textPrimary,
                fontWeight: cur ? FontWeight.w900 : FontWeight.w400,
                fontSize: cur ? 21 : 18,
              )),
        ),
      ),
      const SizedBox(width: 6),
      widget.trailing,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final cur = widget.isCurrent;

    if (!cur) {
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: AppTheme.cardBg,
          border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
        ),
        child: _content(false),
      );
    }

    final fill = Color.lerp(AppTheme.cardBg, AppTheme.primary, 0.45)!;
    // বর্ডার ঘেঁষে ধীরে ঘোরা একটা ছোট আলোর ধূমকেতু — কোনো বড় আভা নেই।
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        child: CustomPaint(
          painter: _CometBorderPainter(_ctrl, _neon),
          child: Padding(
            padding: const EdgeInsets.all(2.4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: fill,
              ),
              child: _content(true),
            ),
          ),
        ),
      ),
    );
  }
}

/// ওয়াক্তের বর্ডারে সমান গতিতে ঘোরা আলোর রেখা: ক্ষীণ স্থির বর্ডার + একটা লেজওয়ালা
/// উজ্জ্বল অংশ। আলো শুধু বর্ডারের গায়েই থাকে (খুব সামান্য নরম আভা), চারদিকে ছড়ায় না।
class _CometBorderPainter extends CustomPainter {
  final Animation<double> anim;
  final Color color;

  _CometBorderPainter(this.anim, this.color) : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 2.2;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(15)));
    final metric = path.computeMetrics().first;
    final total = metric.length;

    // ১) ক্ষীণ স্থির বর্ডার
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = color.withOpacity(0.30),
    );

    // ২) ঘূর্ণায়মান লেজ: ছোট ছোট টুকরো, মাথার দিকে ক্রমশ উজ্জ্বল
    const tailFraction = 0.24; // বর্ডারের ২৪% জুড়ে লেজ
    const slices = 28;
    final head = anim.value * total;
    final tail = total * tailFraction;
    final sliceLen = tail / slices;

    void seg(double from, double to, Paint paint) {
      // বর্ডারের শুরু/শেষ ছাড়িয়ে গেলে ঘুরে অন্য প্রান্ত থেকে আঁকা
      var f = from, t = to;
      if (t <= 0) {
        f += total;
        t += total;
      }
      if (f < 0) {
        canvas.drawPath(metric.extractPath(f + total, total), paint);
        f = 0;
      }
      if (t > total) {
        canvas.drawPath(metric.extractPath(0, t - total), paint);
        t = total;
      }
      if (t > f) canvas.drawPath(metric.extractPath(f, t), paint);
    }

    for (var i = 0; i < slices; i++) {
      final k = (i + 1) / slices; // ০ → ১ (লেজ থেকে মাথা)
      final from = head - tail + i * sliceLen;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..color = Color.lerp(color.withOpacity(0.0), color, k * k)!;
      seg(from, from + sliceLen + 0.6, paint);
    }

    // ৩) মাথায় ছোট উজ্জ্বল বিন্দু + সামান্য নরম আভা (সর্বোচ্চ ~৪px)
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke + 1.5
      ..color = color.withOpacity(0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);
    final tip = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = Colors.white.withOpacity(0.95);
    seg(head - total * 0.05, head, glow);
    seg(head - total * 0.012, head, tip);
  }

  @override
  bool shouldRepaint(covariant _CometBorderPainter old) => old.color != color;
}

// ═══════════════════════════════════════════
// "আজকের রোজা" কার্ড:
//  • টাইটেল: রমজানে "১ রমজান", "২ রমজান"…; অন্য সময় বিশেষ নফল রোজা থাকলে তার
//    নাম (আইয়ামে বীজ, সোম/বৃহস্পতি, শাওয়াল, আরাফা, আশুরা, জুলহিজ্জাহ, শা'বান);
//    কিছুই না থাকলে "আজকের রোজা"
//  • ডানে গোল বাটন: চাপলে সবুজ টিক (রেখেছি), আবার চাপলে খালি। রমজানে দিন শেষে না
//    চাপলে অটো লাল ক্রস (আগের মতোই)। রমজানের বাইরে কিছু অটো বদলায় না।
//  • নিচের লাইনে: অন্য লেবেল ও কাউন্টডাউন (রমজান ১০০ দিন, শবে বরাত/কদর ১৫ দিন)
class _TodaySection extends StatelessWidget {
  final AppLanguage lang;
  final RozaCardInfo? info;
  final String? status;
  final VoidCallback onTap;

  const _TodaySection({
    required this.lang, required this.info, required this.status, required this.onTap,
  });

  String _ordinal(int n) {
    if (lang.isBn) {
      const bn = {
        1: '১ম', 2: '২য়', 3: '৩য়', 4: '৪র্থ', 5: '৫ম',
        6: '৬ষ্ঠ', 7: '৭ম', 8: '৮ম', 9: '৯ম',
      };
      return bn[n] ?? '${lang.toLocalNum(n)}ম';
    }
    switch (n) {
      case 1: return '1st';
      case 2: return '2nd';
      case 3: return '3rd';
      default: return '${n}th';
    }
  }

  String _labelText(RozaLabel l) {
    final isBn = lang.isBn;
    switch (l.kind) {
      case 'arafah':
        return isBn ? 'আরাফার দিনের রোজা' : 'Fast of Arafah';
      case 'ashura':
        return isBn ? 'আশুরার রোজা' : 'Fast of Ashura';
      case 'shawwal':
        return isBn ? 'শাওয়াল মাসের ${_ordinal(l.n)} রোজা' : '${_ordinal(l.n)} Shawwal fast';
      case 'dhulhijjah':
        return isBn ? 'জুলহিজ্জাহ রোজা ${_ordinal(l.n)}' : 'Dhul Hijjah fast ${_ordinal(l.n)}';
      case 'beed':
        return isBn ? 'আইয়ামে বীজের রোজা ${_ordinal(l.n)}' : 'Ayyam al-Beed fast ${_ordinal(l.n)}';
      case 'shaban':
        return isBn ? 'শা’বান মাসের রোজা' : "Sha'ban fast";
      case 'monday':
        return isBn ? 'সোমবারের রোজা' : 'Monday fast';
      case 'thursday':
        return isBn ? 'বৃহস্পতিবারের রোজা' : 'Thursday fast';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = lang.isBn;
    String n2s(int n) => lang.toLocalNum(n);
    final i = info;

    // ── টাইটেল ──
    final defaultTitle = isBn ? 'আজকের রোজা' : "Today's Fasting";
    String title = defaultTitle;
    if (i != null) {
      if (i.ramadanDay != null) {
        title = isBn ? '${n2s(i.ramadanDay!)} রমজান' : 'Ramadan ${i.ramadanDay}';
      } else if (i.labels.isNotEmpty) {
        title = _labelText(i.labels.first);
      }
    }
    final bool special = title != defaultTitle;

    // ── নিচের ছোট ট্যাগগুলো: (লেখা, আইকন, উজ্জ্বল কি না) ──
    final List<List<dynamic>> chips = [];
    String? note;
    if (i != null) {
      if (i.ramadanDay == null) {
        for (final l in i.labels.skip(1)) {
          chips.add([_labelText(l), Icons.star_rounded, false]);
        }
        if (i.labels.any((l) => l.kind == 'ashura')) {
          note = isBn
              ? '৯-১০ অথবা ১০-১১ মুহাররম — দুইটি রোজা রাখুন'
              : 'Fast 9-10 or 10-11 Muharram (two days)';
        }
      }

      if (i.isBaratNight) {
        chips.add([isBn ? 'শবে বরাত' : 'Shab-e-Barat', Icons.nights_stay_rounded, true]);
      } else if (i.daysToBarat != null) {
        chips.add([
          isBn
              ? 'শবে বরাত শুরু হতে বাকি দিন ${n2s(i.daysToBarat!)}'
              : 'Days left until Shab-e-Barat: ${i.daysToBarat}',
          Icons.nights_stay_rounded, false,
        ]);
      }

      if (i.qadrNightNumber != null) {
        final q = i.qadrNightNumber!;
        chips.add([
          isBn ? '${_ordinal(q)} শবে কদর' : '${_ordinal(q)} Shab-e-Qadr',
          Icons.auto_awesome, true,
        ]);
      } else if (i.daysToQadr != null) {
        chips.add([
          isBn
              ? 'শবে কদর শুরু হতে বাকি দিন ${n2s(i.daysToQadr!)}'
              : 'Days left until Shab-e-Qadr: ${i.daysToQadr}',
          Icons.auto_awesome, false,
        ]);
      }
    }

    final isDone = status == 'prayed';
    final isMissed = status == 'missed';
    final Color accent = isDone
        ? AppTheme.completed
        : isMissed ? AppTheme.missed : AppTheme.gold;
    final Color circleColor = isDone
        ? AppTheme.completed
        : isMissed ? AppTheme.missed : AppTheme.textSecondary;

    final String subtitle = isDone
        ? (isBn ? 'আলহামদুলিল্লাহ, রোজা রাখা হয়েছে' : 'Alhamdulillah, fast completed')
        : isMissed
            ? (isBn ? 'আজকের রোজা কাযা হয়েছে' : "Today's fast was missed")
            : (isBn ? 'রোজা রাখলে ডানের বৃত্তে চাপ দিন' : 'Tap the circle if you are fasting');

    Widget chip(String text, IconData icon, bool bright) {
      final c = bright ? AppTheme.gold : AppTheme.textPrimary;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: (bright ? AppTheme.gold : AppTheme.primary).withOpacity(0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: (bright ? AppTheme.gold : AppTheme.primary).withOpacity(0.35)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: AppTheme.gold),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.w600))),
        ]),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.45)),
        boxShadow: [BoxShadow(color: accent.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(isDone ? Icons.check_circle_rounded : Icons.wb_twilight_rounded,
                    color: accent, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (special)
                    Text(defaultTitle,
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5)),
                  Text(title,
                      style: TextStyle(
                          color: isDone ? AppTheme.completed : AppTheme.gold,
                          fontWeight: FontWeight.bold, fontSize: 19, height: 1.25)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5, height: 1.3)),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDone || isMissed) ? circleColor : Colors.transparent,
                  border: Border.all(
                    color: (isDone || isMissed) ? circleColor : circleColor.withOpacity(0.6),
                    width: 2,
                  ),
                ),
                child: isDone
                    ? const Icon(Icons.check, color: Colors.white, size: 21)
                    : isMissed
                        ? const Icon(Icons.close, color: Colors.white, size: 21)
                        : null,
              ),
            ]),
          ),
        ),
        if (chips.isNotEmpty || note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (chips.isNotEmpty)
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [for (final c in chips) chip(c[0] as String, c[1] as IconData, c[2] as bool)],
                ),
              if (note != null)
                Padding(
                  padding: EdgeInsets.only(top: chips.isNotEmpty ? 10 : 0),
                  child: Text(note, style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5, height: 1.4)),
                ),
            ]),
          ),
      ]),
    );
  }
}

// ═══════════════════════════════════════════
// "পরবর্তী রমজান" কার্ড:
//  • রমজান শুরু হতে লাইভ কাউন্টডাউন (দিন · ঘন্টা · মিনিট · সেকেন্ড)
//  • সম্ভাব্য শুরু ও শেষের তারিখ, হিজরি সাল
//  • রমজান চলাকালে কাউন্টডাউনের বদলে দিনের অগ্রগতি
//  • তারিখ হিজরি ক্যালেন্ডার + ব্যবহারকারীর হিজরি অ্যাডজাস্ট থেকে হিসাব হয়;
//    চাঁদ দেখার উপর নির্ভরশীল।
class _RamadanCard extends StatefulWidget {
  final AppLanguage lang;
  final int adjust;
  final RozaCardInfo info;
  const _RamadanCard({required this.lang, required this.adjust, required this.info});

  @override
  State<_RamadanCard> createState() => _RamadanCardState();
}

class _RamadanCardState extends State<_RamadanCard> {
  Timer? _timer;
  RamadanSpan? _span;
  String? _spanKey;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  RamadanSpan _getSpan(bool inRamadan) {
    final key = '${widget.adjust}|$inRamadan|${DateHelper.dateKey(DateTime.now())}';
    if (_span == null || _spanKey != key) {
      _spanKey = key;
      _span = DateHelper.ramadanSpan(inRamadan ? widget.info.fastDate : DateTime.now(), widget.adjust);
    }
    return _span!;
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isBn = lang.isBn;
    String n2s(int n) => lang.toLocalNum(n);
    String two(int n) => n < 10 ? '${n2s(0)}${n2s(n)}' : n2s(n);
    String dateStr(DateTime d) => '${lang.dayName(d.weekday)}, ${lang.formatDate(d)}';

    final info = widget.info;
    final inRamadan = info.ramadanDay != null;
    final span = _getSpan(inRamadan);

    const white = Colors.white;
    final white70 = Colors.white.withOpacity(0.72);
    const gold = Color(0xFFFFD700);

    // ── মাঝের অংশ: কাউন্টডাউন অথবা অগ্রগতি ──
    Widget middle;
    if (!inRamadan) {
      final now = DateTime.now();
      final target = DateTime(span.start.year, span.start.month, span.start.day);
      var diff = target.difference(now);
      if (diff.isNegative) diff = Duration.zero;

      Widget tile(String num, String label) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              decoration: BoxDecoration(
                color: white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: white.withOpacity(0.25)),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(num,
                      style: const TextStyle(color: white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.1)),
                ),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(color: white70, fontSize: 12.5)),
              ]),
            ),
          );

      middle = Row(children: [
        tile(two(diff.inDays), isBn ? 'দিন' : 'Days'),
        const SizedBox(width: 8),
        tile(two(diff.inHours % 24), isBn ? 'ঘন্টা' : 'Hours'),
        const SizedBox(width: 8),
        tile(two(diff.inMinutes % 60), isBn ? 'মিনিট' : 'Min'),
        const SizedBox(width: 8),
        tile(two(diff.inSeconds % 60), isBn ? 'সেকেন্ড' : 'Sec'),
      ]);
    } else {
      final total = span.totalDays;
      final day = info.ramadanDay!.clamp(1, total);
      middle = Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: white.withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: white.withOpacity(0.25)),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(
              isBn ? 'দিন ${n2s(day)} / ${n2s(total)}' : 'Day $day / $total',
              style: const TextStyle(color: white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              isBn ? 'বাকি ${n2s(total - day)} দিন' : '${total - day} days left',
              style: TextStyle(color: white70, fontSize: 14),
            ),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: day / total,
              minHeight: 10,
              backgroundColor: white.withOpacity(0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(gold),
            ),
          ),
        ]),
      );
    }

    Widget dateCol(String label, DateTime d, {bool end = false}) => Expanded(
          child: Column(
            crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: white70, fontSize: 12.5)),
              const SizedBox(height: 3),
              Text(dateStr(d),
                  textAlign: end ? TextAlign.end : TextAlign.start,
                  style: const TextStyle(color: white, fontSize: 14, fontWeight: FontWeight.bold, height: 1.3)),
            ],
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0B2F26), Color(0xFF145A41)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withOpacity(0.35)),
        ),
        child: Stack(children: [
          // সাজসজ্জা: হালকা চাঁদ ও তারা
          Positioned(
            right: -18, top: -18,
            child: Icon(Icons.nightlight_round, size: 130, color: white.withOpacity(0.06)),
          ),
          Positioned(
            right: 70, top: 56,
            child: Icon(Icons.star_rounded, size: 14, color: gold.withOpacity(0.35)),
          ),
          Positioned(
            left: 150, top: 8,
            child: Icon(Icons.star_rounded, size: 10, color: white.withOpacity(0.25)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.nightlight_round, color: gold, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      inRamadan
                          ? (isBn ? 'এখন রমজান চলছে' : 'Ramadan is here')
                          : (isBn ? 'পরবর্তী রমজান' : 'Next Ramadan'),
                      style: TextStyle(color: white70, fontSize: 12.5),
                    ),
                    Text(
                      isBn ? 'রমজান ${n2s(span.hijriYear)}' : 'Ramadan ${span.hijriYear}',
                      style: const TextStyle(color: white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2),
                    ),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E8E64),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    inRamadan
                        ? (isBn ? 'রমজান মোবারক' : 'Ramadan Mubarak')
                        : (isBn ? 'রমজানের প্রতীক্ষায়' : 'Awaiting Ramadan'),
                    style: const TextStyle(color: white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              middle,
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    dateCol(isBn ? 'সম্ভাব্য শুরুর তারিখ' : 'Expected start', span.start),
                    const SizedBox(width: 12),
                    dateCol(isBn ? 'সম্ভাব্য শেষের তারিখ' : 'Expected end', span.end, end: true),
                  ]),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: white.withOpacity(0.15)),
                  const SizedBox(height: 8),
                  Text(
                    isBn ? '*চাঁদ দেখার উপর নির্ভরশীল' : '*Subject to moon sighting',
                    style: TextStyle(color: white70, fontSize: 12.5, fontStyle: FontStyle.italic),
                  ),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════
class _TodayPrayerRow extends StatelessWidget {
  final String name, time;
  final String? status;
  final AppLanguage lang;
  final VoidCallback onAdai, onQaza;

  const _TodayPrayerRow({
    required this.name, required this.time, required this.status,
    required this.lang, required this.onAdai, required this.onQaza,
  });

  @override
  Widget build(BuildContext context) {
    final isAdai = status == 'prayed';
    final isQaza = status == 'missed';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: TextStyle(
              color: isAdai ? AppTheme.completed : isQaza ? AppTheme.missed : AppTheme.textPrimary,
              fontSize: 16, fontWeight: FontWeight.w500)),
            if (time.isNotEmpty)
              Text(time, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ],
        )),
        _CircleBtn(icon: Icons.check, label: lang.isBn ? 'আদায়' : 'Prayed',
            color: AppTheme.completed, selected: isAdai, onTap: onAdai),
        const SizedBox(width: 12),
        _CircleBtn(icon: Icons.close, label: lang.isBn ? 'কাযা' : 'Qaza',
            color: AppTheme.missed, selected: isQaza, onTap: onQaza),
      ]),
    );
  }
}

// ═══════════════════════════════════════════
class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _CircleBtn({
    required this.icon, required this.label, required this.color,
    required this.selected, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: selected ? color : color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: selected ? 2.5 : 1.5),
            boxShadow: selected
                ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, spreadRadius: 1)]
                : [],
          ),
          child: Icon(icon, color: selected ? Colors.white : color, size: 26),
        ),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(
          color: selected ? color : AppTheme.textSecondary,
          fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        )),
      ]),
    );
  }
}

// ═══════════════════════════════════════════
class _HijriSimple {
  static int fromDate(DateTime date) {
    try {
      final jd = _gjToJul(date.year, date.month, date.day);
      final l = jd - 1948441 + 10632;
      final n = (l - 1) ~/ 10631;
      final l2 = l - 10631 * n + 354;
      final j = ((10985 - l2) ~/ 5316) * ((50 * l2) ~/ 17719) +
          ((l2) ~/ 5670) * ((43 * l2) ~/ 15238);
      final l3 = l2 - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
          ((j) ~/ 16) * ((15238 * j) ~/ 43) + 29;
      final m = (24 * l3) ~/ 709;
      return l3 - (709 * m) ~/ 24;
    } catch (_) {
      return 0;
    }
  }

  static int getMonth(DateTime date) {
    try {
      final jd = _gjToJul(date.year, date.month, date.day);
      final l = jd - 1948441 + 10632;
      final n = (l - 1) ~/ 10631;
      final l2 = l - 10631 * n + 354;
      final j = ((10985 - l2) ~/ 5316) * ((50 * l2) ~/ 17719) +
          ((l2) ~/ 5670) * ((43 * l2) ~/ 15238);
      final l3 = l2 - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
          ((j) ~/ 16) * ((15238 * j) ~/ 43) + 29;
      final m = (24 * l3) ~/ 709;
      return m;
    } catch (_) {
      return 0;
    }
  }

  static int _gjToJul(int y, int m, int d) {
    int a = (14 - m) ~/ 12;
    int yr = y + 4800 - a;
    int mo = m + 12 * a - 3;
    return d + (153 * mo + 2) ~/ 5 + 365 * yr + yr ~/ 4 - yr ~/ 100 + yr ~/ 400 - 32045;
  }
}
