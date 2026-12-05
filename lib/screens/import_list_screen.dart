import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/ayah_list_parser.dart';
import '../utils/quran_collections_helper.dart';
import '../utils/quran_database_helper.dart';

// ═══════════════════════════════════════════
// তালিকা পেস্ট করে দোয়া/আমলের কালেকশন বানানো।
//
// ১) তালিকার লেখা পেস্ট করুন  ২) "বিশ্লেষণ করুন" — অ্যাপ সূরা ও আয়াত বের করে
// আরবি টেক্সটসহ দেখায়  ৩) যাচাই করে নাম দিয়ে "তৈরি করুন"।
// কিছু তৈরি হয় না যতক্ষণ আপনি নিজে নিশ্চিত না করেন।
// ═══════════════════════════════════════════
class ImportListScreen extends StatefulWidget {
  final AppLanguage lang;
  const ImportListScreen({super.key, required this.lang});

  @override
  State<ImportListScreen> createState() => _ImportListScreenState();
}

class _ImportListScreenState extends State<ImportListScreen> {
  final TextEditingController _text = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _previewKey = GlobalKey();

  AyahListParser? _parser;
  AyahListParseResult? _result;
  List<bool> _selected = [];
  Map<int, String> _arabic = {};
  bool _busy = false;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<AyahListParser> _buildParser() async {
    final chapters = await QuranDatabaseHelper.getChapters();
    final counts = <int, int>{};
    final translit = <int, String>{};
    for (final c in chapters) {
      final s = c['sura'] as int;
      counts[s] = c['ayas_count'] as int? ?? 0;
      translit[s] = c['name_transliteration'] as String? ?? '';
    }
    return AyahListParser(ayaCounts: counts, translit: translit);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData('text/plain');
    final t = data?.text ?? '';
    if (t.trim().isEmpty) {
      _snack(widget.lang.isBn ? 'ক্লিপবোর্ডে কোনো লেখা নেই' : 'Clipboard is empty');
      return;
    }
    setState(() => _text.text = t);
  }

  Future<void> _analyse() async {
    final isBn = widget.lang.isBn;
    if (_text.text.trim().isEmpty) {
      _snack(isBn ? 'আগে তালিকার লেখা পেস্ট করুন' : 'Paste the list first');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      _parser ??= await _buildParser();
      final res = _parser!.parse(_text.text);
      final arabic = <int, String>{};
      for (var i = 0; i < res.entries.length; i++) {
        final e = res.entries[i];
        if (!e.isBad && e.sura != null && e.ayas.isNotEmpty) {
          final row = await QuranDatabaseHelper.getSingleAya(e.sura!, e.ayas.first);
          arabic[i] = row?['text'] as String? ?? '';
        }
      }
      if (!mounted) return;
      setState(() {
        _result = res;
        _arabic = arabic;
        _selected = [for (final e in res.entries) !e.isBad];
        _busy = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _previewKey.currentContext;
        if (c != null) {
          Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _snack(isBn ? 'বিশ্লেষণ করতে সমস্যা হয়েছে' : 'Could not analyse the list');
    }
  }

  int get _selectedAyaCount {
    final r = _result;
    if (r == null) return 0;
    var n = 0;
    for (var i = 0; i < r.entries.length; i++) {
      if (_selected[i]) n += r.entries[i].ayas.length;
    }
    return n;
  }

  Future<void> _create() async {
    final isBn = widget.lang.isBn;
    final r = _result;
    if (r == null) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      _snack(isBn ? 'কালেকশনের একটা নাম দিন' : 'Give the collection a name');
      return;
    }
    final picked = <AyahListEntry>[
      for (var i = 0; i < r.entries.length; i++)
        if (_selected[i] && !r.entries[i].isBad) r.entries[i]
    ];
    if (picked.isEmpty) {
      _snack(isBn ? 'কমপক্ষে একটা অংশ বেছে নিন' : 'Select at least one item');
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await QuranCollectionsHelper.createCollection(name);
      for (final e in picked) {
        await QuranCollectionsHelper.insertMultipleAyasAfter(id, e.sura!, e.ayas);
      }
      QuranCollectionsHelper.changes.value++;
      if (!mounted) return;
      Navigator.pop(context, name);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(isBn ? 'কালেকশন তৈরি করতে সমস্যা হয়েছে' : 'Could not create the collection');
    }
  }

  /// [1,2,3,7,9,10] → "১-৩, ৭, ৯-১০"
  String _rangeText(List<int> ayas) {
    final lang = widget.lang;
    final parts = <String>[];
    var i = 0;
    while (i < ayas.length) {
      var j = i;
      while (j + 1 < ayas.length && ayas[j + 1] == ayas[j] + 1) {
        j++;
      }
      if (j > i) {
        parts.add('${lang.toLocalNum(ayas[i])}-${lang.toLocalNum(ayas[j])}');
      } else {
        parts.add(lang.toLocalNum(ayas[i]));
      }
      i = j + 1;
    }
    return parts.join(', ');
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppTheme.textSecondary),
        filled: true,
        fillColor: AppTheme.fieldFill,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.primary.withOpacity(0.35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.accent),
        ),
      );

