import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/quran_collections_helper.dart';
import '../utils/collection_quick_player.dart';
import '../data/daily_zikr_data.dart';
import '../utils/daily_zikr_helper.dart';
import 'collection_detail_screen.dart';

// ═══════════════════════════════════════════
// দৈনিক আমল — আগের "আমার কোরআন" ট্যাবের কালেকশন ফিচারটাই এখানে সরানো হয়েছে।
//
// ডেটা সম্পূর্ণ আগের জায়গাতেই আছে (QuranCollectionsHelper → quran_collections.db),
// তাই কোনো ডেটা কপি/ট্রান্সফার করার দরকার নেই এবং পুরনো ব্যাকআপ ফাইলও
// আগের মতোই রিস্টোর হয়। শুধু দেখানোর জায়গা বদলেছে।
// ═══════════════════════════════════════════
class DailyAmalScreen extends StatefulWidget {
  final AppLanguage lang;
  const DailyAmalScreen({super.key, required this.lang});

  @override
  State<DailyAmalScreen> createState() => _DailyAmalScreenState();
}

class _DailyAmalScreenState extends State<DailyAmalScreen> {
  List<Map<String, dynamic>> _collections = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    // ব্যাকআপ রিস্টোর করলে তালিকা নিজে থেকেই নতুন করে লোড হবে
    QuranCollectionsHelper.changes.addListener(_load);
  }

  @override
  void dispose() {
    QuranCollectionsHelper.changes.removeListener(_load);
    super.dispose();
  }

  static const String _orderPrefKey = 'daily_amal_collection_order';

  // ফিক্সড ৩ সেকশনের তথ্য: সেকশন id → {collectionId, done, total}
  final Map<String, ({int collectionId, int done, int total})> _sections = {};

  Future<void> _load() async {
    final all = await QuranCollectionsHelper.getCollections();
    // ফিক্সড সেকশনের পেছনের কালেকশনগুলো নিচের তালিকায় দেখানো হবে না
    final collections = all.where((c) => !DailyZikrHelper.isFixedName(c['name'] as String?)).toList();
    final ordered = await _applySavedOrder(collections);
    await _loadSections();
    if (!mounted) return;
    setState(() {
      _collections = ordered;
      _loading = false;
    });
  }

  /// ব্যবহারকারীর সাজানো ক্রম (SharedPreferences) প্রয়োগ করে।
  /// ডাটাবেসে কোনো পরিবর্তন লাগে না, তাই ব্যাকআপ/রিস্টোর আগের মতোই থাকে।
  /// নতুন তৈরি কালেকশন (ক্রমে নেই) একদম উপরে আসে।
  Future<List<Map<String, dynamic>>> _applySavedOrder(
      List<Map<String, dynamic>> collections) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_orderPrefKey) ?? const <String>[];
    if (saved.isEmpty) return collections;
    final rank = <int, int>{};
    for (var i = 0; i < saved.length; i++) {
      final id = int.tryParse(saved[i]);
      if (id != null) rank[id] = i;
    }
    final fresh = collections.where((c) => !rank.containsKey(c['id'] as int)).toList();
    final known = collections.where((c) => rank.containsKey(c['id'] as int)).toList()
      ..sort((a, b) => rank[a['id'] as int]!.compareTo(rank[b['id'] as int]!));
    return [...fresh, ...known];
  }

  Future<void> _saveOrder() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _orderPrefKey,
      _collections.map((c) => (c['id'] as int).toString()).toList(),
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    setState(() {
      final item = _collections.removeAt(oldIndex);
      _collections.insert(newIndex, item);
    });
    _saveOrder();
  }

  Future<void> _loadSections() async {
    for (final sec in kFixedZikrSections) {
      final id = await DailyZikrHelper.collectionIdFor(sec.id);
      final p = await DailyZikrHelper.progress(id);
      _sections[sec.id] = (collectionId: id, done: p.done, total: p.total);
    }
  }

  Future<void> _openSection(FixedZikrSection section) async {
    final info = _sections[section.id];
    if (info == null) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => CollectionDetailScreen(
        lang: widget.lang,
        collectionId: info.collectionId,
        collectionName: widget.lang.isBn ? section.titleBn : section.titleEn,
        timelineMode: true,
      ),
    ));
    _load(); // জিকির যোগ/সম্পন্ন হলে কার্ডের সংখ্যা ও প্রগ্রেস হালনাগাদ
  }

  void _playSection(FixedZikrSection section) {
    final info = _sections[section.id];
    if (info == null) return;
    if (info.total == 0) {
      final isBn = widget.lang.isBn;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isBn
            ? 'আগে কার্ডে চেপে ভেতরে জিকির যোগ করুন'
            : 'Open the card and add some adhkar first'),
      ));
      return;
    }
    CollectionQuickPlayer.toggle(info.collectionId);
  }

  Future<void> _createCollection() async {
    final isBn = widget.lang.isBn;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: Text(
          isBn ? 'নতুন কালেকশন' : 'New Collection',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: isBn ? 'যেমন: ৩৩ আয়াত' : 'e.g. 33 Verses',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppTheme.primary.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.accent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(isBn ? 'বাতিল' : 'Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(isBn ? 'তৈরি করুন' : 'Create', style: TextStyle(color: AppTheme.gold)),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      await QuranCollectionsHelper.createCollection(name);
      _load();
    }
  }

  Future<void> _deleteCollection(int id, String name) async {
    final isBn = widget.lang.isBn;
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // বাইরে ট্যাপ করলে বন্ধ হবে না — স্পষ্ট বাটনে চাপতে হবে
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        icon: const Icon(Icons.warning_amber_rounded, color: AppTheme.missed, size: 40),
        title: Text(
          isBn ? 'সতর্কতা!' : 'Warning!',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppTheme.missed, fontWeight: FontWeight.bold),
        ),
        content: Text(
          isBn
              ? '"$name" কালেকশনটি এবং এর ভেতরের সব আয়াত/দোয়া স্থায়ীভাবে মুছে যাবে। এটি আর ফিরিয়ে আনা যাবে না।\n\nআপনি কি নিশ্চিত?'
              : 'The collection "$name" and everything inside it will be permanently deleted. This cannot be undone.\n\nAre you sure?',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textPrimary, height: 1.4),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(isBn ? 'না, বাতিল' : 'No, cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            style: TextButton.styleFrom(backgroundColor: AppTheme.missed.withOpacity(0.15)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isBn ? 'হ্যাঁ, মুছুন' : 'Yes, delete', style: const TextStyle(color: AppTheme.missed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await CollectionQuickPlayer.stopIfPlaying(id);
      await QuranCollectionsHelper.deleteCollection(id);
      _load();
    }
  }

  // তিনটা আলাদা রঙের কার্ড — আঙুল দিয়ে ডানে-বামে টেনে (swipe) দেখা যায়।
  // আইকন নেই, কার্ড ছোট (প্রায় দেড়টা কার্ড একসাথে দেখা যায়)।
  Widget _buildFixedCards(bool isBn) {
    final cardWidth = (MediaQuery.of(context).size.width * 0.62).clamp(210.0, 270.0);
    return SizedBox(
      height: 142,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        itemCount: kFixedZikrSections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) => SizedBox(
          width: cardWidth,
          child: _buildFixedCard(kFixedZikrSections[i], isBn),
        ),
      ),
    );
  }

  Widget _buildFixedCard(FixedZikrSection section, bool isBn) {
    final info = _sections[section.id];
    final total = info?.total ?? 0;
    final done = info?.done ?? 0;
    final progress = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    // প্রথমবার যে গঠনে রঙ ঠিকঠাক আসছিল সেটাই: Container + BoxDecoration(gradient)
    return GestureDetector(
      onTap: () => _openSection(section),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: section.gradient,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isBn ? section.titleBn : section.titleEn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              isBn ? '${widget.lang.toLocalNum(total)}টি জিকির' : '$total adhkar',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isBn ? '${widget.lang.toLocalNum(percent)}% সম্পন্ন' : '$percent% done',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                // প্লে/পজ — কার্ডের কালেকশন সরাসরি বাজায়
                ValueListenableBuilder<QuickPlayState>(
                  valueListenable: CollectionQuickPlayer.state,
                  builder: (context, st, _) {
                    final mine = info != null && st.collectionId == info.collectionId;
                    final status = mine ? st.status : QuickPlayStatus.idle;
                    final loading = status == QuickPlayStatus.loading;
                    final playing = status == QuickPlayStatus.playing;
                    return Material(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: loading ? null : () => _playSection(section),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          child: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        color: Colors.white, size: 20),
                                    const SizedBox(width: 2),
                                    Text(
                                      playing
                                          ? (isBn ? 'থামান' : 'Pause')
                                          : (isBn ? 'শুরু' : 'Start'),
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionTile(int index, bool isBn) {
    final col = _collections[index];
    final id = col['id'] as int;
    final name = col['name'] as String;

    return Container(
      key: ValueKey('collection_$id'),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 14, right: 4, top: 4, bottom: 4),
        leading: Icon(Icons.bookmark_border, color: AppTheme.gold),
        title: Text(
          name,
          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // প্লে/পজ বাটন — কালেকশনে না ঢুকেই সরাসরি শোনার জন্য
            ValueListenableBuilder<QuickPlayState>(
              valueListenable: CollectionQuickPlayer.state,
              builder: (context, st, _) {
                final mine = st.collectionId == id;
                final status = mine ? st.status : QuickPlayStatus.idle;
                if (status == QuickPlayStatus.loading) {
                  return SizedBox(
                    width: 48,
                    height: 48,
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: AppTheme.gold),
                      ),
                    ),
                  );
                }
                final playing = status == QuickPlayStatus.playing;
                return IconButton(
                  tooltip: playing
                      ? (isBn ? 'থামান' : 'Pause')
                      : (isBn ? 'শুনুন' : 'Play'),
                  icon: Icon(
                    playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                    color: AppTheme.gold,
                    size: 34,
                  ),
                  onPressed: () => CollectionQuickPlayer.toggle(id),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: AppTheme.textSecondary, size: 20),
              onPressed: () => _deleteCollection(id, name),
            ),
            // চেপে ধরে উপরে-নিচে সরানোর হ্যান্ডেল
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Icon(Icons.drag_indicator, color: AppTheme.textSecondary, size: 24),
              ),
            ),
          ],
        ),
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(
            builder: (_) => CollectionDetailScreen(
              lang: widget.lang,
              collectionId: id,
              collectionName: name,
            ),
          ));
          _load(); // নাম পরিবর্তিত হয়ে থাকতে পারে
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBn ? 'দৈনিক আমল' : 'Daily Amal'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createCollection,
        backgroundColor: AppTheme.gold,
        icon: const Icon(Icons.add, color: Colors.black),
        label: Text(
          isBn ? 'নতুন কালেকশন' : 'New Collection',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : ReorderableListView.builder(
              // উপরের ৩টি ফিক্সড কার্ড header-এ — এগুলো সরানো যায় না
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFixedCards(isBn),
                  const SizedBox(height: 12),
                ],
              ),
              footer: _collections.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        isBn
                            ? 'এখনো কোনো কালেকশন নেই।\nনিচের বাটনে চেপে একটি কালেকশন তৈরি করুন — যেমন "৩৩ আয়াত"।'
                            : 'No collections yet.\nTap below to create one — e.g. "33 Verses".',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : null,
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
              itemCount: _collections.length,
              onReorder: _onReorder,
              itemBuilder: (context, index) => _buildCollectionTile(index, isBn),
            ),
    );
  }
}
