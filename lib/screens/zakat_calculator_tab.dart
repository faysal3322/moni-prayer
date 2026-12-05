import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/zakat_helper.dart';
import '../utils/gold_price_service.dart';

/// যাকাত ক্যালকুলেটর — গ্রুপ-ভিত্তিক ডিজাইন
///
/// ধাপ ১: আজকের সোনা-রূপার দাম (বাটন চাপলে বাজুস থেকে আপডেট হয়)
/// ধাপ ২: সম্পদ (+) — নগদ/তরল, স্বর্ণ-রৌপ্য, বিনিয়োগ, পাওনা, ব্যবসায়িক সম্পদ
/// ধাপ ৩: দায় (−) — ব্যক্তিগত দায়, ব্যবসায়িক দায়
/// ধাপ ৪: ফলাফল — নিসাব পূরণ হলো কি না + যাকাতের পরিমাণ
/// নিচে সবসময় স্থির থাকে: নিসাব, নিট সম্পদ ও যাকাত।
class ZakatCalculatorTab extends StatefulWidget {
  final AppLanguage lang;
  const ZakatCalculatorTab({super.key, required this.lang});

  @override
  State<ZakatCalculatorTab> createState() => _ZakatCalculatorTabState();
}

/// একটি ইনপুট ঘর
class _F {
  final String key;
  final String bn;
  final String en;
  final String? hintBn;
  final String? hintEn;
  final bool advanced; // কম ব্যবহৃত — "আরও দেখান" চাপলে দেখা যায়
  const _F(this.key, this.bn, this.en, {this.hintBn, this.hintEn, this.advanced = false});
}

/// ঘরগুলোর একটি গ্রুপ (কার্ড)
class _G {
  final String id;
  final String bn;
  final String en;
  final String subBn;
  final String subEn;
  final IconData icon;
  final Color color;
  final bool liab;
  final String? noteBn;
  final String? noteEn;
  final List<_F> fields;
  const _G({
    required this.id,
    required this.bn,
    required this.en,
    required this.subBn,
    required this.subEn,
    required this.icon,
    required this.color,
    this.liab = false,
    this.noteBn,
    this.noteEn,
    this.fields = const [],
  });
}

/// সোনা বা রূপার একটি আইটেম
class _Metal {
  String karat;
  bool inBhori;
  final TextEditingController weight = TextEditingController();
  final TextEditingController price = TextEditingController();
  _Metal({this.karat = '22', this.inBhori = false});

  double get grams => (double.tryParse(weight.text.trim().replaceAll(',', '')) ?? 0.0) * (inBhori ? _ZakatCalculatorTabState.bhori : 1);
  double get perGram => double.tryParse(price.text.trim().replaceAll(',', '')) ?? 0.0;
  double get value => grams * perGram;

  Map<String, dynamic> toJson() => {'karat': karat, 'inBhori': inBhori, 'weight': weight.text.trim(), 'price': price.text.trim()};

  void dispose() {
    weight.dispose();
    price.dispose();
  }
}

class _ZakatCalculatorTabState extends State<ZakatCalculatorTab> {
  static const double bhori = GoldPriceService.gramsPerBhori;
  static const double goldNisabGrams = 85.0; // ৭.৫ ভরি
  static const double silverNisabGrams = 595.0; // ৫২.৫ ভরি
  static const double zakatRate = 0.025;

  static const _karatBn = {'22': '২২ ক্যারেট', '21': '২১ ক্যারেট', '18': '১৮ ক্যারেট', 'trad': 'সনাতন'};
  static const _karatEn = {'22': '22 Karat', '21': '21 Karat', '18': '18 Karat', 'trad': 'Traditional'};

  // ── সম্পদ ও দায়ের গ্রুপ ──
  static const _green = Color(0xFF2E7D5B);
  static const _red = Color(0xFFD9534F);

