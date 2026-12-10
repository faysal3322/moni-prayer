import 'dart:async';
import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_language.dart';
import '../utils/app_theme.dart';

/// কিবলা কম্পাসের সব হিসাব ও সেন্সর এক জায়গায়।
///
/// কীভাবে কাজ করে:
///  • কিবলার দিক (bearing) আসে adhan প্যাকেজের [Qibla] থেকে — উত্তর থেকে ঘড়ির কাঁটার
///    দিকে ডিগ্রিতে (বাংলাদেশে প্রায় ২৭৭°–২৭৯°, অর্থাৎ পশ্চিম)।
///  • ফোনের মুখ কোন দিকে আছে (heading) আসে flutter_compass থেকে।
///  • ডায়ালটা heading অনুযায়ী উল্টো দিকে ঘোরে (ঠিক আসল কম্পাসের মতো), আর কাবার
///    আইকন ডায়ালের "কিবলা ডিগ্রি"-র জায়গায় বসে থাকে। তাই ফোন ঘোরানোর দরকার নেই —
///    ফোন যেদিকেই থাক, কাবা ঘুরে ঠিক কিবলার দিকে চলে যায়, আর "কিবলা X° ডানে/বামে"
///    লেখায় দেখা যায় কতটা ঘুরলে কিবলামুখী হবেন।
///  • লোকেশন: হোম স্ক্রিন যে lat/lng সেভ করে রাখে সেটাই ব্যবহার হয় (আলাদা GPS/পারমিশন
///    ডায়ালগ নেই)। কিছু না থাকলে ঢাকার কোঅর্ডিনেট ধরা হয়।
class QiblaController extends ChangeNotifier with WidgetsBindingObserver {
  static const double _defaultLat = 23.8103; // ঢাকা (ফলব্যাক)
  static const double _defaultLng = 90.4125;

  /// ফোনের মুখ যে দিকে (০–৩৬০°), সেন্সর না পাওয়া পর্যন্ত null।
  double? heading;

  /// কিবলার দিক (উত্তর থেকে ঘড়ির কাঁটার দিকে, ০–৩৬০°)।
  double qibla = 277.0;

  /// ডিভাইসে কম্পাস সেন্সর আছে কি না।
  bool sensorAvailable = true;

  /// কিবলার ±৩° এর মধ্যে আছে কি না।
  bool aligned = false;

  /// উইজেট স্ক্রিনে দেখা যাচ্ছে কি না (IndexedStack-এ লুকানো ট্যাবে rebuild বন্ধ রাখতে)।
  bool active = true;

  StreamSubscription<CompassEvent>? _sub;
  Timer? _locTimer;
  double _lastNotified = -999;
  bool _disposed = false;

  QiblaController() {
    WidgetsBinding.instance.addObserver(this);
    _loadLocation();
    // হোম স্ক্রিন পরে GPS পেলে নতুন লোকেশন তুলে নেওয়ার জন্য
    _locTimer = Timer.periodic(const Duration(seconds: 30), (_) => _loadLocation());
    _startSensor();
  }

  /// কিবলা থেকে ফোনের মুখ কত ডিগ্রি ডানে (+) বা বামে (−) — -১৮০ থেকে +১৮০।
  double? get relative => heading == null ? null : _norm180(qibla - heading!);

  static double _norm180(double a) {
    var x = a % 360;
    if (x > 180) x -= 360;
    if (x < -180) x += 360;
    return x;
  }