  Widget _helpCard(bool isBn) {
    final examples = isBn
        ? const [
            'সূরা বাকারা ২৫৫ নং আয়াত',
            'সূরা বাকারার শেষ ৩ আয়াত',
            'সূরা রহমান ৩৩ থেকে ৪০',
            'সূরা ইখলাস, ফালাক ও নাস',
            '2:255-257',
          ]
        : const [
            'Surah Baqarah 255',
            'Surah Baqarah last 3 ayat',
            'Surah Rahman 33 to 40',
            'Surah Ikhlas, Falaq and Nas',
            '2:255-257',
          ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.lightbulb_outline, color: AppTheme.gold, size: 20),
          const SizedBox(width: 8),
          Text(
            isBn ? 'যেভাবে লিখলে ভালো বোঝে' : 'Formats that work',
            style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ]),
        const SizedBox(height: 8),
        for (final e in examples)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('•  $e', style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.4)),
          ),
        const SizedBox(height: 8),
        Text(
          isBn
              ? 'প্রতি লাইনে একটা করে লিখুন (১., ২. দিয়ে শুরু করলেও চলবে)। অন্য কোথা থেকে কপি করা পুরো তালিকাও পেস্ট করতে পারেন — সূরা-আয়াতের সাথে সম্পর্কহীন লাইনগুলো আলাদা করে দেখানো হবে।'
              : 'One item per line (numbering is fine). You can also paste a whole list copied from elsewhere — unrelated lines are shown separately.',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5, height: 1.45),
        ),
      ]),
    );
  }

  Widget _entryCard(int index, AyahListEntry e, bool isBn) {
    final lang = widget.lang;
    final bad = e.isBad;
    final hasWarn = e.warnings.isNotEmpty;
    final Color border = bad
        ? AppTheme.missed.withOpacity(0.6)
        : hasWarn
            ? Colors.orange.withOpacity(0.7)
            : AppTheme.primary.withOpacity(0.25);

    String title;
    if (e.sura == null) {
      title = isBn ? 'বোঝা যায়নি' : 'Not understood';
    } else {
      final n = _parser?.ayaCounts[e.sura!] ?? 0;
      final name = AyahListParser.suraNameBn(e.sura!);
      final whole = e.ayas.isNotEmpty && e.ayas.length == n;
      title = whole
          ? (isBn ? 'সূরা $name — পুরো সূরা' : 'Surah $name — full')
          : (isBn ? 'সূরা $name • আয়াত ${_rangeText(e.ayas)}' : 'Surah $name • Ayah ${_rangeText(e.ayas)}');
    }
    final arabic = _arabic[index] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Checkbox(
            value: _selected[index],
            activeColor: AppTheme.gold,
            checkColor: Colors.black,
            onChanged: bad ? null : (v) => setState(() => _selected[index] = v ?? false),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(title,
                        style: TextStyle(
                            color: bad ? AppTheme.missed : AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5)),
                  ),
                  if (!bad)
                    Text(
                      isBn ? '${lang.toLocalNum(e.ayas.length)} আয়াত' : '${e.ayas.length} ayat',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                    ),
                ]),
                if (arabic.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      arabic,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                          color: AppTheme.textPrimary, fontFamily: 'ScheherazadeNew', fontSize: 20, height: 1.7),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${isBn ? 'লেখা' : 'Line'}: ${e.sourceLine}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, height: 1.35),
                  ),
                ),
                if (bad && e.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('⚠ ${e.error}',
                        style: const TextStyle(color: AppTheme.missed, fontSize: 13, height: 1.35)),
                  ),
                for (final w in e.warnings)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text('⚠ $w', style: const TextStyle(color: Colors.orange, fontSize: 13, height: 1.35)),
                  ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _preview(bool isBn) {
    final lang = widget.lang;
    final r = _result!;
    final badCount = r.entries.where((e) => e.isBad).length;
    final selectedCount = _selected.where((s) => s).length;

    return Column(
      key: _previewKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Row(children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(color: AppTheme.gold, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(isBn ? 'যাচাই করুন' : 'Review',
              style: TextStyle(color: AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 8),
        if (r.entries.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.missed.withOpacity(0.5)),
            ),
            child: Text(
              isBn
                  ? 'কোনো সূরা বা আয়াত বোঝা যায়নি। উপরের উদাহরণের মতো করে লিখে আবার চেষ্টা করুন।'
                  : 'No surah or ayah could be recognised. Try the formats above.',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.45),
            ),
          )
        else ...[
          Text(
            isBn
                ? '${lang.toLocalNum(r.entries.length - badCount)}টি অংশ বোঝা গেছে • বেছে নেওয়া: ${lang.toLocalNum(selectedCount)}টি অংশ, মোট ${lang.toLocalNum(_selectedAyaCount)} আয়াত'
                : '${r.entries.length - badCount} items recognised • selected: $selectedCount items, $_selectedAyaCount ayat',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.4),
          ),
          if (badCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                isBn
                    ? '${lang.toLocalNum(badCount)}টি লাইন বোঝা যায়নি — নিচে লাল চিহ্ন দেওয়া আছে। লেখা ঠিক করে আবার বিশ্লেষণ করতে পারেন।'
                    : '$badCount line(s) could not be understood (marked red). Fix the text and analyse again.',
                style: const TextStyle(color: AppTheme.missed, fontSize: 13, height: 1.4),
              ),
            ),
          const SizedBox(height: 10),
          for (var i = 0; i < r.entries.length; i++) _entryCard(i, r.entries[i], isBn),
        ],
        if (r.ignored.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: AppTheme.textSecondary,
              collapsedIconColor: AppTheme.textSecondary,
              title: Text(
                isBn
                    ? 'সূরা-আয়াত নয় বলে বাদ গেছে (${lang.toLocalNum(r.ignored.length)}টি লাইন)'
                    : 'Skipped as not a surah/ayah (${r.ignored.length} lines)',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5),
              ),
              children: [
                for (final l in r.ignored)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(l, style: TextStyle(color: AppTheme.textSecondary, fontSize: 12.5, height: 1.4)),
                    ),
                  ),
              ],
            ),
          ),
        if (r.entries.any((e) => !e.isBad)) ...[
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            style: TextStyle(color: AppTheme.textPrimary),
            decoration: _fieldDecoration(isBn ? 'কালেকশনের নাম (যেমন: মানযিল)' : 'Collection name (e.g. Manzil)'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _create,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.gold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.black),
                    )
                  : const Icon(Icons.playlist_add_check),
              label: Text(
                isBn
                    ? 'কালেকশন তৈরি করুন (${lang.toLocalNum(_selectedAyaCount)} আয়াত)'
                    : 'Create collection ($_selectedAyaCount ayat)',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5),
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;
    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'তালিকা থেকে বানান' : 'Build from list')),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          _helpCard(isBn),
          const SizedBox(height: 14),
          TextField(
            controller: _text,
            minLines: 7,
            maxLines: 12,
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 15, height: 1.5),
            decoration: _fieldDecoration(
              isBn ? 'এখানে তালিকাটা পেস্ট করুন বা লিখুন…' : 'Paste or type the list here…',
            ),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _paste,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.gold,
                  side: BorderSide(color: AppTheme.gold.withOpacity(0.6)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.content_paste, size: 20),
                label: Text(isBn ? 'পেস্ট করুন' : 'Paste'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() {
                  _text.clear();
                  _result = null;
                }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textSecondary,
                  side: BorderSide(color: AppTheme.divider24),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.clear, size: 20),
                label: Text(isBn ? 'মুছুন' : 'Clear'),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _busy ? null : _analyse,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryLight,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(isBn ? 'বিশ্লেষণ করুন' : 'Analyse',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.5)),
            ),
          ),
          if (_result != null) _preview(isBn),
        ],
      ),
    );
  }
}