  static const List<_G> _assetGroups = [
    _G(
      id: 'cash',
      bn: 'নগদ ও তরল সম্পদ',
      en: 'Cash & Liquid Assets',
      subBn: 'নগদ, ব্যাংক জমা ও আমানত',
      subEn: 'Cash, bank deposits & savings',
      icon: Icons.account_balance_wallet_outlined,
      color: _green,
      fields: [
        _F('cash_hand', 'হাতে নগদ টাকা', 'Cash in hand'),
        _F('bank', 'ব্যাংক একাউন্টে জমাকৃত অর্থ', 'Money in bank accounts',
            hintBn: 'সঞ্চয়, চলতি ও স্যালারি অ্যাকাউন্টসহ', hintEn: 'Savings, current & salary accounts'),
        _F('special_deposit', 'বিশেষ জমা অ্যাকাউন্ট', 'Special deposit accounts',
            hintBn: 'FDR, DPS ইত্যাদি', hintEn: 'FDR, DPS etc.', advanced: true),
        _F('forex', 'বৈদেশিক মুদ্রা', 'Foreign currency', hintBn: 'টাকায় মূল্য লিখুন', hintEn: 'Value in Taka', advanced: true),
        _F('security_deposit', 'কারো কাছে গচ্ছিত আমানত / সিকিউরিটি মানি', 'Deposits / security money held by others', advanced: true),
        _F('samity', 'সমিতিতে সঞ্চিত নগদ অর্থ', 'Savings in cooperative society', advanced: true),
        _F('bank_guarantee', 'ব্যাংক গ্যারান্টি মানি', 'Bank guarantee money', advanced: true),
        _F('insurance', 'বীমায় জমাকৃত প্রিমিয়াম', 'Insurance premium paid', advanced: true),
      ],
    ),
    // স্বর্ণ ও রৌপ্য — বিশেষ কার্ড (id = metals)
    _G(
      id: 'metals',
      bn: 'স্বর্ণ ও রৌপ্য',
      en: 'Gold & Silver',
      subBn: 'ওজন দিন — মূল্য নিজে হিসাব হবে',
      subEn: 'Enter weight — value is calculated',
      icon: Icons.diamond_outlined,
      color: Color(0xFFB8860B),
    ),
    _G(
      id: 'invest',
      bn: 'বিনিয়োগ ও সঞ্চয়',
      en: 'Investments & Savings',
      subBn: 'সঞ্চয়পত্র, ফান্ড, শেয়ার ও ব্যবসায় বিনিয়োগ',
      subEn: 'Certificates, funds, shares & business investment',
      icon: Icons.trending_up,
      color: _green,
      fields: [
        _F('savings_cert', 'বন্ড, ট্রেজারি বিল, সঞ্চয়পত্র', 'Bonds, treasury bills, savings certificates'),
        _F('provident', 'প্রভিডেন্ট ফান্ড', 'Provident fund'),
        _F('shares', 'কোম্পানির শেয়ার', 'Company shares', hintBn: 'বর্তমান বাজারমূল্য', hintEn: 'Current market value'),
        _F('biz_invest', 'ব্যবসায় বিনিয়োগকৃত অর্থ', 'Money invested in business'),
      ],
    ),
    _G(
      id: 'receivable',
      bn: 'পাওনা ও অন্যান্য আয়',
      en: 'Receivables & Other Income',
      subBn: 'অন্যের কাছে পাওনা ও সঞ্চিত আয়',
      subEn: 'Money owed to you & saved income',
      icon: Icons.call_received,
      color: _green,
      fields: [
        _F('owed', 'অন্যের কাছে পাওনা টাকা', 'Money owed to you', hintBn: 'যা ফেরত পাওয়ার আশা আছে', hintEn: 'Which you expect to recover'),
        _F('sold_due', 'বিক্রিত পণ্যের বকেয়া মূল্য', 'Unpaid price of goods sold'),
        _F('rent_income', 'বিভিন্ন উৎসের আয়ের সঞ্চিত অর্থ', 'Saved income from various sources',
            hintBn: 'বাড়ি ভাড়া, গাড়ি ভাড়া ইত্যাদি', hintEn: 'House rent, vehicle rent etc.'),
        _F('other_assets', 'অন্যান্য যাকাতযোগ্য সম্পদ', 'Other zakatable assets', advanced: true),
      ],
    ),
    _G(
      id: 'business',
      bn: 'ব্যবসায়িক সম্পদ (পণ্যদ্রব্য)',
      en: 'Business Assets (Trade Goods)',
      subBn: 'বিক্রির উদ্দেশ্যে কেনা পণ্য, মজুদ ও সম্পত্তি',
      subEn: 'Goods, stock & property bought for resale',
      icon: Icons.work_outline,
      color: _green,
      noteBn: 'জমি, ফ্ল্যাট, গাড়ি ইত্যাদি শুধু তখনই দিন যখন সেগুলো বিক্রির উদ্দেশ্যে কেনা। নিজের বসবাসের বাড়ি বা ব্যবহারের গাড়ি যাকাতযোগ্য নয়।',
      noteEn: 'Enter land, flats or vehicles only if bought for resale. Your own home or personal vehicle is not zakatable.',
      fields: [
        _F('trade_goods', 'সকল ব্যবসার বিক্রয়যোগ্য পণ্য', 'Goods for sale (all businesses)', hintBn: 'কোম্পানির বিক্রয়যোগ্য পণ্যসহ', hintEn: 'Including company goods'),
        _F('raw_material', 'পণ্য তৈরির মজুদ কাঁচামাল', 'Raw material stock'),
        _F('biz_land', 'ব্যবসার উদ্দেশ্যে ক্রয়কৃত জমি, প্লট', 'Land / plots bought for business', advanced: true),
        _F('biz_flat', 'ব্যবসার জন্য ক্রয়কৃত ফ্ল্যাট, বাড়ি', 'Flats / houses bought for business', advanced: true),
        _F('biz_vehicle', 'ব্যবসার গাড়ি', 'Business vehicles (for sale)', advanced: true),
        _F('biz_animal', 'ব্যবসার জন্য ক্রয়কৃত পশু-পাখি', 'Animals / birds bought for business', advanced: true),
      ],
    ),
  ];

