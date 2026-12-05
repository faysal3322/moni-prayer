import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../utils/app_language.dart';
import '../utils/app_theme.dart';
import '../utils/zakat_helper.dart';

/// যাকাত স্টেটমেন্ট — কোন সালে কত প্রদেয়, কত তারিখে কত টাকা জমা হলো, কত বাকি।
///
/// বাংলা যুক্তাক্ষর PDF লাইব্রেরিতে ভেঙে যায়, তাই পেজগুলো আগে Flutter-এর নিজস্ব
/// টেক্সট ইঞ্জিনে (যা বাংলা ঠিকঠাক দেখায়) আঁকা হয়, তারপর ছবি করে PDF-এ বসানো হয়।
class ZakatStatementScreen extends StatefulWidget {
  final AppLanguage lang;
  final List<ZakatRecord> records;
  const ZakatStatementScreen({super.key, required this.lang, required this.records});

  @override
  State<ZakatStatementScreen> createState() => _ZakatStatementScreenState();
}

class _Item {
  final double height;
  final Widget widget;
  _Item(this.height, this.widget);
}

class _ZakatStatementScreenState extends State<ZakatStatementScreen> {
  static const double pageW = 595;
  static const double pageH = 842;
  static const double pad = 32;

  final List<GlobalKey> _keys = [];
  bool _busy = false;

  bool get isBn => widget.lang.isBn;

  // ── ফরম্যাট ──

