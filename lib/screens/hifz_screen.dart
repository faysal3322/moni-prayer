import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as so;
import '../utils/quran_database_helper.dart';

enum St { pending, ok, minor, wrong }

class W {
  W(this.text, this.aya, this.no) : key = skel(text);
  final String text, key;
  final int aya, no;
  St st = St.pending;
  bool helped = false;
}

/// মিলানোর জন্য শব্দের কাঠামো: হরকত ও আলিফ বাদ
String skel(String s) => s
    .replaceAll('و\u0670', '')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll('ئ', 'ي')
    .replaceAll('ؤ', 'و')
    .replaceAll(RegExp('[^\u0621-\u064A]|[ءآأإاـ]'), '');

double sim(String a, String b) {
  if (a.isEmpty || b.isEmpty) return a == b ? 1 : 0;
  var p = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final c = [i];
    for (var j = 1; j <= b.length; j++) {
      c.add(min(min(c[j - 1] + 1, p[j] + 1), p[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1)));
    }
    p = c;
  }
  return 1 - p.last / max(a.length, b.length);
}

class HifzScreen extends StatefulWidget {
  const HifzScreen({super.key});
  @override
  State<HifzScreen> createState() => _HifzState();
}

class _HifzState extends State<HifzScreen> {
  static const base = 'https://huggingface.co/Abdou/quran-asr-tiny/resolve/main/';
  final rec = AudioRecorder();
  final player = AudioPlayer();
  so.OfflineRecognizer? asr;
  List<Map<String, dynamic>> chapters = [];
  List<W> words = [];
  int sura = 1, pos = 0, mode = 1, silent = 0;
  bool muted = false, hearing = false;
  String status = 'প্রস্তুত হচ্ছে…';
  final buf = <double>[];
  int fresh = 0, alarm = 0;
  SharedPreferences? prefs;
  StreamSubscription<Uint8List>? mic;
  Timer? watchdog;
  DateTime lastChunk = DateTime.now();
  bool opening = false;
  double level = 0;
  int anchor = -1, cost = 0;
  List<double>? test;
  String heardText = '';
  // পিছিয়ে পড়লে আবার ধরা
  int stuck = 0, candidate = -1;
  // শিক্ষক: delay = কত সেকেন্ড থামলে বলবেন (০ = বন্ধ)
  int delay = 2, prompts = 0, turn = 0, hint = -1;
  bool armed = false, lost = false;
  DateTime lastVoice = DateTime.now();
  final fetching = <String>{};
  String cache = '';
  double noise = 0.002;
  final scroll = ScrollController();
  List<List<int>> rows = [];
  double rowsWidth = 0;
  static const rowH = 62.0;
  static const arabic = TextStyle(fontFamily: 'ScheherazadeNew', fontSize: 28);

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    try {
      chapters = await QuranDatabaseHelper.getChapters();
      prefs = await SharedPreferences.getInstance();
      mode = prefs!.getInt('hifz_mode') ?? 1;
      delay = prefs!.getInt('hifz_delay') ?? 2;
      cache = (await getTemporaryDirectory()).path;
      await load(prefs!.getInt('hifz_last') ?? 1);
      final dir = (await getApplicationSupportDirectory()).path;
      for (final n in ['model.int8.onnx', 'tokens.txt']) {
        final f = File('$dir/$n');
        if (await f.exists()) continue;
        say('প্রথমবার ভয়েস মডেল নামছে (প্রায় ১৯ MB)…');
        final r = await http.get(Uri.parse('$base$n'));
        if (r.statusCode != 200) throw 'ডাউনলোড ব্যর্থ ${r.statusCode}';
        final part = await File('${f.path}.part').writeAsBytes(r.bodyBytes);
        await part.rename(f.path);
      }
      so.initBindings();
      asr = so.OfflineRecognizer(so.OfflineRecognizerConfig(
          model: so.OfflineModelConfig(
              zipformerCtc: so.OfflineZipformerCtcModelConfig(model: '$dir/model.int8.onnx'),
              tokens: '$dir/tokens.txt',
              numThreads: 2)));
      if (!await rec.hasPermission()) throw 'মাইক্রোফোনের অনুমতি দিন';
      await openMic();
      if (!mounted) return;
      // ২ সেকেন্ড কোনো শব্দ-ডেটা না এলে মাইক আবার চালু
      watchdog = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (muted) return;
        final now = DateTime.now();
        if (now.difference(lastChunk).inSeconds >= 2) {
          openMic();
          return;
        }
        // পড়তে পড়তে থেমে গেলে তবেই শিক্ষক বলবেন; পড়ার মাঝে কখনো নয়
        final wait = now.difference(lastVoice).inMilliseconds;
        if (delay > 0 && armed && !lost && test == null && prompts < 2 && wait >= (delay + prompts * 6) * 1000) teach();
      });
      say('শুনছি… পড়তে থাকুন');
    } catch (e) {
      say('সমস্যা: $e');
    }
  }

  Future<void> openMic() async {
    if (opening) return;
    opening = true;
    try {
      await mic?.cancel();
      if (await rec.isRecording() || await rec.isPaused()) await rec.stop();
      final stream = await rec.startStream(const RecordConfig(
          encoder: AudioEncoder.pcm16bits, sampleRate: 16000, numChannels: 1));
      if (mounted) mic = stream.listen(onAudio);
      lastChunk = DateTime.now();
    } catch (e) {
      say('মাইক চালু হয়নি: $e');
    }
    opening = false;
  }

  void say(String s) {
    if (mounted) setState(() => status = s);
  }

  Future<void> load(int s, [int? resume]) async {
    final data = await QuranDatabaseHelper.getAyatUthmani(s);
    final list = <W>[];
    for (final r in data) {
      var t = (r['text'] as String)
          .split(' ')
          .where((x) => skel(x).isNotEmpty || x.contains('ا'))
          .toList();
      final aya = r['aya'] as int;
      // আয়াতের লেখায় বিসমিল্লাহ থাকলেই কেবল বাদ যাবে
      if (aya == 1 && s != 1 && t.length > 4 && skel(t[0]) == 'بسم' && skel(t[1]) == 'لله') {
        t = t.skip(4).toList();
      }
      for (var i = 0; i < t.length; i++) {
        list.add(W(t[i], aya, i + 1));
      }
    }
    // আগের অগ্রগতি ফিরিয়ে আনা
    final saved = prefs?.getString('hifz_$s') ?? '';
    var at = 0;
    if (saved.length == list.length) {
      for (var i = 0; i < list.length; i++) {
        final v = int.parse(saved[i]);
        list[i].st = St.values[v % 4];
        list[i].helped = v >= 4;
        if (v % 4 == 1 || v % 4 == 2) at = i + 1;
      }
    }
    // এই সূরায় শেষ যেখানে ছিলেন সেখানেই ফেরা
    at = (resume ?? prefs?.getInt('hifz_pos_$s') ?? at).clamp(0, list.length).toInt();
    prefs?.setInt('hifz_last', s);
    if (mounted) {
      turn++;
      player.stop();
      setState(() {
        sura = s;
        words = list;
        pos = at;
        buf.clear();
        anchor = -1;
        fresh = 0;
        muted = false;
        unsettle();
        rows = [];
        rowsWidth = 0;
      });
      follow();
      prefetch();
    }
  }

  /// নতুন জায়গা থেকে শুরুর আগে পুরোনো হিসাব মোছা
  void unsettle() {
    buf.clear();
    anchor = -1;
    fresh = silent = 0;
    stuck = prompts = 0;
    candidate = hint = -1;
    armed = lost = false;
  }

  void save() {
    prefs?.setString('hifz_$sura', words.map((w) => w.st.index + (w.helped ? 4 : 0)).join());
    prefs?.setInt('hifz_pos_$sura', pos);
  }

  /// সর্বশেষ পাঁচটি পঠিত জায়গা ("সূরা:আয়াত:শব্দ")
  void remember() {
    if (pos <= 0 || pos > words.length) return;
    final aya = words[pos - 1].aya;
    final list = prefs?.getStringList('hifz_recent') ?? [];
    // একটানা পড়লে একই জায়গা হালনাগাদ হবে, দূরে গেলে নতুন জায়গা
    list.removeWhere((e) {
      final v = e.split(':').map(int.parse).toList();
      return v[0] == sura && (v[1] - aya).abs() <= 3;
    });
    list.insert(0, '$sura:$aya:$pos');
    prefs?.setStringList('hifz_recent', list.take(5).toList());
  }

  void showRecent() {
    final list = prefs?.getStringList('hifz_recent') ?? [];
    showModalBottomSheet(
        context: context,
        builder: (c) => SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const ListTile(title: Text('সর্বশেষ পঠিত')),
                if (list.isEmpty) const ListTile(title: Text('এখনো কিছু পড়া হয়নি')),
                for (final e in list)
                  Builder(builder: (_) {
                    final v = e.split(':').map(int.parse).toList();
                    final name = chapters.where((x) => x['sura'] == v[0]).map((x) => x['name_transliteration']).join();
                    return ListTile(
                      leading: const Icon(Icons.history),
                      title: Text('${v[0]}. $name'),
                      subtitle: Text('আয়াত ${v[1]}'),
                      onTap: () {
                        Navigator.pop(c);
                        load(v[0], v[2]);
                      },
                    );
                  }),
              ]),
            ));
  }

  /// বর্তমান লাইনে স্ক্রল করা
  void follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!scroll.hasClients) return;
        final r = rows.indexWhere((x) => x.contains(pos));
        if (r < 0) return;
        scroll.animateTo(min(max(0, r - 2) * rowH, scroll.position.maxScrollExtent),
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });

  Future<void> reset() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('এই সূরার অগ্রগতি মুছবেন?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('না')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('মুছুন')),
              ],
            ));
    if (yes == true) {
      await prefs?.remove('hifz_$sura');
      await prefs?.remove('hifz_pos_$sura');
      await load(sura);
    }
  }

  void onAudio(Uint8List bytes) {
    lastChunk = DateTime.now();
    if (muted) return;
    final d = ByteData.sublistView(bytes);
    if (test != null) {
      for (var i = 0; i + 1 < bytes.length; i += 2) {
        test!.add(d.getInt16(i, Endian.little) / 32768);
      }
      return;
    }
    var sum = 0.0;
    final n = bytes.length ~/ 2;
    if (n == 0) return;
    for (var i = 0; i < n; i++) {
      final v = d.getInt16(i * 2, Endian.little) / 32768;
      buf.add(v);
      sum += v * v;
    }
    final rms = sqrt(sum / n);
    // ঘরের আওয়াজ অনুযায়ী নীরবতার সীমা
    noise = rms < noise ? rms : min(0.006, noise * 1.003 + 0.000005);
    final quiet = rms < max(0.006, noise * 2.5);
    if (!quiet) lastVoice = DateTime.now();
    if ((rms - level).abs() > 0.004) setState(() => level = rms);
    silent = quiet ? silent + n : 0;
    fresh += n;
    if (hearing == quiet && silent != n) setState(() => hearing = !quiet);
    final paused = silent > 4800;
    final end = paused || buf.length > 96000;
    // থামার অপেক্ষা না করে প্রতি ০.৬ সেকেন্ডে শোনা অংশ যাচাই
    if (end || (fresh > max(4000, cost * 48) && buf.length > silent + 4000)) {
      if (buf.length > silent + 4800) recognize(Float32List.fromList(buf), end, paused);
      fresh = 0;
      if (end) {
        // দ্রুত পড়ার সময় শব্দের মাঝখানে না কেটে সবচেয়ে শান্ত জায়গায় কাটা
        buf.removeRange(0, paused ? max(0, buf.length - 4800) : quietCut());
        silent = 0;
        anchor = -1;
      }
    }
  }

  int quietCut() {
    var best = max(0, buf.length - 24000);
    var low = double.infinity;
    for (var i = best; i + 1600 <= buf.length - 4000; i += 800) {
      var e = 0.0;
      for (var j = i; j < i + 1600; j++) {
        e += buf[j] * buf[j];
      }
      if (e < low) {
        low = e;
        best = i + 800;
      }
    }
    return best;
  }

  String decode(Float32List samples) {
    // আস্তে পড়লে আওয়াজ বাড়িয়ে মডেলে দেওয়া
    var peak = 0.0;
    for (final v in samples) {
      peak = max(peak, v.abs());
    }
    final gain = peak > 0.02 ? min(8.0, max(1.0, 0.7 / peak)) : 1.0;
    final s = asr!.createStream();
    s.acceptWaveform(samples: Float32List.fromList([for (final v in samples) v * gain]), sampleRate: 16000);
    asr!.decode(s);
    final text = asr!.getResult(s).text;
    s.free();
    return text;
  }

  void recognize(Float32List samples, bool end, bool paused) {
    final clock = Stopwatch()..start();
    final text = decode(samples);
    cost = clock.elapsedMilliseconds;
    final h = text.split(' ').map(skel).join();
    if (anchor < 0 || anchor > pos) anchor = pos;
    final before = pos, old = alarm;
    final quality = h.isEmpty || pos >= words.length ? 0.0 : align(h);
    var moved = pos != before;
    if (!moved && h.length >= 16) {
      // শোনা শেষ অংশ কি এখানকার, নাকি ছাত্র অন্য জায়গায় পড়ছে?
      lost = !near(h.substring(h.length - 16));
      if (lost && catchUp(h)) {
        moved = true;
        buf.removeRange(0, max(0, buf.length - 8000));
        anchor = -1;
      }
    }
    if (moved) {
      armed = true;
      lost = false;
      stuck = prompts = 0;
      candidate = hint = -1;
    } else if (paused && !lost && pos == anchor && h.length >= 4 && quality > 0.5 && pos < words.length) {
      words[pos].st = St.wrong;
      alarm++;
    }
    if (!mounted) return;
    setState(() {
      if (text.isNotEmpty) heardText = '$text (${cost}ms)';
    });
    if (moved || alarm != old) save();
    if (moved) {
      remember();
      follow();
      prefetch();
    }
  }

  /// tail-এর সাথে words[from..to) এর প্রতিটি জায়গার অমিল (কম = ভালো মিল)
  ({List<int> d, List<int> start, List<int> owner}) compare(String tail, int from, int to) {
    final t = StringBuffer();
    final owner = <int>[];
    for (var w = from; w < to; w++) {
      t.write(words[w].key);
      owner.addAll(List.filled(words[w].key.length, w));
    }
    final target = t.toString();
    final n = target.length;
    var d = List<int>.filled(n + 1, 0);
    var start = List<int>.generate(n + 1, (j) => j);
    for (var i = 1; i <= tail.length; i++) {
      final c = List<int>.filled(n + 1, i);
      final f = List<int>.filled(n + 1, 0);
      for (var j = 1; j <= n; j++) {
        var best = d[j - 1] + (tail[i - 1] == target[j - 1] ? 0 : 1);
        var at = start[j - 1];
        if (d[j] + 1 < best) {
          best = d[j] + 1;
          at = start[j];
        }
        if (c[j - 1] + 1 < best) {
          best = c[j - 1] + 1;
          at = f[j - 1];
        }
        c[j] = best;
        f[j] = at;
      }
      d = c;
      start = f;
    }
    return (d: d, start: start, owner: owner);
  }

  bool near(String tail) {
    final r = compare(tail, max(0, pos - 14), min(words.length, pos + 4));
    return r.d.skip(1).any((x) => x <= tail.length * 0.3);
  }

  /// ছাত্র যেখানে পড়ছে পুরো সূরায় খুঁজে সেখানে চলে যাওয়া
  bool catchUp(String h) {
    stuck++;
    final tail = h.substring(max(0, h.length - 36));
    final r = compare(tail, 0, words.length);
    final n = r.owner.length;
    if (n == 0) return false;
    var best = 1;
    for (var j = 2; j <= n; j++) {
      if (r.d[j] < r.d[best]) best = j;
    }
    if (r.d[best] > tail.length * 0.2) {
      candidate = -1;
      return false;
    }
    // একই কথা কয়েক জায়গায় থাকলে সামনের সবচেয়ে কাছেরটি
    var end = -1, places = 0, seen = -100;
    for (var j = 1; j <= n; j++) {
      if (r.d[j] > r.d[best] + 1) continue;
      final w = r.owner[j - 1];
      if (w - seen > 8) places++;
      seen = w;
      if (end < 0 && w >= pos) end = j;
      if (end >= 0 && r.owner[end - 1] + 3 >= w && r.d[j] < r.d[end]) end = j;
    }
    if (places == 1) end = best;
    if (end < 0 || (places > 1 && r.owner[end - 1] > pos + 60)) return false;
    final first = r.owner[min(r.start[end], n - 1)];
    var last = r.owner[end - 1];
    if (end < n && r.owner[end] == last) last--; // অর্ধেক শোনা শব্দ নয়
    if (last - first < 2 || (last <= pos + 1 && last >= pos - 8)) return false;
    final confirmed = candidate >= 0 && last >= candidate && last <= candidate + 8;
    final sure = places == 1 && tail.length >= 24 && r.d[end] <= tail.length * 0.1;
    candidate = last;
    if (!sure && !confirmed) return false;
    // পড়ার মাঝে বাদ পড়া শব্দ লাল থাকবে; অনেক দূরে গেলে সেটা নতুন জায়গা থেকে পড়া
    if (armed && first > pos && first - pos <= 250) {
      for (var i = pos; i < first; i++) {
        words[i].st = St.wrong;
      }
      alarm++;
    }
    for (var i = first; i <= last; i++) {
      words[i].st = words[i].st == St.wrong ? St.minor : St.ok;
    }
    pos = last + 1;
    return true;
  }

  /// শিক্ষক: থেমে যাওয়া জায়গা থেকে পাঁচটি শব্দ পড়ে দেন
  Future<void> teach() async {
    if (muted || pos >= words.length) return;
    prompts++;
    final list = words.sublist(pos, min(words.length, pos + 5));
    hint = pos + list.length;
    setState(() => list.first.st = St.wrong);
    alarm++;
    save();
    follow();
    await speak(list, 1.25);
  }

  File clip(W w) {
    String p(int x) => x.toString().padLeft(3, '0');
    return File('$cache/wbw_${p(sura)}_${p(w.aya)}_${p(w.no)}.mp3');
  }

  Uri link(W w) => Uri.parse('https://audio.qurancdn.com/wbw/${clip(w).path.split('wbw_').last}');

  /// সামনের শব্দগুলোর অডিও আগেই নামিয়ে রাখা, যাতে সাথে সাথে বাজে
  void prefetch() {
    if (cache.isEmpty) return;
    for (var i = pos; i < min(words.length, pos + 8); i++) {
      final file = clip(words[i]), url = link(words[i]);
      if (file.existsSync() || !fetching.add(file.path)) continue;
      () async {
        try {
          final r = await http.get(url).timeout(const Duration(seconds: 10));
          if (r.statusCode == 200) {
            final part = await File('${file.path}.part').writeAsBytes(r.bodyBytes);
            await part.rename(file.path);
          }
        } catch (_) {
          // ইন্টারনেট না থাকলে পরে আবার চেষ্টা হবে
        }
        fetching.remove(file.path);
      }();
    }
  }

  /// শোনা অক্ষরগুলো সামনের আয়াতের সাথে মেলায়; শব্দ জোড়া লাগলে বা ভাঙলেও ধরে
  double align(String h) {
    final from = max(0, anchor - 6), to = min(words.length, max(anchor, hint) + 3 + h.length ~/ 2);
    final t = StringBuffer();
    final owner = <int>[];
    final starts = <int, double>{};
    for (var w = from; w < to; w++) {
      // পিছন থেকে (পুনরায় পড়া) শুরু হতে পারে, কিন্তু সামনে লাফিয়ে নয়
      if (w <= anchor) starts[owner.length] = (anchor - w) * 0.05;
      // শিক্ষক যে শব্দগুলো বলেছেন তার যেকোনোটি থেকে ধরা যাবে
      if (w > anchor && w < hint) starts[owner.length] = 0.1;
      t.write(words[w].key);
      owner.addAll(List.filled(words[w].key.length, w));
    }
    final target = t.toString();
    final m = h.length, n = owner.length;
    final d = List.generate(m + 1, (_) => List<double>.filled(n + 1, 1e9));
    for (var j = 0; j <= n; j++) {
      d[0][j] = min(starts[j] ?? 1e9, j > 0 ? d[0][j - 1] + 1 : 1e9);
    }
    double diag(int i, int j) => d[i - 1][j - 1] + (h[i - 1] == target[j - 1] ? 0 : 1);
    for (var i = 1; i <= m; i++) {
      d[i][0] = d[i - 1][0] + 0.6; // শুরুর বাড়তি শব্দ (যেমন আউযুবিল্লাহ)
      for (var j = 1; j <= n; j++) {
        d[i][j] = min(diag(i, j), min(d[i - 1][j] + 1, d[i][j - 1] + 1));
      }
    }
    var end = 0;
    for (var j = 1; j <= n; j++) {
      if (d[m][j] <= d[m][end]) end = j;
    }
    final quality = d[m][end] / m;
    if (quality > 0.45) return quality;

    final hits = <int, int>{};
    for (var i = m, j = end; i > 0 && j > 0;) {
      if (d[i][j] == diag(i, j)) {
        if (h[i - 1] == target[j - 1]) hits[owner[j - 1]] = (hits[owner[j - 1]] ?? 0) + 1;
        i--;
        j--;
      } else if (d[i][j] == d[i - 1][j] + 1) {
        i--;
      } else {
        j--;
      }
    }
    double ratio(int w) => words[w].key.isEmpty ? 1 : (hits[w] ?? 0) / words[w].key.length;
    // দুই অক্ষর বা তার ছোট শব্দ পুরোপুরি মিলতে হবে
    bool ok(int w, [double need = 0.6]) =>
        w < to && (hits[w] ?? 0) > 0 && ratio(w) >= (words[w].key.length <= 2 ? 1 : need);
    // ক্রমানুসারে ভরবে; বড়জোর একটি শব্দ টপকানো যাবে, যদি ঠিক পরের দুটি ভালোভাবে মেলে
    var last = pos - 1;
    var begin = pos;
    for (var w = pos; w < min(hint, to); w++) {
      if (ok(w) && (w == pos || ok(w + 1))) {
        begin = w;
        break;
      }
    }
    for (var w = begin; w < to;) {
      if (words[w].key.isEmpty) {
        w++;
      } else if (ok(w)) {
        last = w++;
      } else if (ok(w + 1, 0.8) && ok(w + 2, 0.8) && words[w + 1].key.length + words[w + 2].key.length >= 6) {
        last = w + 2;
        w += 3;
      } else {
        break;
      }
    }
    if (last < pos) return quality;
    for (var i = max(anchor, begin > pos ? begin : anchor); i <= last; i++) {
      final r = ratio(i);
      var st = r >= 0.8 ? St.ok : (r >= 0.3 ? St.minor : St.wrong);
      if (i >= pos) {
        if (words[i].st == St.wrong && st == St.ok) st = St.minor;
        words[i].st = st;
      } else if (st.index < words[i].st.index) {
        words[i].st = st;
      }
    }
    pos = last + 1;
    return quality;
  }

  /// ৬ সেকেন্ড রেকর্ড করে সমস্যা কোথায় তা জানায়
  Future<void> diagnose() async {
    if (asr == null || muted || test != null) return;
    say('পরীক্ষা চলছে: এখন বিসমিল্লাহ পড়ুন (৬ সেকেন্ড)');
    test = [];
    await Future.delayed(const Duration(seconds: 6));
    final a = Float32List.fromList(test!);
    test = null;
    buf.clear();
    anchor = -1;
    silent = 0;
    if (!mounted) return;
    say('শুনছি… পড়তে থাকুন');
    var peak = 0.0, sum = 0.0;
    for (final v in a) {
      peak = max(peak, v.abs());
      sum += v * v;
    }
    final text = a.isEmpty ? '' : decode(a);
    final verdict = a.length < 64000
        ? 'মাইক থেকে পুরো অডিও আসছে না'
        : peak < 0.03
            ? 'মাইকের আওয়াজ প্রায় নেই'
            : text.trim().split(' ').length < 3
                ? 'অডিও আসছে, কিন্তু মডেল চিনতে পারছে না। রেকর্ডটি শুনে দেখুন'
                : 'মাইক ও মডেল কাজ করছে';

    // নিজের রেকর্ড শোনার জন্য WAV ফাইল
    final wav = ByteData(44 + a.length * 2);
    void tag(int at, String t) {
      for (var i = 0; i < 4; i++) {
        wav.setUint8(at + i, t.codeUnitAt(i));
      }
    }
    void u32(int at, int v) => wav.setUint32(at, v, Endian.little);
    tag(0, 'RIFF');
    u32(4, 36 + a.length * 2);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    u32(16, 16);
    wav.setUint16(20, 1, Endian.little);
    wav.setUint16(22, 1, Endian.little);
    u32(24, 16000);
    u32(28, 32000);
    wav.setUint16(32, 2, Endian.little);
    wav.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    u32(40, a.length * 2);
    for (var i = 0; i < a.length; i++) {
      wav.setInt16(44 + i * 2, (a[i] * 32767).round().clamp(-32768, 32767).toInt(), Endian.little);
    }
    final file = File('${(await getTemporaryDirectory()).path}/hifz_test.wav');
    await file.writeAsBytes(wav.buffer.asUint8List());
    if (!mounted) return;

    await showDialog(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('পরীক্ষার ফল'),
              content: Text('$verdict\n\nঅডিও: ${(a.length / 16000).toStringAsFixed(1)} সেকেন্ড\n'
                  'সর্বোচ্চ আওয়াজ: ${peak.toStringAsFixed(3)}\n'
                  'গড় আওয়াজ: ${a.isEmpty ? 0 : sqrt(sum / a.length).toStringAsFixed(3)}\n'
                  'মডেল শুনল: $text'),
              actions: [
                TextButton(
                    onPressed: () async {
                      muted = true;
                      await player.setFilePath(file.path);
                      await player.play();
                      await player.stop();
                      await openMic();
                      muted = false;
                    },
                    child: const Text('আমার রেকর্ড শুনুন')),
                TextButton(onPressed: () => Navigator.pop(c), child: const Text('বন্ধ')),
              ],
            ));
  }

  /// বক্সে চাপ: সাথে সাথে শব্দ দেখায়, শোনায়, আর পড়ার জায়গা এখানে আনে
  void hear(int i) {
    setState(() {
      pos = i;
      words[i].helped = true;
      unsettle();
    });
    save();
    prefetch();
    speak([words[i]], 1.0);
  }

  /// শব্দগুলো পড়ে শোনায়। নতুন ডাক এলে আগেরটি সাথে সাথে থেমে যায়।
  Future<void> speak(List<W> list, double speed) async {
    final mine = ++turn;
    setState(() {
      muted = true;
      for (final w in list) {
        w.helped = true;
      }
      buf.clear();
      anchor = -1;
      fresh = silent = 0;
    });
    try {
      await player.stop();
      if (mine != turn) return;
      await player.setVolume(1.0);
      await player.setSpeed(speed);
      await player
          .setAudioSource(ConcatenatingAudioSource(children: [
            for (final w in list) clip(w).existsSync() ? AudioSource.file(clip(w).path) : AudioSource.uri(link(w))
          ]))
          .timeout(const Duration(seconds: 8));
      if (mine != turn) return;
      await player.play().timeout(const Duration(seconds: 30));
      if (mine != turn) return;
      await player.stop();
    } catch (_) {
      if (mine != turn) return;
      await player.stop();
      say('শব্দটি শোনাতে ইন্টারনেট লাগবে');
    }
    if (!mounted || mine != turn) return;
    save();
    await openMic();
    if (mine != turn) return;
    lastVoice = DateTime.now();
    if (mounted) setState(() => muted = false);
  }

  @override
  void dispose() {
    watchdog?.cancel();
    mic?.cancel();
    rec.dispose();
    scroll.dispose();
    player.dispose();
    asr?.free();
    super.dispose();
  }

  double widthOf(W w) {
    final t = TextPainter(text: TextSpan(text: w.text, style: arabic), textDirection: TextDirection.rtl, textScaler: MediaQuery.textScalerOf(context))..layout();
    return max(44, t.width + 16);
  }

  /// সূরা-জুড়ে টানা লাইন সাজানো; ঋণাত্মক সংখ্যা মানে আয়াত চিহ্ন
  void pack(double width) {
    rowsWidth = width;
    rows = [[]];
    var used = 0.0;
    void add(int item, double w) {
      if (used + w > width && rows.last.isNotEmpty) {
        rows.add([]);
        used = 0;
      }
      rows.last.add(item);
      used += w + 5;
    }

    for (var i = 0; i < words.length; i++) {
      add(i, widthOf(words[i]));
      if (i == words.length - 1 || words[i + 1].aya != words[i].aya) add(-words[i].aya, 40);
    }
  }

  Widget box(int i, bool dark) {
    final w = words[i];
    final ink = dark ? Colors.white : Colors.black;
    final current = i == pos;
    final c = switch (w.st) {
      St.wrong => Colors.redAccent,
      St.minor => Colors.orange,
      _ => current ? Colors.teal : ink.withOpacity(0.12),
    };
    final open = w.st == St.ok || w.st == St.minor || w.helped;
    final shown = open || mode == 0 ? w.text : (mode == 2 ? w.text.characters.first : '');
    final Widget child = Container(
      width: widthOf(w),
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.withOpacity(w.st == St.pending ? 0.07 : 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: w.helped ? Colors.purpleAccent : c, width: current ? 2 : 1),
      ),
      child: Stack(alignment: Alignment.center, children: [
        Text(shown, maxLines: 1, style: arabic.copyWith(color: open ? ink : ink.withOpacity(0.35))),
        // শোনার সময় পরের তিন ঘরে সবুজ দাগ
        if (hearing && !muted && !open && i >= pos && w.aya == words[pos].aya)
          const Positioned(
              bottom: 2, left: 8, right: 8,
              child: LinearProgressIndicator(minHeight: 2, color: Colors.greenAccent, backgroundColor: Colors.transparent)),
      ]),
    );
    return GestureDetector(
      onTap: () => hear(i),
      onLongPress: () {
        // চেপে ধরলে শব্দ না শুনিয়ে এখান থেকে পড়া শুরু
        turn++;
        player.stop();
        setState(() {
          muted = false;
          pos = i;
          unsettle();
        });
        save();
        prefetch();
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wrong = words.where((w) => w.st == St.wrong || w.st == St.minor).length;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 46,
        title: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            isExpanded: true,
            value: chapters.isEmpty ? null : sura,
            items: [
              for (final c in chapters)
                DropdownMenuItem(value: c['sura'] as int, child: Text('${c['sura']}. ${c['name_transliteration']}'))
            ],
            onChanged: (v) => load(v!),
          ),
        ),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'শিক্ষক',
            icon: Icon(delay > 0 ? Icons.record_voice_over : Icons.voice_over_off),
            onSelected: (v) {
              setState(() => delay = v);
              prefs?.setInt('hifz_delay', v);
            },
            itemBuilder: (_) => [
              for (final e in const {2: '২ সেকেন্ড থামলে বলবে', 3: '৩ সেকেন্ড থামলে বলবে', 5: '৫ সেকেন্ড থামলে বলবে', 0: 'শিক্ষক বন্ধ'}.entries)
                CheckedPopupMenuItem(value: e.key, checked: delay == e.key, child: Text(e.value)),
            ],
          ),
          IconButton(tooltip: 'সর্বশেষ পঠিত', icon: const Icon(Icons.history), onPressed: showRecent),
          PopupMenuButton<int>(
            onSelected: (v) => v == 0 ? diagnose() : reset(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('সমস্যা পরীক্ষা')),
              PopupMenuItem(value: 1, child: Text('অগ্রগতি মুছুন')),
            ],
          ),
        ],
      ),
      body: Column(children: [
        SegmentedButton<int>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity(vertical: -4), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          segments: const [
            ButtonSegment(value: 0, label: Text('দেখে পড়ুন')),
            ButtonSegment(value: 1, label: Text('মুখস্থ')),
            ButtonSegment(value: 2, label: Text('প্রথম অক্ষর')),
          ],
          selected: {mode},
          onSelectionChanged: (v) {
            setState(() => mode = v.first);
            prefs?.setInt('hifz_mode', mode);
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
          child: Row(children: [
            Expanded(child: LinearProgressIndicator(value: words.isEmpty ? 0 : pos / words.length, minHeight: 4)),
            const SizedBox(width: 8),
            Text('$pos/${words.length}  ভুল $wrong', style: const TextStyle(fontSize: 12)),
          ]),
        ),
        Expanded(
          child: LayoutBuilder(builder: (_, box_) {
            final width = box_.maxWidth - 16;
            if (words.isNotEmpty && (rows.isEmpty || rowsWidth != width)) {
              pack(width);
              follow();
            }
            return ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(8),
              itemExtent: rowH,
              itemCount: rows.length,
              itemBuilder: (_, r) => Row(textDirection: TextDirection.rtl, children: [
                for (final i in rows[r])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 5),
                    child: i >= 0
                        ? box(i, dark)
                        : SizedBox(width: 40, child: Center(child: Text('﴿${-i}﴾', style: const TextStyle(color: Colors.teal, fontSize: 16)))),
                  ),
              ]),
            );
          }),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
             // মাইকের আওয়াজের মাত্রা ও মডেল যা শুনল
             LinearProgressIndicator(value: min(1, level * 12), minHeight: 3, color: Colors.greenAccent),
             Text('শুনলাম: $heardText', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
             Row(children: [
              Icon(muted ? Icons.volume_up : Icons.mic, color: hearing ? Colors.greenAccent : Colors.teal, size: 20),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(muted ? 'শুনে নিন…' : '$status  •  চাপ দিলে শুনবেন',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
             ]),
            ]),
          ),
        ),
      ]),
    );
  }
}