  static const List<_G> _liabGroups = [
    _G(
      id: 'personal',
      bn: 'ব্যক্তিগত ও সাংসারিক দায়',
      en: 'Personal & Household Debts',
      subBn: 'যে ঋণ ও বকেয়া মোট সম্পদ থেকে বাদ যাবে',
      subEn: 'Debts deducted from your wealth',
      icon: Icons.error_outline,
      color: _red,
      liab: true,
      fields: [
        _F('household_loan', 'সাংসারিক প্রয়োজনে গৃহীত ঋণ', 'Loans taken for household needs'),
        _F('personal_loan', 'ব্যক্তিগত পর্যায়ের অন্যান্য ঋণ', 'Other personal loans', hintBn: 'ব্যাংক, এনজিও, সমিতি বা ব্যক্তির কাছ থেকে', hintEn: 'Bank, NGO, society or individuals'),
        _F('unpaid_bills', 'পেছনের বকেয়া বাড়ি ভাড়া, ইউটিলিটি বিল, ট্যাক্স', 'Overdue rent, utility bills, taxes'),
        _F('unpaid_salary', 'বকেয়া কর্মচারী বেতন-ভাতা', 'Unpaid employee salary', hintBn: 'যাকাত-বর্ষের ভেতরের', hintEn: 'Within the zakat year'),
        _F('installment', 'কিস্তিতে প্রদেয় ঋণ (এক বছরের অংশ)', 'Installment loans (due within 1 year)',
            hintBn: 'মেয়াদী ঋণের যতটুকু এক বছরে পরিশোধ করতে হবে', hintEn: 'Only the part payable within one year'),
        _F('mahr', 'স্ত্রীর মহর (বকেয়া)', 'Unpaid wife\'s dower (mahr)'),
      ],
    ),
    _G(
      id: 'bizdebt',
      bn: 'ব্যবসায়িক দায়',
      en: 'Business Debts',
      subBn: 'ব্যবসার ঋণ ও দেনা',
      subEn: 'Business loans & payables',
      icon: Icons.store_outlined,
      color: _red,
      liab: true,
      fields: [
        _F('biz_trade_loan', 'ব্যবসায়িক লেনদেনের ঋণ', 'Business transaction debts'),
        _F('biz_dependent_loan', 'ব্যবসার সকল ঋণ যার ওপর সংসার নির্ভরশীল', 'Business loans your household depends on',
            hintBn: 'যে ব্যবসার ওপর নিজের ও সংসারের খরচ নির্ভরশীল', hintEn: 'Business your own and family expenses depend on'),
        _F('dev_loan', 'ডেভেলপমেন্ট ঋণের যাকাতযোগ্য সম্পদ ক্রয়ের অংশ', 'Development loan spent on zakatable assets',
            hintBn: 'ঋণের যে অংশ যাকাতযোগ্য সম্পদ কিনতে খরচ হয়েছে', hintEn: 'Part of loan spent buying zakatable assets', advanced: true),
      ],
    ),
  ];

  // ── অবস্থা ──
  final Map<String, TextEditingController> _c = {};
  final List<_Metal> _gold = [];
  final List<_Metal> _silver = [];
  final _goldNisabC = TextEditingController();
  final _silverNisabC = TextEditingController();
  final Set<String> _expanded = {};

  String _nisabBasis = 'silver'; // 'gold' | 'silver'
  bool _loading = true;

