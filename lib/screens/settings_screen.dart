import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';
import '../utils/app_language.dart';
import '../utils/time_format_prefs.dart';
import '../utils/database_helper.dart';
import '../utils/quran_collections_helper.dart';
import '../utils/quran_bookmarks_helper.dart';
import '../utils/quran_prefs.dart';
import '../utils/zakat_helper.dart';
import '../utils/umrah_progress.dart';
import '../utils/umrah_text_prefs.dart';
import '../main.dart';
import 'notification_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppLanguage lang;
  final VoidCallback onChanged;
  const SettingsScreen({super.key, required this.lang, required this.onChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _backupChannel = MethodChannel('com.example.moni_prayer/backup');

  late TextEditingController _nameCtrl;
  String _currentLang = 'bn';
  int _hijriAdjust = 0;
  bool _use24Hour = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentLang = prefs.getString('language') ?? 'bn';
      _nameCtrl.text = prefs.getString('user_name') ?? 'FAYSAL';
      _hijriAdjust = prefs.getInt('hijri_adjust') ?? 0;
      _use24Hour = TimeFormatPrefs.use24Hour;
    });
  }

  Future<void> _setTimeFormat(bool use24Hour) async {
    await TimeFormatPrefs.setUse24Hour(use24Hour);
    setState(() => _use24Hour = use24Hour);
    widget.onChanged();
  }

  Future<void> _saveName() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    MoniPrayerApp.of(context)?.setUserName(name);
    widget.onChanged();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(widget.lang.isBn ? 'নাম সেভ হয়েছে' : 'Name saved'),
      backgroundColor: AppTheme.completed,
    ));
  }

  void _setDarkMode(bool dark) {
    MoniPrayerApp.of(context)?.setDarkMode(dark);
    setState(() {});
    widget.onChanged();
  }

  void _setLang(String lang) {
    MoniPrayerApp.of(context)?.setLanguage(lang);
    setState(() => _currentLang = lang);
    widget.onChanged();
  }

  Future<void> _setHijriAdjust(int val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hijri_adjust', val);
    setState(() => _hijriAdjust = val);
    // Notify parent to rebuild so home page hijri date updates
    widget.onChanged();
  }

  /// Saves the backup JSON directly into the phone's public Download
  /// folder, using Android's MediaStore API on the native side. This
  /// avoids relying on the share sheet (which some devices/apps handle
  /// inconsistently) and works the same way across manufacturers,
  /// including MIUI/Xiaomi devices.
  Future<void> _backup() async {
    try {
      // Required on Android 9 and below (declaring the permission in the
      // manifest isn't enough there); on Android 10+ this is a no-op since
      // MediaStore writes to Downloads don't need it.
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (status.isPermanentlyDenied) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(widget.lang.isBn
                ? 'ব্যাকআপের জন্য স্টোরেজ অনুমতি প্রয়োজন। সেটিংস থেকে অনুমতি দিন।'
                : 'Storage permission is needed for backup. Please allow it from Settings.'),
            backgroundColor: AppTheme.missed,
          ));
          return;
        }
      }

      final data = await DatabaseHelper.exportAllData();
      final prefs = await SharedPreferences.getInstance();
      data['user_name'] = prefs.getString('user_name') ?? 'FAYSAL';
      data['language'] = prefs.getString('language') ?? 'bn';
      // কোরআন কালেকশন ("দৈনিক আমল") ও কোরআন সেকশনের সেটিংস (ভাষা টগল,
      // ফন্ট সাইজ ইত্যাদি) এখন এই একই ব্যাকআপ ফাইলে যুক্ত হচ্ছে, যাতে
      // অ্যাপ uninstall/reinstall করলে ব্যবহারকারীর সাজানো আয়াতের
      // সংগ্রহ ও পছন্দগুলো একটামাত্র ফাইল দিয়েই ফিরে পাওয়া যায়।
      data['quran_collections'] = await QuranCollectionsHelper.exportAllCollections();
      // কোরআন পড়ার সময় বুকমার্ক করা আয়াত ("আমার কোরআন" ট্যাব)
      data['quran_bookmarks'] = await QuranBookmarksHelper.exportAll();
      data['quran_prefs'] = await QuranPrefs.exportPrefs();
      // যাকাত সেকশনের ডেটা (বছরভিত্তিক প্রদেয়/প্রদান রেকর্ড ও ক্যালকুলেটরের
      // শেষ ইনপুট) — একই একটামাত্র ব্যাকআপ ফাইলে যোগ হচ্ছে।
      data['zakat'] = await ZakatHelper.exportData();
      // ওমরাহ সেকশন: ট্র্যাকারের অগ্রগতি (ধাপ, টিক, চক্কর, পুরুষ/নারী) এবং
      // দোয়া দেখানোর পছন্দ (আরবি / বাংলা অর্থ / ইংরেজি অর্থ)।
      data['umrah'] = {
        'progress': await UmrahProgress.instance.exportData(),
        'text_prefs': await UmrahTextPrefs.exportData(),
      };
      final now = DateTime.now();
      final fileName =
          'moni_prayer_backup_${now.year}_${now.month.toString().padLeft(2, '0')}_${now.day.toString().padLeft(2, '0')}.json';

      final savedPath = await _backupChannel.invokeMethod<String>('saveToDownloads', {
        'fileName': fileName,
        'content': jsonEncode(data),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.lang.isBn
            ? 'ব্যাকআপ সেভ হয়েছে: ${savedPath ?? fileName}'
            : 'Backup saved: ${savedPath ?? fileName}'),
        backgroundColor: AppTheme.completed,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'), backgroundColor: AppTheme.missed));
    }
  }

  Future<void> _restore() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: Text(widget.lang.restore, style: TextStyle(color: AppTheme.gold)),
        content: Text(widget.lang.backupWarning, style: TextStyle(color: AppTheme.textPrimary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(widget.lang.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(widget.lang.confirm)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      // FileType.custom + allowedExtensions triggers "This operation is not
      // supported" on some MIUI/Xiaomi file-picker builds. FileType.any
      // works consistently everywhere; we just check the extension after.
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result == null) return;
      final pickedPath = result.files.single.path;
      if (pickedPath == null) return;
      if (!pickedPath.toLowerCase().endsWith('.json')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.lang.isBn
              ? 'দয়া করে একটি .json ব্যাকআপ ফাইল নির্বাচন করুন'
              : 'Please select a .json backup file'),
          backgroundColor: AppTheme.missed,
        ));
        return;
      }
      final file = File(pickedPath);
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      await DatabaseHelper.importAllData(json);
      final prefs = await SharedPreferences.getInstance();
      if (json['user_name'] != null) await prefs.setString('user_name', json['user_name']);
      if (json['language'] != null) await prefs.setString('language', json['language']);
      // কোরআন কালেকশন ও কোরআন সেকশন সেটিংস — পুরনো ব্যাকআপ ফাইলে (এই
      // ফিচার যোগ হওয়ার আগে তৈরি) এই key দুটো নাও থাকতে পারে, তাই null
      // চেক করে নিরাপদে skip করা হচ্ছে যাতে পুরনো ব্যাকআপ রিস্টোর করতে
      // গিয়ে error না হয়।
      if (json['quran_collections'] != null) {
        await QuranCollectionsHelper.importAllCollections(json['quran_collections'] as List);
      }
      // বুকমার্ক — পুরনো ব্যাকআপে এই key নেই, তাই null হলে কিছু বদলায় না
      if (json['quran_bookmarks'] != null) {
        await QuranBookmarksHelper.importAll(json['quran_bookmarks'] as List);
      }
      if (json['quran_prefs'] != null) {
        await QuranPrefs.importPrefs(Map<String, dynamic>.from(json['quran_prefs'] as Map));
      }
      if (json['zakat'] != null) {
        await ZakatHelper.importData(Map<String, dynamic>.from(json['zakat'] as Map));
      }
      // ওমরাহ সেকশন — এই ফিচারের আগের পুরনো ব্যাকআপে 'umrah' key নাও থাকতে
      // পারে, তাই null হলে বর্তমান ওমরাহ সেটিংস যেমন আছে তেমনই থাকবে।
      if (json['umrah'] != null) {
        final u = Map<String, dynamic>.from(json['umrah'] as Map);
        if (u['progress'] != null) {
          await UmrahProgress.instance
              .importData(Map<String, dynamic>.from(u['progress'] as Map));
        }
        if (u['text_prefs'] != null) {
          await UmrahTextPrefs.importData(
              Map<String, dynamic>.from(u['text_prefs'] as Map));
        }
      }
      widget.onChanged();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(widget.lang.isBn ? 'রিস্টোর সম্পন্ন' : 'Restore complete'),
        backgroundColor: AppTheme.completed));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'), backgroundColor: AppTheme.missed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isBn = lang.isBn;

    return Scaffold(
      appBar: AppBar(title: Text(lang.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User name
          _sectionTitle(lang.userName),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(
              controller: _nameCtrl,
              style: TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                hintText: 'FAYSAL',
                hintStyle: TextStyle(color: AppTheme.textSecondary),
                filled: true, fillColor: AppTheme.cardBg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            )),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: _saveName, child: Text(lang.save)),
          ]),

          const SizedBox(height: 24),

          // Language
          _sectionTitle(lang.language),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _LangBtn(label: lang.bangla, selected: _currentLang == 'bn', onTap: () => _setLang('bn'))),
            const SizedBox(width: 12),
            Expanded(child: _LangBtn(label: lang.english, selected: _currentLang == 'en', onTap: () => _setLang('en'))),
          ]),

          const SizedBox(height: 24),

          // থিম: ডার্ক / লাইট
          _sectionTitle(isBn ? 'থিম' : 'Theme'),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _LangBtn(
                label: isBn ? '🌙 ডার্ক মোড' : '🌙 Dark',
                selected: AppTheme.isDark,
                onTap: () => _setDarkMode(true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LangBtn(
                label: isBn ? '☀️ লাইট মোড' : '☀️ Light',
                selected: !AppTheme.isDark,
                onTap: () => _setDarkMode(false),
              ),
            ),
          ]),

          const SizedBox(height: 24),

          // Time Format (12/24 hour)
          _sectionTitle(isBn ? 'সময়ের ফরম্যাট' : 'Time Format'),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _LangBtn(
                label: isBn ? '১২ ঘণ্টা (am/pm)' : '12 Hour (am/pm)',
                selected: !_use24Hour,
                onTap: () => _setTimeFormat(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LangBtn(
                label: isBn ? '২৪ ঘণ্টা' : '24 Hour',
                selected: _use24Hour,
                onTap: () => _setTimeFormat(true),
              ),
            ),
          ]),

          const SizedBox(height: 24),

          // নোটিফিকেশন (নামাজ/নফল/নিষিদ্ধ সময়/রোজা — চালু-বন্ধ, টেস্ট, অনুমতি)
          _sectionTitle(isBn ? 'নোটিফিকেশন' : 'Notifications'),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => NotificationSettingsScreen(lang: lang),
              )),
              icon: const Icon(Icons.notifications_active),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(isBn ? 'নোটিফিকেশন সেটিংস' : 'Notification settings'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Backup & Restore
          _sectionTitle(isBn ? 'ব্যাকআপ ও রিস্টোর' : 'Backup & Restore'),
          const SizedBox(height: 8),
          Text(
            isBn
                ? 'আপনার সমস্ত ডেটা (নামাজ, রোজা, দৈনিক আমল, কোরআন বুকমার্ক, কোরআন সেটিংস, যাকাত হিসাব ও ওমরাহ সেটিংস সহ) Download ফোল্ডারে JSON ফাইলে সেভ করুন বা সেখান থেকে পুনরুদ্ধার করুন।'
                : 'Save all your data (prayers, roza, Daily Amal, Quran bookmarks, Quran settings, Zakat records, and Umrah settings) as a JSON file in your Download folder, or restore from one.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: ElevatedButton.icon(
              onPressed: _restore,
              icon: const Icon(Icons.restore),
              label: Text(lang.restore),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.cardBg, foregroundColor: AppTheme.gold),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: _backup,
              icon: const Icon(Icons.backup),
              label: Text(lang.backup),
            )),
          ]),

          const SizedBox(height: 24),

          // Hijri Adjust
          _sectionTitle(isBn ? 'হিজরি তারিখ সংশোধন' : 'Hijri Date Adjustment'),
          const SizedBox(height: 4),
          Text(
            isBn
                ? 'বাংলাদেশে সাধারণত সৌদি আরব থেকে ১ দিন পিছিয়ে থাকে (ডিফল্ট)। চাঁদ দেখার উপর ভিত্তি করে ±১ দিন পরিবর্তন করুন।'
                : 'Bangladesh is usually 1 day behind Saudi. Adjust ±1 day based on moon sighting.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _adjustBtn('-1', -1),
                const SizedBox(width: 16),
                _adjustBtn('0', 0),
                const SizedBox(width: 16),
                _adjustBtn('+1', 1),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    _hijriAdjust == 0
                        ? (isBn ? 'স্বাভাবিক' : 'Normal')
                        : _hijriAdjust == 1
                            ? (isBn ? '১ দিন এগিয়ে' : '1 day ahead')
                            : (isBn ? '১ দিন পিছিয়ে' : '1 day behind'),
                    style: TextStyle(color: AppTheme.gold, fontSize: 14, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          Center(child: Text(
            'MONI PRAYER v1.0.0\nSolo. Simple. Sacred.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          )),
        ],
      ),
    );
  }

  Widget _adjustBtn(String label, int val) {
    final isSelected = _hijriAdjust == val;
    return GestureDetector(
      onTap: () => _setHijriAdjust(val),
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppTheme.accent : AppTheme.primary.withOpacity(0.4)),
        ),
        child: Center(child: Text(
          label,
          style: TextStyle(color: isSelected ? Colors.white : AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        )),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 15));
  }
}

class _LangBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangBtn({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppTheme.accent : AppTheme.divider),
        ),
        child: Center(child: Text(label, style: TextStyle(
          color: selected ? Colors.white : AppTheme.textSecondary,
          fontWeight: FontWeight.bold))),
      ),
    );
  }
}
