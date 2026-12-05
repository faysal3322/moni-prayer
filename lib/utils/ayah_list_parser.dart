import 'dart:math' as math;

/// একটা লাইন থেকে বোঝা এক টুকরো: একটা সূরার কিছু আয়াত।
class AyahListEntry {
  /// null হলে লাইনটা বোঝা যায়নি ([isBad] true)
  final int? sura;
  final List<int> ayas;
  final List<String> warnings;
  final bool isBad;
  final String? error;
  final String sourceLine;

  const AyahListEntry({
    required this.sura,
    required this.ayas,
    required this.sourceLine,
    this.warnings = const [],
    this.isBad = false,
    this.error,
  });
}

class AyahListParseResult {
  final List<AyahListEntry> entries;

  /// সূরা/আয়াতের সাথে সম্পর্কহীন যে লাইনগুলো বাদ গেছে (ভূমিকা, শিরোনাম ইত্যাদি)
  final List<String> ignored;
  const AyahListParseResult(this.entries, this.ignored);
}

/// পেস্ট করা লেখা (যেমন "সূরা বাকারার শেষ ৩ আয়াত", "সূরা রহমান ৩৩ থেকে ৪০",
/// "2:255-257", "সূরা ইখলাস, ফালাক ও নাস") থেকে সূরা ও আয়াতের তালিকা বের করে।
///
/// সম্পূর্ণ অফলাইন ও নিয়মভিত্তিক (কোনো AI/ইন্টারনেট লাগে না)। যা নিশ্চিত
/// বোঝা যায়নি সেটা warning হিসেবে চিহ্নিত থাকে, যাতে ব্যবহারকারী যাচাই করে নিতে পারেন।
class AyahListParser {
  /// সূরা নম্বর → আয়াত সংখ্যা (১..১১৪)
  final Map<int, int> ayaCounts;

  /// সূরা নম্বর → ইংরেজি translit নাম (ঐচ্ছিক; ইংরেজিতে লেখা তালিকার জন্য)
  final Map<int, String> translit;

  late final List<_IdxItem> _index;

  AyahListParser({required this.ayaCounts, this.translit = const {}}) {
    final list = <_IdxItem>[];
    for (var s = 1; s <= 114; s++) {
      for (final a in _aliases[s - 1]) {
        final f = _foldBn(a);
        if (f.isNotEmpty) list.add(_IdxItem(s, f));
      }
      final t = translit[s];
      if (t != null) {
        final f = _foldLatin(t);
        if (f.isNotEmpty) list.add(_IdxItem(s, f));
      }
    }
    _index = list;
  }

  /// প্রদর্শনের জন্য সূরার বাংলা নাম
  static String suraNameBn(int sura) {
    if (sura < 1 || sura > 114) return '';
    return clean(_aliases[sura - 1].first);
  }

  // ───────────────────────── স্বাভাবিকীকরণ ─────────────────────────

  static const Map<String, String> _digitMap = {
    '০': '0', '১': '1', '২': '2', '৩': '3', '৪': '4',
    '৫': '5', '৬': '6', '৭': '7', '৮': '8', '৯': '9',
    '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
    '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
  };

