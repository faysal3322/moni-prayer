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
  // শিক্ষক
  bool teacher = true, armed = false;
  int misses = 0, prompts = 0;
  DateTime lastVoice = DateTime.now();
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
      teacher = prefs!.getBool('hifz_teacher') ?? true;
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
      watchdog = Timer.periodic(const Duration(seconds: 1), (_) {
        if (muted) return;
        if (DateTime.now().difference(lastChunk).inSeconds >= 2) {
          openMic();
          return;
        }
        // ছাত্র থেমে থাকলে শিক্ষক পড়ে দেবেন: প্রথমবার ৫ সেকেন্ডে, আবার ১০ সেকেন্ডে
        final wait = DateTime.now().difference(lastVoice).inSeconds;
        if (armed && test == null && prompts < 2 && wait >= (prompts == 0 ? 5 : 10)) teach();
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

  Future<void> load(int s) async {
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
    prefs?.setInt('hifz_last', s);
    if (mounted) {
      setState(() {
        sura = s;
        words = list;
        pos = at;
        buf.clear();
        anchor = -1;
        fresh = 0;
        armed = false;
        stuck = misses = prompts = 0;
        candidate = -1;
        rows = [];
        rowsWidth = 0;
      });
      follow();
    }
  }

  void save() => prefs?.setString(
      'hifz_$sura', words.map((w) => w.st.index + (w.helped ? 4 : 0)).join());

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
    if (pos != before) {
      armed = true;
      stuck = misses = prompts = 0;
      candidate = -1;
    } else if (h.length >= 12 && catchUp(h)) {
      // ছাত্র এগিয়ে গিয়েছিল, ধরা হয়েছে; পুরোনো অডিও আর লাগবে না
      buf.removeRange(0, max(0, buf.length - 8000));
      anchor = -1;
    } else if (paused && pos == anchor && h.length >= 4 && quality > 0.5 && candidate < 0 && pos < words.length) {
      words[pos].st = St.wrong;
      alarm++;
      misses++;
    }
    if (!mounted) return;
    setState(() {
      if (text.isNotEmpty) heardText = '$text (${cost}ms)';
    });
    if (pos != before || alarm != old) save();
    if (pos != before) follow();
    // পরপর দুবার ভুল পড়লে শিক্ষক শুনিয়ে দেবেন
    if (misses >= 2 && prompts < 2) teach();
  }

  /// অ্যাপ পিছিয়ে পড়লে: শেষে শোনা অংশ সামনের ৮০ শব্দে খোঁজে।
  /// ভুল লাফ ঠেকাতে লম্বা ও ভালো মিল পরপর দুবার লাগে।
  bool catchUp(String h) {
    if (++stuck < 2 || pos >= words.length) return false;
    final tail = h.substring(max(0, h.length - 30));
    final t = StringBuffer();
    final owner = <int>[];
    for (var w = pos; w < min(words.length, pos + 80); w++) {
      t.write(words[w].key);
      owner.addAll(List.filled(words[w].key.length, w));
    }
    final target = t.toString();
    final m = tail.length, n = target.length;
    if (n == 0) return false;
    // d = খরচ, from = মিলটি কোন অক্ষর থেকে শুরু
    var d = List<int>.filled(n + 1, 0);
    var from = List<int>.generate(n + 1, (j) => j);
    for (var i = 1; i <= m; i++) {
      final c = List<int>.filled(n + 1, i);
      final f = List<int>.filled(n + 1, 0);
      for (var j = 1; j <= n; j++) {
        var cost = d[j - 1] + (tail[i - 1] == target[j - 1] ? 0 : 1);
        var start = from[j - 1];
        if (d[j] + 1 < cost) {
          cost = d[j] + 1;
          start = from[j];
        }
        if (c[j - 1] + 1 < cost) {
          cost = c[j - 1] + 1;
          start = f[j - 1];
        }
        c[j] = cost;
        f[j] = start;
      }
      d = c;
      from = f;
    }
    var end = 1;
    for (var j = 2; j <= n; j++) {
      if (d[j] < d[end]) end = j; // সমান হলে কাছেরটি
    }
    var first = owner[min(from[end], n - 1)];
    var last = owner[end - 1];
    // অর্ধেক শোনা শেষ শব্দ ধরা হবে না
    if (end < n && owner[end] == last) last--;
    if (d[end] > m * 0.2 || last - first < 2 || last <= pos + 1) {
      candidate = -1;
      return false;
    }
    final confirmed = candidate >= 0 && last >= candidate && last <= candidate + 8;
    candidate = last;
    if (!confirmed) return false;
    // মাঝের যে শব্দ শোনা যায়নি সেগুলো কমলা (যাচাই দরকার)
    for (var i = pos; i <= last; i++) {
      words[i].st = i < first ? St.minor : St.ok;
    }
    pos = last + 1;
    armed = true;
    stuck = misses = prompts = 0;
    candidate = -1;
    return true;
  }

  /// শিক্ষক: আটকে যাওয়া ঘর লাল করে শব্দটি পড়ে শোনান।
  /// দ্বিতীয়বার সাথে পরের দুটি শব্দও (একই আয়াতের) শোনান।
  Future<void> teach() async {
    if (!teacher || muted || pos >= words.length) return;
    final first = words[pos];
    final list = [first];
    for (var i = pos + 1; prompts > 0 && i < min(words.length, pos + 3) && words[i].aya == first.aya; i++) {
      list.add(words[i]);
    }
    prompts++;
    misses = 0;
    setState(() {
      first.st = St.wrong;
    });
    alarm++;
    save();
    follow();
    await speak(list);
  }

  /// শোনা অক্ষরগুলো সামনের আয়াতের সাথে মেলায়; শব্দ জোড়া লাগলে বা ভাঙলেও ধরে
  double align(String h) {
    final from = max(0, anchor - 6), to = min(words.length, anchor + 3 + h.length ~/ 2);
    final t = StringBuffer();
    final owner = <int>[];
    final starts = <int, double>{};
    for (var w = from; w < to; w++) {
      // পিছন থেকে (পুনরায় পড়া) শুরু হতে পারে, কিন্তু সামনে লাফিয়ে নয়
      if (w <= anchor) starts[owner.length] = (anchor - w) * 0.05;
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
    for (var w = pos; w < to;) {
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
    for (var i = anchor; i <= last; i++) {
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

  /// বক্সে চাপ দিলে শব্দটি শোনায়
  Future<void> hear(W w) => speak([w]);

  /// শব্দগুলো জোরে পড়ে শোনায়; তখন মাইক উপেক্ষা করা হয়
  Future<void> speak(List<W> list) async {
    if (muted) return;
    final s = sura;
    String p(int x) => x.toString().padLeft(3, '0');
    setState(() {
      muted = true;
      buf.clear();
      anchor = -1;
      fresh = 0;
      silent = 0;
    });
    try {
      await player.setVolume(1.0);
      for (final w in list) {
        if (!mounted || sura != s) break;
        setState(() => w.helped = true);
        await player
            .setUrl('https://audio.qurancdn.com/wbw/${p(s)}_${p(w.aya)}_${p(w.no)}.mp3')
            .timeout(const Duration(seconds: 8));
        await player.play().timeout(const Duration(seconds: 8));
        await player.stop();
      }
    } catch (_) {
      await player.stop();
      say('শব্দটি শোনাতে ইন্টারনেট লাগবে');
    }
    if (!mounted) return;
    save();
    // শোনানোর পর মাইক নতুন করে চালু
    await openMic();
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
      onTap: () => hear(w),
      onLongPress: () {
        // চেপে ধরলে এখান থেকে পড়া শুরু
        setState(() {
          pos = i;
          anchor = -1;
          buf.clear();
          stuck = misses = prompts = 0;
          candidate = -1;
          armed = true;
          lastVoice = DateTime.now();
        });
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
        actions: [IconButton(
              tooltip: teacher ? 'শিক্ষক চালু' : 'শিক্ষক বন্ধ',
              icon: Icon(teacher ? Icons.record_voice_over : Icons.voice_over_off),
              onPressed: () {
                setState(() => teacher = !teacher);
                prefs?.setBool('hifz_teacher', teacher);
              }), IconButton(tooltip: 'সমস্যা পরীক্ষা', icon: const Icon(Icons.troubleshoot), onPressed: diagnose), IconButton(tooltip: 'অগ্রগতি মুছুন', icon: const Icon(Icons.delete_outline), onPressed: reset)],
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
