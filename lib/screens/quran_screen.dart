import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/quran_database_helper.dart';
import '../utils/quran_bookmarks_helper.dart';
import '../utils/quran_prefs.dart';
import 'surah_detail_screen.dart';
import 'juz_detail_screen.dart';
import 'quran_settings_screen.dart';
import 'bangla_quran_screen.dart';
import 'hifz_screen.dart';

class QuranScreen extends StatefulWidget {
  final AppLanguage lang;
  const QuranScreen({super.key, required this.lang});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBn ? 'কোরআন' : 'Quran'),
        actions: [
          IconButton(
            tooltip: 'হিফয ও তিলাওয়াত',
            icon: const Icon(Icons.mic),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HifzScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: isBn ? 'কোরআন সেটিংস' : 'Quran Settings',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => QuranSettingsScreen(lang: widget.lang),
              ));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.gold,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.gold,
          // ফিক্স: নতুন "বাংলা কোরআন" ট্যাব যোগ হওয়ায় এখন মোট ৪টা ট্যাব —
          // ছোট স্ক্রিনে ৪টা ট্যাব-লেবেল ঠাসাঠাসি হয়ে যেতে পারে, তাই
          // isScrollable: true দেওয়া হলো যাতে প্রতিটা ট্যাব নিজের
          // স্বাভাবিক প্রস্থ পায় এবং প্রয়োজনে পাশে স্ক্রল করা যায়।
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: isBn ? 'সূরা' : 'Sura'),
            Tab(text: isBn ? 'পারা' : 'Para'),
            Tab(text: isBn ? 'বাংলা কোরআন' : 'Bangla Quran'),
            Tab(text: isBn ? 'আমার কোরআন' : 'My Quran'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _SuraTab(lang: widget.lang),
          _ParaTab(lang: widget.lang),
          BanglaQuranTab(lang: widget.lang),
          _MyQuranTab(lang: widget.lang),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════
// সূরা ট্যাব — ১১৪টা সূরার তালিকা (আগের QuranScreen-এর মূল লজিক)
// ═══════════════════════════════════════════
class _SuraTab extends StatefulWidget {
  final AppLanguage lang;
  const _SuraTab({required this.lang});

  @override
  State<_SuraTab> createState() => _SuraTabState();
}

class _SuraTabState extends State<_SuraTab> {
  List<Map<String, dynamic>> _chapters = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _loading = true;
  String _error = '';
  final TextEditingController _searchController = TextEditingController();
  // "সর্বশেষ পঠিত অবস্থান" — সূরা নম্বর, আয়াত নম্বর, এবং সূরার নাম
  // (কার্ডে দেখানোর জন্য)। কোনো ডেটা না থাকলে null।
  Map<String, dynamic>? _lastRead;

  @override
  void initState() {
    super.initState();
    _loadChapters();
    _loadLastRead();
  }

  /// এই ট্যাব আবার visible/rebuild হলে (যেমন সূরা পড়ে ফিরে এলে) সর্বশেষ
  /// পঠিত অবস্থান নতুন করে লোড করা হয়, যাতে কার্ডটা আপ-টু-ডেট থাকে।
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadLastRead();
  }

  Future<void> _loadLastRead() async {
    final lastRead = await QuranPrefs.getLastRead();
    if (lastRead == null || !mounted) {
      if (mounted) setState(() => _lastRead = null);
      return;
    }
    final chapter = await QuranDatabaseHelper.getChapter(lastRead['sura']!);
    if (!mounted) return;
    setState(() {
      _lastRead = {
        'sura': lastRead['sura'],
        'aya': lastRead['aya'],
        'name': chapter?['name_transliteration'] ?? '',
        'nameArabic': chapter?['name_arabic'] ?? '',
      };
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadChapters() async {
    try {
      final chapters = await QuranDatabaseHelper.getChapters();
      if (!mounted) return;
      setState(() {
        _chapters = chapters;
        _filtered = chapters;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        _filtered = _chapters;
      } else {
        final q = query.trim().toLowerCase();
        _filtered = _chapters.where((c) {
          final translit = (c['name_transliteration'] as String? ?? '').toLowerCase();
          final suraNum = (c['sura'] ?? '').toString();
          return translit.contains(q) || suraNum == q;
        }).toList();
      }
    });
  }

  String _typeLabel(String? type, bool isBn) {
    if (type == 'Meccan') return isBn ? 'মক্কী' : 'Meccan';
    if (type == 'Medinan') return isBn ? 'মাদানী' : 'Medinan';
    return type ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            style: TextStyle(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: isBn ? 'সূরা খুঁজুন...' : 'Search Surah...',
              hintStyle: TextStyle(color: AppTheme.textSecondary),
              prefixIcon: Icon(Icons.search, color: AppTheme.textSecondary),
              filled: true,
              fillColor: AppTheme.cardBg,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.primary.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.primary.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.accent),
              ),
            ),
          ),
        ),
        // "সর্বশেষ পঠিত অবস্থান" কার্ড — সার্চ চলাকালীন (যখন তালিকা
        // ফিল্টার করা থাকে) দেখানো হয় না, শুধু পুরো সূরা তালিকা দেখা
        // অবস্থায় সবার উপরে দেখানো হয়।
        if (_lastRead != null && _searchController.text.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                // ফিক্স: push-এর ফলাফল await না করলে ফিরে আসার পর
                // last-read কার্ড আপডেট হতো না, যতক্ষণ না অ্যাপ পুরো
                // বন্ধ করে আবার খোলা হতো (bangla_quran_screen.dart-এ
                // একই বাগ ও একই কারণ — বিস্তারিত সেখানকার কমেন্টে)।
                await Navigator.push(context, MaterialPageRoute(
                  settings: const RouteSettings(name: kSurahDetailRouteName),
                  builder: (_) => SurahDetailScreen(
                    lang: widget.lang,
                    sura: _lastRead!['sura'] as int,
                    jumpToAyaNumber: _lastRead!['aya'] as int,
                  ),
                ));
                if (mounted) _loadLastRead();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.bookmark, color: AppTheme.gold, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBn ? 'সর্বশেষ পঠিত অবস্থান' : 'Last read position',
                            style: TextStyle(
                              color: AppTheme.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_lastRead!['name']} (${widget.lang.toLocalNum(_lastRead!['aya'] as int)})',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _lastRead!['nameArabic'] as String? ?? '',
                      style: TextStyle(
                        color: AppTheme.gold,
                        fontSize: 20,
                        fontFamily: 'ScheherazadeNew',
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: _loading
              ? Center(child: CircularProgressIndicator(color: AppTheme.gold))
              : _error.isNotEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          isBn
                              ? 'কোরআন ডাটাবেজ লোড করা যায়নি।\n$_error'
                              : 'Could not load Quran database.\n$_error',
                          style: const TextStyle(color: AppTheme.missed, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _filtered.isEmpty
                      ? Center(
                          child: Text(
                            isBn ? 'কোনো সূরা পাওয়া যায়নি' : 'No surah found',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          itemCount: _filtered.length,
                          itemBuilder: (context, index) {
                            final c = _filtered[index];
                            final suraNum = c['sura'] as int;
                            final nameArabic = c['name_arabic'] as String? ?? '';
                            final nameTranslit = c['name_transliteration'] as String? ?? '';
                            final ayasCount = c['ayas_count'] as int? ?? 0;
                            final type = c['type'] as String?;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.cardBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppTheme.gold.withOpacity(0.6)),
                                  ),
                                  child: Text(
                                    widget.lang.toLocalNum(suraNum),
                                    style: TextStyle(
                                      color: AppTheme.gold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  nameTranslit,
                                  style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: Text(
                                  '${_typeLabel(type, isBn)} • ${widget.lang.toLocalNum(ayasCount)} ${isBn ? "আয়াত" : "verses"}',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                                trailing: Text(
                                  nameArabic,
                                  style: TextStyle(
                                    color: AppTheme.gold,
                                    fontSize: 22,
                                    fontFamily: 'ScheherazadeNew',
                                  ),
                                  textDirection: TextDirection.rtl,
                                ),
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(
                                    settings: const RouteSettings(name: kSurahDetailRouteName),
                                    builder: (_) => SurahDetailScreen(lang: widget.lang, sura: suraNum),
                                  ));
                                  if (mounted) _loadLastRead();
                                },
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════
// পারা ট্যাব — ১ থেকে ৩০ পারার তালিকা
// ═══════════════════════════════════════════
class _ParaTab extends StatefulWidget {
  final AppLanguage lang;
  const _ParaTab({required this.lang});

  @override
  State<_ParaTab> createState() => _ParaTabState();
}

class _ParaTabState extends State<_ParaTab> {
  List<Map<String, dynamic>> _juzList = [];
  Map<int, String> _suraNames = {};
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final juzList = await QuranDatabaseHelper.getJuzList();
      final chapters = await QuranDatabaseHelper.getChapters();
      if (!mounted) return;
      setState(() {
        _juzList = juzList;
        _suraNames = {
          for (final c in chapters) (c['sura'] as int): (c['name_transliteration'] as String? ?? ''),
        };
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            isBn ? 'পারার তালিকা লোড করা যায়নি।\n$_error' : 'Could not load Para list.\n$_error',
            style: const TextStyle(color: AppTheme.missed, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _juzList.length,
      itemBuilder: (context, index) {
        final juz = _juzList[index];
        final juzNumber = juz['id'] as int;
        final startSura = juz['sura'] as int;
        final startAya = juz['aya'] as int;
        final suraName = _suraNames[startSura] ?? '';

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold.withOpacity(0.6)),
              ),
              child: Text(
                widget.lang.toLocalNum(juzNumber),
                style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            title: Text(
              isBn ? 'পারা $juzNumber' : 'Juz $juzNumber',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
            ),
            subtitle: Text(
              '$suraName • ${isBn ? "আয়াত" : "Verse"} ${widget.lang.toLocalNum(startAya)} ${isBn ? "থেকে শুরু" : "onwards"}',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(
                builder: (_) => JuzDetailScreen(lang: widget.lang, juzNumber: juzNumber),
              ));
            },
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════
// আমার কোরআন ট্যাব — কোরআন পড়ার সময় বুকমার্ক করা আয়াতগুলো
// (কালেকশন/দৈনিক আমল এখন আলাদা "দৈনিক আমল" পেজে)
// ═══════════════════════════════════════════
class _MyQuranTab extends StatefulWidget {
  final AppLanguage lang;
  const _MyQuranTab({required this.lang});

  @override
  State<_MyQuranTab> createState() => _MyQuranTabState();
}

class _MyQuranTabState extends State<_MyQuranTab> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    // সূরা পড়ার সময় বুকমার্ক বদলালে (বা ব্যাকআপ রিস্টোর হলে) তালিকা নিজে আপডেট হবে
    QuranBookmarksHelper.changes.addListener(_load);
  }

  @override
  void dispose() {
    QuranBookmarksHelper.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await QuranBookmarksHelper.getAllBookmarks();
    final chapters = await QuranDatabaseHelper.getChapters();
    final names = {
      for (final c in chapters) (c['sura'] as int): (c['name_transliteration'] as String? ?? ''),
    };
    final list = <Map<String, dynamic>>[];
    for (final r in rows) {
      final sura = r['sura'] as int;
      final aya = r['aya'] as int;
      final arabic = await QuranDatabaseHelper.getSingleAya(sura, aya);
      final bangla = await QuranDatabaseHelper.getSingleAyaBangla(sura, aya);
      list.add({
        'sura': sura,
        'aya': aya,
        'name': names[sura] ?? '',
        'arabic': arabic?['text'] as String? ?? '',
        'bangla': bangla?['text'] as String? ?? '',
      });
    }
    if (!mounted) return;
    setState(() {
      _items = list;
      _loading = false;
    });
  }

  Future<void> _remove(Map<String, dynamic> it) async {
    final isBn = widget.lang.isBn;
    final sura = it['sura'] as int;
    final aya = it['aya'] as int;
    await QuranBookmarksHelper.removeBookmark(sura, aya);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(isBn ? 'বুকমার্ক সরানো হয়েছে' : 'Bookmark removed'),
        action: SnackBarAction(
          label: isBn ? 'ফিরিয়ে আনুন' : 'Undo',
          onPressed: () => QuranBookmarksHelper.addBookmark(sura, aya),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.bookmark_border, size: 54, color: AppTheme.gold.withOpacity(0.6)),
            const SizedBox(height: 12),
            Text(
              isBn
                  ? 'এখনো কোনো বুকমার্ক নেই।\nকোরআন পড়ার সময় আয়াত খুলে বুকমার্ক আইকনে চাপ দিলে এখানে জমা থাকবে।'
                  : 'No bookmarks yet.\nTap the bookmark icon on an ayah while reading and it will be saved here.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final it = _items[index];
        final sura = it['sura'] as int;
        final aya = it['aya'] as int;
        final arabic = it['arabic'] as String;
        final bangla = it['bangla'] as String;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(
                settings: const RouteSettings(name: kSurahDetailRouteName),
                builder: (_) => SurahDetailScreen(lang: widget.lang, sura: sura, jumpToAyaNumber: aya),
              ));
              _load();
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.bookmark, color: AppTheme.gold, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isBn
                          ? '${it['name']} • আয়াত ${widget.lang.toLocalNum(aya)}'
                          : '${it['name']} • Ayah $aya',
                      style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15.5),
                    ),
                  ),
                  IconButton(
                    tooltip: isBn ? 'বুকমার্ক সরান' : 'Remove bookmark',
                    icon: Icon(Icons.delete_outline, color: AppTheme.textSecondary, size: 21),
                    onPressed: () => _remove(it),
                  ),
                ]),
                if (arabic.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 10),
                    child: Text(
                      arabic,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontFamily: 'ScheherazadeNew',
                        fontSize: 22,
                        height: 1.8,
                      ),
                    ),
                  ),
                if (bangla.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, right: 10),
                    child: Text(
                      bangla,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13.5, height: 1.4),
                    ),
                  ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