  /// বাংলা/আরবি অঙ্ক → ASCII, শূন্য-প্রস্থ চিহ্ন বাদ, য়/ড়/ঢ় এক রূপে।
  /// কোডের ভেতরের ধ্রুবক ও ইনপুট দুটোই এর মধ্য দিয়ে যায়, যাতে একই অক্ষর
  /// দুই রকম কোডপয়েন্টে লেখা থাকলেও মিলে যায়।
  static String clean(String s) {
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(_digitMap[ch] ?? ch);
    }
    return b
        .toString()
        .replaceAll('\u200C', '')
        .replaceAll('\u200D', '')
        .replaceAll('\u09AF\u09BC', '\u09DF')
        .replaceAll('\u09A1\u09BC', '\u09DC')
        .replaceAll('\u09A2\u09BC', '\u09DD');
  }

  static final Map<String, String> _foldMap = _buildFoldMap();
  static Map<String, String> _buildFoldMap() {
    final m = <String, String>{};
    void a(String chars, String to) {
      for (final c in chars.split('')) {
        m[c] = to;
      }
    }

    a('ইঈিী', 'i');
    a('উঊুূ', 'u');
    a('এে', 'e');
    a('ওো', 'o');
    a('আা', 'a');
    a('সশষছ', 's');
    a('জয', 'j');
    a('নণ', 'n');
    a('\u09DC\u09DD', 'r');
    a('\u09DF', 'i');
    a('\u0981\u0982\u0983', '');
    return m;
  }

  static const String _drop =
      "\u09CD'\u2019\u2018\u02BC\u02BF`-\u2013 _.,\u0964:;!?()\"\u201C\u201D";

  /// বাংলা নামের "ধ্বনি-সমান" রূপ: ী/ি, ূ/ু, শ/ষ/স ইত্যাদি এক, হসন্ত ও দ্বিত্ব বাদ।
  static String _foldBn(String input) {
    final s = clean(input).replaceAll('\u09CD\u09AC', '').replaceAll('\u09CD\u09AF', '');
    final out = StringBuffer();
    var last = '';
    for (final ch in s.split('')) {
      if (_drop.contains(ch)) continue;
      final c = _foldMap[ch] ?? ch;
      if (c.isEmpty || c == last) continue;
      out.write(c);
      last = c;
    }
    return out.toString();
  }

  static final RegExp _latinArticle = RegExp(r'^(al|an|ar|as|at|ad|az|ash|adh|aal)');
  static String _foldLatin(String input) {
    var s = input.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    s = s.replaceFirst(_latinArticle, '');
    final out = StringBuffer();
    var last = '';
    for (final ch in s.split('')) {
      if (ch == last) continue;
      out.write(ch);
      last = ch;
    }
    return out.toString();
  }

  static final RegExp _bnChar = RegExp('[\u0980-\u09FF]');

  static int _lev(String a, String b) {
    if (a == b) return 0;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = <int>[i];
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur.add(math.min(math.min(prev[j] + 1, cur[j - 1] + 1), prev[j - 1] + cost));
      }
      prev = cur;
    }
    return prev.last;
  }

  static int _tol(int n) => n <= 3 ? 0 : (n <= 6 ? 1 : 2);

  static final RegExp _article = RegExp(clean(r'^(আল|আন|আর|আস|আত|আদ|আশ|আয|আজ)[\s\-]+(.+)$'));

  /// নাম থেকে সূরা খোঁজে। null = মেলেনি।
  _Match? _matchName(String rawName, {bool exactOnly = false}) {
    final name = clean(rawName);
    final base = <String>[name];
    final am = _article.firstMatch(name);
    if (am != null) base.add(am.group(2)!);
    final cands = <String>[...base];
    final sufs = [clean('ের'), clean('র'), clean('য়ের')];
    for (final b in base) {
      for (final suf in sufs) {
        if (b.endsWith(suf) && b.length > suf.length + 1) {
          cands.add(b.substring(0, b.length - suf.length));
        }
      }
    }

    int bestSura = -1;
    var bestDist = 1 << 20;
    var tied = <int>[];
    for (final cand in cands) {
      final f = _bnChar.hasMatch(cand) ? _foldBn(cand) : _foldLatin(cand);
      if (f.isEmpty) continue;
      final perSura = <int, int>{};
      for (final it in _index) {
        final d = _lev(f, it.folded);
        final cur = perSura[it.sura];
        if (cur == null || d < cur) perSura[it.sura] = d;
      }
      for (final e in perSura.entries) {
        if (e.value < bestDist) {
          bestDist = e.value;
          bestSura = e.key;
          tied = [e.key];
        } else if (e.value == bestDist && !tied.contains(e.key)) {
          tied.add(e.key);
        }
      }
      if (bestSura != -1 && bestDist == 0) break;
    }
    if (bestSura == -1) return null;
    final first = cands.first;
    final flen = _bnChar.hasMatch(first) ? _foldBn(first).length : _foldLatin(first).length;
    final allowed = exactOnly ? 0 : _tol(flen);
    if (bestDist > allowed) return null;
    return _Match(bestSura, bestDist, tied.length > 1);
  }

  // ───────────────────────── মূল পার্সার ─────────────────────────

  static final RegExp _key =
      RegExp(clean(r'(সূরাতুল|সূরাহ|সূরা|সুরাহ|সুরা|surah|surat|sura)'), caseSensitive: false);

  static final Set<String> _stop = {
    'এর', 'এ', 'শুরু', 'শুরুর', 'শুরুতে', 'শেষ', 'শেষের', 'মোট', 'আয়াত', 'আয়াতের',
    'আয়াতসমূহ', 'নং', 'নম্বর', 'প্রথম', 'পুরো', 'সম্পূর্ণ', 'থেকে', 'হতে',
    'verse', 'verses', 'ayah', 'ayat', 'first', 'last', 'total',
  }.map(clean).toSet();

  static final List<String> _cut =
      ['অর্থাৎ', 'অর্থাত', 'যেমন', 'যথা', '('].map(clean).toList();

  static final RegExp _refRe = RegExp(
      clean(r'(\d{1,3})\s*[:：]\s*(\d{1,3})(?:\s*(?:-|–|—|to|থেকে)\s*(\d{1,3}))?'));
  static final RegExp _kursiRe = RegExp(clean(r'আয়াতুল\s*(কুরসী|কুরসি|কুরছি)'));
  static final RegExp _splitRe = RegExp(clean(r'[,،]|\sও\s|\sএবং\s|\sআর\s'));
  static final RegExp _totalRe = RegExp(clean(r'মোট\s*(\d+)'));
  static final RegExp _firstRe = RegExp(clean(r'(?:শুরু(?:র|তে)?|প্রথম|first)\D{0,12}?(\d+)'));
  static final RegExp _lastRe = RegExp(clean(r'(?:শেষ(?:ের)?|last)\D{0,12}?(\d+)'));
  static final RegExp _rangeRe = RegExp(clean(r'(\d+)\s*(?:-|–|—|থেকে|হতে|to)\s*(\d+)'));
  static final RegExp _rangeFullRe =
      RegExp(clean(r'(\d+)\s*(?:-|–|—|থেকে|হতে|to)\s*(\d+)(\s*পর্যন্ত)?'));
  static final RegExp _countAfterRe = RegExp(clean(r'^\s*(?:টি\s*)?আয়াত'));
  static final RegExp _numRe = RegExp(r'\d+');
  static final RegExp _digitRe = RegExp(r'\d');
  static final RegExp _trimPunctRe =
      RegExp("^[,\u0964:;.'\"\u201C\u201D()]+|[,\u0964:;.'\"\u201C\u201D()]+\$");
  static final RegExp _endSepRe = RegExp('[,\u0964;:]\$');
  static final RegExp _tailDandaRe = RegExp('[\u0964.:;]+\$');
  static final RegExp _bulletRe = RegExp('^[\\s\u2022\\-\u2013*\u00B7]+');
  static final RegExp _numberingRe = RegExp('^\\d{1,3}\\s*[.)\u0964]\\s*');
  static final RegExp _markerRe =
      RegExp(clean(r'(\s|^)(\d{1,3})\s*[.)]\s*(?=সূরা|সুরা)'));
  static final RegExp _wsRe = RegExp(r'\s+');

  /// "শেষ দুই আয়াত", "প্রথম দশ আয়াত" — বাংলা সংখ্যার শব্দ
  static final Map<String, int> _numWords = {
    'এক': 1, 'দুই': 2, 'দুটি': 2, 'তিন': 3, 'তিনটি': 3, 'চার': 4, 'চারটি': 4,
    'পাঁচ': 5, 'পাঁচটি': 5, 'ছয়': 6, 'ছয়টি': 6, 'সাত': 7, 'সাতটি': 7,
    'আট': 8, 'আটটি': 8, 'নয়': 9, 'নয়টি': 9, 'দশ': 10, 'দশটি': 10,
    'এগারো': 11, 'বারো': 12, 'তেরো': 13, 'চৌদ্দ': 14, 'পনেরো': 15,
  }.map((k, v) => MapEntry(clean(k), v));

  static final Set<String> _posWords =
      {'শুরু', 'শুরুর', 'শুরুতে', 'শেষ', 'শেষের', 'প্রথম', 'মোট'}.map(clean).toSet();

  static final String _ayatWord = clean('আয়াত');

  static final RegExp _edgePunctRe = RegExp('^[,\u0964]+|[,\u0964]+\$');

  /// "শেষ দুই আয়াত" → "শেষ 2 আয়াত"
  String _numWordsToDigits(String rest) {
    final toks = rest.split(_wsRe).where((t) => t.isNotEmpty).toList();
    final out = <String>[];
    for (var i = 0; i < toks.length; i++) {
      final c = toks[i].replaceAll(_edgePunctRe, '');
      final v = _numWords[c];
      final prevIsPos = i > 0 && _posWords.contains(toks[i - 1].replaceAll(_edgePunctRe, ''));
      final nextIsAyat = i + 1 < toks.length && toks[i + 1].startsWith(_ayatWord);
      if (v != null && (prevIsPos || nextIsAyat)) {
        out.add('$v');
      } else {
        out.add(toks[i]);
      }
    }
    return out.join(' ');
  }

  AyahListParseResult parse(String text) {
    final normalized =
        clean(text).replaceAllMapped(_markerRe, (m) => '\n${m.group(2)}. ');
    final entries = <AyahListEntry>[];
    final ignored = <String>[];
    for (final raw in normalized.split('\n')) {
      if (raw.trim().isEmpty) continue;
      final r = _parseLine(raw);
      if (r == null) {
        ignored.add(raw.trim());
      } else {
        entries.addAll(r);
      }
    }
    return AyahListParseResult(entries, ignored);
  }

  AyahListEntry _bad(String msg, String line) =>
      AyahListEntry(sura: null, ayas: const [], sourceLine: line, isBad: true, error: msg);

  AyahListEntry _make(int s, List<int> ayas, List<String> warns, String line) {
    if (s < 1 || s > 114) return _bad('সূরা নম্বর ঠিক নয়: $s', line);
    final n = ayaCounts[s] ?? 0;
    final ok = ayas.where((a) => a >= 1 && a <= n).toList();
    final w = List<String>.from(warns);
    if (ok.length != ayas.length) {
      w.add('সূরায় মাত্র $n আয়াত আছে — বাইরের আয়াত বাদ গেছে');
    }
    if (ok.isEmpty) {
      return AyahListEntry(
          sura: s,
          ayas: const [],
          sourceLine: line,
          warnings: w,
          isBad: true,
          error: 'আয়াত নম্বর সূরার সীমার বাইরে (মোট $n আয়াত)');
    }
    final sorted = ok.toSet().toList()..sort();
    return AyahListEntry(sura: s, ayas: sorted, sourceLine: line, warnings: w);
  }

  List<int> _seq(int a, int b) => [for (var i = a; i <= b; i++) i];

  List<AyahListEntry>? _parseLine(String rawLine) {
    final original = rawLine.trim();
    var line = original.replaceFirst(_bulletRe, '').replaceFirst(_numberingRe, '');
    for (final cutWord in _cut) {
      final ci = line.indexOf(cutWord);
      if (ci > 0) line = line.substring(0, ci);
    }
    line = line.trim();
    if (line.isEmpty) return null;

    // ১) সংখ্যায় রেফারেন্স: 2:255, ২:২৫৫-২৫৭
    final refs = _refRe.allMatches(line).toList();
    if (refs.isNotEmpty) {
      final out = <AyahListEntry>[];
      for (final m in refs) {
        final s = int.parse(m.group(1)!);
        final a = int.parse(m.group(2)!);
        final b = m.group(3) != null ? int.parse(m.group(3)!) : a;
        out.add(_make(s, _seq(math.min(a, b), math.max(a, b)), const [], original));
      }
      return out;
    }

    // ২) সূরার নাম
    final km = _key.firstMatch(line);
    final strict = km == null;
    String after;
    if (km != null) {
      after = line.substring(km.end).trim();
    } else {
      if (_kursiRe.hasMatch(line)) return [_make(2, [255], const [], original)];
      final tc = line.split(_wsRe).length;
      final hasDigit = _digitRe.hasMatch(line);
      if (tc > 5 || (!hasDigit && tc > 3)) return null;
      after = line;
    }

    final toks = after.split(_wsRe).where((t) => t.isNotEmpty).toList();
    final nameParts = <String>[];
    var i = 0;
    while (i < toks.length) {
      final t = toks[i];
      final c = t.replaceAll(_trimPunctRe, '');
      if (_digitRe.hasMatch(c) || _stop.contains(c)) break;
      if (_numWords.containsKey(c) && i + 1 < toks.length && toks[i + 1].startsWith(_ayatWord)) break;
      if (c.isNotEmpty) nameParts.add(c);
      i++;
      if (_endSepRe.hasMatch(t)) break;
    }
    final rest = toks.sublist(i).join(' ');

    // একাধিক পূর্ণ সূরা: "সূরা ইখলাস, ফালাক ও নাস"
    if (!_digitRe.hasMatch(after) && !strict) {
      final parts =
          after.split(_splitRe).map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        final res = <_Match>[];
        var allOk = true;
        for (final p in parts) {
          final mm = _matchName(p.replaceAll(_tailDandaRe, ''));
          if (mm == null) {
            allOk = false;
            break;
          }
          res.add(mm);
        }
        if (allOk) {
          return [
            for (final r in res) _make(r.sura, _seq(1, ayaCounts[r.sura] ?? 0), const [], original)
          ];
        }
      }
    }

    if (nameParts.isEmpty) {
      return strict ? null : [_bad('সূরার নাম পাওয়া যায়নি', original)];
    }
    final nm = nameParts.join(' ');
    final m = _matchName(nm, exactOnly: strict);
    if (m == null) {
      return strict ? null : [_bad('সূরার নাম বোঝা যায়নি: "$nm"', original)];
    }
    final warns = <String>[];
    if (m.ambiguous) {
      warns.add('নামটা একাধিক সূরার সাথে মিলছে — যাচাই করুন');
    } else if (m.dist > 0) {
      warns.add('নাম প্রায় মিলেছে ("$nm") — যাচাই করুন');
    }
    return [_analyse(m.sura, ayaCounts[m.sura] ?? 0, rest, warns, original)];
  }

  String _blank(String t, Match m) => '${t.substring(0, m.start)} ${t.substring(m.end)}';

  AyahListEntry _analyse(int s, int n, String rest, List<String> warns, String line) {
    var t = _numWordsToDigits(rest);
    int? total;
    int? first;
    int? last;

    var m = _totalRe.firstMatch(t);
    if (m != null) {
      total = int.parse(m.group(1)!);
      t = _blank(t, m);
    }
    m = _firstRe.firstMatch(t);
    if (m != null) {
      first = int.parse(m.group(1)!);
      t = _blank(t, m);
    }
    m = _lastRe.firstMatch(t);
    if (m != null) {
      last = int.parse(m.group(1)!);
      t = _blank(t, m);
    }

    final explicit = <int>{};
    for (final r in _rangeRe.allMatches(t)) {
      final a = int.parse(r.group(1)!);
      final b = int.parse(r.group(2)!);
      explicit.addAll(_seq(math.min(a, b), math.max(a, b)));
    }
    t = t.replaceAll(_rangeFullRe, ' ');

    int? count;
    for (final nm in _numRe.allMatches(t)) {
      final v = int.parse(nm.group(0)!);
      final tail = t.substring(nm.end, math.min(t.length, nm.end + 12));
      if (_countAfterRe.hasMatch(tail)) {
        count = v;
      } else {
        explicit.add(v);
      }
    }

    List<int> ayas;
    if (explicit.isNotEmpty) {
      ayas = explicit.toList()..sort();
      final exp = <int>{};
      if (first != null) exp.addAll(_seq(1, first));
      if (last != null) exp.addAll(_seq(math.max(1, n - last + 1), n));
      if (exp.isNotEmpty && !ayas.toSet().containsAll(exp)) {
        warns.add('"শুরু/শেষ"-এর হিসাব ও আয়াত নম্বর মিলছে না — নম্বরগুলোই ধরা হয়েছে');
      }
      final want = total ?? count;
      if (want != null && want != ayas.length) {
        warns.add('লেখা আছে $want আয়াত, কিন্তু নম্বর থেকে হয় ${ayas.length} আয়াত');
      }
    } else if (first != null || last != null) {
      ayas = [];
      if (first != null) ayas.addAll(_seq(1, math.min(first, n)));
      if (last != null) ayas.addAll(_seq(math.max(1, n - last + 1), n));
      if ((first != null && first > n) || (last != null && last > n)) {
        warns.add('সূরায় মাত্র $n আয়াত আছে');
      }
    } else if (total != null || count != null) {
      final v = total ?? count!;
      if (v == n) {
        ayas = _seq(1, n);
      } else if (total != null) {
        ayas = _seq(1, n);
        warns.add('সূরায় $n আয়াত আছে, লেখা আছে $v — পুরো সূরা ধরা হয়েছে');
      } else {
        ayas = _seq(1, math.min(v, n));
        warns.add('শুরুর $v আয়াত ধরা হয়েছে — যাচাই করুন');
      }
    } else {
      ayas = _seq(1, n);
    }
    return _make(s, ayas, warns, line);
  }

  // ───────────────────────── সূরার বাংলা নামের তালিকা ─────────────────────────
  // সূচক = সূরা নম্বর - ১; প্রথম নামটা প্রদর্শনে দেখানো হয়।
  static const List<List<String>> _aliases = [
    ['ফাতিহা', 'ফাতেহা', 'আলফাতিহা', 'উম্মুল কিতাব'],
    ['বাকারা', 'বাকারাহ', 'বাক্বারা', 'বাকারাহ', 'আল বাকারা'],
    ['আলে ইমরান', 'আল ইমরান', 'আলি ইমরান', 'ইমরান'],
    ['নিসা', 'আন নিসা'],
    ['মায়িদা', 'মায়েদা', 'মায়িদাহ', 'মায়েদাহ', 'আল মায়িদা'],
    ['আনআম', 'আনয়াম', 'আন আম'],
    ['আরাফ', 'আল আরাফ'],
    ['আনফাল', 'আল আনফাল'],
    ['তাওবা', 'তওবা', 'তাওবাহ', 'বারাআত'],
    ['ইউনুস'],
    ['হুদ'],
    ['ইউসুফ'],
    ['রাদ', 'রাদ'],
    ['ইবরাহীম', 'ইব্রাহীম', 'ইবরাহিম', 'ইব্রাহিম'],
    ['হিজর'],
    ['নাহল'],
    ['বনী ইসরাঈল', 'বনি ইসরাইল', 'বনী ইসরাইল', 'ইসরা', 'আল ইসরা'],
    ['কাহফ', 'কাহাফ', 'আল কাহাফ', 'আল কাহফ'],
    ['মারইয়াম', 'মরিয়ম', 'মারিয়াম'],
    ['ত্বহা', 'তাহা', 'ত্বা-হা', 'তোয়াহা', 'ত্ব-হা'],
    ['আম্বিয়া', 'আল আম্বিয়া'],
    ['হজ্জ', 'হজ', 'হাজ্জ', 'হজ্ব'],
    ['মুমিনুন', 'মুমিনূন', 'আল মুমিনুন', 'মুমিনিন'],
    ['নূর', 'নুর', 'আন নূর'],
    ['ফুরকান', 'ফুরক্বান', 'আল ফুরকান'],
    ['শুআরা', 'শোয়ারা', 'শুয়ারা', 'শুআরা'],
    ['নামল', 'নমল', 'আন নামল'],
    ['কাসাস', 'ক্বাসাস', 'কাছাছ'],
    ['আনকাবুত', 'আনকাবূত', 'আন কাবুত'],
    ['রুম', 'রূম'],
    ['লুকমান', 'লোকমান', 'লুক্বমান'],
    ['সাজদা', 'সিজদা', 'সাজদাহ', 'সেজদা', 'আস সাজদা'],
    ['আহযাব', 'আহজাব'],
    ['সাবা'],
    ['ফাতির', 'ফাতীর', 'ফাত্বির', 'ফাতিরা'],
    ['ইয়াসীন', 'ইয়াসিন', 'ইয়া-সীন'],
    ['সাফফাত', 'সাফ্ফাত', 'ছাফফাত'],
    ['সোয়াদ', 'ছোয়াদ', 'সাদ', 'স্বাদ'],
    ['যুমার', 'জুমার'],
    ['গাফির', 'গাফের', 'মুমিন'],
    ['ফুসসিলাত', 'হা-মীম সাজদা', 'হামীম সাজদা'],
    ['শূরা', 'শুরা'],
    ['যুখরুফ', 'জুখরুফ'],
    ['দুখান', 'দোখান'],
    ['জাসিয়া', 'জাছিয়া'],
    ['আহক্বাফ', 'আহকাফ'],
    ['মুহাম্মাদ', 'মুহাম্মদ'],
    ['ফাতহ', 'ফাত্হ'],
    ['হুজুরাত'],
    ['ক্বাফ', 'কাফ'],
    ['যারিয়াত', 'জারিয়াত'],
    ['তূর', 'তুর'],
    ['নাজম', 'নাজ্ম'],
    ['কামার', 'ক্বামার'],
    ['রহমান', 'রাহমান', 'আর রহমান'],
    ['ওয়াকিয়া', 'ওয়াক্বিয়া', 'ওয়াকিয়াহ'],
    ['হাদীদ', 'হাদিদ'],
    ['মুজাদালা', 'মুজাদিলা'],
    ['হাশর', 'হাশ্র'],
    ['মুমতাহিনা', 'মুমতাহানা'],
    ['সাফ', 'সফ'],
    ['জুমুআ', 'জুমা', 'জুমুয়া', 'জুমআ'],
    ['মুনাফিকুন', 'মুনাফিকূন'],
    ['তাগাবুন'],
    ['তালাক', 'ত্বালাক'],
    ['তাহরীম', 'তাহরিম'],
    ['মুলক', 'মূলক', 'মুল্ক'],
    ['কলম', 'ক্বলম', 'ক্বালাম'],
    ['হাক্কা', 'হাক্কাহ', 'হাক্বক্বাহ'],
    ['মাআরিজ', 'মাআরিজ'],
    ['নূহ', 'নুহ'],
    ['জ্বিন', 'জিন'],
    ['মুযযাম্মিল', 'মুজ্জাম্মিল', 'মুযাম্মিল'],
    ['মুদ্দাসসির', 'মুদ্দাসির'],
    ['কিয়ামাহ', 'কিয়ামা', 'ক্বিয়ামাহ'],
    ['ইনসান', 'দাহর'],
    ['মুরসালাত'],
    ['নাবা', 'আন নাবা'],
    ['নাযিআত', 'নাজিয়াত', 'নাযিয়াত'],
    ['আবাসা'],
    ['তাকভীর', 'তাকউইর', 'তাকবীর'],
    ['ইনফিতার'],
    ['মুতাফফিফীন', 'মুতাফফিফিন', 'মুতাফ্ফিফীন'],
    ['ইনশিকাক'],
    ['বুরুজ'],
    ['তারিক', 'ত্বারিক'],
    ['আলা', 'আলা', 'আলা'],
    ['গাশিয়া', 'গাশিয়াহ'],
    ['ফাজর', 'ফজর'],
    ['বালাদ'],
    ['শামস'],
    ['লাইল'],
    ['দুহা', 'যোহা', 'দোহা', 'জোহা'],
    ['ইনশিরাহ', 'আলাম নাশরাহ', 'শারহ'],
    ['তীন', 'তিন'],
    ['আলাক', 'আলাক্ব'],
    ['কদর', 'কাদর', 'ক্বদর'],
    ['বাইয়্যিনাহ', 'বাইয়িনাহ', 'বায়্যিনাহ'],
    ['যিলযাল', 'জিলজাল', 'যিলযালাহ'],
    ['আদিয়াত'],
    ['কারিআহ', 'কারিয়া', 'ক্বারিআহ'],
    ['তাকাসুর'],
    ['আসর', 'আছর'],
    ['হুমাযাহ', 'হুমাযা', 'হুমাজাহ'],
    ['ফীল', 'ফিল'],
    ['কুরাইশ', 'কুরায়শ'],
    ['মাউন', 'মাঊন'],
    ['কাউসার', 'কাওসার'],
    ['কাফিরুন', 'কাফিরূন'],
    ['নাসর', 'নাছর'],
    ['লাহাব', 'মাসাদ'],
    ['ইখলাস', 'ইখলাছ'],
    ['ফালাক', 'ফালাক্ব', 'ফালাক্ক'],
    ['নাস', 'নাছ'],
  ];
}

class _IdxItem {
  final int sura;
  final String folded;
  const _IdxItem(this.sura, this.folded);
}

class _Match {
  final int sura;
  final int dist;
  final bool ambiguous;
  const _Match(this.sura, this.dist, this.ambiguous);
}
