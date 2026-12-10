import 'dart:convert';
import 'package:flutter/services.dart';

/// পূর্ণ-পর্দা অ্যালার্টের native অংশের (Kotlin: AlertScheduler/AlertActivity)
/// সাথে যোগাযোগ। native অংশ না থাকলে (যেমন iOS) সব মেথড নিরাপদে "না" ফেরত দেয়।
class AlertBridge {
  static const MethodChannel _ch = MethodChannel('com.example.moni_prayer/alerts');

  /// অ্যালার্টের তালিকা native-এ পাঠায়। সফল হলে কয়টা বসেছে তা ফেরত দেয়;
  /// native অংশ কাজ না করলে null।
  static Future<int?> schedule(
    List<Map<String, dynamic>> alerts, {
    required String ok,
    required String hint,
  }) async {
    try {
      return await _ch.invokeMethod<int>('schedule', {
        'json': jsonEncode({'ok': ok, 'hint': hint, 'alerts': alerts}),
      });
    } catch (_) {
      return null;
    }
  }

  static Future<void> cancel() async {
    try {
      await _ch.invokeMethod('cancel');
    } catch (_) {}
  }

  /// "অন্য অ্যাপের উপর দেখানো" অনুমতি দেওয়া আছে কি না।
  static Future<bool> canDrawOverlays() async {
    try {
      return await _ch.invokeMethod<bool>('canDrawOverlays') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlay() async {
    try {
      await _ch.invokeMethod('requestOverlay');
    } catch (_) {}
  }

  /// Xiaomi/MIUI-এর অ্যাপ-অনুমতির পাতা (না পেলে সাধারণ অ্যাপ-সেটিংস)।
  static Future<void> openMiuiPermissions() async {
    try {
      await _ch.invokeMethod('openMiuiPermissions');
    } catch (_) {}
  }

  /// [seconds] সেকেন্ড পরে (০ = এখনই) একটা টেস্ট অ্যালার্ট।
  static Future<bool> test({
    int seconds = 10,
    required String heading,
    required String message,
    String kind = 'fard',
    required String ok,
    required String hint,
  }) async {
    try {
      return await _ch.invokeMethod<bool>('test', {
            'seconds': seconds,
            'heading': heading,
            'message': message,
            'kind': kind,
            'ok': ok,
            'hint': hint,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
