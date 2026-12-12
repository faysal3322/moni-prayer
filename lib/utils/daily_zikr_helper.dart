import 'package:shared_preferences/shared_preferences.dart';
import 'quran_collections_helper.dart';

/// সকাল/সন্ধ্যা/ঘুমের জিকির — এই ৩টা ফিক্সড সেকশনের প্রতিটার পেছনে একটা
/// আসল কালেকশন আছে (quran_collections.db-তে), তাই আয়াত/দোয়া যোগ, প্লে,
/// ব্যাকআপ — সব আগের কালেকশনের মতোই কাজ করে।
///
/// কালেকশনের নাম `__fixed:<id>` — এই নামের কালেকশন "দৈনিক আমল" তালিকায়
/// দেখানো হয় না (নিচে [isFixedName])। প্রথমবার দরকার হলে নিজে তৈরি হয়,
/// তাই নতুন ইনস্টলেও কিছু করা লাগে না।
class DailyZikrHelper {
  DailyZikrHelper._();

  static const String _prefix = '__fixed:';

  static bool isFixedName(String? name) => name != null && name.startsWith(_prefix);

  /// সেকশনের কালেকশন আইডি — না থাকলে তৈরি করে।
  static Future<int> collectionIdFor(String sectionId) async {
    final all = await QuranCollectionsHelper.getCollections();
    final wanted = '$_prefix$sectionId';
    for (final c in all) {
      if (c['name'] == wanted) return c['id'] as int;
    }
    return QuranCollectionsHelper.createCollection(wanted);
  }

  /// আইটেম/গ্রুপের একক চিহ্ন: গ্রুপ হলে group_key, নাহলে আইটেম আইডি।
  static String entryKey(Map<String, dynamic> item) {
    final g = item['group_key'] as String?;
    return g ?? 'i${item['id']}';
  }

  /// কালেকশনে মোট কয়টা এন্ট্রি (গ্রুপকে একটা ধরে)।
  static Future<int> entryCount(int collectionId) async {
    final items = await QuranCollectionsHelper.getCollectionItems(collectionId);
    return items.map(entryKey).toSet().length;
  }

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  static String _prefKey(int collectionId) => 'zikr_done_${collectionId}_${_today()}';

  /// আজকের সম্পন্ন এন্ট্রির সেট — প্রতিদিন নতুন করে খালি শুরু হয়।
  static Future<Set<String>> loadDone(int collectionId) async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_prefKey(collectionId)) ?? const <String>[]).toSet();
  }

  static Future<void> setDone(int collectionId, String key, bool done) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_prefKey(collectionId)) ?? const <String>[]).toSet();
    done ? set.add(key) : set.remove(key);
    await prefs.setStringList(_prefKey(collectionId), set.toList());
  }

  /// (সম্পন্ন, মোট) — কার্ডের প্রগ্রেসের জন্য। মুছে ফেলা আইটেমের পুরনো চিহ্ন বাদ যায়।
  static Future<({int done, int total})> progress(int collectionId) async {
    final items = await QuranCollectionsHelper.getCollectionItems(collectionId);
    final keys = items.map(entryKey).toSet();
    final done = (await loadDone(collectionId)).where(keys.contains).length;
    return (done: done, total: keys.length);
  }
}