  String _money(double v) {
    final r = (v * 100).round() / 100;
    final s = r == r.roundToDouble() ? r.toInt().toString() : r.toStringAsFixed(2);
    final parts = s.split('.');
    final d = parts[0];
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && (d.length - i) % 3 == 0) b.write(',');
      b.write(d[i]);
    }
    return parts.length > 1 ? '$b.${parts[1]}' : b.toString();
  }

  String _taka(double v) => '${_money(v)} ${isBn ? 'টাকা' : 'Taka'}';

  TextStyle _ts({double size = 12, FontWeight w = FontWeight.normal, Color c = const Color(0xFF1B1B1B)}) =>
      TextStyle(fontSize: size, fontWeight: w, color: c, height: 1.25, decoration: TextDecoration.none);

  static const _green = Color(0xFF1B5E20);
  static const _red = Color(0xFFC62828);
  static const _line = Color(0xFFD7DDD7);

  // ── পেজের উপাদান ──

  Widget _header(double totalPayable, double totalPaid) {
    final remaining = (totalPayable - totalPaid).clamp(0.0, double.infinity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isBn ? 'যাকাত স্টেটমেন্ট' : 'Zakat Statement', style: _ts(size: 22, w: FontWeight.bold, c: Colors.white)),
                    const SizedBox(height: 3),
                    Text(widget.lang.appName, style: _ts(size: 11, c: Colors.white70)),
                  ],
                ),
              ),
              Text(
                (isBn ? 'তৈরির তারিখ:\n' : 'Generated:\n') + widget.lang.formatDate(DateTime.now()),
                textAlign: TextAlign.right,
                style: _ts(size: 11, c: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _sumBox(isBn ? 'মোট প্রদেয়' : 'Total Payable', _taka(totalPayable), const Color(0xFF1B1B1B))),
            const SizedBox(width: 8),
            Expanded(child: _sumBox(isBn ? 'মোট প্রদান' : 'Total Paid', _taka(totalPaid), _green)),
            const SizedBox(width: 8),
            Expanded(child: _sumBox(isBn ? 'মোট বাকি' : 'Total Remaining', _taka(remaining), remaining > 0 ? _red : _green)),
          ],
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _sumBox(String label, String value, Color c) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7F4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _ts(size: 10.5, c: const Color(0xFF616161))),
          const SizedBox(height: 3),
          Text(value, style: _ts(size: 13.5, w: FontWeight.bold, c: c)),
        ],
      ),
    );
  }

  _Item _yearItem(ZakatRecord r) {
    final due = (r.payable - r.paid).clamp(0.0, double.infinity);
    return _Item(
      70,
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF6E0),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE6C46A)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(isBn ? '${r.year} সাল' : 'Year ${r.year}', style: _ts(size: 16, w: FontWeight.bold, c: const Color(0xFF8A6200))),
              ),
              _yearStat(isBn ? 'প্রদেয়' : 'Payable', _money(r.payable), const Color(0xFF1B1B1B)),
              _yearStat(isBn ? 'প্রদান' : 'Paid', _money(r.paid), _green),
              _yearStat(isBn ? 'বাকি' : 'Remaining', _money(due), due > 0 ? _red : _green),
            ],
          ),
        ),
      ),
    );
  }

  Widget _yearStat(String label, String value, Color c) {
    return Expanded(
      flex: 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: _ts(size: 10, c: const Color(0xFF616161))),
          const SizedBox(height: 2),
          Text(value, style: _ts(size: 13, w: FontWeight.bold, c: c)),
        ],
      ),
    );
  }

  _Item _tableHead() => _Item(
        30,
        Container(
          height: 28,
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          color: _green,
          child: Row(
            children: [
              SizedBox(width: 34, child: Text(isBn ? 'নং' : 'No.', style: _ts(size: 11, w: FontWeight.bold, c: Colors.white))),
              Expanded(child: Text(isBn ? 'জমার তারিখ' : 'Date', style: _ts(size: 11, w: FontWeight.bold, c: Colors.white))),
              Text(isBn ? 'জমার পরিমাণ (টাকা)' : 'Amount (Taka)', style: _ts(size: 11, w: FontWeight.bold, c: Colors.white)),
            ],
          ),
        ),
      );

  _Item _row(String no, String date, double amount, {bool alt = false}) => _Item(
        28,
        Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: alt ? const Color(0xFFF4F7F4) : Colors.white,
            border: const Border(bottom: BorderSide(color: _line, width: 0.8)),
          ),
          child: Row(
            children: [
              SizedBox(width: 34, child: Text(no, style: _ts(size: 12))),
              Expanded(child: Text(date, style: _ts(size: 12))),
              Text(_money(amount), style: _ts(size: 12.5, w: FontWeight.w600)),
            ],
          ),
        ),
      );

  _Item _totalRow(double paid) => _Item(
        32,
        Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          color: const Color(0xFFEAF3EA),
          child: Row(
            children: [
              Expanded(child: Text(isBn ? 'এই বছরে মোট জমা' : 'Total paid this year', style: _ts(size: 12, w: FontWeight.bold))),
              Text(_taka(paid), style: _ts(size: 12.5, w: FontWeight.bold, c: _green)),
            ],
          ),
        ),
      );

  _Item _textItem(String text, {double h = 26}) => _Item(
        h,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(text, style: _ts(size: 11.5, c: const Color(0xFF616161))),
        ),
      );

  _Item _gap(double h) => _Item(h, SizedBox(height: h));

  // ── পেজ ভাগ করা ──

  List<List<_Item>> _buildPages() {
    final recs = widget.records;
    final totalPayable = recs.fold<double>(0, (a, r) => a + r.payable);
    final totalPaid = recs.fold<double>(0, (a, r) => a + r.paid);

    final items = <_Item>[];
    for (final r in recs) {
      items.add(_yearItem(r));
      items.add(_tableHead());

      final pays = [...r.payments]..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      final known = pays.fold<double>(0, (a, p) => a + p.amount);
      final gap = r.paid - known;
      var n = 0;
      if (gap > 0.009) {
        n++;
        items.add(_row(widget.lang.toLocalNum(n), isBn ? 'আগের জমা (তারিখ রেকর্ড নেই)' : 'Earlier payments (no date)', gap, alt: n.isEven));
      }
      for (final p in pays) {
        n++;
        items.add(_row(widget.lang.toLocalNum(n), widget.lang.formatDate(p.dateTime), p.amount, alt: n.isEven));
      }
      if (n == 0) items.add(_textItem(isBn ? 'এই বছরে এখনো কোনো টাকা জমা হয়নি।' : 'No payment made for this year yet.'));
      items.add(_totalRow(r.paid));
      if (r.note.isNotEmpty) items.add(_textItem((isBn ? 'নোট: ' : 'Note: ') + r.note, h: 30));
      items.add(_gap(10));
    }

    // পেজ ১-এ হেডার জায়গা নেয়
    const headerH = 168.0;
    const footerH = 26.0;
    final usable = pageH - pad * 2 - footerH;

    final pages = <List<_Item>>[];
    var cur = <_Item>[];
    var used = headerH; // প্রথম পেজ
    for (final it in items) {
      if (used + it.height > usable && cur.isNotEmpty) {
        pages.add(cur);
        cur = <_Item>[];
        used = 0;
      }
      cur.add(it);
      used += it.height;
    }
    pages.add(cur);

    // প্রথম পেজের হেডার আলাদা করে দিতে একটা বিশেষ আইটেম বসাই
    pages[0].insert(0, _Item(headerH, _header(totalPayable, totalPaid)));
    return pages;
  }

  Widget _pageWidget(List<_Item> items, int index, int total) {
    return Container(
      width: pageW,
      height: pageH,
      color: Colors.white,
      padding: const EdgeInsets.all(pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRect(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: items.map((e) => e.widget).toList()),
            ),
          ),
          SizedBox(
            height: 26,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                '${widget.lang.appName}  •  ${isBn ? 'পৃষ্ঠা' : 'Page'} ${widget.lang.toLocalNum(index + 1)}/${widget.lang.toLocalNum(total)}',
                style: _ts(size: 10, c: const Color(0xFF9E9E9E)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── PDF তৈরি ও শেয়ার ──

  Future<void> _exportPdf() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final doc = pw.Document();
      for (final k in _keys) {
        final boundary = k.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await boundary.toImage(pixelRatio: 3);
        final bytes = (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        final mem = pw.MemoryImage(bytes);
        doc.addPage(pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(mem, fit: pw.BoxFit.fill),
        ));
      }
      final dir = await getTemporaryDirectory();
      final now = DateTime.now();
      final name =
          'zakat_statement_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}.pdf';
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(await doc.save());
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        subject: isBn ? 'যাকাত স্টেটমেন্ট' : 'Zakat Statement',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isBn ? 'স্টেটমেন্ট তৈরি করা যায়নি। আবার চেষ্টা করুন।' : 'Could not create the statement. Please try again.')),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = _buildPages();
    while (_keys.length < pages.length) {
      _keys.add(GlobalKey());
    }
    if (_keys.length > pages.length) _keys.removeRange(pages.length, _keys.length);

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'যাকাত স্টেটমেন্ট' : 'Zakat Statement')),
      body: widget.records.isEmpty
          ? Center(child: Text(isBn ? 'কোনো হিসাব নেই।' : 'No records.', style: TextStyle(color: AppTheme.textSecondary)))
          : LayoutBuilder(builder: (context, c) {
              final scale = (c.maxWidth - 24) / pageW;
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                child: Column(
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 2))],
                        ),
                        child: SizedBox(
                          width: pageW * scale,
                          height: pageH * scale,
                          child: FittedBox(
                            fit: BoxFit.fill,
                            child: RepaintBoundary(
                              key: _keys[i],
                              child: Material(
                                color: Colors.white,
                                child: DefaultTextStyle.merge(
                                  style: const TextStyle(color: Color(0xFF1B1B1B), decoration: TextDecoration.none),
                                  child: _pageWidget(pages[i], i, pages.length),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
      floatingActionButton: widget.records.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _busy ? null : _exportPdf,
              backgroundColor: AppTheme.gold,
              foregroundColor: Colors.black,
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Icon(Icons.download_rounded),
              label: Text(isBn ? 'PDF ডাউনলোড / শেয়ার' : 'Download / Share PDF', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
    );
  }
}
