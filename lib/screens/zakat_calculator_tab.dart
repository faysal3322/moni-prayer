import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/zakat_helper.dart';
import '../utils/gold_price_service.dart';

/// যাকাত ক্যালকুলেটর (সহজ ধাপ-ভিত্তিক ডিজাইন)
///
/// ধাপ ১: আজকের সোনা-রূপার দাম (বাটন চাপলে বাজুস থেকে আপডেট হয়)
/// ধাপ ২: আপনার সম্পদ (সোনা/রূপা শুধু পরিমাণ দিন — দাম অটো বসে)
/// ধাপ ৩: আপনার দেনা
/// ধাপ ৪: ফলাফল — নিসাব পূরণ হলো কি না + যাকাতের পরিমাণ
///
/// নেট শুধু ব্যবহারকারী "দাম আপডেট" বাটন চাপলেই ব্যবহার হয়, তাই ব্যাটারি/ডেটা
/// খরচ হয় না। সর্বশেষ আনা দাম ও তারিখ ফোনে সংরক্ষিত থাকে।
class ZakatCalculatorTab extends StatefulWidget {
  final AppLanguage lang;
  const ZakatCalculatorTab({super.key, required this.lang});

  @override
  State<ZakatCalculatorTab> createState() => _ZakatCalculatorTabState();
}

class _ZakatCalculatorTabState extends State<ZakatCalculatorTab> {
  final _goldWeightC = TextEditingController();
  final _goldPriceC = TextEditingController();
  final _silverWeightC = TextEditingController();
  final _silverPriceC = TextEditingController();
  final _cashC = TextEditingController();
  final _providentC = TextEditingController();
  final _goodsC = TextEditingController();
  final _receivableC = TextEditingController();
  final _otherAssetsC = TextEditingController();
  final _bankLoanC = TextEditingController();
  final _otherLiabC = TextEditingController();

  String _nisabBasis = 'silver'; // 'gold' | 'silver'
  bool _loading = true;

  // স্বয়ংক্রিয় দাম
  Map<String, double> _goldPrices = {};
  Map<String, double> _silverPrices = {};
  String _goldKarat = '22';
  String _silverKarat = '22';
  DateTime? _updatedAt;
  bool _fetching = false;
  String? _fetchError;
  bool _manualPrice = false; // দাম নিজে বদলানোর অংশ খোলা কি না

  // ওজনের একক
  bool _goldInBhori = false;
  bool _silverInBhori = false;

  Timer? _saveTimer;

  static const double goldNisabGrams = 85.0; // ৭.৫ ভরি
  static const double silverNisabGrams = 595.0; // ৫২.৫ ভরি
  static const double zakatRate = 0.025;
  static const double bhori = GoldPriceService.gramsPerBhori;

  static const _karatLabelsBn = {'22': '২২ ক্যারেট', '21': '২১ ক্যারেট', '18': '১৮ ক্যারেট', 'trad': 'সনাতন'};
  static const _karatLabelsEn = {'22': '22 Karat', '21': '21 Karat', '18': '18 Karat', 'trad': 'Traditional'};

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> get _all => [
        _goldWeightC, _goldPriceC, _silverWeightC, _silverPriceC, _cashC,
        _providentC, _goodsC, _receivableC, _otherAssetsC, _bankLoanC, _otherLiabC,
      ];

  // ── লোড/সেভ ──