  Future<void> _loadLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('lat') ?? _defaultLat;
      final lng = prefs.getDouble('lng') ?? _defaultLng;
      final q = Qibla(Coordinates(lat, lng)).direction;
      final nq = (q % 360 + 360) % 360;
      if ((nq - qibla).abs() > 0.05 && !_disposed) {
        qibla = nq;
        _update(force: true);
      }
    } catch (_) {}
  }

  void _startSensor() {
    final stream = FlutterCompass.events;
    if (stream == null) {
      sensorAvailable = false;
      notifyListeners();
      return;
    }
    _sub?.cancel();
    _sub = stream.listen((e) {
      final h = e.heading;
      if (h == null) return;
      _onHeading(h);
    }, onError: (_) {
      sensorAvailable = false;
      _update(force: true);
    });
  }

  void _stopSensor() {
    _sub?.cancel();
    _sub = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_sub == null) _startSensor();
    } else if (state == AppLifecycleState.paused) {
      _stopSensor(); // ব্যাকগ্রাউন্ডে ব্যাটারি বাঁচাতে সেন্সর বন্ধ
    }
  }

  void _onHeading(double raw) {
    final r = (raw % 360 + 360) % 360;
    if (heading == null) {
      heading = r;
    } else {
      // ০/৩৬০ সীমানা পেরিয়েও নরম (low-pass) গড়
      var d = r - heading!;
      if (d > 180) d -= 360;
      if (d < -180) d += 360;
      heading = ((heading! + d * 0.22) % 360 + 360) % 360;
    }

    final wasAligned = aligned;
    aligned = (relative ?? 999).abs() <= 3;
    if (aligned && !wasAligned && active) {
      HapticFeedback.lightImpact();
    }
    _update();
  }

  void _update({bool force = false}) {
    if (_disposed) return;
    if (!active && !force) return;
    final h = heading ?? 0;
    // খুব ছোট কাঁপুনিতে বারবার rebuild না করার জন্য
    if (!force && (h - _lastNotified).abs() < 0.4) return;
    _lastNotified = h;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _locTimer?.cancel();
    _stopSensor();
    super.dispose();
  }

  // ── লেখার সাহায্যকারী ──

  /// "পশ্চিম", "উত্তর-পশ্চিম" ইত্যাদি (৮ দিক)।
  static String directionName(double deg, bool isBn) {
    const bn = [
      'উত্তর', 'উত্তর-পূর্ব', 'পূর্ব', 'দক্ষিণ-পূর্ব',
      'দক্ষিণ', 'দক্ষিণ-পশ্চিম', 'পশ্চিম', 'উত্তর-পশ্চিম',
    ];
    const en = [
      'North', 'North-East', 'East', 'South-East',
      'South', 'South-West', 'West', 'North-West',
    ];
    final i = (((deg % 360) + 22.5) ~/ 45) % 8;
    return isBn ? bn[i] : en[i];
  }

  /// হোম কার্ডের লেখা: "কিবলা 277° পশ্চিম"
  String bearingText(AppLanguage lang) =>
      '${lang.isBn ? 'কিবলা' : 'Qibla'} ${qibla.round()}° ${directionName(qibla, lang.isBn)}';

  /// পূর্ণ স্ক্রিনের লেখা: "কিবলা 176° ডানে" / "আপনি এখন কিবলামুখী"
  String relativeText(AppLanguage lang) {
    final rel = relative;
    if (rel == null) return bearingText(lang);
    if (rel.abs() <= 2) {
      return lang.isBn ? 'আপনি এখন কিবলামুখী ✓' : 'You are facing the Qibla ✓';
    }
    final deg = rel.abs().round();
    if (lang.isBn) return 'কিবলা $deg° ${rel > 0 ? 'ডানে' : 'বামে'}';
    return 'Qibla $deg° ${rel > 0 ? 'right' : 'left'}';
  }
}

/// কম্পাসের ডায়াল। [heading] ও [qibla] দিলে নিজে এঁকে নেয়।
class QiblaDial extends StatelessWidget {
  final double size;
  final double heading; // ফোনের মুখ (ডিগ্রি)
  final double qibla; // কিবলার দিক (ডিগ্রি)
  final bool aligned;

  const QiblaDial({
    super.key,
    required this.size,
    required this.heading,
    required this.qibla,
    this.aligned = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _QiblaDialPainter(
          heading: heading,
          qibla: qibla,
          aligned: aligned,
          dark: AppTheme.isDark,
        ),
      ),
    );
  }
}

class _QiblaDialPainter extends CustomPainter {
  final double heading;
  final double qibla;
  final bool aligned;
  final bool dark;

  _QiblaDialPainter({
    required this.heading,
    required this.qibla,
    required this.aligned,
    required this.dark,
  });

  static double _rad(double deg) => deg * math.pi / 180;

