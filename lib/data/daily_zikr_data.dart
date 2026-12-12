import 'package:flutter/material.dart';

// ═══════════════════════════════════════════
// দৈনিক আমল পেজের উপরের ৩টি ফিক্সড কার্ড।
//
// • এই ৩টি কার্ড ডাটাবেসে নেই — কোডে বসানো, তাই নতুন ইনস্টল করলেও সবসময় আসবে।
// • এগুলো ড্র্যাগ করে সরানো যায় না (নিচের কালেকশন তালিকা সরানো যায়)।
// • জিকিরের আসল ডাটা পরে বসানোর জন্য শুধু [zikrCount] বদলালেই হবে,
//   আর প্রগ্রেস ও প্লে লজিক বসাতে daily_amal_screen.dart-এর TODO দেখুন।
// ═══════════════════════════════════════════
class FixedZikrSection {
  final String id;
  final String titleBn;
  final String titleEn;
  final IconData icon;

  /// কার্ডের গ্র্যাডিয়েন্ট রঙ (বাম-উপর → ডান-নিচ)
  final List<Color> gradient;

  /// কার্ডে "N টি জিকির" দেখানোর সংখ্যা — ডাটা পেলে এখানে বসাবেন।
  final int zikrCount;

  const FixedZikrSection({
    required this.id,
    required this.titleBn,
    required this.titleEn,
    required this.icon,
    required this.gradient,
    this.zikrCount = 0,
  });
}

const List<FixedZikrSection> kFixedZikrSections = [
  FixedZikrSection(
    id: 'morning_zikr',
    titleBn: 'সকালের জিকির',
    titleEn: 'Morning Adhkar',
    icon: Icons.wb_sunny_rounded,
    gradient: [Color(0xFFF5A300), Color(0xFFB36B00)],
  ),
  FixedZikrSection(
    id: 'evening_zikr',
    titleBn: 'সন্ধ্যার জিকির',
    titleEn: 'Evening Adhkar',
    icon: Icons.nights_stay_rounded,
    gradient: [Color(0xFF3B2A6B), Color(0xFF1E1440)],
  ),
  FixedZikrSection(
    id: 'sleep_zikr',
    titleBn: 'ঘুমের জিকির',
    titleEn: 'Sleep Adhkar',
    icon: Icons.bedtime_rounded,
    gradient: [Color(0xFF1F4E79), Color(0xFF0D2540)],
  ),
];