  Future<void> _loadSaved() async {
    final s = await ZakatHelper.getLastCalculatorInputs();
    _cashC.text = _fmtIn(s['cash']);
    _goldWeightC.text = _fmtIn(s['goldGrams']);
    _goldPriceC.text = _fmtIn(s['goldPricePerGram']);
    _silverWeightC.text = _fmtIn(s['silverGrams']);
    _silverPriceC.text = _fmtIn(s['silverPricePerGram']);
    _providentC.text = _fmtIn(s['providentFund']);
    _goodsC.text = _fmtIn(s['goodsStock']);
    _receivableC.text = _fmtIn(s['receivables']);
    _otherAssetsC.text = _fmtIn(s['otherAssets']);
    _bankLoanC.text = _fmtIn(s['bankLoan']);
    _otherLiabC.text = _fmtIn(s['otherLiabilities']);
    _nisabBasis = s['nisabBasis'] as String? ?? 'silver';

    final cache = await ZakatHelper.getPriceCache();
    if (cache != null) {
      _goldPrices = _toMap(cache['gold']);
      _silverPrices = _toMap(cache['silver']);
      _goldKarat = cache['goldKarat'] as String? ?? '22';
      _silverKarat = cache['silverKarat'] as String? ?? '22';
      _updatedAt = DateTime.tryParse(cache['fetchedAt'] as String? ?? '');
    }
    if (mounted) setState(() => _loading = false);
  }