  // ── রঙ (লাইট মোড নমুনা স্ক্রিনশটের মতো, ডার্ক মোডে গাঢ় সংস্করণ) ──
  Color get _outerCenter => dark ? const Color(0xFF1F252A) : const Color(0xFFFFFFFF);
  Color get _outerEdge => dark ? const Color(0xFF171B1F) : const Color(0xFFEAF1FC);
  Color get _outerRing => dark ? const Color(0xFF2E3C4C) : const Color(0xFFDCE8FA);
  Color get _dialCenter => dark ? const Color(0xFF262D33) : const Color(0xFFFFFFFF);
  Color get _dialEdge => dark ? const Color(0xFF1C2227) : const Color(0xFFEEF4FD);
  Color get _dialShadow => dark ? const Color(0x99000000) : const Color(0x55789BDD);
  Color get _tick => dark ? const Color(0xFF7D8781) : const Color(0xFF9AA09A);
  Color get _label => dark ? const Color(0xFFA9B1AC) : const Color(0xFF6F7670);
  Color get _letter => dark ? const Color(0xFFB9C1BC) : const Color(0xFF5E6A5E);
  Color get _north => dark ? const Color(0xFFEF6F55) : const Color(0xFFC4553A);
  Color get _needle => dark ? const Color(0xFFC3D07A) : const Color(0xFFA3B05F);
  Color get _innerRing => dark ? const Color(0xFF34424F) : const Color(0xFFDCE8FA);

  @override
  void paint(Canvas canvas, Size size) {
    final R = size.width / 2;
    canvas.translate(R, R);

    // ১) বাইরের বড় গোল (নরম গ্রেডিয়েন্ট + হালকা বর্ডার)
    final outerRect = Rect.fromCircle(center: Offset.zero, radius: R);
    canvas.drawCircle(
      Offset.zero,
      R * 0.985,
      Paint()
        ..shader = RadialGradient(
          colors: [_outerCenter, _outerCenter, _outerEdge],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(outerRect),
    );
    canvas.drawCircle(
      Offset.zero,
      R * 0.985,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, R * 0.014)
        ..color = _outerRing,
    );

    // ২) মাঝের ডায়াল ডিস্ক (নিচে নরম ছায়া)
    final dialR = R * 0.60;
    canvas.drawCircle(
      Offset(0, R * 0.025),
      dialR,
      Paint()
        ..color = _dialShadow
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, R * 0.07),
    );
    canvas.drawCircle(
      Offset.zero,
      dialR,
      Paint()
        ..shader = RadialGradient(
          colors: [_dialCenter, _dialEdge],
          stops: const [0.55, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: dialR)),
    );

