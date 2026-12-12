import 'package:flutter/material.dart';

// ═══════════════════════════════════════════
// দৈনিক আমল পেজের উপরের ৩টি ফিক্সড কার্ড।
//
// • এই ৩টি কার্ড ডাটাবেসে নেই — কোডে বসানো, তাই নতুন ইনস্টল করলেও সবসময় আসবে।
// • এগুলো ড্র্যাগ করে সরানো যায় না (নিচের কালেকশন তালিকা সরানো যায়)।
// • প্রতিটা কার্ডের ভেতরে ঢুকে + বাটনে আয়াত/দোয়া যোগ করা যায় (আসল কালেকশন
//   হিসেবে সেভ হয় — DailyZikrHelper দেখুন), তাই কোডে সংখ্যা বসাতে হয় না।
// ═══════════════════════════════════════════
class FixedZikrSection {
  final String id;
  final String titleBn;
  final String titleEn;

  /// কার্ডের গ্র্যাডিয়েন্ট রঙ (বাম-উপর → ডান-নিচ)
  final List<Color> gradient;

  const FixedZikrSection({
    required this.id,
    required this.titleBn,
    required this.titleEn,
    required this.gradient,
  });
}

const List<FixedZikrSection> kFixedZikrSections = [
  FixedZikrSection(
    id: 'morning_zikr',
    titleBn: 'সকালের জিকির',
    titleEn: 'Morning Adhkar',
    gradient: [Color(0xFFF5A300), Color(0xFFB36B00)],
  ),
  FixedZikrSection(
    id: 'evening_zikr',
    titleBn: 'সন্ধ্যার জিকির',
    titleEn: 'Evening Adhkar',
    gradient: [Color(0xFF3B2A6B), Color(0xFF1E1440)],
  ),
  FixedZikrSection(
    id: 'sleep_zikr',
    titleBn: 'ঘুমের জিকির',
    titleEn: 'Sleep Adhkar',
    gradient: [Color(0xFF1F4E79), Color(0xFF0D2540)],
  ),
];
