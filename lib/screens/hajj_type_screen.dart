import 'package:flutter/material.dart';

import '../utils/app_language.dart';
import 'umrah_screen.dart';

/// হোমের "হজ্ব" ক্যাটাগরির প্রবেশ পাতা — হজ্বের ধরন নির্বাচন।
///
/// চারটি কার্ড (তামাত্তু, কেরান, ইফরাদ, ওমরাহ) সব একই স্টাইলে।
/// "ওমরাহ" কার্ডে ট্যাপ করলে আগের [UmrahScreen] খোলে (কোনো পরিবর্তন ছাড়া)।
/// বাকি তিনটির পেজ তৈরি হলে নিচের [_HajjType.builder]-এ বসিয়ে দিন।
class HajjTypeScreen extends StatelessWidget {
  final AppLanguage lang;
  const HajjTypeScreen({super.key, required this.lang});

  static const Color _green = Color(0xFF0B4D36);
  static const Color _gold = Color(0xFFC9A24B);
  static const Color _bg = Color(0xFFF6F1E4);
  static const Color _ink = Color(0xFF3B1F14);

  bool get _bn => lang.isBn;
  String _t(String bn, String en) => _bn ? bn : en;

  List<_HajjType> _types() => [
        _HajjType(
          arabic: 'تَمَتُّع',
          title: _t('হজ্জে তামাত্তু', 'Hajj Tamattu'),
          badge: _t('সবচেয়ে প্রচলিত', 'Most common'),
          subtitle: _t('আলাদা উমরা, তারপর হজ্ব', 'Umrah first, then Hajj'),
        ),
        _HajjType(
          arabic: 'قِرَان',
          title: _t('হজ্জে কেরান', 'Hajj Qiran'),
          badge: _t('সবচেয়ে উত্তম', 'Most virtuous'),
          subtitle: _t('একই ইহরামে উমরা + হজ্ব', 'Umrah + Hajj in one ihram'),
        ),
        _HajjType(
          arabic: 'إِفْرَاد',
          title: _t('হজ্জে ইফরাদ', 'Hajj Ifrad'),
          subtitle: _t('শুধু হজ্ব, উমরা ছাড়া', 'Hajj only, without Umrah'),
        ),
        _HajjType(
          arabic: 'عُمْرَة',
          title: _t('উমরাহ', 'Umrah'),
          badge: _t('যেকোনো সময়', 'Any time'),
          subtitle: _t('শুধু উমরা পালন', 'Umrah only'),
          builder: (_) => UmrahScreen(lang: lang),
        ),
      ];

  void _open(BuildContext context, _HajjType t) {
    if (t.builder != null) {
      Navigator.push(context, MaterialPageRoute(builder: t.builder!));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(_t('শীঘ্রই আসছে', 'Coming soon')),
          duration: const Duration(seconds: 1),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final types = _types();
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t('হজ্বের ধরন নির্বাচন', 'Choose Hajj type'),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _green),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _t('আপনি কোন হজ্ব বা উমরা করছেন?',
                              'Which Hajj or Umrah are you performing?'),
                          style: const TextStyle(fontSize: 16, color: _ink),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(
                        side: BorderSide(color: Color(0x22000000))),
                    elevation: 2,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.close, color: _ink, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0x22000000)),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: types.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) => _card(context, types[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, _HajjType t) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _open(context, t),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: _green,
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  t.arabic,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                      fontFamily: 'ScheherazadeNew',
                      fontSize: 26,
                      color: _gold),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(t.title,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: _green)),
                        if (t.badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: _green,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _gold),
                            ),
                            child: Text(t.badge!,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(t.subtitle,
                        style: const TextStyle(fontSize: 15, color: _ink)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _gold, width: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HajjType {
  final String arabic;
  final String title;
  final String? badge;
  final String subtitle;
  final WidgetBuilder? builder;
  const _HajjType({
    required this.arabic,
    required this.title,
    this.badge,
    required this.subtitle,
    this.builder,
  });
}
