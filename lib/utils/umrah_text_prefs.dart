import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ওমরাহ অডিওর নিচে কোন লেখা দেখানো হবে — আরবি দোয়া / বাংলা অর্থ / ইংরেজি অর্থ।
/// তিনটি আলাদা অন-অফ। সব ধাপের সব অডিও কার্ডে একই পছন্দ খাটে, আর অ্যাপ বন্ধ
/// করে খুললেও মনে থাকে।
///
/// ব্যবহারকারী কিছু না বদলালে আগের মতোই চলবে: আরবি + অ্যাপের ভাষা অনুযায়ী
/// (বাংলা মোডে বাংলা অর্থ, ইংরেজি মোডে ইংরেজি অর্থ)।
class UmrahTextPrefs {
  UmrahTextPrefs._();

  static const _kArabic = 'umrah_show_arabic';
  static const _kBn = 'umrah_show_bn';
  static const _kEn = 'umrah_show_en';

  /// পছন্দ বদলালে বা লোড হলে এর মান বাড়ে — কার্ডগুলো এটা শুনে নিজেকে আবার আঁকে।
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  // null = ব্যবহারকারী এখনো বদলায়নি (ডিফল্ট চলবে)
  static bool? _arabic;
  static bool? _bn;
  static bool? _en;
  static Future<void>? _loading;

  static Future<void> ensureLoaded() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _arabic = p.getBool(_kArabic);
      _bn = p.getBool(_kBn);
      _en = p.getBool(_kEn);
    } catch (_) {
      // পড়া না গেলে ডিফল্টেই চলবে
    }
    changes.value++;
  }

  static bool showArabic() => _arabic ?? true;
  static bool showBn(bool appIsBn) => _bn ?? appIsBn;
  static bool showEn(bool appIsBn) => _en ?? !appIsBn;

  /// তিনটি মানই একসাথে সেভ হয় (তাই পরে অ্যাপের ভাষা বদলালেও পছন্দ ঠিক থাকে)।
  static Future<void> save({
    required bool arabic,
    required bool bn,
    required bool en,
  }) async {
    _arabic = arabic;
    _bn = bn;
    _en = en;
    changes.value++;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kArabic, arabic);
      await p.setBool(_kBn, bn);
      await p.setBool(_kEn, en);
    } catch (_) {}
  }
}
