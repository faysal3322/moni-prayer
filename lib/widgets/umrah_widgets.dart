import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/umrah_data.dart';
import '../utils/app_language.dart';
import '../utils/app_theme.dart';
import '../utils/umrah_progress.dart';

/// ওমরাহ স্ক্রিনগুলোর সবুজ বাটনের রঙ
const Color kUmrahGreen = Color(0xFF3F9468);

Widget umrahBox({required Widget child, Color? border, Color? fill}) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: fill ?? AppTheme.cardBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border ?? AppTheme.divider),
    ),
    child: child,
  );
}

Widget umrahSectionLabel(String text, Color color) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.bold),
    ),
  );
}

/// বড় সবুজ বাটন (স্ক্রিনশটের মতো — গোল কোণ, ডানে তীর)
class UmrahPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  const UmrahPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: enabled ? kUmrahGreen : AppTheme.divider24,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: enabled ? Colors.white : AppTheme.soft,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(icon, color: enabled ? Colors.white : AppTheme.soft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// পুরুষ / নারী নির্বাচন
class UmrahGenderChips extends StatelessWidget {
  final AppLanguage lang;
  const UmrahGenderChips({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final p = UmrahProgress.instance;
    return AnimatedBuilder(
      animation: p,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChoiceChip(
            label: Text(lang.isBn ? 'পুরুষ' : 'Male',
                style: const TextStyle(fontSize: 12)),
            selected: !p.female,
            onSelected: (_) => p.setFemale(false),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 6),
          ChoiceChip(
            label: Text(lang.isBn ? 'নারী' : 'Female',
                style: const TextStyle(fontSize: 12)),
            selected: p.female,
            onSelected: (_) => p.setFemale(true),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// দোয়া কার্ড (আরবি · উচ্চারণ · অর্থ)
class UmrahDuaCard extends StatelessWidget {
  final UmrahDua dua;
  final AppLanguage lang;
  const UmrahDuaCard({super.key, required this.dua, required this.lang});

  @override
  Widget build(BuildContext context) {
    final d = dua;
    return umrahBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.title,
                  style: TextStyle(
                    color: AppTheme.gold,
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${d.arabic}\n\n${d.translit}\n\n${d.meaning}',
                    ),
                  );
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(lang.isBn ? 'কপি হয়েছে' : 'Copied'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                },
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child:
                      Icon(Icons.copy_rounded, size: 18, color: AppTheme.soft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                d.arabic,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'ScheherazadeNew',
                  fontSize: 26,
                  height: 2.0,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            d.translit,
            style: TextStyle(
              color: AppTheme.accent,
              fontSize: 14,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.meaning,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          if (d.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.overlay.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                d.note,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ক্রমবাচক সংখ্যা: বাংলায় ১ম, ২য়, ৩য়, ৪র্থ, ৫ম, ৬ষ্ঠ, ৭ম — ইংরেজিতে 1st, 2nd, 3rd…
String umrahOrdinal(AppLanguage lang, int n) {
  if (lang.isBn) {
    const bnOrd = {1: 'ম', 2: 'য়', 3: 'য়', 4: 'র্থ', 6: 'ষ্ঠ'};
    return '${lang.toLocalNum(n)}${bnOrd[n] ?? 'ম'}';
  }
  const en = {1: 'st', 2: 'nd', 3: 'rd'};
  return '$n${en[n] ?? 'th'}';
}

/// তাওয়াফ / সাঈ কাউন্টার (আগের লজিকই, [UmrahProgress]-এ সেভ হয়)
class UmrahCounterCard extends StatelessWidget {
  final UmrahCounter kind;
  final AppLanguage lang;
  const UmrahCounterCard({super.key, required this.kind, required this.lang});

  @override
  Widget build(BuildContext context) {
    final p = UmrahProgress.instance;
    final bn = lang.isBn;
    String t(String b, String e) => bn ? b : e;
    String n(int v) => lang.toLocalNum(v);

    final isTawaf = kind == UmrahCounter.tawaf;
    final count = p.counterOf(kind);
    final done = count >= 7;
    final next = count + 1;
    final nextOrd = umrahOrdinal(lang, next);

    String title;
    String hint;
    String? hint2;
    if (isTawaf) {
      title = t('তাওয়াফ কাউন্টার', 'Tawaf counter');
      if (done) {
        hint = t(
          'সাত চক্কর পূর্ণ! হাজরে আসওয়াদে আবার ইসতিলাম (অষ্টমবার) করুন, চাদর দিয়ে দুই কাঁধ ঢেকে নিন, তারপর দুই রাকাত নামাজ।',
          'Seven rounds complete! Make istilam once more, cover both shoulders, then pray two rak\'ahs.',
        );
      } else if (count == 0) {
        hint = t(
          'হাজরে আসওয়াদ বরাবর দাঁড়িয়ে ইসতিলাম করে ১ম চক্কর শুরু করুন। কাবা থাকবে আপনার বামে।',
          'Face the Black Stone, make istilam and begin round 1. The Kaaba stays on your left.',
        );
      } else if (next <= 3) {
        hint = t(
          '$nextOrd চক্কর: পুরুষরা রমল করুন (কাঁধ হেলিয়ে একটু দ্রুত ছোট পদক্ষেপ)। হাজরে আসওয়াদ বরাবর এলে ইসতিলাম।',
          'Round $next: men do raml (brisk short steps). Istilam at the Black Stone.',
        );
      } else {
        hint = t(
          '$nextOrd চক্কর: স্বাভাবিক গতিতে হাঁটুন। হাজরে আসওয়াদ বরাবর এলে ইসতিলাম।',
          'Round $next: walk normally. Istilam at the Black Stone.',
        );
      }
      hint2 = done
          ? null
          : t(
              'রুকনে ইয়ামানী থেকে হাজরে আসওয়াদের মাঝে: “রাব্বানা আতিনা ফিদ দুনইয়া হাসানাহ…”',
              'Between the Yemeni corner and the Black Stone: "Rabbana atina…"',
            );
    } else {
      title = t('সাঈ কাউন্টার', 'Sa\'i counter');
      final atSafa = count % 2 == 0;
      if (done) {
        hint = t(
          'সাত চক্কর পূর্ণ — আপনি এখন মারওয়ায়। সাঈ শেষ!',
          'Seven laps done — you are at Marwa. Sa\'i complete!',
        );
      } else if (count == 0) {
        hint = t(
          'সাফায় যান: “ইন্নাস সাফা ওয়াল মারওয়াতা মিন শা‘আইরিল্লাহ — আবদাউ বিমা বাদাআল্লাহু বিহি”, কিবলামুখী হয়ে তিনবার তাকবীর, দোয়া। তারপর মারওয়ার দিকে ১ম চক্কর শুরু করুন।',
          'Go to Safa, recite the verse, face the Kaaba, takbeer and dua, then start lap 1 toward Marwa.',
        );
      } else {
        hint = t(
          '$nextOrd চক্কর: ${atSafa ? 'সাফা থেকে মারওয়ার' : 'মারওয়া থেকে সাফার'} দিকে। এখন আপনি ${atSafa ? 'সাফায়' : 'মারওয়ায়'} — কিবলামুখী হয়ে দোয়া করে রওনা হোন।',
          'Lap $next: ${atSafa ? 'Safa → Marwa' : 'Marwa → Safa'}.',
        );
      }
      hint2 = done
          ? null
          : t(
              'দুই সবুজ বাতির মাঝে পুরুষ দ্রুত চলবেন; নারী স্বাভাবিক গতিতে।',
              'Men move briskly between the green lights; women walk normally.',
            );
    }

    final int percent = (count * 100 / 7).round();
    final int remaining = done ? 0 : 7 - count;
    final Color doneC = AppTheme.completed;
    final Color idleC = AppTheme.divider24;
    final Color onGold = AppTheme.isDark ? Colors.black : Colors.white;

    void inc() {
      if (count >= 7) return;
      HapticFeedback.mediumImpact();
      p.setCounter(kind, count + 1);
    }

    Future<void> confirmReset() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t('আবার শুরু করবেন?', 'Start over?')),
          content: Text(t(
              'এতে সম্পন্ন করা সব চক্কর মুছে ০ হয়ে যাবে।',
              'This will clear all completed rounds back to 0.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t('না', 'No')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t('হ্যাঁ, শুরু করুন', 'Yes, start over')),
            ),
          ],
        ),
      );
      if (ok == true) p.setCounter(kind, 0);
    }

    // ── ১–৭ চক্করের ধাপ-সূচক (সম্পন্ন / চলমান / বাকি) ──
    Widget stepCell(int i) {
      final isDone = i <= count;
      final isCur = !done && i == next;
      final double d = isCur ? 40 : 32;
      final Color border = isDone
          ? doneC
          : isCur
              ? AppTheme.gold
              : idleC;
      final String st = isDone
          ? t('সম্পন্ন', 'done')
          : isCur
              ? t('চলমান', 'current')
              : t('বাকি', 'left');
      return Expanded(
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 3,
                          color: i == 1
                              ? Colors.transparent
                              : (i - 1 <= count ? doneC : idleC),
                        ),
                      ),
                      SizedBox(width: d),
                      Expanded(
                        child: Container(
                          height: 3,
                          color: i == 7
                              ? Colors.transparent
                              : (i <= count ? doneC : idleC),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: d,
                    height: d,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCur
                          ? AppTheme.gold
                          : isDone
                              ? doneC
                              : AppTheme.cardBg,
                      border: Border.all(color: border, width: 2),
                      boxShadow: isCur
                          ? [
                              BoxShadow(
                                color: AppTheme.gold.withOpacity(0.5),
                                blurRadius: 10,
                              )
                            ]
                          : null,
                    ),
                    child: Text(
                      n(i),
                      style: TextStyle(
                        fontSize: isCur ? 18 : 15,
                        fontWeight: FontWeight.bold,
                        color: isCur
                            ? onGold
                            : isDone
                                ? Colors.white
                                : AppTheme.soft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${umrahOrdinal(lang, i)} ${t('চক্কর', 'round')}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isCur ? FontWeight.bold : FontWeight.w500,
                  color: isCur ? AppTheme.gold : AppTheme.textPrimary,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '($st)',
                style: TextStyle(
                  fontSize: 10,
                  color: isDone
                      ? doneC
                      : isCur
                          ? AppTheme.gold
                          : AppTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ── তিনটি তথ্য-বক্স ──
    Widget stat(IconData icon, Color ic, String label, String value,
        {bool highlight = false}) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: highlight
                ? AppTheme.gold.withOpacity(0.14)
                : AppTheme.fieldFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlight ? AppTheme.gold : AppTheme.divider,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: ic, size: 22),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return umrahBox(
      border: AppTheme.gold.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.gold,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (var i = 1; i <= 7; i++) stepCell(i)],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              stat(Icons.check_circle, doneC, t('সম্পন্ন হয়েছে', 'Completed'),
                  '${n(count)} / ${n(7)}'),
              stat(Icons.autorenew, AppTheme.gold,
                  t('বর্তমান চক্কর', 'Current round'),
                  done ? t('সম্পন্ন', 'Done') : nextOrd,
                  highlight: !done),
              stat(Icons.schedule, AppTheme.textSecondary,
                  t('বাকি রয়েছে', 'Remaining'),
                  bn ? '${n(remaining)}টি' : '$remaining'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  isTawaf
                      ? t('তাওয়াফের অগ্রগতি', 'Tawaf progress')
                      : t('সাঈর অগ্রগতি', 'Sa\'i progress'),
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${n(percent)}%',
                style: TextStyle(
                  color: doneC,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: count / 7,
              minHeight: 10,
              backgroundColor: AppTheme.divider,
              valueColor: AlwaysStoppedAnimation<Color>(doneC),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book, color: doneC, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hint,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      if (hint2 != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          hint2,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: done ? null : inc,
            icon: const Icon(Icons.check),
            label: Text(
              done
                  ? t('সম্পন্ন ✅', 'Done ✅')
                  : t('$nextOrd চক্কর সম্পন্ন হয়েছে',
                      'Round $next completed'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      count > 0 ? () => p.setCounter(kind, count - 1) : null,
                  icon: const Icon(Icons.undo, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('আগের চক্করে ফিরুন', 'Previous round')),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: count > 0 ? confirmReset : null,
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(t('আবার শুরু করুন', 'Start over')),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