    // ৩) ভেতরের দুটো রিং
    canvas.drawCircle(
      Offset.zero,
      R * 0.385,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = R * 0.05
        ..color = _innerRing.withOpacity(dark ? 0.6 : 0.55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, R * 0.03),
    );
    canvas.drawCircle(
      Offset.zero,
      R * 0.255,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, R * 0.018)
        ..color = _innerRing,
    );

    // ৪) ঘূর্ণায়মান অংশ: টিক, ডিগ্রি, N/E/S/W — heading অনুযায়ী উল্টো ঘোরে
    canvas.save();
    canvas.rotate(-_rad(heading));
    _paintScale(canvas, R, dialR);
    _paintLetters(canvas, R);
    canvas.restore();

    // ৫) কিবলার কাঁটা + মাঝের তারা (কাবার দিকে)
    final theta = _rad(qibla - heading);
    canvas.save();
    canvas.rotate(theta);
    final shaft = Paint()
      ..color = _needle
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2.0, R * 0.022);
    canvas.drawLine(Offset(0, R * 0.17), Offset(0, -R * 0.40), shaft);
    final head = Path()
      ..moveTo(0, -R * 0.47)
      ..lineTo(-R * 0.05, -R * 0.37)
      ..lineTo(R * 0.05, -R * 0.37)
      ..close();
    canvas.drawPath(head, Paint()..color = _needle);
    canvas.restore();

    _paintStar(canvas, R * 0.065, _needle);

    // ৬) কাবার আইকন — কিবলার ডিগ্রির জায়গায়
    final kr = R * 0.155;
    final kc = Offset(math.sin(theta), -math.cos(theta)) * (R * 0.765);
    if (aligned) {
      canvas.drawCircle(
        kc,
        kr * 1.25,
        Paint()
          ..color = const Color(0xFF43A047).withOpacity(0.35)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, kr * 0.35),
      );
    }
    canvas.drawCircle(
      kc.translate(0, kr * 0.12),
      kr,
      Paint()
        ..color = Colors.black.withOpacity(dark ? 0.55 : 0.18)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, kr * 0.22),
    );
    canvas.drawCircle(kc, kr, Paint()..color = dark ? const Color(0xFFF2F2F2) : Colors.white);
    if (aligned) {
      canvas.drawCircle(
        kc,
        kr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2, kr * 0.12)
          ..color = const Color(0xFF43A047),
      );
    }
    _paintKaaba(canvas, kc, kr * 0.62);
  }

  void _paintScale(Canvas canvas, double R, double dialR) {
    final small = Paint()
      ..color = _tick
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.0, R * 0.012);
    final big = Paint()
      ..color = _tick
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.6, R * 0.024);
    final outer = dialR * 0.965;

    for (int deg = 0; deg < 360; deg += 10) {
      final isMajor = deg % 30 == 0;
      final len = isMajor ? R * 0.085 : R * 0.04;
      canvas.save();
      canvas.rotate(_rad(deg.toDouble()));
      canvas.drawLine(Offset(0, -outer), Offset(0, -(outer - len)), isMajor ? big : small);
      canvas.restore();
    }

    // ডিগ্রি লেখা (প্রতি ৩০°)। খুব ছোট সাইজে লেখা অপাঠ্য হয়, তাই বাদ।
    final fs = R * 0.075;
    if (fs < 5.5) return;
    for (int deg = 0; deg < 360; deg += 30) {
      final tp = TextPainter(
        text: TextSpan(
          text: '$deg°',
          style: TextStyle(
            color: _label,
            fontSize: fs,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.rotate(_rad(deg.toDouble()));
      canvas.translate(0, -R * 0.445);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  void _paintLetters(Canvas canvas, double R) {
    const letters = ['N', 'E', 'S', 'W'];
    final fs = math.max(9.0, R * 0.085);
    for (int i = 0; i < 4; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: letters[i],
          style: TextStyle(
            color: i == 0 ? _north : _letter,
            fontSize: fs,
            fontWeight: FontWeight.w800,
            fontFamily: 'Roboto',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.rotate(_rad(i * 90.0));
      canvas.translate(0, -R * 0.80);
      // অক্ষরটা ডায়ালের নিজস্ব দিকেই থাকে (নমুনা স্ক্রিনশটের মতো)
      canvas.rotate(-_rad(i * 90.0));
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  void _paintStar(Canvas canvas, double r, Color color) {
    final p = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r * 0.12, -r * 0.12, r, 0)
      ..quadraticBezierTo(r * 0.12, r * 0.12, 0, r)
      ..quadraticBezierTo(-r * 0.12, r * 0.12, -r, 0)
      ..quadraticBezierTo(-r * 0.12, -r * 0.12, 0, -r)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  /// কালো কাবা ঘর (আইসোমেট্রিক ঘনক + সোনালি বেল্ট)।
  void _paintKaaba(Canvas canvas, Offset c, double s) {
    Offset p(double x, double y) => Offset(c.dx + x * s, c.dy + (y + 0.06) * s);
    const k = 0.87;

    final top = Path()
      ..moveTo(p(0, -1).dx, p(0, -1).dy)
      ..lineTo(p(k, -0.5).dx, p(k, -0.5).dy)
      ..lineTo(p(0, 0).dx, p(0, 0).dy)
      ..lineTo(p(-k, -0.5).dx, p(-k, -0.5).dy)
      ..close();
    final left = Path()
      ..moveTo(p(-k, -0.5).dx, p(-k, -0.5).dy)
      ..lineTo(p(0, 0).dx, p(0, 0).dy)
      ..lineTo(p(0, 1).dx, p(0, 1).dy)
      ..lineTo(p(-k, 0.5).dx, p(-k, 0.5).dy)
      ..close();
    final right = Path()
      ..moveTo(p(0, 0).dx, p(0, 0).dy)
      ..lineTo(p(k, -0.5).dx, p(k, -0.5).dy)
      ..lineTo(p(k, 0.5).dx, p(k, 0.5).dy)
      ..lineTo(p(0, 1).dx, p(0, 1).dy)
      ..close();

    canvas.drawPath(top, Paint()..color = const Color(0xFF3B3B3B));
    canvas.drawPath(left, Paint()..color = const Color(0xFF1B1B1B));
    canvas.drawPath(right, Paint()..color = const Color(0xFF0B0B0B));

    // সোনালি বেল্ট (দুই পাশের মুখে, ওপরের দিকে)
    const f1 = 0.20, f2 = 0.36;
    double lerp(double a, double b, double t) => a + (b - a) * t;
    final gold = Paint()..color = const Color(0xFFD9A520);
    final lb = Path()
      ..moveTo(p(-k, lerp(-0.5, 0.5, f1)).dx, p(-k, lerp(-0.5, 0.5, f1)).dy)
      ..lineTo(p(0, lerp(0, 1, f1)).dx, p(0, lerp(0, 1, f1)).dy)
      ..lineTo(p(0, lerp(0, 1, f2)).dx, p(0, lerp(0, 1, f2)).dy)
      ..lineTo(p(-k, lerp(-0.5, 0.5, f2)).dx, p(-k, lerp(-0.5, 0.5, f2)).dy)
      ..close();
    final rb = Path()
      ..moveTo(p(0, lerp(0, 1, f1)).dx, p(0, lerp(0, 1, f1)).dy)
      ..lineTo(p(k, lerp(-0.5, 0.5, f1)).dx, p(k, lerp(-0.5, 0.5, f1)).dy)
      ..lineTo(p(k, lerp(-0.5, 0.5, f2)).dx, p(k, lerp(-0.5, 0.5, f2)).dy)
      ..lineTo(p(0, lerp(0, 1, f2)).dx, p(0, lerp(0, 1, f2)).dy)
      ..close();
    canvas.drawPath(lb, gold);
    canvas.drawPath(rb, gold);
  }

  @override
  bool shouldRepaint(covariant _QiblaDialPainter old) =>
      old.heading != heading ||
      old.qibla != qibla ||
      old.aligned != aligned ||
      old.dark != dark;
}

/// হোম স্ক্রিনের ছোট "কম্পাস" সেকশন — ক্যাটাগরির নিচে বসে।
/// বাঁয়ে লেখা + "পূর্ণ স্ক্রিনে দেখুন" বাটন, ডানে চলন্ত ছোট কম্পাস।
class QiblaHomeCard extends StatefulWidget {
  final AppLanguage lang;
  final VoidCallback onOpen;

  const QiblaHomeCard({super.key, required this.lang, required this.onOpen});

  @override
  State<QiblaHomeCard> createState() => _QiblaHomeCardState();
}

class _QiblaHomeCardState extends State<QiblaHomeCard> {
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
    // লুকানো ট্যাবে (IndexedStack) থাকলে rebuild বন্ধ — ব্যাটারি বাঁচে
    _c.active = TickerMode.of(context);
    final isBn = widget.lang.isBn;
    final accent = AppTheme.isDark ? const Color(0xFFC3D07A) : const Color(0xFF8A9A45);

    return Material(
      color: AppTheme.cardBg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: widget.onOpen,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.isDark ? AppTheme.divider : const Color(0xFFE4E8C8),
              width: 1.4,
            ),
          ),
          child: LayoutBuilder(builder: (context, box) {
            final dial = math.min(170.0, box.maxWidth * 0.46);
            return Row(
              children: [
                Expanded(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isBn ? 'কম্পাস' : 'Compass',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _c.bearingText(widget.lang),
                          style: TextStyle(color: AppTheme.textPrimary, fontSize: 16),
                        ),
                        const SizedBox(height: 14),
                        OutlinedButton(
                          onPressed: widget.onOpen,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: accent,
                            side: BorderSide(color: accent, width: 1.6),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isBn ? 'পূর্ণ স্ক্রিনে দেখুন' : 'View full screen',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) => QiblaDial(
                    size: dial,
                    heading: _c.heading ?? 0,
                    qibla: _c.qibla,
                    aligned: _c.aligned,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
