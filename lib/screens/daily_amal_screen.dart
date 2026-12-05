import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/quran_collections_helper.dart';
import '../utils/collection_quick_player.dart';
import 'collection_detail_screen.dart';
import 'import_list_screen.dart';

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

  Future<void> _load() async {
    final collections = await QuranCollectionsHelper.getCollections();
    if (!mounted) return;
    setState(() {
      _collections = collections;
      _loading = false;
    });
  }

  /// তালিকা পেস্ট করে কালেকশন বানানো (যেমন মানযিলের আয়াতের তালিকা)
  Future<void> _importFromList() async {
    final created = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ImportListScreen(lang: widget.lang)),
    );
    _load();
    if (created != null && mounted) {
      final isBn = widget.lang.isBn;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(isBn ? '"$created" কালেকশন তৈরি হয়েছে' : 'Collection "$created" created'),
        ));
    }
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

  @override
  Widget build(BuildContext context) {
    final isBn = widget.lang.isBn;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBn ? 'দৈনিক আমল' : 'Daily Amal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: isBn ? 'তালিকা পেস্ট করে বানান' : 'Build from a pasted list',
            onPressed: _importFromList,
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'daily_amal_import_fab',
            onPressed: _importFromList,
            backgroundColor: AppTheme.surface,
            foregroundColor: AppTheme.gold,
            elevation: 2,
            icon: const Icon(Icons.content_paste),
            label: Text(
              isBn ? 'তালিকা থেকে বানান' : 'From a list',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'daily_amal_new_fab',
            onPressed: _createCollection,
            backgroundColor: AppTheme.gold,
            icon: const Icon(Icons.add, color: Colors.black),
            label: Text(
              isBn ? 'নতুন কালেকশন' : 'New Collection',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : _collections.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isBn
                          ? 'এখনো কোনো আমল নেই।\nনিচের বাটনে চেপে একটি কালেকশন তৈরি করুন — যেমন "সকাল-সন্ধ্যার আমল" বা "৩৩ আয়াত"।'
                          : 'No collections yet.\nTap below to create one — e.g. "33 Verses".',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                  itemCount: _collections.length,
                  itemBuilder: (context, index) {
                    final col = _collections[index];
                    final id = col['id'] as int;
                    final name = col['name'] as String;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primary.withOpacity(0.25)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                  },
                ),
    );
  }
}