  Map<String, double> _goldPrices = {};
  Map<String, double> _silverPrices = {};
  DateTime? _updatedAt;
  bool _fetching = false;
  String? _fetchError;
  bool _manualPrice = false;

  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    for (final g in [..._assetGroups, ..._liabGroups]) {
      for (final f in g.fields) {
        _c[f.key] = TextEditingController();
      }
    }
    _load();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    for (final c in _c.values) {
      c.dispose();
    }
    for (final m in [..._gold, ..._silver]) {
      m.dispose();
    }
    _goldNisabC.dispose();
    _silverNisabC.dispose();
    super.dispose();
  }

  bool get isBn => widget.lang.isBn;

  // ── লোড/সেভ ──

  Future<void> _load() async {
    final cache = await ZakatHelper.getPriceCache();
    if (cache != null) {
      _goldPrices = _toMap(cache['gold']);
      _silverPrices = _toMap(cache['silver']);
      _updatedAt = DateTime.tryParse(cache['fetchedAt'] as String? ?? '');
    }

    final st = await ZakatHelper.getCalcState();
    if (st != null) {
      final fields = (st['fields'] as Map?) ?? {};
      fields.forEach((k, v) {
        _c[k.toString()]?.text = v.toString();
      });
      for (final j in (st['gold'] as List?) ?? const []) {
        _gold.add(_metalFrom(Map<String, dynamic>.from(j as Map)));
      }
      for (final j in (st['silver'] as List?) ?? const []) {
        _silver.add(_metalFrom(Map<String, dynamic>.from(j as Map)));
      }
      _nisabBasis = st['nisabBasis'] as String? ?? 'silver';
      _goldNisabC.text = st['goldNisab'] as String? ?? '';
      _silverNisabC.text = st['silverNisab'] as String? ?? '';
    } else {
      await _migrateOld();
    }
    if (mounted) setState(() => _loading = false);
  }

  /// আগের সংস্করণে সেভ করা মান নতুন ঘরে তুলে আনে
  Future<void> _migrateOld() async {
    final s = await ZakatHelper.getLastCalculatorInputs();
    void put(String key, dynamic v) {
      final d = (v as num?)?.toDouble() ?? 0.0;
      if (d > 0) _c[key]?.text = _fmtIn(d);
    }

    put('cash_hand', s['cash']);
    put('provident', s['providentFund']);
    put('trade_goods', s['goodsStock']);
    put('owed', s['receivables']);
    put('other_assets', s['otherAssets']);
    put('personal_loan', s['bankLoan']);
    put('household_loan', s['otherLiabilities']);

    final gg = (s['goldGrams'] as num?)?.toDouble() ?? 0.0;
    if (gg > 0) {
      final m = _Metal();
      m.weight.text = _fmtIn(gg);
      m.price.text = _fmtIn(s['goldPricePerGram']);
      _gold.add(m);
    }
    final sg = (s['silverGrams'] as num?)?.toDouble() ?? 0.0;
    if (sg > 0) {
      final m = _Metal();
      m.weight.text = _fmtIn(sg);
      m.price.text = _fmtIn(s['silverPricePerGram']);
      _silver.add(m);
    }
    _nisabBasis = s['nisabBasis'] as String? ?? 'silver';
    _goldNisabC.text = _fmtIn(s['goldNisabPrice']);
    _silverNisabC.text = _fmtIn(s['silverNisabPrice']);
  }

  _Metal _metalFrom(Map<String, dynamic> j) {
    final m = _Metal(karat: j['karat'] as String? ?? '22', inBhori: j['inBhori'] as bool? ?? false);
    m.weight.text = j['weight'] as String? ?? '';
    m.price.text = j['price'] as String? ?? '';
    return m;
  }

  Map<String, double> _toMap(dynamic m) {
    if (m is! Map) return {};
    return m.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save() async {
    await ZakatHelper.saveCalcState({
      'fields': {
        for (final e in _c.entries)
          if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
      },
      'gold': _gold.map((m) => m.toJson()).toList(),
      'silver': _silver.map((m) => m.toJson()).toList(),
      'nisabBasis': _nisabBasis,
      'goldNisab': _goldNisabC.text.trim(),
      'silverNisab': _silverNisabC.text.trim(),
    });
  }

  // ── হেল্পার ──

  double _n(String key) => double.tryParse((_c[key]?.text ?? '').trim().replaceAll(',', '')) ?? 0.0;
  double _numC(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0.0;

  String _fmtIn(dynamic v) {
    final d = (v as num?)?.toDouble() ?? 0.0;
    if (d == 0.0) return '';
    return d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(2);
  }

  String _money(double v) {
    final r = (v * 100).round() / 100;
    final s = r == r.roundToDouble() ? r.toInt().toString() : r.toStringAsFixed(2);
    final parts = s.split('.');
    final digits = parts[0];
    final b = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) b.write(',');
      b.write(digits[i]);
    }
    return parts.length > 1 ? '$b.${parts[1]}' : b.toString();
  }

  String _taka(double v) => '${_money(v)} ${isBn ? 'টাকা' : 'Taka'}';

  void _changed() {
    setState(() {});
    _scheduleSave();
  }

  double _groupTotal(_G g) => g.fields.fold<double>(0, (a, f) => a + _n(f.key));

  // ── দাম আপডেট ──

  Future<void> _updatePrices() async {
    if (_fetching) return;
    setState(() {
      _fetching = true;
      _fetchError = null;
    });
    try {
      final p = await GoldPriceService.fetch();
      _goldPrices = p.gold;
      _silverPrices = p.silver;
      _updatedAt = p.fetchedAt;
      _applyPrices();
      await ZakatHelper.savePriceCache(
        gold: _goldPrices,
        silver: _silverPrices,
        fetchedAt: p.fetchedAt,
        goldKarat: '22',
        silverKarat: '22',
      );
      _scheduleSave();
    } on GoldPriceException catch (e) {
      _fetchError = e.message;
    } catch (_) {
      _fetchError = 'unknown';
    }
    if (mounted) setState(() => _fetching = false);
  }

  /// আইটেমগুলোর দাম ও নিসাবের দাম নতুন আনা দাম দিয়ে ভরে
  void _applyPrices() {
    for (final m in _gold) {
      final v = _goldPrices[m.karat];
      if (v != null) m.price.text = v.toStringAsFixed(2);
    }
    for (final m in _silver) {
      final v = _silverPrices[m.karat];
      if (v != null) m.price.text = v.toStringAsFixed(2);
    }
    final g = _goldPrices['22'] ?? (_goldPrices.isEmpty ? null : _goldPrices.values.first);
    final s = _silverPrices['22'] ?? (_silverPrices.isEmpty ? null : _silverPrices.values.first);
    if (g != null) _goldNisabC.text = g.toStringAsFixed(2);
    if (s != null) _silverNisabC.text = s.toStringAsFixed(2);
  }

  String _errorText() {
    final e = _fetchError ?? '';
    if (e == 'network' || e == 'timeout') {
      return isBn
          ? 'ইন্টারনেট সংযোগ পাওয়া যায়নি। সংযোগ দেখে আবার চেষ্টা করুন, অথবা নিজে দাম লিখুন।'
          : 'No internet connection. Please try again, or enter the price manually.';
    }
    return isBn
        ? 'এই মুহূর্তে বাজুস থেকে দাম আনা যায়নি। নিজে দাম লিখে হিসাব করতে পারেন।'
        : 'Could not fetch prices from BAJUS right now. You can enter the price manually.';
  }

  String _updatedText() {
    final d = _updatedAt;
    if (d == null) return isBn ? 'এখনও দাম আনা হয়নি' : 'Price not updated yet';
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? (isBn ? 'দুপুর/রাত' : 'PM') : (isBn ? 'সকাল' : 'AM');
    final time = isBn ? '$ap $h:$m' : '$h:$m $ap';
    return isBn ? 'সর্বশেষ আপডেট: ${widget.lang.formatDate(d)}, $time' : 'Last updated: ${widget.lang.formatDate(d)}, $time';
  }

  void _resetAll() {
    setState(() {
      for (final c in _c.values) {
        c.clear();
      }
      final old = [..._gold, ..._silver];
      _gold.clear();
      _silver.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final m in old) {
          m.dispose();
        }
      });
    });
    _save();
  }

  void _addMetal(bool gold) {
    final m = _Metal();
    final v = (gold ? _goldPrices : _silverPrices)[m.karat];
    if (v != null) m.price.text = v.toStringAsFixed(2);
    setState(() => (gold ? _gold : _silver).add(m));
    _scheduleSave();
  }

  void _removeMetal(bool gold, _Metal m) {
    setState(() => (gold ? _gold : _silver).remove(m));
    // ফ্রেম শেষ হলে dispose করি, যাতে মুছে ফেলা ঘরের TextField আগে নিজে বন্ধ হতে পারে
    WidgetsBinding.instance.addPostFrameCallback((_) => m.dispose());
    _scheduleSave();
  }

  // ── UI ──

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }

    final goldValue = _gold.fold<double>(0, (a, m) => a + m.value);
    final silverValue = _silver.fold<double>(0, (a, m) => a + m.value);
    final fieldAssets = _assetGroups.fold<double>(0, (a, g) => a + _groupTotal(g));
    final totalAssets = fieldAssets + goldValue + silverValue;
    final totalLiab = _liabGroups.fold<double>(0, (a, g) => a + _groupTotal(g));
    final netAssets = (totalAssets - totalLiab).clamp(0.0, double.infinity);

    final goldNisab = _numC(_goldNisabC) * goldNisabGrams;
    final silverNisab = _numC(_silverNisabC) * silverNisabGrams;
    final nisab = _nisabBasis == 'gold' ? goldNisab : silverNisab;
    final eligible = nisab > 0 && netAssets >= nisab;
    final zakat = eligible ? netAssets * zakatRate : 0.0;

    return Column(children: [
      Expanded(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _intro(),
              const SizedBox(height: 14),
              _stepHeader('১', isBn ? 'আজকের সোনা-রূপার দাম' : 'Today\'s Gold & Silver Price', Icons.price_change_outlined),
              _priceCard(),
              const SizedBox(height: 18),
              _stepHeader('২', isBn ? 'আপনার সম্পদ (+)' : 'Your Assets (+)', Icons.add_circle_outline),
              for (final g in _assetGroups) g.id == 'metals' ? _metalsCard(g, goldValue, silverValue) : _groupCard(g),
              _totalBand(isBn ? 'মোট সম্পদ' : 'Total Assets', totalAssets, AppTheme.gold),
              const SizedBox(height: 18),
              _stepHeader('৩', isBn ? 'আপনার দায় (−)' : 'Your Debts (−)', Icons.remove_circle_outline),
              for (final g in _liabGroups) _groupCard(g),
              _totalBand(isBn ? 'মোট দায়' : 'Total Debts', totalLiab, const Color(0xFFE57373)),
              const SizedBox(height: 18),
              _stepHeader('৪', isBn ? 'ফলাফল' : 'Result', Icons.fact_check_outlined),
              _nisabCard(isBn, netAssets, nisab, goldNisab, silverNisab, eligible),
              const SizedBox(height: 12),
              _resultCard(isBn, netAssets, nisab, eligible, zakat),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _resetAll,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(isBn ? 'সব মুছে নতুন করে শুরু' : 'Clear all & start over'),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(height: 6),
              _nisabBasisCard(isBn),
              const SizedBox(height: 10),
              Text(
                isBn
                    ? 'এই ক্যালকুলেটর শুধু আনুমানিক হিসাব দেয়। নির্দিষ্ট মাসআলার জন্য যোগ্য আলেমের পরামর্শ নিন।'
                    : 'This calculator gives an estimate only. Please consult a qualified scholar for specific rulings.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.4),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      // কীবোর্ড খোলা থাকলে নিচের বার লুকানো থাকে, যাতে লেখার জায়গা না কমে
      if (MediaQuery.of(context).viewInsets.bottom == 0) _bottomBar(isBn, nisab, netAssets, zakat),
    ]);
  }

  Widget _intro() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primary.withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: AppTheme.gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isBn
                  ? 'যে ঘরগুলো আপনার নেই সেগুলো খালি রাখুন। ওপর থেকে নিচে ধাপে ধাপে পূরণ করলেই যাকাতের হিসাব নিজে নিজে হয়ে যাবে।'
                  : 'Leave blank anything you don\'t have. Fill the steps from top to bottom and your zakat is calculated automatically.',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepHeader(String n, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: const Color(0xFFE0662B),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: Colors.white,
              child: Text(widget.lang.isBn ? n : _enDigit(n), style: const TextStyle(color: Color(0xFFE0662B), fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))),
            Icon(icon, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  String _enDigit(String bn) {
    const m = {'১': '1', '২': '2', '৩': '3', '৪': '4'};
    return m[bn] ?? bn;
  }

  BoxDecoration _cardDeco() => BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.25), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      );

  // ── দামের কার্ড ──

  Widget _priceCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _fetching ? null : _updatePrices,
              icon: _fetching
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.sync),
              label: Text(
                _fetching ? (isBn ? 'দাম আনা হচ্ছে…' : 'Fetching…') : (isBn ? 'আজকের দাম আপডেট করুন' : 'Update today\'s price'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, size: 15, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(_updatedText(), style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5))),
            ],
          ),
          if (_fetchError != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTheme.missed.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Text(_errorText(), style: TextStyle(color: AppTheme.textPrimary, fontSize: 12.5, height: 1.4)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _priceTile(isBn ? 'সোনা ২২ ক্যারেট (প্রতি গ্রাম)' : 'Gold 22K / gram', _numC(_goldNisabC))),
              const SizedBox(width: 10),
              Expanded(child: _priceTile(isBn ? 'রূপা ২২ ক্যারেট (প্রতি গ্রাম)' : 'Silver 22K / gram', _numC(_silverNisabC))),
            ],
          ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => setState(() => _manualPrice = !_manualPrice),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(_manualPrice ? Icons.expand_less : Icons.edit_outlined, size: 18, color: AppTheme.gold),
                  const SizedBox(width: 6),
                  Text(isBn ? 'দাম নিজে লিখতে চান?' : 'Enter price manually', style: TextStyle(color: AppTheme.gold, fontSize: 13)),
                ],
              ),
            ),
          ),
          if (_manualPrice)
            Row(
              children: [
                Expanded(child: _smallField(_goldNisabC, isBn ? 'সোনা — টাকা/গ্রাম' : 'Gold — Taka/gram')),
                const SizedBox(width: 10),
                Expanded(child: _smallField(_silverNisabC, isBn ? 'রূপা — টাকা/গ্রাম' : 'Silver — Taka/gram')),
              ],
            ),
          Text(
            isBn
                ? 'এই দাম দিয়ে নিসাব ঠিক হয়। প্রতিটি সোনা/রূপার আইটেমের দাম নিচে আলাদাভাবে ক্যারেট অনুযায়ী বসে।'
                : 'These prices set the nisab. Each gold/silver item below gets its own price by karat.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.4),
          ),
          const SizedBox(height: 4),
          Text(
            isBn ? 'সূত্র: বাংলাদেশ জুয়েলার্স সমিতি (বাজুস) — bajus.org' : 'Source: Bangladesh Jewellers Association (BAJUS) — bajus.org',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _priceTile(String label, double v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5)),
          const SizedBox(height: 3),
          Text(v > 0 ? '৳ ${_money(v)}' : '—', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _smallField(TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: TextStyle(color: AppTheme.textPrimary),
      onChanged: (_) => _changed(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
        filled: true,
        fillColor: AppTheme.background,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  // ── গ্রুপ কার্ড (নগদ, বিনিয়োগ, পাওনা, ব্যবসা, দায়) ──

  Widget _groupHeader(_G g, {double? total}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: g.color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(g.icon, color: g.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isBn ? g.bn : g.en, style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 2),
                Text(isBn ? g.subBn : g.subEn, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5, height: 1.3)),
              ],
            ),
          ),
          if (total != null && total > 0)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(_money(total), style: TextStyle(color: g.color, fontWeight: FontWeight.bold, fontSize: 14)),
            ),
        ],
      ),
    );
  }

  Widget _groupCard(_G g) {
    final hasAdv = g.fields.any((f) => f.advanced);
    final open = _expanded.contains(g.id);
    final shown = g.fields.where((f) => !f.advanced || open || _n(f.key) > 0).toList();
    final hiddenCount = g.fields.where((f) => f.advanced && !(open || _n(f.key) > 0)).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _groupHeader(g, total: _groupTotal(g)),
            Divider(height: 1, color: AppTheme.divider),
            if ((isBn ? g.noteBn : g.noteEn) != null)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.gold.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: AppTheme.gold),
                    const SizedBox(width: 8),
                    Expanded(child: Text(isBn ? g.noteBn! : g.noteEn!, style: TextStyle(color: AppTheme.textPrimary, fontSize: 12, height: 1.4))),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final f in shown) _field(f, g)],
              ),
            ),
            if (hasAdv)
              Center(
                child: TextButton.icon(
                  onPressed: () => setState(() => open ? _expanded.remove(g.id) : _expanded.add(g.id)),
                  icon: Icon(open ? Icons.expand_less : Icons.expand_more, size: 20),
                  label: Text(
                    open
                        ? (isBn ? 'কম দেখান' : 'Show less')
                        : (isBn ? 'আরও $hiddenCount টি ঘর দেখান' : 'Show $hiddenCount more'),
                  ),
                  style: TextButton.styleFrom(foregroundColor: g.color),
                ),
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  /// একটি সারি: বাম পাশে ক্যাটেগরির নাম, ডান পাশে টাকার অংক লেখার ঘর
  Widget _field(_F f, _G g) {
    final hint = isBn ? f.hintBn : f.hintEn;
    final c = _c[f.key]!;
    final hasValue = c.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
        decoration: BoxDecoration(
          color: hasValue ? g.color.withOpacity(0.06) : AppTheme.background.withOpacity(0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: hasValue ? g.color.withOpacity(0.45) : AppTheme.divider, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // বাম পাশ — ক্যাটেগরির নাম (বড় লেখা)
            Expanded(
              flex: 11,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isBn ? f.bn : f.en,
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600, height: 1.25),
                    ),
                    if (hint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(hint, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5, height: 1.2)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // ডান পাশ — টাকার অংক
            Expanded(
              flex: 9,
              child: TextField(
                controller: c,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.right,
                onChanged: (_) => _changed(),
                style: TextStyle(color: g.color, fontSize: 18, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '0.00',
                  hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.55), fontWeight: FontWeight.normal, fontSize: 17),
                  suffixText: ' ৳',
                  suffixStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 16, fontWeight: FontWeight.normal),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillField(TextEditingController c, String hint, {String suffix = '৳', Color? accent, VoidCallback? onChanged}) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) {
        _changed();
        if (onChanged != null) onChanged();
      },
      style: TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7), fontWeight: FontWeight.normal),
        suffixText: suffix,
        suffixStyle: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: AppTheme.divider, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: accent ?? AppTheme.primary, width: 1.6),
        ),
      ),
    );
  }

  // ── স্বর্ণ ও রৌপ্য কার্ড ──

  Widget _metalsCard(_G g, double goldValue, double silverValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _groupHeader(g, total: goldValue + silverValue),
            Divider(height: 1, color: AppTheme.divider),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metalSection(true, isBn ? 'স্বর্ণের বিবরণ' : 'Gold details', _gold),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: AppTheme.divider),
                  const SizedBox(height: 14),
                  _metalSection(false, isBn ? 'রৌপ্যের বিবরণ' : 'Silver details', _silver),
                  const SizedBox(height: 8),
                  Text(
                    isBn ? '(১ ভরি = ১১.৬৬৪ গ্রাম)' : '(1 bhori = 11.664 g)',
                    style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.85), fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metalSection(bool gold, String title, List<_Metal> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: AppTheme.textPrimary, fontSize: 15, fontWeight: FontWeight.w600))),
            OutlinedButton.icon(
              onPressed: () => _addMetal(gold),
              icon: const Icon(Icons.add, size: 18),
              label: Text(gold ? (isBn ? 'স্বর্ণ যোগ করুন' : 'Add gold') : (isBn ? 'রৌপ্য যোগ করুন' : 'Add silver')),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                side: BorderSide(color: AppTheme.divider),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                gold ? (isBn ? 'কোনো স্বর্ণের আইটেম যোগ করা হয়নি।' : 'No gold item added.') : (isBn ? 'কোনো রৌপ্যের আইটেম যোগ করা হয়নি।' : 'No silver item added.'),
                style: TextStyle(color: AppTheme.textSecondary, fontStyle: FontStyle.italic, fontSize: 13),
              ),
            ),
          )
        else
          for (var i = 0; i < items.length; i++) _metalItem(gold, items[i], i + 1),
      ],
    );
  }

  Widget _metalItem(bool gold, _Metal m, int no) {
    final labels = isBn ? _karatBn : _karatEn;
    final prices = gold ? _goldPrices : _silverPrices;
    final unit = m.inBhori ? (isBn ? 'ভরি' : 'bhori') : (isBn ? 'গ্রাম' : 'g');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${widget.lang.toLocalNum(no)}.', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: m.karat,
                    isDense: true,
                    isExpanded: true,
                    items: labels.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        m.karat = v;
                        final p = prices[v];
                        if (p != null) m.price.text = p.toStringAsFixed(2);
                      });
                      _scheduleSave();
                    },
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _removeMetal(gold, m),
                icon: Icon(Icons.delete_outline, color: _red, size: 22),
                visualDensity: VisualDensity.compact,
                tooltip: isBn ? 'মুছুন' : 'Remove',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(flex: 5, child: _pillField(m.weight, isBn ? 'ওজন' : 'Weight', suffix: unit)),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(visualDensity: VisualDensity.compact),
                  segments: [
                    ButtonSegment(value: false, label: Text(isBn ? 'গ্রাম' : 'Gram')),
                    ButtonSegment(value: true, label: Text(isBn ? 'ভরি' : 'Bhori')),
                  ],
                  selected: {m.inBhori},
                  onSelectionChanged: (s) {
                    final g = m.grams;
                    setState(() {
                      m.inBhori = s.first;
                      m.weight.text = g == 0 ? '' : _fmtIn(m.inBhori ? g / bhori : g);
                    });
                    _scheduleSave();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _pillField(m.price, isBn ? 'দাম (প্রতি গ্রাম)' : 'Price per gram'),
          const SizedBox(height: 8),
          if (m.perGram <= 0)
            Text(
              isBn ? '⚠️ ওপরে "আজকের দাম আপডেট করুন" চাপুন, অথবা এখানে দাম লিখুন' : '⚠️ Tap "Update today\'s price" above, or type the price here',
              style: TextStyle(color: AppTheme.pendingText, fontSize: 12),
            )
          else
            Text(
              isBn ? 'এই আইটেমের মূল্য = ${_taka(m.value)}' : 'Value of this item = ${_taka(m.value)}',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }

  Widget _totalBand(String label, double v, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 15)),
          Flexible(
            child: Text(_taka(v), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }

  /// স্ক্রিনের নিচে স্থির তিন সারি: নিসাব, নিট সম্পদ, যাকাত (ওপরের অংশ স্ক্রল করলেও নড়ে না)
  Widget _bottomBar(bool isBn, double nisab, double net, double zakat) {
    Widget row(Color bg, String label, String value, {bool star = false, VoidCallback? onTap, bool bold = false}) {
      return Material(
        color: bg,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              children: [
                Flexible(
                  child: Text(label, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: bold ? FontWeight.bold : FontWeight.w500)),
                ),
                if (star) const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(Icons.star, color: Colors.white, size: 14),
                ),
                const Spacer(),
                Text(value, style: TextStyle(color: Colors.white, fontSize: bold ? 19 : 17, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(const Color(0xFF3F5B4D), isBn ? 'যাকাতের নিসাব' : 'Zakat Nisab', nisab > 0 ? _money(nisab) : '0.0',
                star: true,
                onTap: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text(isBn ? 'নিসাব কী?' : 'What is Nisab?'),
                        content: Text(isBn
                            ? 'নিসাব হলো যাকাত ফরজ হওয়ার ন্যূনতম সম্পদের সীমা। আপনার নিট সম্পদ এর সমান বা বেশি হলে যাকাত দিতে হবে।\n\nবর্তমান ভিত্তি: ${_nisabBasis == 'gold' ? 'সোনা (৮৫ গ্রাম)' : 'রূপা (৫৯৫ গ্রাম)'}'
                            : 'Nisab is the minimum wealth at which zakat becomes obligatory. If your net wealth reaches it, zakat is due.\n\nCurrent basis: ${_nisabBasis == 'gold' ? 'Gold (85 g)' : 'Silver (595 g)'}'),
                        actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(isBn ? 'ঠিক আছে' : 'OK'))],
                      ),
                    )),
            row(const Color(0xFF2D4439), isBn ? 'মোট সম্পদ (দেনা বাদে)' : 'Net Wealth (after debts)', _money(net)),
            row(const Color(0xFF263A31), isBn ? 'যাকাত' : 'Zakat', _money(zakat), bold: true),
          ],
        ),
      ),
    );
  }

  Widget _nisabCard(bool isBn, double net, double nisab, double goldNisab, double silverNisab, bool eligible) {
    final progress = nisab > 0 ? (net / nisab).clamp(0.0, 1.0) : 0.0;
    final pct = nisab > 0 ? (net / nisab * 100) : 0.0;
    final color = eligible ? AppTheme.completed : AppTheme.pendingText;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag_outlined, color: AppTheme.gold, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(isBn ? 'নিসাব (যাকাত ফরজ হওয়ার সীমা)' : 'Nisab (minimum threshold)', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
                child: Text(
                  nisab <= 0
                      ? (isBn ? 'দাম নেই' : 'No price')
                      : eligible
                          ? (isBn ? 'নিসাব পূর্ণ ✓' : 'Above nisab ✓')
                          : (isBn ? 'নিসাবের নিচে' : 'Below nisab'),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppTheme.divider,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isBn ? 'নিসাবের দিকে অগ্রগতি: ${pct.toStringAsFixed(1)}%' : 'Progress to nisab: ${pct.toStringAsFixed(1)}%',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _nisabTile(isBn ? 'আপনার নিট সম্পদ' : 'Your net wealth', net)),
              const SizedBox(width: 10),
              Expanded(
                child: _nisabTile(
                  _nisabBasis == 'gold' ? (isBn ? 'সোনার নিসাব (৮৫ গ্রাম)' : 'Gold nisab (85 g)') : (isBn ? 'রূপার নিসাব (৫৯৫ গ্রাম)' : 'Silver nisab (595 g)'),
                  nisab,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nisabTile(String label, double v) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppTheme.background, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5)),
          const SizedBox(height: 3),
          Text(v > 0 ? '৳ ${_money(v)}' : '—', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _resultCard(bool isBn, double net, double nisab, bool eligible, double zakat) {
    String msg;
    IconData icon;
    if (nisab <= 0) {
      msg = isBn ? 'নিসাব বের করতে ওপরের ১ নম্বর ধাপে "আজকের দাম আপডেট করুন" চাপুন।' : 'Tap "Update today\'s price" in step 1 to work out the nisab.';
      icon = Icons.info_outline;
    } else if (!eligible) {
      msg = isBn ? 'আপনার নিট সম্পদ নিসাবের কম, তাই এখন আপনার ওপর যাকাত ফরজ নয়।' : 'Your net wealth is below the nisab, so zakat is not obligatory on you now.';
      icon = Icons.check_circle_outline;
    } else {
      msg = isBn ? 'আপনার নিট সম্পদ ${_taka(net)} এর ২.৫% যাকাত দিতে হবে।' : '2.5% of your net wealth (${_taka(net)}) is due as zakat.';
      icon = Icons.volunteer_activism;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 28),
          const SizedBox(height: 8),
          Text(isBn ? 'আপনার প্রদেয় যাকাত' : 'Your Zakat Due', style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(_taka(zakat), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _nisabBasisCard(bool isBn) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isBn ? 'নিসাব কিসের ভিত্তিতে ধরবেন?' : 'Nisab based on?', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Text(
            isBn
                ? 'সাধারণত রূপার নিসাব ধরা হয়, কারণ এতে বেশি মানুষের ওপর যাকাত আসে ও গরিবদের উপকার হয়। সোনার নিসাব (৮৫ গ্রাম = ৭.৫ ভরি) চাইলে সেটাও বেছে নিতে পারেন। নিশ্চিত না হলে রূপা রাখুন।'
                : 'Silver nisab is commonly used as it benefits the poor more. You may choose gold nisab (85 g = 7.5 bhori) instead. If unsure, keep silver.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5, height: 1.45),
          ),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'silver', label: Text(isBn ? 'রূপা (৫৯৫ গ্রাম)' : 'Silver (595 g)')),
              ButtonSegment(value: 'gold', label: Text(isBn ? 'সোনা (৮৫ গ্রাম)' : 'Gold (85 g)')),
            ],
            selected: {_nisabBasis},
            onSelectionChanged: (s) {
              setState(() => _nisabBasis = s.first);
              _scheduleSave();
            },
          ),
        ],
      ),
    );
  }
}
