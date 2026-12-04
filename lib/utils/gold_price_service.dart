import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// একটা ক্যারেটের (২২/২১/১৮/সনাতন) সোনা ও রূপার প্রতি গ্রাম দর।
class MetalPrices {
  /// key: '22' | '21' | '18' | 'trad' — মান: প্রতি গ্রাম টাকা
  final Map<String, double> gold;
  final Map<String, double> silver;
  final DateTime fetchedAt;

  const MetalPrices({
    required this.gold,
    required this.silver,
    required this.fetchedAt,
  });

  bool get hasGold => gold.isNotEmpty;
  bool get hasSilver => silver.isNotEmpty;
}

class GoldPriceException implements Exception {
  final String message;
  GoldPriceException(this.message);
  @override
  String toString() => message;
}

/// বাজুসের (bajus.org/gold-price) পেজ থেকে সোনা ও রূপার দাম এনে প্রতি গ্রামে
/// রূপান্তর করে। শুধু ব্যবহারকারী বাটন চাপলেই কল হয় — ব্যাকগ্রাউন্ডে নয়।
///
/// পেজের HTML গঠন বদলালেও যেন কাজ করে, তাই নির্দিষ্ট ট্যাগের বদলে পেজের
/// লেখা (text) থেকে "২২ ক্যারেট / 22 KARAT / সনাতন" ইত্যাদি লেবেলের পাশের
/// সংখ্যা খোঁজা হয়। বাংলা অংকও ইংরেজিতে রূপান্তর করা হয়।
class GoldPriceService {
  static const String url = 'https://bajus.org/gold-price';
  static const double gramsPerBhori = 11.664;

  static Future<MetalPrices> fetch() async {
    final http.Response res;
    try {
      res = await http.get(Uri.parse(url), headers: {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 '
                '(KHTML, like Gecko) Chrome/124.0 Mobile Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml',
        'Accept-Language': 'bn,en;q=0.8',
      }).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw GoldPriceException('timeout');
    } catch (e) {
      throw GoldPriceException('network');
    }
    if (res.statusCode != 200) {
      throw GoldPriceException('http_${res.statusCode}');
    }
    final parsed = parse(res.body);
    if (!parsed.hasGold) throw GoldPriceException('parse');
    return parsed;
  }

  // ── পার্সিং ──

  static MetalPrices parse(String html) {
    final text = _toText(html);
    if (kDebugMode) debugPrint('BAJUS text length: ${text.length}');

    final lower = text.toLowerCase();

    // রূপার সেকশন কোথায় শুরু — প্রথম ক্যারেট লেবেলের পরের প্রথম "রূপা/silver"।
    final firstKarat = _karatRe.firstMatch(lower)?.start ?? 0;
    int silverStart = -1;
    for (final m in RegExp(r'silver|রূপা|রুপা|রৌপ্য').allMatches(lower)) {
      if (m.start > firstKarat + 20) {
        silverStart = m.start;
        break;
      }
    }

    final goldText = silverStart > 0 ? text.substring(0, silverStart) : text;
    final silverText = silverStart > 0 ? text.substring(silverStart) : '';

    final gold = <String, double>{};
    final silver = <String, double>{};

    for (final k in _labels.entries) {
      final g = _findPrice(goldText, k.value);
      if (g != null) {
        // প্রতি ভরি হলে গ্রামে নামানো (সোনা প্রতি গ্রাম সাধারণত < ৬০,০০০)
        final perGram = g >= 60000 ? g / gramsPerBhori : g;
        if (perGram >= 3000 && perGram <= 60000) gold[k.key] = perGram;
      }
      if (silverText.isNotEmpty) {
        final s = _findPrice(silverText, k.value);
        if (s != null) {
          // রূপা প্রতি ভরি সাধারণত ১,০০০+, প্রতি গ্রাম < ১,০০০
          final perGram = s >= 1000 ? s / gramsPerBhori : s;
          if (perGram >= 20 && perGram <= 3000) silver[k.key] = perGram;
        }
      }
    }

    return MetalPrices(gold: gold, silver: silver, fetchedAt: DateTime.now());
  }

  static final RegExp _karatRe =
      RegExp(r'(22|21|18)\s*(k\b|karat|carat|ক্যারেট|ক্যারেট)|সনাতন|traditional');

  static final Map<String, RegExp> _labels = {
    '22': RegExp(r'22\s*(k\b|karat|carat|ক্যারেট)', caseSensitive: false),
    '21': RegExp(r'21\s*(k\b|karat|carat|ক্যারেট)', caseSensitive: false),
    '18': RegExp(r'18\s*(k\b|karat|carat|ক্যারেট)', caseSensitive: false),
    'trad': RegExp(r'সনাতন|traditional', caseSensitive: false),
  };

  /// লেবেলের পরের ~১৫০ অক্ষরের মধ্যে প্রথম বৈধ সংখ্যা (১,০০০ বা তার বেশি
  /// নয়, গ্রাম-দরও ধরতে ৩ অংকের উপরের) খুঁজে বের করে।
  static double? _findPrice(String text, RegExp label) {
    final m = label.firstMatch(text);
    if (m == null) return null;
    final end = (m.end + 150).clamp(0, text.length);
    final window = text.substring(m.end, end);
    for (final n in RegExp(r'\d[\d,]*(?:\.\d+)?').allMatches(window)) {
      final v = double.tryParse(n.group(0)!.replaceAll(',', ''));
      if (v != null && v >= 20) return v;
    }
    return null;
  }

  static String _toText(String html) {
    var s = html
        .replaceAll(RegExp(r'<script[\s\S]*?</script>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<style[\s\S]*?</style>', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'<[^>]+>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&#2547;', '৳');
    const bn = '০১২৩৪৫৬৭৮৯';
    final buf = StringBuffer();
    for (final ch in s.runes) {
      final c = String.fromCharCode(ch);
      final i = bn.indexOf(c);
      buf.write(i >= 0 ? i.toString() : c);
    }
    return buf.toString().replaceAll(RegExp(r'\s+'), ' ');
  }
}
