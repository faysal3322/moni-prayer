import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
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
  bool muted = false;
  String status = 'প্রস্তুত হচ্ছে…';
  final buf = <double>[];

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    try {
      chapters = await QuranDatabaseHelper.getChapters();
      await load(1);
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
      final stream = await rec.startStream(const RecordConfig(
          encoder: AudioEncoder.pcm16bits, sampleRate: 16000, numChannels: 1));
      if (!mounted) return;
      stream.listen(onAudio);
      say('শুনছি… পড়তে থাকুন');
    } catch (e) {
      say('সমস্যা: $e');
    }
  }

  void say(String s) {
    if (mounted) setState(() => status = s);
  }

  Future<void> load(int s) async {
    final rows = await QuranDatabaseHelper.getAyatUthmani(s);
    final list = <W>[];
    for (final r in rows) {
      var t = (r['text'] as String)
          .split(' ')
          .where((x) => skel(x).isNotEmpty || x.contains('ا'))
          .toList();
      final aya = r['aya'] as int;
      if (aya == 1 && s != 1 && s != 9) t = t.skip(4).toList(); // বিসমিল্লাহ
      for (var i = 0; i < t.length; i++) {
        list.add(W(t[i], aya, i + 1));
      }
    }
    if (mounted) {
      setState(() {
        sura = s;
        words = list;
        pos = 0;
        buf.clear();
      });
    }
  }

  void onAudio(Uint8List bytes) {
    if (muted) return;
    final d = ByteData.sublistView(bytes);
    var sum = 0.0;
    final n = bytes.length ~/ 2;
    if (n == 0) return;
    for (var i = 0; i < n; i++) {
      final v = d.getInt16(i * 2, Endian.little) / 32768;
      buf.add(v);
      sum += v * v;
    }
    final quiet = sqrt(sum / n) < 0.012;
    silent = quiet ? silent + n : 0;
    // ৪০০ মি.সে. বিরতি বা ৭ সেকেন্ড হলে যাচাই
    if (silent > 6400 || buf.length > 112000) {
      if (buf.length - silent > 4800) recognize(Float32List.fromList(buf));
      buf.clear();
      silent = 0;
    }
  }

  void recognize(Float32List samples) {
    final s = asr!.createStream();
    s.acceptWaveform(samples: samples, sampleRate: 16000);
    asr!.decode(s);
    final text = asr!.getResult(s).text;
    s.free();
    final heard = text.split(' ').map(skel).where((x) => x.isNotEmpty).toList();
    if (mounted) setState(() => match(heard));
  }

  void match(List<String> heard) {
    for (var h = 0; h < heard.length && pos < words.length; h++) {
      var best = 0.0, at = pos, used = 1;
      for (var k = pos; k < min(pos + 3, words.length); k++) {
        for (var u = 1; u <= 2 && h + u <= heard.length; u++) {
          final v = sim(heard.sublist(h, h + u).join(), words[k].key) - (k - pos) * 0.05;
          if (v > best) {
            best = v;
            at = k;
            used = u;
          }
        }
      }
      if (best >= 0.7 || (at == pos && best >= 0.5)) {
        for (var i = pos; i < at; i++) {
          words[i].st = St.wrong; // বাদ পড়েছে
        }
        words[at].st = best >= 0.9 ? St.ok : St.minor;
        pos = at + 1;
        h += used - 1;
      } else {
        words[pos].st = St.wrong;
      }
    }
  }

  /// বক্সে চাপ দিলে শব্দটি শোনায়; তখন মাইক উপেক্ষা করা হয়
  Future<void> hear(W w) async {
    if (muted) return;
    String p(int x) => x.toString().padLeft(3, '0');
    setState(() {
      muted = true;
      w.helped = true;
      buf.clear();
    });
    try {
      await player.setUrl('https://audio.qurancdn.com/wbw/${p(sura)}_${p(w.aya)}_${p(w.no)}.mp3');
      await player.play();
      await player.stop();
    } catch (_) {
      say('শব্দটি শোনাতে ইন্টারনেট লাগবে');
    }
    if (mounted) setState(() => muted = false);
  }

  @override
  void dispose() {
    rec.dispose();
    player.dispose();
    asr?.free();
    super.dispose();
  }

  Widget box(int i, bool dark) {
    final w = words[i];
    final ink = dark ? Colors.white : Colors.black;
    final c = switch (w.st) {
      St.wrong => Colors.redAccent,
      St.minor => Colors.orange,
      _ => i == pos ? Colors.teal : ink.withOpacity(0.12),
    };
    final open = w.st == St.ok || w.st == St.minor || w.helped || (w.st == St.wrong && i < pos);
    final shown = open || mode == 0
        ? w.text
        : mode == 2
            ? w.text.characters.first
            : '    ';
    return GestureDetector(
      onTap: () => hear(w),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: const BoxConstraints(minWidth: 58, minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: c.withOpacity(w.st == St.pending ? 0.07 : 0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: w.helped ? Colors.purpleAccent : c, width: i == pos ? 2.5 : 1),
          boxShadow: i == pos ? [BoxShadow(color: Colors.teal.withOpacity(0.5), blurRadius: 12)] : null,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(shown,
              style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: 28,
                  color: open ? (w.st == St.wrong ? Colors.redAccent : ink) : ink.withOpacity(0.35))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ayat = words.map((w) => w.aya).toSet().toList();
    final wrong = words.where((w) => w.st == St.wrong).length;
    final helped = words.where((w) => w.helped).length;
    return Scaffold(
      appBar: AppBar(title: const Text('হিফয ও তিলাওয়াত'), centerTitle: true),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('দেখে পড়ুন')),
            ButtonSegment(value: 1, label: Text('মুখস্থ')),
            ButtonSegment(value: 2, label: Text('প্রথম অক্ষর')),
          ],
          selected: {mode},
          onSelectionChanged: (v) => setState(() => mode = v.first),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            LinearProgressIndicator(
                value: words.isEmpty ? 0 : pos / words.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 6),
            Text('$pos / ${words.length}   •   ভুল $wrong   •   সাহায্য $helped'),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: ayat.length,
            itemBuilder: (_, n) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Wrap(
                textDirection: TextDirection.rtl,
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (var i = 0; i < words.length; i++)
                    if (words[i].aya == ayat[n]) box(i, dark),
                  Text('﴿${ayat[n]}﴾', style: const TextStyle(color: Colors.teal, fontSize: 18)),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          child: ListTile(
            leading: Icon(muted ? Icons.volume_up : Icons.mic, color: Colors.teal, size: 32),
            title: Text(muted ? 'শুনে নিন…' : status),
            subtitle: const Text('ভুলে গেলে বক্সে চাপ দিন। এটি ভুল করতে পারে, শিক্ষকের বিকল্প নয়।'),
          ),
        ),
      ]),
    );
  }
}
