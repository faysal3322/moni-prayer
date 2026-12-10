import 'package:shared_preferences/shared_preferences.dart';

/// কোন ধরনের notification চালু/বন্ধ থাকবে — Settings → নোটিফিকেশন থেকে
/// বদলানো যায়। সবগুলো ডিফল্টে চালু।
class NotificationPrefs {
  static const _kFard = 'notif_fard';
  static const _kNafl = 'notif_nafl';
  static const _kForbidden = 'notif_forbidden';
  static const _kRoza = 'notif_roza';
  static const _kSehriIftar = 'notif_sehri_iftar';
  static const _kWake = 'notif_wake_screen';

  /// ৫ ওয়াক্ত ফরজ নামাজ শুরু
  static bool fard = true;

  /// ইশরাক, দুহা/চাশত, আওওয়াবিন, তাহাজ্জুদ, জুমআর প্রস্তুতি
  static bool nafl = true;

  /// সালাতের ৩টি নিষিদ্ধ সময়ের শুরু
  static bool forbidden = true;

  /// আইয়ামে বীজ, সোম-বৃহস্পতিবার, আরাফা, আশুরা, রমজানের অনুস্মারক
  static bool roza = true;

  /// রোজার দিনে সেহরি শেষ হওয়ার সতর্কতা + ইফতার
  static bool sehriIftar = true;

  /// পূর্ণ-পর্দা অ্যালার্ট: স্ক্রিন বন্ধ/লক থাকলে স্ক্রিন জ্বলে উঠে পুরো পৃষ্ঠা জুড়ে
  /// দেখাবে; ফোন চালু থাকলে (অনুমতি থাকলে) অন্য অ্যাপের উপর পপ-আপ কার্ড।
  static bool wakeScreen = true;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    fard = p.getBool(_kFard) ?? true;
    nafl = p.getBool(_kNafl) ?? true;
    forbidden = p.getBool(_kForbidden) ?? true;
    roza = p.getBool(_kRoza) ?? true;
    sehriIftar = p.getBool(_kSehriIftar) ?? true;
    wakeScreen = p.getBool(_kWake) ?? true;
  }

  static Future<void> setFard(bool v) => _set(_kFard, v, () => fard = v);
  static Future<void> setNafl(bool v) => _set(_kNafl, v, () => nafl = v);
  static Future<void> setForbidden(bool v) =>
      _set(_kForbidden, v, () => forbidden = v);
  static Future<void> setRoza(bool v) => _set(_kRoza, v, () => roza = v);
  static Future<void> setSehriIftar(bool v) =>
      _set(_kSehriIftar, v, () => sehriIftar = v);
  static Future<void> setWakeScreen(bool v) =>
      _set(_kWake, v, () => wakeScreen = v);

  static Future<void> _set(String key, bool v, void Function() apply) async {
    apply();
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, v);
  }
}