  Map<String, double> _toMap(dynamic m) {
    if (m is! Map) return {};
    return m.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _saveInputs);
  }

  Future<void> _saveInputs() async {
    final gp = _num(_goldPriceC);
    final sp = _num(_silverPriceC);
    await ZakatHelper.saveCalculatorInputs(
      cash: _num(_cashC),
      goldGrams: _goldGrams,
      goldPricePerGram: gp,
      silverGrams: _silverGrams,
      silverPricePerGram: sp,
      liabilities: _num(_bankLoanC) + _num(_otherLiabC),
      nisabBasis: _nisabBasis,
      silverNisabPrice: sp,
      goldNisabPrice: gp,
      providentFund: _num(_providentC),
      goodsStock: _num(_goodsC),
      receivables: _num(_receivableC),
      otherAssets: _num(_otherAssetsC),
      bankLoan: _num(_bankLoanC),
      otherLiabilities: _num(_otherLiabC),
    );
  }

  // ── হেল্পার ──

  double _num(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0.0;
  double get _goldGrams => _num(_goldWeightC) * (_goldInBhori ? bhori : 1);
  double get _silverGrams => _num(_silverWeightC) * (_silverInBhori ? bhori : 1);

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

  String _taka(double v) => '${_money(v)} ${widget.lang.isBn ? 'টাকা' : 'Taka'}';

  void _changed() {
    setState(() {});
    _scheduleSave();
  }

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
      if (!_goldPrices.containsKey(_goldKarat) && _goldPrices.isNotEmpty) {
        _goldKarat = _goldPrices.containsKey('22') ? '22' : _goldPrices.keys.first;
      }
      if (!_silverPrices.containsKey(_silverKarat) && _silverPrices.isNotEmpty) {
        _silverKarat = _silverPrices.containsKey('22') ? '22' : _silverPrices.keys.first;
      }
      _applyPrices();
      await ZakatHelper.savePriceCache(
        gold: _goldPrices,
        silver: _silverPrices,
        fetchedAt: p.fetchedAt,
        goldKarat: _goldKarat,
        silverKarat: _silverKarat,
      );
      _scheduleSave();
    } on GoldPriceException catch (e) {
      _fetchError = e.message;
    } catch (_) {
      _fetchError = 'unknown';
    }
    if (mounted) setState(() => _fetching = false);
  }

  void _applyPrices() {
    final g = _goldPrices[_goldKarat];
    final s = _silverPrices[_silverKarat];
    if (g != null) _goldPriceC.text = g.toStringAsFixed(2);
    if (s != null) _silverPriceC.text = s.toStringAsFixed(2);
  }

  String _errorText(bool isBn) {
    final e = _fetchError ?? '';
    if (e == 'network' || e == 'timeout') {
      return isBn
          ? 'ইন্টারনেট সংযোগ পাওয়া যায়নি। সংযোগ দেখে আবার চেষ্টা করুন, অথবা নিচে নিজে দাম লিখুন।'
          : 'No internet connection. Please try again, or enter the price manually below.';
    }
    return isBn
        ? 'এই মুহূর্তে বাজুস থেকে দাম আনা যায়নি। নিচে নিজে দাম লিখে হিসাব করতে পারেন।'
        : 'Could not fetch prices from BAJUS right now. You can enter the price manually below.';
  }

  String _updatedText(bool isBn) {
    final d = _updatedAt;
    if (d == null) {
      return isBn ? 'এখনও দাম আনা হয়নি' : 'Price not updated yet';
    }
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final ap = d.hour >= 12 ? (isBn ? 'দুপুর/রাত' : 'PM') : (isBn ? 'সকাল' : 'AM');
    final time = isBn ? '$ap $h:$m' : '$h:$m $ap';
    return isBn
        ? 'সর্বশেষ আপডেট: ${widget.lang.formatDate(d)}, $time'
        : 'Last updated: ${widget.lang.formatDate(d)}, $time';
  }

  void _resetAll() {
    setState(() {
      for (final c in [_cashC, _goldWeightC, _silverWeightC, _providentC, _goodsC, _receivableC, _otherAssetsC, _bankLoanC, _otherLiabC]) {
        c.clear();
      }
    });
    _saveInputs();
  }

  // ── UI ──

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }

    final goldPrice = _num(_goldPriceC);
    final silverPrice = _num(_silverPriceC);
    final goldValue = _goldGrams * goldPrice;
    final silverValue = _silverGrams * silverPrice;

    final totalAssets = goldValue + silverValue + _num(_cashC) + _num(_providentC) + _num(_goodsC) + _num(_receivableC) + _num(_otherAssetsC);
    final totalLiab = _num(_bankLoanC) + _num(_otherLiabC);
    final netAssets = (totalAssets - totalLiab).clamp(0.0, double.infinity);

    final goldNisab = goldPrice * goldNisabGrams;
    final silverNisab = silverPrice * silverNisabGrams;
    final nisab = _nisabBasis == 'gold' ? goldNisab : silverNisab;
    final eligible = nisab > 0 && netAssets >= nisab;
    final zakat = eligible ? netAssets * zakatRate : 0.0;

    return Column(children: [
      Expanded(child: SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _intro(isBn),
          const SizedBox(height: 14),
          _stepHeader('১', isBn ? 'আজকের সোনা-রূপার দাম' : 'Today\'s Gold & Silver Price', Icons.price_change_outlined),
          _priceCard(isBn),
          const SizedBox(height: 18),
          _stepHeader('২', isBn ? 'আপনার সম্পদ' : 'Your Wealth', Icons.account_balance_wallet_outlined),
          _moneyField(_cashC, isBn ? 'নগদ টাকা ও ব্যাংকে জমা' : 'Cash & bank deposit', Icons.payments_outlined,
              hint: isBn ? 'হাতে ও ব্যাংকে মোট কত টাকা আছে' : null),
          _metalField(
            controller: _goldWeightC,
            title: isBn ? 'সোনা (গহনা, বার ইত্যাদি)' : 'Gold (jewellery, bars etc.)',
            icon: Icons.diamond_outlined,
            inBhori: _goldInBhori,
            onUnit: (v) => setState(() {
              final g = _goldGrams;
              _goldInBhori = v;
              _goldWeightC.text = g == 0 ? '' : _fmtIn(v ? g / bhori : g);
              _scheduleSave();
            }),
            value: goldValue,
            price: goldPrice,
            isBn: isBn,
          ),
          _metalField(
            controller: _silverWeightC,
            title: isBn ? 'রূপা' : 'Silver',
            icon: Icons.circle_outlined,
            inBhori: _silverInBhori,
            onUnit: (v) => setState(() {
              final g = _silverGrams;
              _silverInBhori = v;
              _silverWeightC.text = g == 0 ? '' : _fmtIn(v ? g / bhori : g);
              _scheduleSave();
            }),
            value: silverValue,
            price: silverPrice,
            isBn: isBn,
          ),
          _moneyField(_providentC, isBn ? 'প্রভিডেন্ট ফান্ড, শেয়ার, বন্ড, বীমা, সঞ্চয়পত্র' : 'Provident fund, shares, bonds, insurance, savings certificates', Icons.savings_outlined),
          _moneyField(_goodsC, isBn ? 'ব্যবসার পণ্য বা মালামাল (বিক্রয়মূল্য)' : 'Business goods / stock', Icons.inventory_2_outlined),
          _moneyField(_receivableC, isBn ? 'পাওনা, ধার দেওয়া টাকা, অগ্রিম' : 'Money owed to you, loans given, advances', Icons.call_received),
          _moneyField(_otherAssetsC, isBn ? 'অন্যান্য যাকাতযোগ্য সম্পদ' : 'Other zakatable assets', Icons.more_horiz),
          _totalBand(isBn ? 'মোট সম্পদ' : 'Total Assets', totalAssets, AppTheme.gold),
          const SizedBox(height: 18),
          _stepHeader('৩', isBn ? 'আপনার দেনা' : 'Your Debts', Icons.money_off_csred_outlined),
          _moneyField(_bankLoanC, isBn ? 'ব্যাংক / এনজিও / সমিতির ঋণ' : 'Bank / NGO loan', Icons.account_balance_outlined,
              hint: isBn ? 'যে টাকা এখনই পরিশোধ করতে হবে' : null),
          _moneyField(_otherLiabC, isBn ? 'অন্যান্য দেনা (ধার, বকেয়া বিল)' : 'Other debts (borrowed, unpaid bills)', Icons.receipt_long_outlined),
          _totalBand(isBn ? 'মোট দেনা' : 'Total Debts', totalLiab, const Color(0xFFE57373)),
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
      ))),
      // কীবোর্ড খোলা থাকলে নিচের বার লুকানো থাকে, যাতে লেখার জায়গা না কমে
      if (MediaQuery.of(context).viewInsets.bottom == 0)
        _bottomBar(isBn, nisab, netAssets, zakat),
    ]);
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

  Widget _intro(bool isBn) {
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
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withOpacity(0.35), width: 1.2),
      );

  Widget _priceCard(bool isBn) {
    final labels = isBn ? _karatLabelsBn : _karatLabelsEn;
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
                _fetching
                    ? (isBn ? 'দাম আনা হচ্ছে…' : 'Fetching…')
                    : (isBn ? 'আজকের দাম আপডেট করুন' : 'Update today\'s price'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, size: 15, color: AppTheme.textSecondary),
              const SizedBox(width: 6),
              Expanded(child: Text(_updatedText(isBn), style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5))),
            ],
          ),
          if (_fetchError != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.missed.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_errorText(isBn), style: TextStyle(color: AppTheme.textPrimary, fontSize: 12.5, height: 1.4)),
            ),
          ],
          if (_goldPrices.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(isBn ? 'সোনার ধরন' : 'Gold type', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _goldPrices.keys.map((k) => ChoiceChip(
                    label: Text(labels[k] ?? k),
                    selected: _goldKarat == k,
                    selectedColor: AppTheme.primary.withOpacity(0.35),
                    onSelected: (_) {
                      setState(() {
                        _goldKarat = k;
                        _applyPrices();
                      });
                      _persistKarat();
                      _scheduleSave();
                    },
                  )).toList(),
            ),
          ],
          if (_silverPrices.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(isBn ? 'রূপার ধরন' : 'Silver type', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: _silverPrices.keys.map((k) => ChoiceChip(
                    label: Text(labels[k] ?? k),
                    selected: _silverKarat == k,
                    selectedColor: AppTheme.primary.withOpacity(0.35),
                    onSelected: (_) {
                      setState(() {
                        _silverKarat = k;
                        _applyPrices();
                      });
                      _persistKarat();
                      _scheduleSave();
                    },
                  )).toList(),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _priceTile(isBn ? 'সোনা (প্রতি গ্রাম)' : 'Gold / gram', _num(_goldPriceC))),
              const SizedBox(width: 10),
              Expanded(child: _priceTile(isBn ? 'রূপা (প্রতি গ্রাম)' : 'Silver / gram', _num(_silverPriceC))),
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
                Expanded(child: _smallField(_goldPriceC, isBn ? 'সোনা — টাকা/গ্রাম' : 'Gold — Taka/gram')),
                const SizedBox(width: 10),
                Expanded(child: _smallField(_silverPriceC, isBn ? 'রূপা — টাকা/গ্রাম' : 'Silver — Taka/gram')),
              ],
            ),
          Text(
            isBn ? 'সূত্র: বাংলাদেশ জুয়েলার্স সমিতি (বাজুস) — bajus.org' : 'Source: Bangladesh Jewellers Association (BAJUS) — bajus.org',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _persistKarat() async {
    if (_updatedAt == null) return;
    await ZakatHelper.savePriceCache(
      gold: _goldPrices,
      silver: _silverPrices,
      fetchedAt: _updatedAt!,
      goldKarat: _goldKarat,
      silverKarat: _silverKarat,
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

  /// সাধারণ টাকার ঘর: আইকন + লেবেল (বামে), ইনপুট (ডানে)
  Widget _moneyField(TextEditingController c, String label, IconData icon, {String? hint}) {
    final isBn = widget.lang.isBn;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        decoration: _cardDeco(),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(icon, color: AppTheme.gold, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(label, style: TextStyle(color: AppTheme.textPrimary, fontSize: 13.5, height: 1.3)),
                          if (hint != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(hint, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11.5)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(width: 1, height: 40, color: AppTheme.primary.withOpacity(0.3)),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _inputBox(c, isBn ? 'টাকা' : 'Taka'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputBox(TextEditingController c, String hint) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      onChanged: (_) => _changed(),
      style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppTheme.background,
        hintText: hint,
        hintStyle: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.normal, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      ),
    );
  }

  /// সোনা/রূপার ঘর: শুধু ওজন দিন (গ্রাম/ভরি) — মূল্য অটো হিসাব হয়
  Widget _metalField({
    required TextEditingController controller,
    required String title,
    required IconData icon,
    required bool inBhori,
    required ValueChanged<bool> onUnit,
    required double value,
    required double price,
    required bool isBn,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.gold, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(flex: 3, child: _inputBox(controller, isBn ? 'কত ${inBhori ? 'ভরি' : 'গ্রাম'}?' : 'How many ${inBhori ? 'bhori' : 'grams'}?')),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                    segments: [
                      ButtonSegment(value: false, label: Text(isBn ? 'গ্রাম' : 'Gram')),
                      ButtonSegment(value: true, label: Text(isBn ? 'ভরি' : 'Bhori')),
                    ],
                    selected: {inBhori},
                    onSelectionChanged: (s) => onUnit(s.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (price <= 0)
              Text(
                isBn ? '⚠️ আগে ওপরে "আজকের দাম আপডেট করুন" চাপুন' : '⚠️ First tap "Update today\'s price" above',
                style: TextStyle(color: AppTheme.pendingText, fontSize: 12),
              )
            else
              Text(
                isBn
                    ? '${controller.text.trim().isEmpty ? '০' : controller.text.trim()} ${inBhori ? 'ভরি' : 'গ্রাম'} এর মূল্য = ${_taka(value)}'
                    : 'Value of ${controller.text.trim().isEmpty ? '0' : controller.text.trim()} ${inBhori ? 'bhori' : 'g'} = ${_taka(value)}',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
              ),
            Text(
              isBn ? '(১ ভরি = ১১.৬৬৪ গ্রাম)' : '(1 bhori = 11.664 g)',
              style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.8), fontSize: 11),
            ),
          ],
        ),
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
