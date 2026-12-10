import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../utils/app_language.dart';
import '../utils/app_theme.dart';
import '../widgets/qibla_compass.dart';

/// পূর্ণ স্ক্রিন কিবলা কম্পাস।
/// ফোন ঘোরানোর দরকার নেই: ডায়াল আসল কম্পাসের মতো ঘোরে, আর কাবার আইকন
/// ডায়ালে কিবলার ডিগ্রির জায়গায় (বাংলাদেশে ≈ পশ্চিম) বসে থাকে।
/// ওপরের লেখায় দেখা যায় কিবলা ফোনের মুখ থেকে কত ডিগ্রি ডানে/বামে।
class QiblaScreen extends StatefulWidget {
  final AppLanguage lang;
  const QiblaScreen({super.key, required this.lang});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  late final QiblaController _c;

  @override
  void initState() {
    super.initState();
    _c = QiblaController();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isBn = lang.isBn;
    final accent = AppTheme.isDark ? const Color(0xFFC3D07A) : const Color(0xFF8A9A45);
    final width = MediaQuery.of(context).size.width;
    final dialSize = math.min(width - 24, 420.0);

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'কিবলা কম্পাস' : 'Qibla Compass')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            _c.active = true;
            final aligned = _c.aligned;
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // কিবলা X° ডানে/বামে
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    color: aligned ? const Color(0xFF43A047).withOpacity(0.12) : Colors.transparent,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: aligned ? const Color(0xFF43A047) : accent,
                      width: 1.6,
                    ),
                  ),
                  child: Text(
                    _c.sensorAvailable ? _c.relativeText(lang) : _c.bearingText(lang),
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 20,
                      fontWeight: aligned ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                QiblaDial(
                  size: dialSize,
                  heading: _c.heading ?? 0,
                  qibla: _c.qibla,
                  aligned: aligned,
                ),
                const SizedBox(height: 24),

                // নির্দেশনা / সেন্সর না থাকার বার্তা
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(
                    !_c.sensorAvailable
                        ? (isBn
                            ? 'এই ফোনে কম্পাস সেন্সর পাওয়া যায়নি। কিবলার দিক: ${_c.bearingText(lang)} (উত্তর থেকে ঘড়ির কাঁটার দিকে)।'
                            : 'No compass sensor found on this phone. Qibla bearing: ${_c.bearingText(lang)} (clockwise from North).')
                        : (isBn
                            ? 'ফোন সমতলে ধরুন। দিক ঠিক না মনে হলে ফোনটি ৮ (আট) আকারে কয়েকবার ঘুরিয়ে নিন। ধাতব বা চুম্বকের কাছ থেকে দূরে থাকুন।'
                            : 'Hold the phone flat. If the direction looks off, move it in a figure-8 a few times and stay away from metal or magnets.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.5),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
