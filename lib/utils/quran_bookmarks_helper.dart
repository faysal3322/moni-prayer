import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Simple ayah bookmarks — a single flat list of "saved verses", separate
/// from the named "দৈনিক আমল" collections (shown in the "আমার কোরআন" tab). Uses its own database file;
/// no shared tables with any other part of the app.
class QuranBookmarksHelper {
  static Database? _db;

  /// বুকমার্ক যোগ/মুছলে বা ব্যাকআপ রিস্টোর হলে মান বাড়ে — "আমার কোরআন" ট্যাব
  /// এটা শুনে নিজের তালিকা নতুন করে লোড করে।
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  static Future<Database> _initDatabase() async {
    final dbDir = await getDatabasesPath();
    final path = join(dbDir, 'quran_bookmarks.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sura INTEGER NOT NULL,
            aya INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(sura, aya)
          )
        ''');
      },
    );
  }

  static Future<bool> isBookmarked(int sura, int aya) async {
    final db = await database;
    final rows = await db.query('bookmarks', where: 'sura = ? AND aya = ?', whereArgs: [sura, aya]);
    return rows.isNotEmpty;
  }

  static Future<void> addBookmark(int sura, int aya) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      {'sura': sura, 'aya': aya, 'created_at': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    changes.value++;
  }

  static Future<void> removeBookmark(int sura, int aya) async {
    final db = await database;
    await db.delete('bookmarks', where: 'sura = ? AND aya = ?', whereArgs: [sura, aya]);
    changes.value++;
  }

  static Future<List<Map<String, dynamic>>> getAllBookmarks() async {
    final db = await database;
    return db.query('bookmarks', orderBy: 'created_at DESC');
  }

  /// ব্যাকআপের জন্য সব বুকমার্ক বের করে আনে।
  static Future<List<Map<String, dynamic>>> exportAll() async {
    final rows = await getAllBookmarks();
    return rows
        .map((r) => {'sura': r['sura'], 'aya': r['aya'], 'created_at': r['created_at']})
        .toList();
  }

  /// ব্যাকআপ থেকে বুকমার্ক ফিরিয়ে আনে। বর্তমান বুকমার্ক মোছা হয় না —
  /// শুধু যেগুলো নেই সেগুলো যোগ হয় (একই সূরা-আয়াত দুইবার হয় না)।
  static Future<void> importAll(List<dynamic> data) async {
    final db = await database;
    final batch = db.batch();
    for (final e in data) {
      final m = Map<String, dynamic>.from(e as Map);
      if (m['sura'] == null || m['aya'] == null) continue;
      batch.insert(
        'bookmarks',
        {
          'sura': m['sura'],
          'aya': m['aya'],
          'created_at': m['created_at'] ?? DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
    changes.value++;
  }
}
