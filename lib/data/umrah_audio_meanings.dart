/// ওমরাহ অডিওর দোয়া ও অর্থ (আরবি + বাংলা + ইংরেজি)।
///
/// ফাইলের নামে `sec<নম্বর>` (যেমন "assets sec14 des ar") থাকলে সেই নম্বর দিয়ে
/// মেলানো হয়। নাম না মিললে ধাপের ক্রম (০, ১, ২ ...) অনুযায়ী মেলে।
/// নতুন ধাপের অর্থ যোগ করতে [UmrahAudioMeanings.bySection] ও [byStepOrder]-এ যোগ করুন।
class UmrahAudioMeaning {
  final String arabic;
  final String bn;
  final String en;
  const UmrahAudioMeaning({
    required this.arabic,
    required this.bn,
    required this.en,
  });
}

class UmrahAudioMeanings {
  UmrahAudioMeanings._();

  static const _d1 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللهِ، تَوَكَّلْتُ عَلَى اللهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللهِ',
    bn: 'আল্লাহর নামে (শুরু করছি), আমি আল্লাহর ওপর ভরসা করলাম; আল্লাহর সাহায্য ছাড়া কোনো শক্তি ও সামর্থ্য নেই।',
    en: 'In the name of Allah, I place my trust in Allah; there is no might and no power except through Allah.',
  );

  static const _d2 = UmrahAudioMeaning(
    arabic: 'اللهُ أَكْبَرُ، اللهُ أَكْبَرُ، اللهُ أَكْبَرُ',
    bn: 'আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান।',
    en: 'Allah is The Greatest, Allah is The Greatest, Allah is The Greatest.',
  );

  static const _d3 = UmrahAudioMeaning(
    arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    bn: 'পবিত্র ও মহান তিনি, যিনি এই বাহনকে আমাদের অধীন করে দিয়েছেন, অথচ আমরা একে বশ করতে সক্ষম ছিলাম না। আর নিশ্চয়ই আমরা আমাদের রবের কাছেই ফিরে যাব।',
    en: 'Glory to Him who has brought this [vehicle] under our control, though we were unable to control it [ourselves], and indeed, to Our Lord we will surely return.',
  );

  static const _d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا، وَاطْوِ عَنَّا بُعْدَهُ، اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الْأَهْلِ، اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ، وَكَآبَةِ الْمَنْظَرِ، وَسُوءِ الْمُنْقَلَبِ فِي الْمَالِ وَالْأَهْلِ',
    bn: 'হে আল্লাহ, আমাদের এই সফরে আমরা আপনার কাছে নেকি ও তাকওয়া চাই, আর এমন আমল চাই যা আপনি পছন্দ করেন। হে আল্লাহ, আমাদের জন্য এই সফর সহজ করে দিন এবং এর দূরত্ব গুটিয়ে দিন। হে আল্লাহ, আপনিই সফরে সঙ্গী এবং পরিবারের তত্ত্বাবধায়ক। হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই সফরের কষ্ট থেকে, মন খারাপ করা দৃশ্য দেখা থেকে এবং সম্পদ ও পরিবারের ব্যাপারে মন্দ পরিণতিতে ফিরে আসা থেকে।',
    en: 'O Allah, we ask You on this journey of ours for righteousness and mindfulness of You, and for deeds that please You. O Allah, make this journey easy for us and shorten its distance. O Allah, You are the Companion on the journey and the One entrusted with our family. O Allah, I seek refuge in You from the hardships of travel, a distressing sight, and an adverse return concerning wealth and family.',
  );

  static const _d5 = UmrahAudioMeaning(
    arabic: 'أَعُوذُ بِكَلِمَاتِ اللهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    bn: 'আমি আল্লাহর পরিপূর্ণ বাণীসমূহের মাধ্যমে তাঁর সৃষ্ট সব কিছুর অনিষ্ট থেকে আশ্রয় চাই।',
    en: 'I seek refuge in the perfect words of Allah from the evil of what He has created.',
  );

  // ───────────── ধাপ ২: ইহরামের পোশাক পরা ─────────────

  static const _s2d1 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللهِ وَبِاللهِ. اللَّهُمَّ اجْعَلْهُ لِي نُورًا وَطَهُورًا وَحِرْزًا وَأَمْنًا مِنْ كُلِّ خَوْفٍ، وَشِفَاءً مِنْ كُلِّ دَاءٍ وَسُقْمٍ. اللَّهُمَّ طَهِّرْنِي، وَطَهِّرْ لِي قَلْبِي، وَاشْرَحْ لِي صَدْرِي، وَأَجْرِ عَلَى لِسَانِي مَحَبَّتَكَ وَمِدْحَتَكَ وَالثَّنَاءَ عَلَيْكَ؛ فَإِنَّهُ لَا قُوَّةَ لِي إِلَّا بِكَ، وَقَدْ عَلِمْتُ أَنَّ قِوَامَ دِينِي التَّسْلِيمُ لِأَمْرِكَ وَالِاتِّبَاعُ لِسُنَّةِ نَبِيِّكَ، صَلَوَاتُكَ عَلَيْهِ وَآلِهِ',
    bn: 'আল্লাহর নামে এবং আল্লাহর সাহায্যে। হে আল্লাহ, এই গোসলকে আমার জন্য নূর, পবিত্রতা, সুরক্ষা, সব ভয় থেকে নিরাপত্তা এবং সব রোগ ও অসুস্থতা থেকে আরোগ্য বানিয়ে দিন। হে আল্লাহ, আমাকে পবিত্র করুন, আমার অন্তরকে পবিত্র করুন, আমার বক্ষ প্রশস্ত করে দিন এবং আমার জিহ্বায় আপনার ভালোবাসা, প্রশংসা ও গুণগান জারি করে দিন। কারণ আপনি ছাড়া আমার কোনো শক্তি নেই। আমি জানি, আমার দ্বীনের ভিত্তি হলো আপনার নির্দেশের সামনে আত্মসমর্পণ এবং আপনার নবীর সুন্নাহর অনুসরণ; তাঁর ও তাঁর পরিবারের ওপর আপনার রহমত বর্ষিত হোক।',
    en: "In the name of Allah and with Allah's help. O Allah, make this bath a light and purification for me, a protection and security from every fear, and a cure for every illness and ailment. O Allah, purify me and my heart, expand my chest, and let my tongue express love, praise, and gratitude to You. I have no strength except through You, and I know that the foundation of my religion is submission to Your command and following the practice of Your Prophet; may Your blessings be upon him and his family.",
  );

  static const _s2d2 = UmrahAudioMeaning(
    arabic: 'الْحَمْدُ لِلَّهِ الَّذِي رَزَقَنِي مَا أُوَارِي بِهِ عَوْرَتِي، وَأُؤَدِّي فِيهِ فَرْضِي، وَأَعْبُدُ فِيهِ رَبِّي، وَأَنْتَهِي فِيهِ إِلَى مَا أَمَرَنِي. الْحَمْدُ لِلَّهِ الَّذِي قَصَدْتُهُ فَبَلَّغَنِي، وَأَرَدْتُهُ فَأَعَانَنِي وَقَبِلَنِي وَلَمْ يَقْطَعْ بِي، وَوَجْهَهُ أَرَدْتُ فَسَلَّمَنِي؛ فَهُوَ حِصْنِي وَكَهْفِي وَحِرْزِي وَظَهْرِي وَمَلَاذِي وَرَجَائِي وَمَنْجَايَ وَذُخْرِي وَعُدَّتِي فِي شِدَّتِي وَرَخَائِي',
    bn: 'সব প্রশংসা আল্লাহর, যিনি আমাকে এমন পোশাক দান করেছেন যা দিয়ে আমি আমার লজ্জাস্থান ঢাকি, আমার ফরজ আদায় করি, আমার রবের ইবাদত করি এবং তিনি আমাকে যা আদেশ করেছেন তার ওপর স্থির থাকি। সব প্রশংসা আল্লাহর, আমি তাঁর দিকে মনোনিবেশ করেছি, তিনি আমাকে (গন্তব্যে) পৌঁছে দিয়েছেন; আমি তাঁকে চেয়েছি, তিনি আমাকে সাহায্য করেছেন, কবুল করেছেন এবং আমাকে পরিত্যাগ করেননি; আমি তাঁর সন্তুষ্টি চেয়েছি, তিনি আমাকে নিরাপদ রেখেছেন। তিনিই আমার দুর্গ, আশ্রয়স্থল, সুরক্ষা, অবলম্বন, ঠাঁই, আশা, মুক্তির উপায়, সঞ্চয় এবং কষ্ট ও স্বাচ্ছন্দ্যে আমার সম্বল।',
    en: 'All praise belongs to Allah, who provided me with clothing by which I cover myself, perform my obligations, worship my Lord, and carry out what He commanded me. All praise belongs to Allah: I sought Him and He enabled me to reach my destination; I desired Him and He helped and accepted me without abandoning me; I sought His countenance and He granted me safety. He is my fortress, refuge, protection, support, shelter, hope, salvation, reserve, and provision in hardship and ease.',
  );

  static const _s2d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ أَنْ تَجْعَلَنِي مِمَّنِ اسْتَجَابَ لَكَ، وَآمَنَ بِوَعْدِكَ، وَاتَّبَعَ أَمْرَكَ؛ فَإِنِّي عَبْدُكَ وَفِي قَبْضَتِكَ، لَا أُوقَى إِلَّا مَا وَقَيْتَ، وَلَا آخُذُ إِلَّا مَا أَعْطَيْتَ. وَقَدْ ذَكَرْتَ الْحَجَّ، فَأَسْأَلُكَ أَنْ تَعْزِمَ لِي عَلَيْهِ عَلَى كِتَابِكَ وَسُنَّةِ نَبِيِّكَ، صَلَوَاتُكَ عَلَيْهِ وَآلِهِ، وَأَنْ تُقَوِّيَنِي عَلَى مَا ضَعُفْتُ عَنْهُ، وَتُسَلِّمَ مِنِّي مَنَاسِكِي فِي يُسْرٍ مِنْكَ وَعَافِيَةٍ، وَاجْعَلْنِي مِنْ وَفْدِكَ الَّذِينَ رَضِيتَهُمْ وَارْتَضَيْتَهُمْ وَسَمَّيْتَهُمْ وَكَتَبْتَهُمْ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে প্রার্থনা করি, আমাকে তাদের অন্তর্ভুক্ত করুন যারা আপনার ডাকে সাড়া দিয়েছে, আপনার প্রতিশ্রুতিতে বিশ্বাস করেছে এবং আপনার নির্দেশ অনুসরণ করেছে। কারণ আমি আপনার বান্দা এবং আপনার মুঠোয়; আপনি যা থেকে রক্ষা করেন কেবল তা থেকেই আমি রক্ষা পাই, আর আপনি যা দেন কেবল তাই আমি পাই। আপনি হজের কথা উল্লেখ করেছেন, তাই আমি প্রার্থনা করি, আপনার কিতাব ও আপনার নবীর সুন্নাহ অনুযায়ী তা পালনের দৃঢ় সংকল্প আমাকে দান করুন; তাঁর ও তাঁর পরিবারের ওপর আপনার রহমত বর্ষিত হোক। আমি যেখানে দুর্বল, সেখানে আমাকে শক্তি দিন, আপনার পক্ষ থেকে সহজতা ও নিরাপত্তার সঙ্গে আমার হজের কার্যাবলি কবুল করুন এবং আমাকে আপনার সেই প্রতিনিধিদলের অন্তর্ভুক্ত করুন, যাদের আপনি পছন্দ করেছেন, সন্তুষ্ট হয়েছেন, নাম রেখেছেন ও লিখে নিয়েছেন।',
    en: 'O Allah, include me among those who respond to Your call, believe Your promise, and follow Your command. I am Your servant and under Your authority; I am protected only when You protect me, and I receive only what You grant. You have mentioned Hajj, so I ask You to make me resolute in performing it according to Your Book and the practice of Your Prophet—may Your blessings be upon him and his family. Strengthen me where I am weak, accept my rites from me with ease and well-being, and include me among the delegation whom You have accepted, chosen, named, and recorded.',
  );

  static const _s2d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي خَرَجْتُ مِنْ شُقَّةٍ بَعِيدَةٍ، وَأَنْفَقْتُ مَالِي ابْتِغَاءَ مَرْضَاتِكَ. اللَّهُمَّ فَتَمِّمْ لِي حَجَّتِي وَعُمْرَتِي',
    bn: 'হে আল্লাহ, আমি দূর-দূরান্ত থেকে বের হয়েছি এবং আপনার সন্তুষ্টি লাভের আশায় আমার সম্পদ ব্যয় করেছি। হে আল্লাহ, আমার হজ ও ওমরাহ পূর্ণ করে দিন।',
    en: 'O Allah, I have travelled from far away and spent my wealth seeking Your pleasure. O Allah, complete my Hajj and Umrah for me.',
  );

  static const _s2d5 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أُرِيدُ التَّمَتُّعَ بِالْعُمْرَةِ إِلَى الْحَجِّ عَلَى كِتَابِكَ وَسُنَّةِ نَبِيِّكَ، صَلَوَاتُكَ عَلَيْهِ وَآلِهِ. فَإِنْ عَرَضَ لِي عَارِضٌ يَحْبِسُنِي، فَحَلَّنِي حَيْثُ حَبَسْتَنِي لِقَدَرِكَ الَّذِي قَدَّرْتَ عَلَيَّ',
    bn: 'হে আল্লাহ, আমি আপনার কিতাব ও আপনার নবীর সুন্নাহ অনুযায়ী হজ পর্যন্ত ওমরাহর মাধ্যমে উপকৃত হতে (তামাত্তু করতে) চাই; তাঁর ও তাঁর পরিবারের ওপর আপনার রহমত বর্ষিত হোক। যদি আমার সামনে কোনো বাধা আসে যা আমাকে আটকে দেয়, তবে আপনি আমার জন্য যে তাকদির নির্ধারণ করেছেন তার কারণে যেখানে আমাকে আটকে দেবেন, সেখানেই আমাকে (ইহরাম থেকে) মুক্ত করে দিন।',
    en: 'O Allah, I intend to perform Umrah followed by Hajj in accordance with Your Book and the practice of Your Prophet—may Your blessings be upon him and his family. If an impediment prevents me, release me where Your decree causes me to stop.',
  );

  static const _s2d6 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنْ لَمْ تَكُنْ حَجَّةً فَعُمْرَةً. أُحْرِمُ لَكَ شَعْرِي وَبَشَرِي وَلَحْمِي وَدَمِي وَعِظَامِي وَمُخِّي وَعَصَبِي مِنَ النِّسَاءِ وَالثِّيَابِ وَالطِّيبِ، أَبْتَغِي بِذَلِكَ وَجْهَكَ وَالدَّارَ الْآخِرَةَ',
    bn: 'হে আল্লাহ, যদি তা হজ না হয়, তবে ওমরাহ হোক। আপনার জন্য আমি আমার চুল, চামড়া, গোশত, রক্ত, হাড়, মজ্জা ও স্নায়ুকে নারী (সহবাস), (সেলাই করা) পোশাক ও সুগন্ধি থেকে ইহরামের নিষেধাজ্ঞার অধীনে রাখলাম; এর মাধ্যমে আমি আপনার সন্তুষ্টি ও আখিরাত কামনা করি।',
    en: 'O Allah, if it is not to be Hajj, then let it be Umrah. For Your sake, I place my hair, skin, flesh, blood, bones, marrow, nerves, marital relations, clothing, and perfume under the restrictions of Ihram, seeking Your countenance and the Hereafter.',
  );

  // ───────────── ধাপ ৩: মীকাতে ইহরামে প্রবেশ ─────────────

  static const _s3d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أُرِيدُ الْعُمْرَةَ، فَيَسِّرْهَا لِي وَتَقَبَّلْهَا مِنِّي',
    bn: 'হে আল্লাহ, আমি ওমরাহ করার ইচ্ছা করছি। আপনি তা আমার জন্য সহজ করে দিন এবং আমার পক্ষ থেকে কবুল করুন।',
    en: 'O Allah, I intend to perform Umrah. Make it easy for me and accept it from me.',
  );

  static const _s3d2 = UmrahAudioMeaning(
    arabic: 'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
    bn: 'আমি হাজির, হে আল্লাহ, আমি হাজির। আমি হাজির, আপনার কোনো শরিক নেই, আমি হাজির। নিশ্চয়ই সমস্ত প্রশংসা, নিয়ামত ও রাজত্ব আপনারই। আপনার কোনো শরিক নেই।',
    en: 'Here I am, O Allah, here I am. Here I am; You have no partner, here I am. All praise, grace, and sovereignty belong to You. You have no partner.',
  );

  // ───────────── ধাপ ৪: হারামে প্রবেশ ─────────────

  static const _s4d1 = UmrahAudioMeaning(
    arabic: 'أَعُوذُ بِاللهِ الْعَظِيمِ، وَبِوَجْهِهِ الْكَرِيمِ، وَسُلْطَانِهِ الْقَدِيمِ، مِنَ الشَّيْطَانِ الرَّجِيمِ',
    bn: 'আমি মহান আল্লাহর কাছে, তাঁর সম্মানিত সত্তার কাছে এবং তাঁর চিরন্তন কর্তৃত্বের কাছে বিতাড়িত শয়তান থেকে আশ্রয় চাই।',
    en: 'I seek refuge in Allah the Magnificent, in His noble countenance, and in His eternal authority from Satan the accursed.',
  );

  static const _s4d2 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللهِ، اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    bn: 'আল্লাহর নামে (প্রবেশ করছি), আল্লাহর রাসূলের ওপর দরূদ ও সালাম বর্ষিত হোক। হে আল্লাহ, আমার জন্য আপনার রহমতের দরজাসমূহ খুলে দিন।',
    en: 'In the name of Allah, and blessings and peace be upon the Messenger of Allah. O Allah, open for me the gates of Your mercy.',
  );

  static const _s4d3 = UmrahAudioMeaning(
    arabic: 'اللهُ أَكْبَرُ - اللهُ أَكْبَرُ - لَا إِلَهَ إِلَّا اللهُ',
    bn: 'আল্লাহ সবচেয়ে মহান। আল্লাহ সবচেয়ে মহান। আল্লাহ ছাড়া কোনো ইলাহ (উপাস্য) নেই।',
    en: 'Allah is The Greatest. Allah is The Greatest. There is no God except Allah.',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ১ ─────────────

  static const _s5r1d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا اكْشِفْ عَنَّا الْعَذَابَ إِنَّا مُؤْمِنُونَ',
    bn: 'হে আমাদের রব, আমাদের থেকে আযাব দূর করে দিন; নিশ্চয়ই আমরা ঈমানদার।',
    en: 'Our Lord! Relieve us of the torment, for we do really believe.',
  );

  static const _s5r1d2 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا اغْفِرْ لَنَا وَلِإِخْوَانِنَا الَّذِينَ سَبَقُونَا بِالْإِيمَانِ وَلَا تَجْعَلْ فِي قُلُوبِنَا غِلًّا لِلَّذِينَ آمَنُوا رَبَّنَا إِنَّكَ رَءُوفٌ رَحِيمٌ',
    bn: 'হে আমাদের রব, আমাদের এবং ঈমানে আমাদের অগ্রগামী ভাইদের ক্ষমা করুন, আর মুমিনদের প্রতি আমাদের অন্তরে কোনো বিদ্বেষ রাখবেন না। হে আমাদের রব, নিশ্চয়ই আপনি পরম দয়ালু, অতি দয়াময়।',
    en: 'Our Lord, forgive us and our brothers who preceded us in faith, and do not place in our hearts any resentment toward those who believe. Our Lord, You are truly Most Kind and Most Merciful.',
  );

  static const _s5r1d3 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا عَلَيْكَ تَوَكَّلْنَا وَإِلَيْكَ أَنَبْنَا وَإِلَيْكَ الْمَصِيرُ',
    bn: 'হে আমাদের রব, আমরা আপনার ওপরই ভরসা করেছি, আপনারই অভিমুখী হয়েছি এবং আপনার কাছেই (আমাদের) প্রত্যাবর্তন।',
    en: 'Our Lord, upon You we have relied, and to You we have returned, and to You is the destination.',
  );

  static const _s5r1d4 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا لَا تَجْعَلْنَا فِتْنَةً لِلَّذِينَ كَفَرُوا وَاغْفِرْ لَنَا رَبَّنَا إِنَّكَ أَنْتَ الْعَزِيزُ الْحَكِيمُ',
    bn: 'হে আমাদের রব, আমাদেরকে কাফিরদের জন্য পরীক্ষার পাত্র বানাবেন না এবং আমাদের ক্ষমা করুন। হে আমাদের রব, নিশ্চয়ই আপনি পরাক্রমশালী, প্রজ্ঞাময়।',
    en: 'Our Lord, make us not [objects of] torment for the disbelievers and forgive us, our Lord. Indeed, it is You who is the Exalted in Might, the Wise.',
  );

  static const _s5r1d5 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا أَتْمِمْ لَنَا نُورَنَا وَاغْفِرْ لَنَا إِنَّكَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    bn: 'হে আমাদের রব, আমাদের জন্য আমাদের নূরকে পূর্ণ করে দিন এবং আমাদের ক্ষমা করুন। নিশ্চয়ই আপনি সব কিছুর ওপর ক্ষমতাবান।',
    en: 'Our Lord! Perfect our light for us and forgive us our sins, for verily You have power over all things.',
  );

  static const _s5r1d6 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    bn: 'হে আমাদের রব, আমাদেরকে দুনিয়াতে কল্যাণ দিন, আখিরাতেও কল্যাণ দিন এবং আমাদেরকে জাহান্নামের আযাব থেকে রক্ষা করুন।',
    en: 'Our Lord, give us in this world (that which is) good and in the Hereafter (that which is) good and protect us from the punishment of the Fire',
  );

  static const _s5r1d7 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَاقَةِ وَمَوَاقِفِ الْخِزْيِ فِي الدُّنْيَا وَالْآخِرَةِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে কুফর, দারিদ্র্য এবং দুনিয়া ও আখিরাতের লাঞ্ছনার স্থানসমূহ থেকে আশ্রয় চাই।',
    en: 'O Allah, I take refuge in You from disbelief, poverty and from any humiliation in this world and the next',
  );

  static const _s5r1d8 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ قَنِّعْنِي بِمَا رَزَقْتَنِي، وَبَارِكْ لِي فِيهِ، وَاخْلُفْ عَلَيَّ كُلَّ غَائِبَةٍ لِي بِخَيْرٍ',
    bn: 'হে আল্লাহ, আপনি আমাকে যা রিজিক দিয়েছেন তাতে আমাকে তৃপ্ত রাখুন, তাতে আমার জন্য বরকত দিন এবং আমার প্রতিটি অনুপস্থিত বা হারানো জিনিসের বিনিময়ে উত্তম কিছু দান করুন।',
    en: 'O Allah, make me content with what You have provided, bless it for me, and replace every absent or lost thing of mine with something better.',
  );

  static const _s5r1d9 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللهِ وَاللهُ أَكْبَرُ',
    bn: 'আল্লাহর নামে (শুরু করছি) এবং আল্লাহ সবচেয়ে মহান।',
    en: 'In the name of Allah and Allah is the Greatest',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ২ ─────────────
  // (৪–৭ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই, তাই সেগুলোই ব্যবহার হয়েছে)

  static const _s5r2d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
    bn: 'হে আমাদের রব, আপনার পক্ষ থেকে আমাদের রহমত দান করুন এবং আমাদের কাজকর্মে সঠিক পথনির্দেশনার ব্যবস্থা করে দিন।',
    en: 'Our Lord, grant us from Yourself mercy and prepare for us from our affair right guidance',
  );

  static const _s5r2d2 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا إِنَّكَ تَعْلَمُ مَا نُخْفِي وَمَا نُعْلِنُ وَمَا يَخْفَى عَلَى اللهِ مِنْ شَيْءٍ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ',
    bn: 'হে আমাদের রব, আমরা যা গোপন করি এবং যা প্রকাশ করি, নিশ্চয়ই আপনি তা জানেন। আসমান ও জমিনের কোনো কিছুই আল্লাহর কাছে গোপন নেই।',
    en: 'Our Lord! You truly know all that we may hide [in our hearts] as well as all that we bring into the open, for nothing whatever, be it on earth or in heaven, remains hidden from Allah',
  );

  static const _s5r2d3 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    bn: 'হে আমাদের রব, আমাদের স্ত্রী ও সন্তানদের পক্ষ থেকে আমাদের চোখের শীতলতা দান করুন এবং আমাদেরকে মুত্তাকীদের জন্য আদর্শ নেতা বানিয়ে দিন।',
    en: 'Our Lord, grant us from among our wives and offspring comfort to our eyes and make us an example for the righteous.',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ৩ ─────────────
  // (৪–৭ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই; ফাইল sec64 এই রাউন্ডে নেই)

  static const _s5r3d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِنْ لَدُنْكَ رَحْمَةً إِنَّكَ أَنْتَ الْوَهَّابُ',
    bn: 'হে আমাদের রব, আপনি আমাদের হিদায়াত দেওয়ার পর আমাদের অন্তরকে বক্র করে দেবেন না এবং আপনার পক্ষ থেকে আমাদের রহমত দান করুন। নিশ্চয়ই আপনি মহান দাতা।',
    en: 'Our Lord! Let not our hearts deviate from the truth after You have guided us, and bestow upon us mercy from Your grace. Verily You are the Giver of bounties without measure',
  );

  static const _s5r3d2 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا ظَلَمْنَا أَنْفُسَنَا وَإِنْ لَمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
    bn: 'হে আমাদের রব, আমরা নিজেদের ওপর জুলুম করেছি। আপনি যদি আমাদের ক্ষমা না করেন এবং আমাদের প্রতি দয়া না করেন, তবে আমরা অবশ্যই ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হব।',
    en: 'Our Lord! We have sinned against ourselves, and unless You grant us forgiveness and bestow Your mercy upon us, we shall most certainly be lost!',
  );

  static const _s5r3d3 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا لَا تَجْعَلْنَا مَعَ الْقَوْمِ الظَّالِمِينَ',
    bn: 'হে আমাদের রব, আমাদেরকে জালিম সম্প্রদায়ের সঙ্গী করবেন না।',
    en: 'Our Lord, do not place us with the wrongdoing people',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ৪ ─────────────
  // (৫–৮ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই)

  static const _s5r4d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
    bn: 'হে আমাদের রব, আমরা যদি ভুলে যাই কিংবা ভুল করি, তবে আমাদের পাকড়াও করবেন না। হে আমাদের রব, আমাদের পূর্ববর্তীদের ওপর যেমন বোঝা চাপিয়েছিলেন, তেমন বোঝা আমাদের ওপর চাপাবেন না। হে আমাদের রব, যে বোঝা বহনের সামর্থ্য আমাদের নেই, তা আমাদের ওপর চাপাবেন না। আমাদের মার্জনা করুন, আমাদের ক্ষমা করুন এবং আমাদের প্রতি দয়া করুন। আপনিই আমাদের অভিভাবক; অতএব কাফির সম্প্রদায়ের বিরুদ্ধে আমাদের সাহায্য করুন।',
    en: 'Our Lord, do not impose blame upon us if we have forgotten or erred. Our Lord, and lay not upon us a burden like that which You laid upon those before us. Our Lord, and burden us not with that which we have no ability to bear. And pardon us; and forgive us; and have mercy upon us. You are our protector, so give us victory over the disbelieving people',
  );

  static const _s5r4d2 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا اغْفِرْ لَنَا ذُنُوبَنَا وَإِسْرَافَنَا فِي أَمْرِنَا وَثَبِّتْ أَقْدَامَنَا وَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
    bn: 'হে আমাদের রব, আমাদের গুনাহসমূহ এবং আমাদের কাজকর্মে সীমালঙ্ঘন ক্ষমা করুন, আমাদের পা দৃঢ় রাখুন এবং কাফির সম্প্রদায়ের বিরুদ্ধে আমাদের সাহায্য করুন।',
    // দ্রষ্টব্য: অ্যাপের স্ক্রিনশটে এই আরবির নিচে "pour patience upon us..." (সূরা বাকারা ২:২৫০) লেখা ছিল,
    // যা এই আরবির (সূরা আলে ইমরান ৩:১৪৭) অনুবাদ নয়। এখানে আরবির সঠিক ইংরেজি অর্থ দেওয়া হয়েছে।
    en: 'Our Lord, forgive us our sins and our excesses in our affairs, make our feet firm, and grant us victory over the disbelieving people.',
  );

  static const _s5r4d3 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا فَاغْفِرْ لَنَا ذُنُوبَنَا وَكَفِّرْ عَنَّا سَيِّئَاتِنَا وَتَوَفَّنَا مَعَ الْأَبْرَارِ',
    bn: 'হে আমাদের রব, আমাদের গুনাহসমূহ ক্ষমা করুন, আমাদের মন্দ কাজগুলো মুছে দিন এবং নেককারদের সঙ্গে আমাদের মৃত্যু দিন।',
    en: 'Our Lord! Forgive us our sins and efface our bad deeds and take our souls in the company of the righteous.',
  );

  static const _s5r4d4 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا وَآتِنَا مَا وَعَدْتَنَا عَلَى رُسُلِكَ وَلَا تُخْزِنَا يَوْمَ الْقِيَامَةِ إِنَّكَ لَا تُخْلِفُ الْمِيعَادَ',
    bn: 'হে আমাদের রব, আপনি আপনার রাসূলদের মাধ্যমে আমাদের যা দেওয়ার প্রতিশ্রুতি দিয়েছেন তা আমাদের দান করুন এবং কিয়ামতের দিন আমাদের লাঞ্ছিত করবেন না। নিশ্চয়ই আপনি প্রতিশ্রুতি ভঙ্গ করেন না।',
    en: 'Our Lord! And grant us that which you have promised to us by Your messengers and save us from shame on the Day of Judgement. Verily You never fail to fulfill Your promise.',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ৫ ─────────────
  // (৪–৭ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই)

  static const _s5r5d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ يَوْمَ يَقُومُ الْحِسَابُ',
    bn: 'হে আমাদের রব, যেদিন হিসাব কায়েম হবে সেদিন আমাকে, আমার পিতামাতাকে এবং মুমিনদের ক্ষমা করে দিন।',
    en: 'Our Lord! Forgive me and my parents and the believers on the Day when the reckoning will take place',
  );

  static const _s5r5d2 = UmrahAudioMeaning(
    arabic: 'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِمَنْ دَخَلَ بَيْتِيَ مُؤْمِنًا وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ وَلَا تَزِدِ الظَّالِمِينَ إِلَّا تَبَارًا',
    bn: 'হে আমার রব, আমাকে, আমার পিতামাতাকে, যে মুমিন অবস্থায় আমার ঘরে প্রবেশ করে তাকে এবং সব মুমিন নারী-পুরুষকে ক্ষমা করুন। আর জালিমদের ধ্বংস ছাড়া আর কিছুই বাড়িয়ে দেবেন না।',
    en: 'My Lord! forgive me and my parents and him who enters my house believing, and the believing men and the believing women; and do not increase the unjust in aught but destruction!',
  );

  static const _s5r5d3 = UmrahAudioMeaning(
    arabic: 'رَبِّ أَوْزِعْنِي أَنْ أَشْكُرَ نِعْمَتَكَ الَّتِي أَنْعَمْتَ عَلَيَّ وَعَلَى وَالِدَيَّ وَأَنْ أَعْمَلَ صَالِحًا تَرْضَاهُ وَأَصْلِحْ لِي فِي ذُرِّيَّتِي إِنِّي تُبْتُ إِلَيْكَ وَإِنِّي مِنَ الْمُسْلِمِينَ',
    bn: 'হে আমার রব, আপনি আমাকে ও আমার পিতামাতাকে যে নিয়ামত দান করেছেন তার শুকরিয়া আদায় করার এবং আপনার পছন্দনীয় সৎকর্ম করার তাওফিক দিন। আমার জন্য আমার সন্তানদের সৎ বানিয়ে দিন। নিশ্চয়ই আমি আপনার কাছে তাওবা করলাম এবং আমি মুসলিমদের অন্তর্ভুক্ত।',
    en: 'My Lord, enable me to be grateful for Your favor which You have bestowed upon me and upon my parents and to work righteousness of which You will approve and make righteous for me my offspring. Indeed, I have repented to You, and indeed, I am of the Muslims',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ৬ ─────────────
  // (৬–৯ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই)

  static const _s5r6d1 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    bn: 'হে আমাদের রব, আমাদেরকে দুনিয়াতে কল্যাণ দিন, আখিরাতেও কল্যাণ দিন এবং আমাদেরকে জাহান্নামের আযাব থেকে রক্ষা করুন।',
    en: 'Our Lord, give us in this world [that which is] good and in the Hereafter [that which is] good and protect us from the punishment of the Fire',
  );

  static const _s5r6d2 = UmrahAudioMeaning(
    arabic: 'أَنِّي مَسَّنِيَ الضُّرُّ وَأَنْتَ أَرْحَمُ الرَّاحِمِينَ',
    bn: 'নিশ্চয়ই আমাকে দুঃখ-কষ্ট স্পর্শ করেছে, আর আপনি দয়াবানদের মধ্যে সর্বশ্রেষ্ঠ দয়াবান।',
    en: 'Verily, distress has seized me, and You are the Most Merciful of all those who show mercy',
  );

  static const _s5r6d3 = UmrahAudioMeaning(
    arabic: 'رَبِّ أَعُوذُ بِكَ مِنْ هَمَزَاتِ الشَّيَاطِينِ',
    bn: 'হে আমার রব, আমি শয়তানদের প্ররোচনা থেকে আপনার কাছে আশ্রয় চাই।',
    en: 'My Lord! I seek refuge in You from the temptations of the devils',
  );

  static const _s5r6d4 = UmrahAudioMeaning(
    arabic: 'وَأَعُوذُ بِكَ رَبِّ أَنْ يَحْضُرُونِ',
    bn: 'হে আমার রব, তারা আমার কাছে উপস্থিত হওয়া থেকেও আমি আপনার কাছে আশ্রয় চাই।',
    en: 'I seek refuge with you, Lord, so that they may not come near me',
  );

  static const _s5r6d5 = UmrahAudioMeaning(
    arabic: 'رَبِّ قَدْ آتَيْتَنِي مِنَ الْمُلْكِ وَعَلَّمْتَنِي مِنْ تَأْوِيلِ الْأَحَادِيثِ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ أَنْتَ وَلِيِّي فِي الدُّنْيَا وَالْآخِرَةِ تَوَفَّنِي مُسْلِمًا وَأَلْحِقْنِي بِالصَّالِحِينَ',
    bn: 'হে আমার রব, আপনি আমাকে রাজত্ব দান করেছেন এবং স্বপ্নের ব্যাখ্যা শিক্ষা দিয়েছেন। হে আসমান ও জমিনের স্রষ্টা, দুনিয়া ও আখিরাতে আপনিই আমার অভিভাবক। মুসলিম অবস্থায় আমার মৃত্যু দিন এবং আমাকে সৎকর্মশীলদের সঙ্গে মিলিত করুন।',
    en: 'My Lord, You have given me authority and taught me something of the interpretation of dreams. O Originator of the heavens and earth, You are my Protector in this world and in the Hereafter. Cause me to die as a Muslim [submitting to You], and join me with the righteous.',
  );

  // ───────────── ধাপ ৫: তাওয়াফের ৭ চক্কর — রাউন্ড ৭ ─────────────
  // (৫–৮ নম্বর দোয়া রাউন্ড ১-এর ৬–৯ নম্বরের হুবহু একই)

  static const _s5r7d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، وَلَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
    bn: 'হে আল্লাহ, আমি নিজের ওপর অনেক জুলুম করেছি, আর আপনি ছাড়া গুনাহ ক্ষমা করার কেউ নেই। তাই আপনার পক্ষ থেকে আমাকে ক্ষমা করুন এবং আমার প্রতি দয়া করুন। নিশ্চয়ই আপনি অতি ক্ষমাশীল, পরম দয়ালু।',
    en: 'O Allah, I have greatly wronged myself and no one forgives sins but You. So, grant me forgiveness and have mercy on me. Surely, you are Forgiving, Merciful',
  );

  static const _s5r7d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ، دِقَّهُ وَجِلَّهُ، وَأَوَّلَهُ وَآخِرَهُ، وَعَلَانِيَتَهُ وَسِرَّهُ',
    bn: 'হে আল্লাহ, আমার সব গুনাহ ক্ষমা করে দিন, ছোট ও বড়, প্রথম ও শেষ, প্রকাশ্য ও গোপন।',
    en: 'O Allah, forgive me all my sins, great and small, the first and the last, those that are apparent and those that are hidden',
  );

  static const _s5r7d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اغْفِرْ لِي، وَارْحَمْنِي، وَاهْدِنِي، وَاجْبُرْنِي، وَعَافِنِي، وَارْزُقْنِي، وَارْفَعْنِي',
    bn: 'হে আল্লাহ, আমাকে ক্ষমা করুন, আমার প্রতি দয়া করুন, আমাকে হিদায়াত দিন, আমার ঘাটতি পূরণ করে আমাকে সামলে নিন, আমাকে নিরাপদে ও সুস্থ রাখুন, আমাকে রিজিক দিন এবং আমাকে উচ্চ মর্যাদা দিন।',
    en: 'O Allah forgive me, have mercy on me, guide me, support me, protect me, provide for me and elevate me.',
  );

  static const _s5r7d4 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا وَاجْعَلْنَا مُسْلِمَيْنِ لَكَ وَمِنْ ذُرِّيَّتِنَا أُمَّةً مُسْلِمَةً لَكَ وَأَرِنَا مَنَاسِكَنَا وَتُبْ عَلَيْنَا إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
    bn: 'হে আমাদের রব, আমাদের দুজনকে আপনার অনুগত বানিয়ে দিন এবং আমাদের বংশধরদের মধ্য থেকে আপনার অনুগত একটি জাতি তৈরি করুন। আমাদেরকে ইবাদতের নিয়ম-পদ্ধতি দেখিয়ে দিন এবং আমাদের তাওবা কবুল করুন। নিশ্চয়ই আপনি তাওবা কবুলকারী, পরম দয়ালু।',
    en: 'Our Lord! Make us submissive to You and make out of our descendants a community that submits itself to You, and show us the ways of Your worship, and turn to us in mercy. You are Much-Relenting, Most Compassionate',
  );

  // ───────────── ধাপ ৭: তাওয়াফ শেষে ৩৭টি দোয়া ─────────────
  // ফাইল: sec103–sec112 (দোয়া ১–১০) এবং sec114–sec140 (দোয়া ১১–৩৭); sec113 নেই

  static const _s7d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আমার দ্বীন, দুনিয়া, পরিবার ও সম্পদের ব্যাপারে ক্ষমা ও নিরাপত্তা (আফিয়াত) চাই।',
    en: 'O Allah, I ask You for pardon and well-being in my religion, my worldly life, my family, and my wealth.',
  );

  static const _s7d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
    bn: 'হে আল্লাহ, আমার দোষত্রুটি ঢেকে দিন এবং আমার ভয়ভীতিকে নিরাপত্তায় বদলে দিন। হে আল্লাহ, আমাকে হেফাজত করুন আমার সামনে থেকে, পেছন থেকে, ডান দিক থেকে, বাম দিক থেকে ও ওপর থেকে। আর আমি আপনার মহত্ত্বের আশ্রয় চাই, নিচ থেকে হঠাৎ আক্রান্ত হওয়া থেকে।',
    en: 'O Allah, conceal my faults and calm my fears. O Allah, protect me from in front of me, from behind me, on my right, on my left, and from above me. I seek refuge in Your greatness from being unexpectedly harmed from beneath me.',
  );

  static const _s7d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ',
    bn: 'হে আল্লাহ, আমার শরীরে সুস্থতা দিন। হে আল্লাহ, আমার শ্রবণশক্তিতে সুস্থতা দিন। হে আল্লাহ, আমার দৃষ্টিশক্তিতে সুস্থতা দিন। আপনি ছাড়া কোনো ইলাহ নেই।',
    en: 'O Allah, grant health to my body. O Allah, preserve my hearing. O Allah, preserve my sight. There is no deity except You.',
  );

  static const _s7d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে কুফর ও দারিদ্র্য থেকে আশ্রয় চাই এবং কবরের আযাব থেকে আশ্রয় চাই। আপনি ছাড়া কোনো ইলাহ নেই।',
    en: 'O Allah, I seek refuge in You from disbelief and poverty, and I seek refuge in You from the punishment of the grave. There is no deity except You.',
  );

  static const _s7d5 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    bn: 'হে আল্লাহ, আপনিই আমার রব, আপনি ছাড়া কোনো ইলাহ নেই। আপনি আমাকে সৃষ্টি করেছেন এবং আমি আপনার বান্দা। আমি যথাসাধ্য আপনার অঙ্গীকার ও প্রতিশ্রুতির ওপর আছি। আমি যা করেছি তার অনিষ্ট থেকে আপনার কাছে আশ্রয় চাই। আমার ওপর আপনার নিয়ামতের স্বীকৃতি দিচ্ছি এবং আমার গুনাহের স্বীকারোক্তি দিচ্ছি। অতএব আমাকে ক্ষমা করুন, কারণ আপনি ছাড়া গুনাহ ক্ষমা করার কেউ নেই।',
    en: 'O Allah, You are my Lord; there is no deity except You. You created me and I am Your servant. I uphold Your covenant and promise as much as I am able. I seek refuge in You from the evil of what I have done. I acknowledge Your favor upon me and I acknowledge my sin, so forgive me, for no one forgives sins except You.',
  );

  static const _s7d6 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَأَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَأَعُوذُ بِكَ مِنْ غَلَبَةِ الدَّيْنِ وَقَهْرِ الرِّجَالِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে দুশ্চিন্তা ও দুঃখ থেকে আশ্রয় চাই; অক্ষমতা ও অলসতা থেকে, কৃপণতা ও ভীরুতা থেকে আশ্রয় চাই; এবং ঋণের বোঝা ও মানুষের দমন-পীড়ন থেকে আশ্রয় চাই।',
    en: 'O Allah! I seek refuge in You from worry and sorrow. I seek refuge in You from impotence and sloth, from stinginess and cowardice, and I seek refuge in You from the burden of debt and from being humbled by men',
  );

  static const _s7d7 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اجْعَلْ أَوَّلَ هَذَا الْيَوْمِ صَلَاحًا، وَأَوْسَطَهُ فَلَاحًا، وَآخِرَهُ نَجَاحًا، وَأَسْأَلُكَ خَيْرَيِ الدُّنْيَا وَالْآخِرَةِ يَا أَرْحَمَ الرَّاحِمِينَ',
    bn: 'হে আল্লাহ, এই দিনের শুরুকে কল্যাণময়, মধ্যভাগকে সফল এবং শেষভাগকে সার্থক করে দিন। হে পরম দয়ালুদের মধ্যে সর্বশ্রেষ্ঠ দয়ালু, আমি আপনার কাছে দুনিয়া ও আখিরাতের কল্যাণ চাই।',
    en: 'O Allah! Make the beginning of this day good, the middle prosperous, and the end successful. I ask You to grant me the good of this world and of the Hereafter, O Most Merciful of all Who shows us Mercy!',
  );

  static const _s7d8 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الرِّضَا بَعْدَ الْقَضَاءِ، وَبَرْدَ الْعَيْشِ بَعْدَ الْمَوْتِ، وَلَذَّةَ النَّظَرِ إِلَى وَجْهِكَ الْكَرِيمِ، وَالشَّوْقَ إِلَى لِقَائِكَ، فِي غَيْرِ ضَرَّاءَ مُضِرَّةٍ، وَلَا فِتْنَةٍ مُضِلَّةٍ، وَأَعُوذُ بِكَ أَنْ أَظْلِمَ أَوْ أُظْلَمَ، أَوْ أَعْتَدِيَ أَوْ يُعْتَدَى عَلَيَّ، أَوْ أَكْتَسِبَ خَطِيئَةً أَوْ ذَنْبًا لَا تَغْفِرُهُ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই: আপনার সিদ্ধান্তের পর সন্তুষ্টি, মৃত্যুর পর জীবনের শীতলতা, আপনার সম্মানিত চেহারার দিকে তাকানোর স্বাদ এবং আপনার সাক্ষাতের আগ্রহ, কোনো ক্ষতিকর বিপদ বা পথভ্রষ্টকারী ফিতনা ছাড়া। আমি আপনার কাছে আশ্রয় চাই জুলুম করা বা জুলুমের শিকার হওয়া থেকে, সীমালঙ্ঘন করা বা সীমালঙ্ঘনের শিকার হওয়া থেকে, এবং এমন ভুল বা গুনাহ অর্জন করা থেকে যা আপনি ক্ষমা করবেন না।',
    en: 'O Allah, I ask You for contentment after Your decree, the pleasantness of life after death, the delight of looking at Your noble Face, and the longing to meet You, without harmful adversity or a misleading trial. I seek refuge in You from wronging others or being wronged, from transgressing or being transgressed against, and from committing an error or sin that You do not forgive.',
  );

  static const _s7d9 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُرَدَّ إِلَى أَرْذَلِ الْعُمُرِ. اللَّهُمَّ اهْدِنِي لِأَحْسَنِ الْأَعْمَالِ وَأَحْسَنِ الْأَخْلَاقِ، لَا يَهْدِي لِأَحْسَنِهَا إِلَّا أَنْتَ، وَاصْرِفْ عَنِّي سَيِّئَهَا، لَا يَصْرِفُ عَنِّي سَيِّئَهَا إِلَّا أَنْتَ. اللَّهُمَّ أَصْلِحْ لِي دِينِي، وَوَسِّعْ لِي فِي دَارِي، وَبَارِكْ لِي فِي رِزْقِي',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই বার্ধক্যের চরম দুর্বলতায় ফিরে যাওয়া থেকে। হে আল্লাহ, আমাকে সর্বোত্তম আমল ও সর্বোত্তম চরিত্রের পথ দেখান; আপনি ছাড়া কেউ সর্বোত্তমের পথ দেখায় না। আর আমার থেকে মন্দ আমল ও মন্দ চরিত্র দূরে সরিয়ে দিন; আপনি ছাড়া কেউ তা দূর করতে পারে না। হে আল্লাহ, আমার দ্বীনকে সংশোধন করে দিন, আমার বাসস্থানে প্রশস্ততা দিন এবং আমার রিজিকে বরকত দিন।',
    en: 'O Allah! I seek refuge in You from the feebleness of old age. O Allah! Guide me to the best of deeds and the best of morals, as none can guide to the best except You, and save me from bad deeds, as none can save me from what is bad except You. O Allah! Strengthen my faith, expand my living space and bless me in my livelihood',
  );

  static const _s7d10 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْقَسْوَةِ وَالْغَفْلَةِ وَالذِّلَّةِ وَالْمَسْكَنَةِ، وَأَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفُسُوقِ وَالشِّقَاقِ وَالسُّمْعَةِ وَالرِّيَاءِ، وَأَعُوذُ بِكَ مِنَ الصَّمَمِ وَالْبَكَمِ وَالْجُنُونِ وَالْجُذَامِ وَسَيِّئِ الْأَسْقَامِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই অন্তরের কঠোরতা, উদাসীনতা, লাঞ্ছনা ও দীনতা থেকে। আমি আপনার কাছে আশ্রয় চাই কুফর, পাপাচার, বিভেদ, খ্যাতিলোভ ও লোক-দেখানো আমল থেকে। আমি আপনার কাছে আশ্রয় চাই বধিরতা, বোবাত্ব, পাগলামি, কুষ্ঠরোগ ও মারাত্মক ব্যাধি থেকে।',
    en: 'O Allah, I seek refuge in You from hardness of heart, heedlessness, humiliation, and destitution. I seek refuge in You from disbelief, wickedness, discord, seeking reputation, and showing off. I seek refuge in You from deafness, muteness, madness, leprosy, and serious illnesses.',
  );

  static const _s7d11 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عِلْمٍ لَا يَنْفَعُ، وَقَلْبٍ لَا يَخْشَعُ، وَنَفْسٍ لَا تَشْبَعُ، وَدَعْوَةٍ لَا يُسْتَجَابُ لَهَا',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই এমন জ্ঞান থেকে যা উপকার করে না, এমন অন্তর থেকে যা বিনয়ী হয় না, এমন মন থেকে যা তৃপ্ত হয় না এবং এমন দোয়া থেকে যা কবুল হয় না।',
    en: 'O Allah, I seek refuge in You from knowledge that does not benefit, a heart that is not humble, a soul that is never satisfied, and a supplication that is not answered.',
  );

  static const _s7d12 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ شَرِّ مَا عَمِلْتُ، وَمِنْ شَرِّ مَا لَمْ أَعْمَلْ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا عَلِمْتُ، وَمِنْ شَرِّ مَا لَمْ أَعْلَمْ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই আমার করা কাজের অনিষ্ট থেকে এবং যা করিনি তার অনিষ্ট থেকে; আমি যা জানি তার অনিষ্ট থেকে এবং যা জানি না তার অনিষ্ট থেকে।',
    en: 'O Allah! I seek refuge in You from the evil of what I did and from the evil of what I did not do; from the evil of what I know and from the evil of what I did not know',
  );

  static const _s7d13 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ زَوَالِ نِعْمَتِكَ، وَتَحَوُّلِ عَافِيَتِكَ، وَفُجَاءَةِ نِقْمَتِكَ، وَجَمِيعِ سَخَطِكَ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই আপনার নিয়ামত চলে যাওয়া, আপনার দেওয়া নিরাপত্তা বদলে যাওয়া, আপনার আকস্মিক শাস্তি এবং আপনার সব ধরনের অসন্তুষ্টি থেকে।',
    en: 'O Allah! I seek refuge in You from a decline in Your favor, from a change in Your protection, from Your sudden punishment and all Your displeasure',
  );

  static const _s7d14 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَدْمِ وَالتَّرَدِّي، وَمِنَ الْغَرَقِ وَالْحَرَقِ وَالْهَرَمِ، وَأَعُوذُ بِكَ مِنْ أَنْ يَتَخَبَّطَنِيَ الشَّيْطَانُ عِنْدَ الْمَوْتِ، وَأَعُوذُ بِكَ مِنْ أَنْ أَمُوتَ لَدِيغًا، وَأَعُوذُ بِكَ مِنْ طَمَعٍ يَهْدِي إِلَى طَبَعٍ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ مُنْكَرَاتِ الْأَخْلَاقِ وَالْأَعْمَالِ وَالْأَهْوَاءِ وَالْأَدْوَاءِ، وَأَعُوذُ بِكَ مِنْ غَلَبَةِ الدَّيْنِ، وَقَهْرِ الْعَدُوِّ، وَشَمَاتَةِ الْأَعْدَاءِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই চাপা পড়া ও উঁচু থেকে পড়ে যাওয়া থেকে, ডুবে যাওয়া, পুড়ে যাওয়া ও চরম বার্ধক্য থেকে। আমি আপনার কাছে আশ্রয় চাই মৃত্যুর সময় শয়তান আমাকে বিভ্রান্ত করা থেকে, বিষাক্ত দংশনে মারা যাওয়া থেকে এবং এমন লোভ থেকে যা লাঞ্ছনার দিকে নিয়ে যায়। হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই মন্দ চরিত্র, মন্দ আমল, কুপ্রবৃত্তি ও রোগব্যাধি থেকে; এবং ঋণের চাপ, শত্রুর দমন ও শত্রুদের উপহাস থেকে।',
    en: 'O Allah, I seek refuge in You from being crushed by a collapse or falling from a height, from drowning, burning, and senility. I seek refuge in You from Satan confusing me at the time of death, from dying of a venomous bite, and from greed that leads to disgraceful conduct. O Allah, I seek refuge in You from reprehensible character, deeds, whims, and diseases; from overwhelming debt, the domination of an enemy, and the gloating of enemies.',
  );

  static const _s7d15 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَصْلِحْ لِي دِينِيَ الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِيَ الَّتِي فِيهَا مَعَادِي، وَاجْعَلِ الْحَيَاةَ زِيَادَةً لِي فِي كُلِّ خَيْرٍ، وَاجْعَلِ الْمَوْتَ رَاحَةً لِي مِنْ كُلِّ شَرٍّ',
    bn: 'হে আল্লাহ, আমার দ্বীনকে সংশোধন করে দিন, যা আমার সব কাজের রক্ষাকবচ। আমার দুনিয়াকে সংশোধন করুন, যেখানে আমার জীবিকা। আমার আখিরাতকে সংশোধন করুন, যেখানে আমার প্রত্যাবর্তন। জীবনকে আমার জন্য সব কল্যাণে বৃদ্ধির কারণ বানান এবং মৃত্যুকে সব অনিষ্ট থেকে আমার জন্য শান্তি বানান।',
    en: 'O Allah! Strengthen my religion, which is my fortress, make this world a better place of sojourn for me, and grant me a good life in the Hereafter which will be my abode. Make my life increase in all goodness and my death a rest from all evil',
  );

  static const _s7d16 = UmrahAudioMeaning(
    arabic: 'رَبِّ أَعِنِّي وَلَا تُعِنْ عَلَيَّ، وَانْصُرْنِي وَلَا تَنْصُرْ عَلَيَّ، وَاهْدِنِي وَيَسِّرِ الْهُدَى لِي',
    bn: 'হে আমার রব, আমাকে সাহায্য করুন, আমার বিরুদ্ধে কাউকে সাহায্য করবেন না; আমাকে বিজয় দিন, আমার বিরুদ্ধে কাউকে বিজয়ী করবেন না; আমাকে হিদায়াত দিন এবং হিদায়াতের পথ আমার জন্য সহজ করে দিন।',
    en: 'O Allah! Support me and help me, and do not let others overpower me; guide me and make the following of Your Commands easy for me',
  );

  static const _s7d17 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اجْعَلْنِي لَكَ ذَكَّارًا، لَكَ شَكَّارًا، لَكَ مِطْوَاعًا، إِلَيْكَ مُخْبِتًا، لَكَ أَوَّاهًا مُنِيبًا، رَبِّ تَقَبَّلْ تَوْبَتِي، وَاغْسِلْ حَوْبَتِي، وَأَجِبْ دَعْوَتِي، وَثَبِّتْ حُجَّتِي، وَاهْدِ قَلْبِي، وَسَدِّدْ لِسَانِي، وَاسْلُلْ سَخِيمَةَ صَدْرِي',
    bn: 'হে আল্লাহ, আমাকে আপনার অধিক জিকিরকারী, অধিক কৃতজ্ঞ, অধিক অনুগত, বিনয়ী এবং অনুতপ্ত ও প্রত্যাবর্তনকারী বানিয়ে দিন। হে আমার রব, আমার তাওবা কবুল করুন, আমার গুনাহ ধুয়ে দিন, আমার দোয়া কবুল করুন, আমার যুক্তি দৃঢ় করুন, আমার অন্তরকে হিদায়াত দিন, আমার জবানকে সঠিক রাখুন এবং আমার অন্তর থেকে বিদ্বেষ দূর করে দিন।',
    en: 'O Allah! Make me grateful to You, mindful of You, full of fear toward You, devoted to the obedience of You, humble before You, earnest in supplication, and penitent. My Lord, accept my repentance, wash away my sins, answer my supplication, establish my veracity, guide my heart, make my tongue truthful, and remove all ill-feeling from my heart',
  );

  static const _s7d18 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الثَّبَاتَ فِي الْأَمْرِ، وَالْعَزِيمَةَ عَلَى الرُّشْدِ، وَأَسْأَلُكَ شُكْرَ نِعْمَتِكَ وَحُسْنَ عِبَادَتِكَ، وَأَسْأَلُكَ قَلْبًا سَلِيمًا، وَلِسَانًا صَادِقًا، وَأَسْأَلُكَ مِنْ خَيْرِ مَا تَعْلَمُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا تَعْلَمُ، وَأَسْتَغْفِرُكَ مِمَّا تَعْلَمُ، وَأَنْتَ عَلَّامُ الْغُيُوبِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে সব কাজে দৃঢ়তা এবং সঠিক পথে অবিচল সংকল্প চাই। আমি আপনার নিয়ামতের শুকরিয়া ও উত্তমরূপে আপনার ইবাদত করার তাওফিক চাই। আমি আপনার কাছে সুস্থ অন্তর ও সত্যবাদী জবান চাই। আপনার জানা সব কল্যাণ আমি চাই, আপনার জানা সব অনিষ্ট থেকে আশ্রয় চাই এবং আপনার জানা সব ভুলের জন্য ক্ষমা চাই। আপনিই অদৃশ্য সম্পর্কে সম্যক জ্ঞাত।',
    en: 'O Allah, I ask You for steadfastness in all matters and determination upon right guidance. I ask You to make me grateful for Your favor and excellent in worshipping You, and to grant me a sound heart and truthful tongue. I ask You for the good that You know, seek refuge in You from the evil that You know, and ask Your forgiveness for what You know. You are the Knower of the unseen.',
  );

  static const _s7d19 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَلْهِمْنِي رُشْدِي، وَقِنِي شَرَّ نَفْسِي. اللَّهُمَّ إِنِّي أَسْأَلُكَ فِعْلَ الْخَيْرَاتِ، وَتَرْكَ الْمُنْكَرَاتِ، وَحُبَّ الْمَسَاكِينِ، وَأَنْ تَغْفِرَ لِي وَتَرْحَمَنِي، وَإِذَا أَرَدْتَ بِعِبَادِكَ فِتْنَةً فَتَوَفَّنِي إِلَيْكَ غَيْرَ مَفْتُونٍ',
    bn: 'হে আল্লাহ, আমাকে সঠিক পথের বুঝ দান করুন এবং আমার নফসের অনিষ্ট থেকে রক্ষা করুন। হে আল্লাহ, আমি আপনার কাছে চাই ভালো কাজ করার, মন্দ কাজ ছেড়ে দেওয়ার এবং মিসকিনদের ভালোবাসার তাওফিক; আর আপনি আমাকে ক্ষমা করুন ও দয়া করুন। আপনি যখন আপনার বান্দাদের কোনো ফিতনায় ফেলতে চান, তখন আমাকে ফিতনায় না পড়া অবস্থায় আপনার কাছে তুলে নিন।',
    en: 'O Allah, inspire me with right guidance and protect me from the evil of my own soul. O Allah, I ask You to enable me to do good, leave wrongdoing, and love the poor, and that You forgive me and have mercy on me. If You decree a trial for Your servants, take me to You without being led astray by it.',
  );

  static const _s7d20 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ حُبَّكَ، وَحُبَّ مَنْ يُحِبُّكَ، وَحُبَّ كُلِّ عَمَلٍ يُقَرِّبُنِي إِلَى حُبِّكَ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আপনার ভালোবাসা চাই, আপনাকে যারা ভালোবাসে তাদের ভালোবাসা চাই এবং এমন প্রতিটি আমলের ভালোবাসা চাই যা আমাকে আপনার ভালোবাসার নিকটবর্তী করে।',
    en: 'O Allah! I ask You for Your love and the love of those who love You, and for the love of every action which will bring me closer to Your love',
  );

  static const _s7d21 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ الْمَسْأَلَةِ، وَخَيْرَ الدُّعَاءِ، وَخَيْرَ النَّجَاحِ، وَخَيْرَ الثَّوَابِ، وَثَبِّتْنِي، وَثَقِّلْ مَوَازِينِي، وَحَقِّقْ إِيمَانِي، وَارْفَعْ دَرَجَاتِي، وَتَقَبَّلْ صَلَاتِي، وَاغْفِرْ خَطِيئَاتِي، وَأَسْأَلُكَ الدَّرَجَاتِ الْعُلَى مِنَ الْجَنَّةِ. اللَّهُمَّ إِنِّي أَسْأَلُكَ فَوَاتِحَ الْخَيْرِ، وَخَوَاتِمَهُ، وَجَوَامِعَهُ، وَأَوَّلَهُ، وَآخِرَهُ، وَظَاهِرَهُ، وَبَاطِنَهُ، وَالدَّرَجَاتِ الْعُلَى مِنَ الْجَنَّةِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে সর্বোত্তম প্রার্থনা, সর্বোত্তম দোয়া, সর্বোত্তম সফলতা ও সর্বোত্তম প্রতিদান চাই। আমাকে দৃঢ় রাখুন, আমার আমলের পাল্লা ভারী করুন, আমার ঈমানকে বাস্তব করুন, আমার মর্যাদা উঁচু করুন, আমার নামাজ কবুল করুন এবং আমার ভুলত্রুটি ক্ষমা করুন। আমি আপনার কাছে জান্নাতের সর্বোচ্চ মর্যাদা চাই। হে আল্লাহ, আমি আপনার কাছে কল্যাণের সূচনা, সমাপ্তি, সামগ্রিকতা, প্রথম, শেষ, প্রকাশ্য ও গোপন সবটুকু এবং জান্নাতের সর্বোচ্চ মর্যাদা চাই।',
    en: 'O Allah, I ask You for the best request, the best supplication, the best success, and the best reward. Make me steadfast, make my scale heavy, confirm my faith, raise my ranks, accept my prayer, forgive my sins, and grant me the highest ranks in Paradise. O Allah, I ask You for the beginnings, endings, entirety, first, last, outward, and inward of goodness, and for the highest ranks in Paradise.',
  );

  static const _s7d22 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ أَنْ تَرْفَعَ ذِكْرِي، وَتَضَعَ وِزْرِي، وَتُطَهِّرَ قَلْبِي، وَتُحَصِّنَ فَرْجِي، وَتَغْفِرَ لِي ذَنْبِي، وَأَسْأَلُكَ الدَّرَجَاتِ الْعُلَى مِنَ الْجَنَّةِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই যে আপনি আমার আলোচনা উঁচু করুন, আমার বোঝা নামিয়ে দিন, আমার অন্তর পবিত্র করুন, আমার লজ্জাস্থান হেফাজত করুন, আমার গুনাহ ক্ষমা করুন; আর আমি আপনার কাছে জান্নাতের সর্বোচ্চ মর্যাদা চাই।',
    en: 'O Allah, raise my remembrance, remove my burden, purify my heart, guard my chastity, forgive my sin, and grant me the highest ranks in Paradise.',
  );

  static const _s7d23 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ أَنْ تُبَارِكَ فِي سَمْعِي، وَفِي بَصَرِي، وَفِي رُوحِي، وَفِي خَلْقِي، وَفِي خُلُقِي، وَفِي أَهْلِي، وَفِي مَحْيَايَ، وَفِي مَمَاتِي، وَفِي عَمَلِي، وَتَقَبَّلْ حَسَنَاتِي، وَأَسْأَلُكَ الدَّرَجَاتِ الْعُلَى مِنَ الْجَنَّةِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই যে আপনি আমার শ্রবণ, দৃষ্টি, আত্মা, আকৃতি, চরিত্র, পরিবার, জীবন, মৃত্যু ও আমলে বরকত দিন, আমার নেক আমলগুলো কবুল করুন; আর আমি আপনার কাছে জান্নাতের সর্বোচ্চ মর্যাদা চাই।',
    en: 'O Allah, bless my hearing, my sight, my soul, my physical form, my character, my family, my life, my death, and my deeds. Accept my good deeds, and I ask You for the highest ranks in Paradise.',
  );

  static const _s7d24 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ جَهْدِ الْبَلَاءِ، وَدَرَكِ الشَّقَاءِ، وَسُوءِ الْقَضَاءِ، وَشَمَاتَةِ الْأَعْدَاءِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আশ্রয় চাই কঠিন বিপদ, দুর্ভাগ্যের নাগাল, মন্দ ফয়সালা এবং শত্রুদের উপহাস থেকে।',
    en: 'O Allah! I seek refuge in You against difficulties, calamities, troubles, oppression and the ridicule of enemies.',
  );

  static const _s7d25 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ مُقَلِّبَ الْقُلُوبِ، ثَبِّتْ قَلْبِي عَلَى دِينِكَ. اللَّهُمَّ مُصَرِّفَ الْقُلُوبِ وَالْأَبْصَارِ، صَرِّفْ قُلُوبَنَا عَلَى طَاعَتِكَ',
    bn: 'হে আল্লাহ, হে অন্তরসমূহের পরিবর্তনকারী, আমার অন্তরকে আপনার দ্বীনের ওপর দৃঢ় রাখুন। হে আল্লাহ, হে অন্তর ও দৃষ্টির পরিচালক, আমাদের অন্তরগুলোকে আপনার আনুগত্যের দিকে ফিরিয়ে দিন।',
    en: 'O Allah, Controller of hearts, keep my heart firm upon Your religion. O Allah, Director of hearts and sight, direct our hearts toward obedience to You.',
  );

  static const _s7d26 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَحْسِنْ عَاقِبَتَنَا فِي الْأُمُورِ كُلِّهَا، وَأَجِرْنَا مِنْ خِزْيِ الدُّنْيَا وَعَذَابِ الْآخِرَةِ',
    bn: 'হে আল্লাহ, আমাদের সব কাজের পরিণাম উত্তম করে দিন এবং আমাদেরকে দুনিয়ার লাঞ্ছনা ও আখিরাতের আযাব থেকে রক্ষা করুন।',
    en: 'O Allah! Grant us the best of outcomes in all our affairs, and save us from disgrace in this world and from punishment in the Hereafter',
  );

  static const _s7d27 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اقْسِمْ لَنَا مِنْ خَشْيَتِكَ مَا تَحُولُ بِهِ بَيْنَنَا وَبَيْنَ مَعْصِيَتِكَ، وَمِنْ طَاعَتِكَ مَا تُبَلِّغُنَا بِهِ جَنَّتَكَ، وَمِنَ الْيَقِينِ مَا تُهَوِّنُ بِهِ عَلَيْنَا مَصَائِبَ الدُّنْيَا، وَمَتِّعْنَا بِأَسْمَاعِنَا وَأَبْصَارِنَا وَقُوَّتِنَا مَا أَحْيَيْتَنَا، وَاجْعَلْهَا الْوَارِثَ مِنَّا، وَاجْعَلْ ثَأْرَنَا عَلَى مَنْ ظَلَمَنَا، وَانْصُرْنَا عَلَى مَنْ عَادَانَا، وَلَا تَجْعَلِ الدُّنْيَا أَكْبَرَ هَمِّنَا وَلَا مَبْلَغَ عِلْمِنَا، وَلَا تَجْعَلْ مُصِيبَتَنَا فِي دِينِنَا، وَلَا تُسَلِّطْ عَلَيْنَا بِذُنُوبِنَا مَنْ لَا يَخَافُكَ وَلَا يَرْحَمُنَا',
    bn: 'হে আল্লাহ, আমাদের এমন পরিমাণ আপনার ভয় দান করুন যা আমাদের ও আপনার অবাধ্যতার মাঝে অন্তরায় হবে; এমন আনুগত্য দিন যা আমাদের আপনার জান্নাতে পৌঁছাবে; এবং এমন দৃঢ় বিশ্বাস দিন যা দিয়ে দুনিয়ার বিপদগুলো আমাদের জন্য সহজ করে দেবেন। আমরা যতদিন বেঁচে থাকি, আমাদের শ্রবণ, দৃষ্টি ও শক্তি দিয়ে আমাদের উপকৃত রাখুন এবং এগুলোকে আমাদের উত্তরাধিকারী (শেষ পর্যন্ত অবশিষ্ট) করুন। যে আমাদের ওপর জুলুম করেছে তার ওপর আমাদের ন্যায্য প্রতিশোধের অধিকার দিন এবং যে আমাদের সঙ্গে শত্রুতা করেছে তার বিরুদ্ধে আমাদের সাহায্য করুন। দুনিয়াকে আমাদের সবচেয়ে বড় চিন্তা ও জ্ঞানের শেষ সীমা বানাবেন না, আমাদের দ্বীনের ব্যাপারে আমাদের কোনো বিপদ দেবেন না এবং আমাদের গুনাহের কারণে এমন কাউকে আমাদের ওপর কর্তৃত্ব দেবেন না যে আপনাকে ভয় করে না এবং আমাদের প্রতি দয়া করে না।',
    en: 'O Allah! Grant us such fear of You as will come between us and acts of disobedience to You; such obedience to You as will bring us to Your Garden; and such certainty that the calamities of this world will be made easy for us by You. Let us enjoy our hearing, our sight and our faculties as long as You grant us life, and let it be the last to be taken away from us. Avenge us from those who have wronged us and help us against our enemies. Let no calamity befall our religion; let not worldly affairs be our greatest care or all about which we know; and Let not those who have no fear of You and who do not show mercy toward us rule over us.',
  );

  static const _s7d28 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مُوجِبَاتِ رَحْمَتِكَ، وَعَزَائِمَ مَغْفِرَتِكَ، وَالْغَنِيمَةَ مِنْ كُلِّ بِرٍّ، وَالسَّلَامَةَ مِنْ كُلِّ شَرٍّ، وَالْفَوْزَ بِالْجَنَّةِ، وَالنَّجَاةَ مِنَ النَّارِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই আপনার রহমত লাভের উপায়সমূহ, আপনার ক্ষমার দৃঢ় নিশ্চয়তা, প্রতিটি নেক কাজ থেকে প্রাপ্তি, সব অনিষ্ট থেকে নিরাপত্তা, জান্নাতে সফলতা এবং জাহান্নাম থেকে মুক্তি।',
    en: 'O Allah! I ask You to bestow Your Mercy on me, to Forgive me, to Protect me from every sin, to give me a share of every good, and to Grant me the attainment of the Garden and salvation from the Fire.',
  );

  static const _s7d29 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ لَا تَدَعْ لَنَا ذَنْبًا إِلَّا غَفَرْتَهُ، وَلَا عَيْبًا إِلَّا سَتَرْتَهُ، وَلَا هَمًّا إِلَّا فَرَّجْتَهُ، وَلَا دَيْنًا إِلَّا قَضَيْتَهُ، وَلَا حَاجَةً مِنْ حَوَائِجِ الدُّنْيَا وَالْآخِرَةِ هِيَ لَكَ رِضًا وَلَنَا صَلَاحٌ إِلَّا قَضَيْتَهَا يَا أَرْحَمَ الرَّاحِمِينَ',
    bn: 'হে আল্লাহ, আমাদের কোনো গুনাহ ক্ষমা না করে ছাড়বেন না, কোনো দোষ গোপন না করে ছাড়বেন না, কোনো দুশ্চিন্তা দূর না করে ছাড়বেন না, কোনো ঋণ পরিশোধ না করে ছাড়বেন না এবং দুনিয়া ও আখিরাতের এমন কোনো প্রয়োজন অপূর্ণ রাখবেন না যাতে আপনার সন্তুষ্টি আছে এবং আমাদের কল্যাণ আছে। হে পরম দয়ালু।',
    en: 'O Allah, leave no sin of ours unforgiven, no fault unconcealed, no worry unrelieved, no debt unpaid, and no beneficial need of this world or the Hereafter unfulfilled. O Most Merciful, have mercy on us.',
  );

  static const _s7d30 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ رَحْمَةً مِنْ عِنْدِكَ تَهْدِي بِهَا قَلْبِي، وَتَجْمَعُ بِهَا أَمْرِي، وَتَلُمُّ بِهَا شَعَثِي، وَتَحْفَظُ بِهَا غَائِبِي، وَتَرْفَعُ بِهَا شَاهِدِي، وَتُبَيِّضُ بِهَا وَجْهِي، وَتُزَكِّي بِهَا عَمَلِي، وَتُلْهِمُنِي بِهَا رُشْدِي، وَتَرُدُّ بِهَا الْفِتَنَ عَنِّي، وَتَعْصِمُنِي بِهَا مِنْ كُلِّ سُوءٍ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আপনার পক্ষ থেকে এমন রহমত চাই যার মাধ্যমে আপনি আমার অন্তরকে হিদায়াত দেবেন, আমার কাজগুলো গুছিয়ে দেবেন, আমার বিক্ষিপ্ততা দূর করবেন, আমার অনুপস্থিত বিষয়গুলো হেফাজত করবেন, আমার প্রকাশ্য অবস্থাকে উন্নত করবেন, আমার চেহারা উজ্জ্বল করবেন, আমার আমল পরিশুদ্ধ করবেন, আমাকে সঠিক পথের বুঝ দেবেন, আমার থেকে ফিতনা দূরে সরিয়ে দেবেন এবং সব মন্দ থেকে আমাকে রক্ষা করবেন।',
    en: 'O Allah! I ask for mercy from You by which You will guide my heart, settle my affairs, remove my worries, protect me from what is unseen to me, make my face radiant, purify my deeds, inspire me with wisdom, avert calamities from me, and protect me from every evil',
  );

  static const _s7d31 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْفَوْزَ يَوْمَ الْقَضَاءِ، وَعَيْشَ السُّعَدَاءِ، وَمَنْزِلَ الشُّهَدَاءِ، وَمُرَافَقَةَ الْأَنْبِيَاءِ، وَالنَّصْرَ عَلَى الْأَعْدَاءِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই ফয়সালার দিনে সফলতা, সৌভাগ্যবানদের জীবন, শহীদদের মর্যাদা, নবীদের সঙ্গ এবং শত্রুদের বিরুদ্ধে বিজয়।',
    en: 'O Allah! I ask You for success on the day of Judgement, and a life of happiness, and the rank of martyrs, the companionship of the prophets, and victory over the enemies',
  );

  static const _s7d32 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ صِحَّةً فِي إِيمَانٍ، وَإِيمَانًا فِي حُسْنِ خُلُقٍ، وَنَجَاحًا يَتْبَعُهُ فَلَاحٌ، وَرَحْمَةً مِنْكَ، وَعَافِيَةً وَمَغْفِرَةً وَرِضْوَانًا',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই ঈমানের সুস্থতা (সঠিকতা), উত্তম চরিত্রের সঙ্গে ঈমান, এমন সফলতা যার পর চূড়ান্ত কামিয়াবি আসে, আপনার পক্ষ থেকে রহমত, নিরাপত্তা, ক্ষমা ও সন্তুষ্টি।',
    en: 'O Allah! I ask You for correctness of belief; for a faith which leads to good conduct; for a success which results in eternal felicity, for mercy, health and forgiveness from You, and for your pleasure',
  );

  static const _s7d33 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الصِّحَّةَ وَالْعِفَّةَ، وَحُسْنَ الْخُلُقِ، وَالرِّضَا بِالْقَدَرِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই সুস্থতা, চারিত্রিক পবিত্রতা, উত্তম চরিত্র এবং তাকদিরের প্রতি সন্তুষ্টি।',
    en: 'O Allah! I ask You for health, for integrity, for good character, and that I may be pleased with my portion',
  );

  static const _s7d34 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ كُلِّ دَابَّةٍ أَنْتَ آخِذٌ بِنَاصِيَتِهَا، إِنَّ رَبِّي عَلَى صِرَاطٍ مُسْتَقِيمٍ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আমার নফসের অনিষ্ট থেকে এবং এমন প্রতিটি প্রাণীর অনিষ্ট থেকে আশ্রয় চাই যার কপালের চুল আপনার হাতে ধরা। নিশ্চয়ই আমার রব সরল পথের ওপর আছেন।',
    en: 'O Allah, I seek refuge in You from the evil of my own soul and from the evil of every creature whose forelock You hold. Indeed, my Lord is upon a straight path.',
  );

  static const _s7d35 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنَّكَ تَسْمَعُ كَلَامِي، وَتَرَى مَكَانِي، وَتَعْلَمُ سِرِّي وَعَلَانِيَتِي، وَلَا يَخْفَى عَلَيْكَ شَيْءٌ مِنْ أَمْرِي، وَأَنَا الْبَائِسُ الْفَقِيرُ، الْمُسْتَغِيثُ الْمُسْتَجِيرُ، وَالْوَجِلُ الْمُشْفِقُ، الْمُقِرُّ الْمُعْتَرِفُ إِلَيْكَ بِذَنْبِهِ، أَسْأَلُكَ مَسْأَلَةَ الْمِسْكِينِ، وَأَدْعُوكَ دُعَاءَ الْخَائِفِ الضَّرِيرِ، دُعَاءَ مَنْ خَضَعَتْ لَكَ رَقَبَتُهُ، وَذَلَّ لَكَ جَسَدُهُ، وَرَغِمَ لَكَ أَنْفُهُ',
    bn: 'হে আল্লাহ, আপনি আমার কথা শোনেন, আমার অবস্থান দেখেন এবং আমার গোপন ও প্রকাশ্য সব জানেন; আমার কোনো বিষয়ই আপনার কাছে গোপন নয়। আমি দুর্দশাগ্রস্ত অভাবী, সাহায্যপ্রার্থী ও আশ্রয়প্রার্থী, ভীত ও শঙ্কিত, নিজের গুনাহ স্বীকারকারী। আমি আপনার কাছে মিসকিনের মতো চাই, আপনাকে ডাকি ভীত ও বিপদগ্রস্ত ব্যক্তির মতো; এমন ব্যক্তির দোয়া যার ঘাড় আপনার সামনে নত হয়েছে, যার শরীর আপনার সামনে হীন হয়েছে এবং যার নাক আপনার সামনে ধুলায় মিশেছে।',
    en: 'O Allah, You hear my words, see my situation, and know what I conceal and what I disclose. Nothing of my affairs is hidden from You. I am the distressed and needy one, seeking help and protection, fearful and apprehensive, acknowledging and confessing my sin to You. I ask You as a destitute person asks, and I call upon You as one who is fearful and afflicted: the supplication of one whose neck has submitted to You, whose body has humbled itself before You, and whose face has been lowered before You.',
  );

  static const _s7d36 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ صِحَّةً فِي إِيمَانِي، وَحُسْنًا فِي خُلُقِي، وَمَغْفِرَةً لِذُنُوبِي، وَرِضْوَانًا مِنْكَ فِي الْآخِرَةِ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে চাই আমার ঈমানের সুস্থতা, আমার চরিত্রের সৌন্দর্য, আমার গুনাহের ক্ষমা এবং আখিরাতে আপনার পক্ষ থেকে সন্তুষ্টি।',
    en: 'O Allah! Grant me soundness of belief, goodness of character, forgiveness of my sins, and Your eternal pleasure in the Hereafter',
  );

  static const _s7d37 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِهِ وَصَحْبِهِ أَجْمَعِينَ',
    bn: 'হে আল্লাহ, আমাদের নেতা মুহাম্মাদ (সাল্লাল্লাহু আলাইহি ওয়া সাল্লাম) এবং তাঁর সকল পরিবার-পরিজন ও সাহাবীদের ওপর রহমত, শান্তি ও বরকত বর্ষণ করুন।',
    en: 'O Allah, send Your blessings, peace, and grace upon our master Muhammad and upon all his family and Companions.',
  );

  // ───────────── ধাপ ৮: জমজমের পানি পান ─────────────

  static const _s8d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا وَاسِعًا، وَشِفَاءً مِنْ كُلِّ دَاءٍ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে উপকারী জ্ঞান, প্রশস্ত রিজিক এবং সব রোগ থেকে আরোগ্য প্রার্থনা করছি।',
    en: 'O Allah, I ask You for beneficial knowledge, abundant provision, and healing from every illness.',
  );

  // ───────────── ধাপ ৯: সাঈর ৭ চক্কর — রাউন্ড ১ ─────────────
  // ফাইল: রাউন্ড ১ = sec152–sec165 (১৪টি)। ১৪ নম্বর দোয়া ৩ নম্বরের হুবহু একই।

  static const _s9r1d1 = UmrahAudioMeaning(
    arabic: 'رَبِّ اغْفِرْ وَارْحَمْ، وَأَنْتَ الْأَعَزُّ الْأَكْرَمُ',
    bn: 'হে আমার রব, আমাকে ক্ষমা করুন ও আমার প্রতি দয়া করুন। নিশ্চয়ই আপনি পরম পরাক্রমশালী ও মহা সম্মানিত।',
    en: 'O my Lord! Forgive (me) and have mercy (on me)! Indeed, You are Most Mighty and Most Honorable',
  );

  static const _s9r1d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا، وَسُبْحَانَ اللَّهِ بُكْرَةً وَأَصِيلًا، وَمِنَ اللَّيْلِ فَاسْجُدْ لَهُ وَسَبِّحْهُ لَيْلًا طَوِيلًا',
    bn: 'আল্লাহ অতি মহান, অত্যন্ত মহান; আল্লাহর জন্য অজস্র প্রশংসা; সকাল-সন্ধ্যা আল্লাহর পবিত্রতা ঘোষণা করছি। রাতের একাংশে তাঁকে সিজদা করুন এবং রাতের দীর্ঘ সময় তাঁর তাসবিহ পাঠ করুন।',
    en: 'Allah is the Greatest, immensely; abundant praise belongs to Allah; and glory be to Allah morning and evening. Prostrate to Him during part of the night and glorify Him through a long part of the night.',
  );

  static const _s9r1d3 = UmrahAudioMeaning(
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ، أَنْجَزَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ',
    bn: 'আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক। তিনি তাঁর প্রতিশ্রুতি পূর্ণ করেছেন, তাঁর বান্দাকে সাহায্য করেছেন এবং একাই (শত্রু) দলগুলোকে পরাজিত করেছেন।',
    en: 'There is no deity except Allah alone. He fulfilled His promise, granted victory to His servant, and defeated the confederates by Himself.',
  );

  static const _s9r1d4 = UmrahAudioMeaning(
    arabic: 'لَا شَيْءَ قَبْلَهُ وَلَا بَعْدَهُ، يُحْيِي وَيُمِيتُ، وَهُوَ حَيٌّ لَا يَمُوتُ وَلَا يَفُوتُ أَبَدًا، بِيَدِهِ الْخَيْرُ وَإِلَيْهِ الْمَصِيرُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    bn: 'তাঁর আগে কিছু নেই, তাঁর পরেও কিছু নেই। তিনি জীবন দেন ও মৃত্যু ঘটান, তিনি চিরঞ্জীব, কখনো মরবেন না এবং কখনো হারিয়ে যাবেন না। সব কল্যাণ তাঁরই হাতে, তাঁর কাছেই (সবার) ফিরে যাওয়া, আর তিনি সব কিছুর ওপর ক্ষমতাবান।',
    en: 'Nothing is before Him or after Him. He gives life and causes death, and He is the Ever-Living who never dies or passes away. All good is in His hand, to Him is the final return, and He has power over all things.',
  );

  static const _s9r1d5 = UmrahAudioMeaning(
    arabic: 'رَبِّ اغْفِرْ وَارْحَمْ وَاعْفُ وَتَكَرَّمْ، وَتَجَاوَزْ عَمَّا تَعْلَمُ، إِنَّكَ تَعْلَمُ مَا لَا نَعْلَمُ، إِنَّكَ أَنْتَ اللَّهُ الْأَعَزُّ الْأَكْرَمُ',
    bn: 'হে আমার রব, ক্ষমা করুন, দয়া করুন, মার্জনা করুন ও অনুগ্রহ করুন; আপনি যা জানেন (আমাদের সেই ত্রুটি) উপেক্ষা করুন। নিশ্চয়ই আপনি তা জানেন যা আমরা জানি না। নিশ্চয়ই আপনিই আল্লাহ, পরম পরাক্রমশালী, মহা সম্মানিত।',
    en: 'O Lord! Forgive and have mercy and pardon and be gracious and excuse what You know, surely You know what we do not know, verily You are Allah, the All-mighty, the most Generous.',
  );

  static const _s9r1d6 = UmrahAudioMeaning(
    arabic: 'رَبِّ نَجِّنَا مِنَ النَّارِ سَالِمِينَ غَانِمِينَ فَرِحِينَ مُسْتَبْشِرِينَ مَعَ عِبَادِكَ الصَّالِحِينَ مَعَ الَّذِينَ أَنْعَمَ اللَّهُ عَلَيْهِمْ مِنَ النَّبِيِّينَ وَالصِّدِّيقِينَ وَالشُّهَدَاءِ وَالصَّالِحِينَ وَحَسُنَ أُولَئِكَ رَفِيقًا ذَلِكَ الْفَضْلُ مِنَ اللَّهِ وَكَفَى بِاللَّهِ عَلِيمًا',
    bn: 'হে আমার রব, আমাদের জাহান্নাম থেকে রক্ষা করুন—নিরাপদ, সফল, আনন্দিত ও সুসংবাদপ্রাপ্ত অবস্থায়—আপনার নেক বান্দাদের সঙ্গে, তাদের সঙ্গে যাদের ওপর আল্লাহ অনুগ্রহ করেছেন: নবী, সিদ্দীক, শহীদ ও সৎকর্মশীলগণ। আর এরা কতই না উত্তম সঙ্গী! এটি আল্লাহর অনুগ্রহ, আর সর্বজ্ঞ হিসেবে আল্লাহই যথেষ্ট।',
    en: 'O Lord! Save us from Fire, and make us safe, successful, happy, rejoicing with Your righteous servants, with those who are blessed by You – the Prophets, the truthful, the martyrs, and the righteous and what good companions are those. That is the bounty of Allah, and it is enough that Allah is All-knowing.',
  );

  static const _s9r1d7 = UmrahAudioMeaning(
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ حَقًّا حَقًّا، لَا إِلَهَ إِلَّا اللَّهُ، وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ',
    bn: 'আল্লাহ ছাড়া কোনো ইলাহ নেই—সত্যিই, সত্যিই। আল্লাহ ছাড়া কোনো ইলাহ নেই, আমরা একমাত্র তাঁরই ইবাদত করি, তাঁর জন্য দ্বীনকে একনিষ্ঠ করে, যদিও কাফিররা তা অপছন্দ করে।',
    en: 'There is no god save Allah, truly right. There is no god save Allah and only Him we do worship; we make our religion sincerely His, though the unbelievers may be averse.',
  );

  static const _s9r1d8 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي عَائِذٌ بِكَ مِنْ شَرِّ مَا أَعْطَيْتَنَا، وَمِنْ شَرِّ مَا مَنَعْتَنَا',
    bn: 'হে আল্লাহ, আপনি আমাদের যা দিয়েছেন তার অনিষ্ট থেকে এবং যা থেকে আমাদের বিরত রেখেছেন তার অনিষ্ট থেকে আমি আপনার আশ্রয় চাই।',
    en: 'O Allah! I take refuge in You from the evil of what You have bestowed on us, and the evil of what You have prohibited for us.',
  );

  static const _s9r1d9 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ تَوَفَّنَا مُسْلِمِينَ، وَأَلْحِقْنَا بِالصَّالِحِينَ، غَيْرَ خَزَايَا وَلَا مَفْتُونِينَ',
    bn: 'হে আল্লাহ, আমাদের মুসলিম অবস্থায় মৃত্যু দিন এবং নেককারদের সঙ্গে মিলিয়ে দিন—লাঞ্ছিত ও ফিতনায় পতিত না করে।',
    en: 'O Allah! Make us die Muslims, and make us join the righteous, neither disgraced nor tempted.',
  );

  static const _s9r1d10 = UmrahAudioMeaning(
    arabic: 'رَبِّ يَسِّرْ وَلَا تُعَسِّرْ، رَبِّ أَتْمِمْ لَنَا بِالْخَيْرِ',
    bn: 'হে আমার রব, আমাদের কাজ সহজ করে দিন, কঠিন করবেন না। হে আমার রব, কল্যাণের সঙ্গে আমাদের কাজ সম্পন্ন করুন।',
    en: 'O Lord! Make our affairs easy not difficult. O Lord! End our affairs well.',
  );

  static const _s9r1d11 = UmrahAudioMeaning(
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ حَقًّا حَقًّا، لَا إِلَهَ إِلَّا اللَّهُ، وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ',
    bn: 'আল্লাহ ছাড়া কোনো ইলাহ নেই—সত্যিই, সত্যিই। আল্লাহ ছাড়া কোনো ইলাহ নেই, আমরা একমাত্র তাঁরই ইবাদত করি, তাঁর জন্য দ্বীনকে একনিষ্ঠ করে, যদিও কাফিররা তা অপছন্দ করে।',
    en: 'There is truly no deity except Allah. There is no deity except Allah, and we worship none but Him, sincerely devoting religion to Him, even though the disbelievers may dislike it.',
  );

  static const _s9r1d12 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ',
    bn: 'আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আর সব প্রশংসা আল্লাহরই।',
    en: 'Allah is the Greatest; Allah is the Greatest; Allah is the Greatest, and all praise belongs to Allah.',
  );

  static const _s9r1d13 = UmrahAudioMeaning(
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، يُحْيِي وَيُمِيتُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    bn: 'আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই, প্রশংসাও তাঁরই। তিনি জীবন দেন ও মৃত্যু ঘটান, আর তিনি সব কিছুর ওপর ক্ষমতাবান।',
    en: 'There is no deity except Allah alone, with no partner. Sovereignty and praise belong to Him. He gives life and causes death, and He has power over all things.',
  );

  static const _s9r1d14 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ২ (sec167–177, ১১টি) ─────────────
  // ৮ = রাউন্ড ১-এর ১ নম্বর, ৯ = রাউন্ড ১-এর ১২, ১০ = রাউন্ড ১-এর ১৩, ১১ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r2d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ، لَا إِلَهَ إِلَّا اللَّهُ الْوَاحِدُ الْأَحَدُ الْفَرْدُ الصَّمَدُ الَّذِي لَمْ يَتَّخِذْ صَاحِبَةً وَلَا وَلَدًا وَلَمْ يَكُنْ لَهُ شَرِيكٌ فِي الْمُلْكِ وَلَمْ يَكُنْ لَهُ وَلِيٌّ مِنَ الذُّلِّ وَكَبِّرْهُ تَكْبِيرًا',
    bn: 'আল্লাহ অতি মহান, আল্লাহ অতি মহান, আল্লাহ অতি মহান, আর সব প্রশংসা তাঁরই। আল্লাহ ছাড়া কোনো ইলাহ নেই; তিনি এক, অদ্বিতীয়, একক, অমুখাপেক্ষী—যিনি কোনো স্ত্রী বা সন্তান গ্রহণ করেননি, রাজত্বে যাঁর কোনো অংশীদার নেই এবং দুর্বলতার কারণে যাঁর কোনো অভিভাবকের প্রয়োজন নেই। আর আমরা তাঁর মহত্ত্ব যথাযথভাবে ঘোষণা করছি।',
    en: 'Allah is Great, Allah is Great, Allah is Great and praise belongs to Him, There is no god save Allah, the One, the Unique, the Everlasting, He Who has taken no consort, and has no Children, He Who has no partner in His kingdom, nor has He a master out of weakness, And we glorify Him greatly.',
  );

  static const _s9r2d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنَّكَ قُلْتَ فِي كِتَابِكَ الْمُنْزَلِ ادْعُونِي أَسْتَجِبْ لَكُمْ دَعَوْنَاكَ رَبَّنَا فَاغْفِرْ لَنَا كَمَا أَمَرْتَنَا إِنَّكَ لَا تُخْلِفُ الْمِيعَادَ',
    bn: 'হে আল্লাহ, আপনি আপনার নাযিলকৃত কিতাবে বলেছেন: “আমাকে ডাকো, আমি তোমাদের ডাকে সাড়া দেব।” হে আমাদের রব, আপনার আদেশ অনুযায়ী আমরা আপনাকে ডেকেছি, তাই আমাদের ক্ষমা করুন। নিশ্চয়ই আপনি প্রতিশ্রুতি ভঙ্গ করেন না।',
    en: 'O Allah! You have said in Your revealed Book “Call unto Me, and I will grant your request.” O Lord! We have called unto You, as You have ordered us; so forgive us, Truly You never do change Your word.',
  );

  static const _s9r2d3 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا إِنَّنَا سَمِعْنَا مُنَادِيًا يُنَادِي لِلْإِيمَانِ أَنْ آمِنُوا بِرَبِّكُمْ فَآمَنَّا رَبَّنَا فَاغْفِرْ لَنَا ذُنُوبَنَا وَكَفِّرْ عَنَّا سَيِّئَاتِنَا وَتَوَفَّنَا مَعَ الْأَبْرَارِ',
    bn: 'হে আমাদের রব, আমরা এক আহ্বানকারীকে ঈমানের দিকে ডাকতে শুনেছি: “তোমাদের রবের প্রতি ঈমান আনো।” তাই আমরা ঈমান এনেছি। হে আমাদের রব, আমাদের গুনাহ ক্ষমা করুন, আমাদের মন্দ কাজগুলো মুছে দিন এবং নেককারদের সঙ্গে আমাদের মৃত্যু দিন।',
    en: 'O Lord! We have heard a caller calling to faith: “Have faith in your Lord.” We have faith; so Lord, forgive us our sins, and acquit us of our evil deeds, and take us to You with the righteous.',
  );

  static const _s9r2d4 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا وَآتِنَا مَا وَعَدْتَنَا عَلَى رُسُلِكَ وَلَا تُخْزِنَا يَوْمَ الْقِيَامَةِ إِنَّكَ لَا تُخْلِفُ الْمِيعَادَ',
    bn: 'হে আমাদের রব, আপনার রাসূলদের মাধ্যমে আমাদের যা দেওয়ার প্রতিশ্রুতি দিয়েছেন তা আমাদের দিন এবং কিয়ামতের দিন আমাদের লাঞ্ছিত করবেন না। নিশ্চয়ই আপনি প্রতিশ্রুতি ভঙ্গ করেন না।',
    en: 'O Lord! Give us what You promised us through Your Prophets, Do not disgrace us on the Day of Judgment, Surely You never do change Your word.',
  );

  static const _s9r2d5 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا عَلَيْكَ تَوَكَّلْنَا وَإِلَيْكَ أَنَبْنَا وَإِلَيْكَ الْمَصِيرُ',
    bn: 'হে আমাদের রব, আমরা আপনার ওপরই ভরসা করেছি, আপনার দিকেই ফিরে এসেছি, আর আপনার কাছেই (সবার) ফিরে যাওয়া।',
    en: 'O Lord! We trust You, and we turn to You, and to You is the final return of all.',
  );

  static const _s9r2d6 = UmrahAudioMeaning(
    arabic: 'رَبَّنَا اغْفِرْ لَنَا وَلِإِخْوَانِنَا الَّذِينَ سَبَقُونَا بِالْإِيمَانِ وَلَا تَجْعَلْ فِي قُلُوبِنَا غِلًّا لِلَّذِينَ آمَنُوا رَبَّنَا إِنَّكَ رَءُوفٌ رَحِيمٌ',
    bn: 'হে আমাদের রব, আমাদের এবং আমাদের সেই ভাইদের ক্ষমা করুন যারা ঈমানের সাথে আমাদের আগে চলে গেছেন, আর ঈমানদারদের প্রতি আমাদের অন্তরে কোনো বিদ্বেষ রাখবেন না। হে আমাদের রব, নিশ্চয়ই আপনি পরম স্নেহশীল, পরম দয়ালু।',
    en: 'O Lord! Forgive us and our brethren who preceded us in faith, and let our hearts hold no grudge against those who have belief, Surely, You are the Kind, the Compassionate.',
  );

  static const _s9r2d7 = UmrahAudioMeaning(
    arabic: 'رَبِّ اغْفِرْ وَارْحَمْ وَاعْفُ وَتَكَرَّمْ وَتَجَاوَزْ عَمَّا تَعْلَمُ، إِنَّكَ تَعْلَمُ مَا لَا نَعْلَمُ إِنَّكَ أَنْتَ اللَّهُ الْأَعَزُّ الْأَكْرَمُ، إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ فَمَنْ حَجَّ الْبَيْتَ أَوِ اعْتَمَرَ فَلَا جُنَاحَ عَلَيْهِ أَنْ يَطَّوَّفَ بِهِمَا وَمَنْ تَطَوَّعَ خَيْرًا فَإِنَّ اللَّهَ شَاكِرٌ عَلِيمٌ',
    bn: 'হে আমার রব, ক্ষমা করুন, দয়া করুন, মার্জনা করুন ও অনুগ্রহ করুন; আপনি যা জানেন (আমাদের সেই ত্রুটি) উপেক্ষা করুন। নিশ্চয়ই আপনি তা জানেন যা আমরা জানি না। নিশ্চয়ই আপনিই আল্লাহ, পরম পরাক্রমশালী, মহা সম্মানিত। নিশ্চয়ই সাফা ও মারওয়া আল্লাহর নিদর্শনসমূহের অন্তর্ভুক্ত। তাই যে কেউ হজ বা উমরা করে, এ দুটির তাওয়াফ (সাঈ) করলে তার কোনো গুনাহ নেই। আর যে স্বেচ্ছায় কোনো ভালো কাজ করে, নিশ্চয়ই আল্লাহ গুণগ্রাহী, সর্বজ্ঞ।',
    en: 'O Lord! Forgive and have mercy and pardon and be gracious and excuse what You know, surely You know what we do not know, verily You are Allah, the All-mighty, the most Generous. Surely, Safa and Marwah are amongst the rituals of Allah; so he who makes pilgrimage to the House or visits it, there is no sin to circumambulate them. And if anyone obeys his own impulse to good deeds, surely Allah is grateful and All-knowing.',
  );

  static const _s9r2d8 = _s9r1d1;
  static const _s9r2d9 = _s9r1d12;
  static const _s9r2d10 = _s9r1d13;
  static const _s9r2d11 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ৩ (sec179–189, ১১টি) ─────────────
  // ১ = রাউন্ড ১-এর ১, ৪ = রাউন্ড ১-এর ৫, ৯ = রাউন্ড ১-এর ১২, ১০ = রাউন্ড ১-এর ১৩, ১১ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r3d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ، رَبَّنَا أَتْمِمْ لَنَا نُورَنَا وَاغْفِرْ لَنَا إِنَّكَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    bn: 'আল্লাহ অতি মহান, আল্লাহ অতি মহান, আর সব প্রশংসা আল্লাহরই। হে আমাদের রব, আমাদের জন্য আমাদের নূর পূর্ণ করে দিন এবং আমাদের ক্ষমা করুন। নিশ্চয়ই আপনি সব কিছুর ওপর ক্ষমতাবান।',
    en: 'Allah is great, Allah is great, and praise belongs to Allah; O Lord! Make our light perfect for us, and forgive us, truly You have power over all things.',
  );

  static const _s9r3d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْخَيْرَ كُلَّهُ عَاجِلَهُ وَآجِلَهُ وَأَسْتَغْفِرُكَ لِذَنْبِي وَأَسْأَلُكَ رَحْمَتَكَ يَا أَرْحَمَ الرَّاحِمِينَ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে সব কল্যাণ চাই—দ্রুত আসা ও পরে আসা সবই। আমি আমার গুনাহের জন্য আপনার কাছে ক্ষমা চাই এবং আপনার রহমত চাই, হে সর্বশ্রেষ্ঠ দয়ালু।',
    en: 'O Allah! I ask You all that is good, present and future good, and I ask You to forgive me my sins, and I ask You Your mercy, O You most Merciful.',
  );

  static const _s9r3d5 = UmrahAudioMeaning(
    arabic: 'رَبِّ زِدْنِي عِلْمًا، وَلَا تُزِغْ قَلْبِي بَعْدَ إِذْ هَدَيْتَنِي، وَهَبْ لِي مِنْ لَدُنْكَ رَحْمَةً، إِنَّكَ أَنْتَ الْوَهَّابُ',
    bn: 'হে আমার রব, আমার জ্ঞান বাড়িয়ে দিন। আপনি আমাকে হিদায়াত দেওয়ার পর আমার অন্তরকে বক্র করবেন না, আর আপনার পক্ষ থেকে আমাকে রহমত দান করুন। নিশ্চয়ই আপনি মহাদাতা।',
    en: 'My Lord, increase me in knowledge. Do not let my heart deviate after You have guided me, and grant me mercy from Yourself. Indeed, You are the Bestower.',
  );

  static const _s9r3d6 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ عَافِنِي فِي سَمْعِي وَبَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ، سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    bn: 'হে আল্লাহ, আমার শ্রবণশক্তি ও দৃষ্টিশক্তিতে আমাকে নিরাপদে রাখুন; আপনি ছাড়া কোনো ইলাহ নেই। হে আল্লাহ, আমি কবরের আযাব থেকে আপনার আশ্রয় চাই; আপনি ছাড়া কোনো ইলাহ নেই। আপনি পবিত্র; নিশ্চয়ই আমি জালিমদের অন্তর্ভুক্ত ছিলাম।',
    en: 'O Allah, preserve my hearing and my sight; there is no deity except You. O Allah, I seek refuge in You from the punishment of the grave; there is no deity except You. Glory be to You; indeed, I have been among the wrongdoers.',
  );

  static const _s9r3d7 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ',
    bn: 'হে আল্লাহ, আমি কুফর ও দারিদ্র্য থেকে আপনার আশ্রয় চাই।',
    en: 'O Allah! I take refuge in You from disbelief and poverty.',
  );

  static const _s9r3d8 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِرِضَاكَ مِنْ سَخَطِكَ، وَبِمُعَافَاتِكَ مِنْ عُقُوبَتِكَ، وَأَعُوذُ بِكَ مِنْكَ، لَا أُحْصِي ثَنَاءً عَلَيْكَ، أَنْتَ كَمَا أَثْنَيْتَ عَلَى نَفْسِكَ، فَلَكَ الْحَمْدُ حَتَّى تَرْضَى',
    bn: 'হে আল্লাহ, আমি আপনার সন্তুষ্টির মাধ্যমে আপনার অসন্তোষ থেকে, আপনার ক্ষমার মাধ্যমে আপনার শাস্তি থেকে আশ্রয় চাই, আর আপনার কাছ থেকে আপনারই কাছে আশ্রয় চাই। আমি আপনার প্রশংসা পুরোপুরি গুনে শেষ করতে পারি না; আপনি তেমনই, যেমন আপনি নিজের প্রশংসা করেছেন। তাই সব প্রশংসা আপনারই, যতক্ষণ না আপনি সন্তুষ্ট হন।',
    en: 'O Allah, I seek refuge in Your pleasure from Your anger, in Your pardon from Your punishment, and in You from You. I cannot praise You sufficiently; You are as You have praised Yourself. All praise is Yours until You are pleased.',
  );

  static const _s9r3d1 = _s9r1d1;
  static const _s9r3d4 = _s9r1d5;
  static const _s9r3d9 = _s9r1d12;
  static const _s9r3d10 = _s9r1d13;
  static const _s9r3d11 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ৪ (sec191–201, ১১টি) ─────────────
  // ৭ = রাউন্ড ১-এর ৫, ৮ = রাউন্ড ১-এর ১, ৯ = রাউন্ড ১-এর ১২, ১০ = রাউন্ড ১-এর ১৩, ১১ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r4d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ. اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ خَيْرِ مَا تَعْلَمُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا تَعْلَمُ، وَأَسْتَغْفِرُكَ لِكُلِّ مَا تَعْلَمُ؛ إِنَّكَ أَنْتَ عَلَّامُ الْغُيُوبِ. لَا إِلَهَ إِلَّا اللَّهُ الْمَلِكُ الْحَقُّ الْمُبِينُ، مُحَمَّدٌ رَسُولُ اللَّهِ صَادِقُ الْوَعْدِ الْأَمِينُ',
    bn: 'আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আর সব প্রশংসা আল্লাহরই। হে আল্লাহ, আপনি যে কল্যাণ জানেন তা আমি আপনার কাছে চাই, আপনি যে অনিষ্ট জানেন তা থেকে আপনার আশ্রয় চাই, আর আপনি যা কিছু জানেন তার জন্য আপনার কাছে ক্ষমা চাই। নিশ্চয়ই আপনি গায়েবের পরিপূর্ণ জ্ঞানী। আল্লাহ ছাড়া কোনো ইলাহ নেই; তিনি মালিক, সুস্পষ্ট সত্য। মুহাম্মাদ আল্লাহর রাসূল, প্রতিশ্রুতিতে সত্যবাদী ও বিশ্বস্ত।',
    en: 'Allah is the Greatest; Allah is the Greatest; Allah is the Greatest, and all praise belongs to Allah. O Allah, I ask You for the good that You know, seek refuge in You from the evil that You know, and ask Your forgiveness for everything that You know. You are the Knower of the unseen. There is no deity except Allah, the Sovereign, the Clear Truth. Muhammad is the Messenger of Allah, true to his promise and trustworthy.',
  );

  static const _s9r4d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ كَمَا هَدَيْتَنِي لِلْإِسْلَامِ أَنْ لَا تَنْزِعَهُ مِنِّي حَتَّى تَتَوَفَّانِي وَأَنَا مُسْلِمٌ',
    bn: 'হে আল্লাহ, আপনি যেমন আমাকে ইসলামের হিদায়াত দিয়েছেন, তেমনই আপনার কাছে চাই—আমার মৃত্যু পর্যন্ত তা আমার কাছ থেকে কেড়ে নেবেন না, যেন আমি মুসলিম অবস্থায় মৃত্যুবরণ করি।',
    en: 'O Allah, just as You guided me to Islam, I ask You not to take it away from me until You cause me to die as a Muslim.',
  );

  static const _s9r4d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا، وَفِي سَمْعِي نُورًا، وَفِي بَصَرِي نُورًا',
    bn: 'হে আল্লাহ, আমার অন্তরে নূর দিন, আমার কানে নূর দিন এবং আমার চোখে নূর দিন।',
    en: 'O Allah! Let there be light in my heart, and light in my ears, and light in my eyes.',
  );

  static const _s9r4d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي، وَأَعُوذُ بِكَ مِنْ شَرِّ وَسَاوِسِ الصَّدْرِ، وَشَتَاتِ الْأَمْرِ، وَفِتْنَةِ الْقَبْرِ',
    bn: 'হে আল্লাহ, আমার বক্ষ প্রশস্ত করে দিন এবং আমার কাজ সহজ করে দিন। আমি আপনার আশ্রয় চাই অন্তরের কুমন্ত্রণা, কাজের বিশৃঙ্খলা ও কবরের ফিতনা থেকে।',
    en: 'O Allah, expand my chest and make my task easy. I seek refuge in You from evil whispers in the heart, scattered affairs, and the trial of the grave.',
  );

  static const _s9r4d5 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ شَرِّ مَا يَلِجُ فِي اللَّيْلِ، وَشَرِّ مَا يَلِجُ فِي النَّهَارِ، وَمِنْ شَرِّ مَا تَهُبُّ بِهِ الرِّيَاحُ، يَا أَرْحَمَ الرَّاحِمِينَ',
    bn: 'হে আল্লাহ, আমি আপনার আশ্রয় চাই রাতে যে অনিষ্ট প্রবেশ করে এবং দিনে যে অনিষ্ট প্রবেশ করে তা থেকে, আর বাতাস যে অনিষ্ট বয়ে আনে তা থেকে। হে সর্বশ্রেষ্ঠ দয়ালু।',
    en: 'O Allah! I take refuge in You from the evil that enters the night and the evil that enters the day, and all evil that the winds come with, surely You are the most Merciful.',
  );

  static const _s9r4d6 = UmrahAudioMeaning(
    arabic: 'سُبْحَانَكَ مَا عَبَدْنَاكَ حَقَّ عِبَادَتِكَ يَا اللَّهُ، سُبْحَانَكَ مَا ذَكَرْنَاكَ حَقَّ ذِكْرِكَ يَا اللَّهُ',
    bn: 'হে আল্লাহ, আপনি পবিত্র; আমরা আপনার ইবাদত যথাযথভাবে করতে পারিনি। হে আল্লাহ, আপনি পবিত্র; আমরা আপনাকে যথাযথভাবে স্মরণ করতে পারিনি।',
    en: 'O Allah! Glory be to You, truly we have not worshiped You as You must be worshipped. O Allah! Glory be to You, truly we have not remembered You as You must be remembered.',
  );

  static const _s9r4d7 = _s9r1d5;
  static const _s9r4d8 = _s9r1d1;
  static const _s9r4d9 = _s9r1d12;
  static const _s9r4d10 = _s9r1d13;
  static const _s9r4d11 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ৫ (sec203–216, ১৪টি) ─────────────
  // ১ = রাউন্ড ১-এর ১, ৫ = রাউন্ড ১-এর ৫, ১২ = রাউন্ড ১-এর ১২, ১৩ = রাউন্ড ১-এর ১৩, ১৪ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r5d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ. سُبْحَانَكَ مَا شَكَرْنَاكَ حَقَّ شُكْرِكَ يَا اللَّهُ',
    bn: 'আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আর সব প্রশংসা আল্লাহরই। হে আল্লাহ, আপনি পবিত্র—আমরা আপনার শুকরিয়া যথাযথভাবে আদায় করতে পারিনি।',
    en: 'Allah is the Greatest; Allah is the Greatest; Allah is the Greatest, and all praise belongs to Allah. Glory be to You—we have not thanked You as You deserve to be thanked, O Allah.',
  );

  static const _s9r5d3 = UmrahAudioMeaning(
    arabic: 'سُبْحَانَكَ مَا أَعْلَى شَأْنَكَ يَا اللَّهُ',
    bn: 'হে আল্লাহ, আপনি পবিত্র; আপনার মর্যাদা কতই না উচ্চ!',
    en: 'Glory be to You; how exalted is Your majesty, O Allah.',
  );

  static const _s9r5d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ حَبِّبْ إِلَيْنَا الْإِيمَانَ، وَزَيِّنْهُ فِي قُلُوبِنَا، وَكَرِّهْ إِلَيْنَا الْكُفْرَ وَالْفُسُوقَ وَالْعِصْيَانَ، وَاجْعَلْنَا مِنَ الرَّاشِدِينَ',
    bn: 'হে আল্লাহ, ঈমানকে আমাদের কাছে প্রিয় করে দিন এবং আমাদের অন্তরে তা সুশোভিত করে দিন। কুফর, পাপাচার ও অবাধ্যতাকে আমাদের কাছে ঘৃণিত করে দিন এবং আমাদের সঠিক পথপ্রাপ্তদের অন্তর্ভুক্ত করুন।',
    en: 'O Allah, make faith beloved to us and beautify it in our hearts; make disbelief, wickedness, and disobedience hateful to us; and make us among the rightly guided.',
  );

  static const _s9r5d6 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
    bn: 'হে আল্লাহ, যেদিন আপনি আপনার বান্দাদের পুনরুত্থিত করবেন, সেদিন আমাকে আপনার আযাব থেকে রক্ষা করুন।',
    en: 'O Allah, protect me from Your punishment on the day You resurrect Your servants.',
  );

  static const _s9r5d7 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اهْدِنِي بِالْهُدَى، وَنَقِّنِي بِالتَّقْوَى، وَاغْفِرْ لِي فِي الْآخِرَةِ وَالْأُولَى',
    bn: 'হে আল্লাহ, আমাকে সঠিক হিদায়াতের পথ দেখান, তাকওয়ার দ্বারা আমাকে পরিশুদ্ধ করুন এবং আখিরাতে ও দুনিয়ায় আমাকে ক্ষমা করুন।',
    en: 'O Allah, guide me with true guidance, purify me through mindfulness of You, and forgive me in the Hereafter and in this life.',
  );

  static const _s9r5d8 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ ابْسُطْ عَلَيْنَا مِنْ بَرَكَاتِكَ وَرَحْمَتِكَ وَفَضْلِكَ وَرِزْقِكَ',
    bn: 'হে আল্লাহ, আমাদের ওপর আপনার বরকত, রহমত, অনুগ্রহ ও রিযিক প্রসারিত করে দিন।',
    en: 'O Allah, shower us with Your blessings, mercy, grace, and provision.',
  );

  static const _s9r5d9 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ النَّعِيمَ الْمُقِيمَ الَّذِي لَا يَحُولُ وَلَا يَزُولُ أَبَدًا',
    bn: 'হে আল্লাহ, আমি আপনার কাছে সেই স্থায়ী নিয়ামত চাই যা কখনো বদলায় না এবং কখনো শেষ হয় না।',
    en: 'O Allah, I ask You for lasting bliss that never changes and never ends.',
  );

  static const _s9r5d10 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اجْعَلْ فِي قَلْبِي نُورًا، وَفِي سَمْعِي نُورًا، وَفِي بَصَرِي نُورًا، وَفِي لِسَانِي نُورًا، وَعَنْ يَمِينِي نُورًا، وَمِنْ فَوْقِي نُورًا، وَاجْعَلْ فِي نَفْسِي نُورًا، وَعَظِّمْ لِي نُورًا',
    bn: 'হে আল্লাহ, আমার অন্তরে, আমার কানে, আমার চোখে ও আমার জিহ্বায় নূর দিন; আমার ডানে ও আমার ওপরে নূর দিন; আমার আত্মার মধ্যে নূর দিন এবং আমার জন্য নূরকে বিশাল করে দিন।',
    en: 'O Allah, place light in my heart, my hearing, my sight, and my tongue; place light on my right and above me; place light within my soul, and magnify light for me.',
  );

  static const _s9r5d11 = UmrahAudioMeaning(
    arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي، وَيَسِّرْ لِي أَمْرِي',
    bn: 'হে আমার রব, আমার বক্ষ প্রশস্ত করে দিন এবং আমার কাজ সহজ করে দিন।',
    en: 'O Lord! Expand my chest and make my affair easy.',
  );

  static const _s9r5d1 = _s9r1d1;
  static const _s9r5d5 = _s9r1d5;
  static const _s9r5d12 = _s9r1d12;
  static const _s9r5d13 = _s9r1d13;
  static const _s9r5d14 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ৬ (sec218–227, ১০টি) ─────────────
  // ৬ = রাউন্ড ১-এর ৫, ৭ = রাউন্ড ১-এর ১, ৮ = রাউন্ড ১-এর ১২, ৯ = রাউন্ড ১-এর ১৩, ১০ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r6d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ. لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ، صَدَقَ وَعْدَهُ، وَنَصَرَ عَبْدَهُ، وَهَزَمَ الْأَحْزَابَ وَحْدَهُ. لَا إِلَهَ إِلَّا اللَّهُ، وَلَا نَعْبُدُ إِلَّا إِيَّاهُ، مُخْلِصِينَ لَهُ الدِّينَ وَلَوْ كَرِهَ الْكَافِرُونَ',
    bn: 'আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আল্লাহ সবচেয়ে মহান, আর সব প্রশংসা আল্লাহরই। আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক। তিনি তাঁর প্রতিশ্রুতি পূর্ণ করেছেন, তাঁর বান্দাকে সাহায্য করেছেন এবং একাই (শত্রু) দলগুলোকে পরাজিত করেছেন। আল্লাহ ছাড়া কোনো ইলাহ নেই; আমরা একমাত্র তাঁরই ইবাদত করি, তাঁর জন্য দ্বীনকে একনিষ্ঠ করে, যদিও কাফিররা তা অপছন্দ করে।',
    en: 'Allah is the Greatest; Allah is the Greatest; Allah is the Greatest, and all praise belongs to Allah. There is no deity except Allah alone. He fulfilled His promise, granted victory to His servant, and defeated the confederates by Himself. There is no deity except Allah; we worship only Him, sincerely devoting the religion to Him even if the disbelievers dislike it.',
  );

  static const _s9r6d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى. اللَّهُمَّ لَكَ الْحَمْدُ كَالَّذِي تَقُولُ، وَخَيْرًا مِمَّا نَقُولُ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে হিদায়াত, তাকওয়া, চারিত্রিক পবিত্রতা ও অমুখাপেক্ষিতা চাই। হে আল্লাহ, সব প্রশংসা আপনারই—যেমন আপনি বলেন, আর আমরা যা বলি তার চেয়েও উত্তমভাবে।',
    en: 'O Allah, I ask You for guidance, piety, chastity, and sufficiency. O Allah, all praise is Yours as You say, and better than what we can say.',
  );

  static const _s9r6d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ رِضَاكَ وَالْجَنَّةَ، وَأَعُوذُ بِكَ مِنْ سَخَطِكَ وَالنَّارِ، وَمِمَّا يُقَرِّبُنِي إِلَيْهَا مِنْ قَوْلٍ أَوْ فِعْلٍ أَوْ عَمَلٍ',
    bn: 'হে আল্লাহ, আমি আপনার কাছে আপনার সন্তুষ্টি ও জান্নাত চাই। আমি আপনার অসন্তোষ ও জাহান্নাম থেকে আশ্রয় চাই, এবং এমন প্রতিটি কথা, কাজ বা আমল থেকেও যা আমাকে জাহান্নামের কাছে নিয়ে যায়।',
    en: 'O Allah, I ask You for Your pleasure and Paradise. I seek refuge in You from Your displeasure and the Fire, and from every word or deed that brings me near it.',
  );

  static const _s9r6d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ بِنُورِكَ اهْتَدَيْنَا، وَبِفَضْلِكَ اسْتَغْنَيْنَا، وَفِي كَنَفِكَ وَإِنْعَامِكَ وَعَطَائِكَ وَإِحْسَانِكَ',
    bn: 'হে আল্লাহ, আপনার নূরেই আমরা হিদায়াত পেয়েছি, আপনার অনুগ্রহেই আমরা অমুখাপেক্ষী হয়েছি, এবং আমরা আপনার আশ্রয়, নিয়ামত, দান ও ইহসানের ছায়ায় আছি।',
    en: 'O Allah, by Your light we are guided, through Your grace we are made self-sufficient, and we remain under Your protection, blessings, gifts, and kindness.',
  );

  static const _s9r6d5 = UmrahAudioMeaning(
    arabic: 'أَصْبَحْنَا وَأَمْسَيْنَا، أَنْتَ الْأَوَّلُ فَلَا شَيْءَ قَبْلَكَ، وَالْآخِرُ فَلَا شَيْءَ بَعْدَكَ، وَالظَّاهِرُ فَلَا شَيْءَ فَوْقَكَ، وَالْبَاطِنُ فَلَا شَيْءَ دُونَكَ. نَعُوذُ بِكَ مِنَ الْفَلَسِ وَالْكَسَلِ وَعَذَابِ الْقَبْرِ وَفِتْنَةِ الْغِنَى، وَنَسْأَلُكَ الْفَوْزَ بِالْجَنَّةِ',
    bn: 'আমরা সকাল ও সন্ধ্যায় উপনীত হয়েছি। আপনিই প্রথম, আপনার আগে কিছু নেই; আপনিই শেষ, আপনার পরে কিছু নেই; আপনিই প্রকাশ্য, আপনার ওপরে কিছু নেই; আপনিই গোপন, আপনার চেয়ে নিকটতর কিছু নেই। আমরা আপনার আশ্রয় চাই দারিদ্র্য, অলসতা, কবরের আযাব ও সম্পদের ফিতনা থেকে, এবং আপনার কাছে জান্নাতের মাধ্যমে সফলতা চাই।',
    en: 'We have reached morning and evening. You are the First, with nothing before You; the Last, with nothing after You; the Manifest, with nothing above You; and the Hidden, with nothing beyond You. We seek refuge in You from poverty, laziness, the punishment of the grave, and the trial of wealth, and we ask You for success in attaining Paradise.',
  );

  static const _s9r6d6 = _s9r1d5;
  static const _s9r6d7 = _s9r1d1;
  static const _s9r6d8 = _s9r1d12;
  static const _s9r6d9 = _s9r1d13;
  static const _s9r6d10 = _s9r1d3;

  // ───────────── ধাপ ৯: সাঈ — রাউন্ড ৭ (sec229–241, ১৩টি) ─────────────
  // ১ = রাউন্ড ১-এর ১, ৪ = রাউন্ড ১-এর ৫, ৭ = রাউন্ড ১-এর ৮, ৮ = রাউন্ড ১-এর ৯, ৯ = রাউন্ড ১-এর ১০, ১১ = রাউন্ড ১-এর ১২, ১২ = রাউন্ড ১-এর ১৩, ১৩ = রাউন্ড ১-এর ৩ (হুবহু একই দোয়া)

  static const _s9r7d2 = UmrahAudioMeaning(
    arabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا',
    bn: 'আল্লাহ অতি মহান, আল্লাহ অতি মহান, আল্লাহ অতি মহান, অত্যন্ত মহান; আর আল্লাহর জন্য অজস্র প্রশংসা।',
    en: 'Allah is great, Allah is great, Allah is great and abundant praise belongs to Allah.',
  );

  static const _s9r7d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ حَبِّبْ إِلَيَّ الْإِيمَانَ، وَزَيِّنْهُ فِي قَلْبِي، وَكَرِّهْ إِلَيَّ الْكُفْرَ وَالْفُسُوقَ وَالْعِصْيَانَ، وَاجْعَلْنِي مِنَ الرَّاشِدِينَ',
    bn: 'হে আল্লাহ, ঈমানকে আমার কাছে প্রিয় করে দিন এবং আমার অন্তরে তা সুশোভিত করে দিন। কুফর, পাপাচার ও অবাধ্যতাকে আমার কাছে ঘৃণিত করে দিন এবং আমাকে সঠিক পথপ্রাপ্তদের অন্তর্ভুক্ত করুন।',
    en: 'O Allah, make faith beloved to me and beautify it in my heart; make disbelief, wickedness, and disobedience hateful to me; and make me among the rightly guided.',
  );

  static const _s9r7d5 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اخْتِمْ بِالْخَيْرَاتِ آجَالَنَا، وَحَقِّقْ بِفَضْلِكَ آمَالَنَا، وَسَهِّلْ لِبُلُوغِ رِضَاكَ سُبُلَنَا، وَحَسِّنْ فِي جَمِيعِ الْأَحْوَالِ أَعْمَالَنَا',
    bn: 'হে আল্লাহ, কল্যাণের মাধ্যমে আমাদের জীবনের সমাপ্তি ঘটান, আপনার অনুগ্রহে আমাদের আশাগুলো পূর্ণ করুন, আপনার সন্তুষ্টি পর্যন্ত পৌঁছানোর পথগুলো আমাদের জন্য সহজ করে দিন, এবং সব অবস্থায় আমাদের আমলকে সুন্দর করে দিন।',
    en: 'O Allah! Terminate our life in righteous deeds, and in Your grace make our wishes true, and smooth our ways to reach Your satisfaction, and in all states improve our deeds.',
  );

  static const _s9r7d6 = UmrahAudioMeaning(
    arabic: 'يَا مُنْقِذَ الْغَرْقَى، يَا مُنْجِيَ الْهَلْكَى، يَا شَاهِدَ كُلِّ نَجْوَى، يَا مُنْتَهَى كُلِّ شَكْوَى، يَا قَدِيمَ الْإِحْسَانِ، يَا دَائِمَ الْمَعْرُوفِ، يَا مَنْ لَا غِنَى بِشَيْءٍ عَنْهُ، وَلَا بُدَّ لِكُلِّ شَيْءٍ مِنْهُ، يَا مَنْ رِزْقُ كُلِّ شَيْءٍ عَلَيْهِ، وَمَصِيرُ كُلِّ شَيْءٍ إِلَيْهِ',
    bn: 'হে ডুবন্তদের উদ্ধারকারী, হে ধ্বংসোন্মুখদের রক্ষাকারী, হে প্রতিটি গোপন কথার সাক্ষী, হে প্রতিটি অভিযোগের শেষ আশ্রয়, হে চিরন্তন অনুগ্রহকারী, হে চিরস্থায়ী দানশীল, হে সেই সত্তা যাঁর থেকে কোনো কিছু অমুখাপেক্ষী নয় এবং প্রতিটি জিনিসের জন্য যিনি অপরিহার্য, হে সেই সত্তা যাঁর ওপর প্রতিটি জিনিসের রিযিকের দায়িত্ব এবং প্রতিটি জিনিসের প্রত্যাবর্তন যাঁর কাছেই।',
    en: 'O You Who rescue the drowning and save the perishing, O You Who witness all whispers, and to Whom all complaints are made, O You Whose bounty is ancient, and Whose beneficence is endless, O You of Whom nothing can be independent, and every thing is dependent on You, Who sustain all, and the return of every thing is to You.',
  );

  static const _s9r7d10 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللَّهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللَّهِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    bn: 'আল্লাহর নামে, আর রাসূলুল্লাহর ওপর দরুদ ও সালাম। হে আল্লাহ, আমি আপনার কাছে আপনার অনুগ্রহ প্রার্থনা করি।',
    en: 'In the name of Allah, and blessings and peace be upon the Messenger of Allah. O Allah, I ask You for Your bounty.',
  );

  static const _s9r7d1 = _s9r1d1;
  static const _s9r7d4 = _s9r1d5;
  static const _s9r7d7 = _s9r1d8;
  static const _s9r7d8 = _s9r1d9;
  static const _s9r7d9 = _s9r1d10;
  static const _s9r7d11 = _s9r1d12;
  static const _s9r7d12 = _s9r1d13;
  static const _s9r7d13 = _s9r1d3;

  // ───────────── ধাপ ১১: ওমরাহ সম্পন্নের দোয়া (sec245–310, ৬৬টি) ─────────────

  static const _s11d1 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَنْتَ رَبِّي، عُدْتُ إِلَيْكَ تَائِبًا خَاضِعًا، أَرْجُوكَ أَنْ تَعْفُوَ عَنْ ذُنُوبِي عَفْوًا لَا يَتْرُكُ لَهَا أَثَرًا',
    bn: 'হে আল্লাহ, আপনিই আমার রব। আমি তাওবাকারী ও বিনীত হয়ে আপনার কাছে ফিরে এসেছি। আমি আপনার কাছে আশা করি, আপনি আমার গুনাহগুলো এমনভাবে ক্ষমা করে দেবেন যে তার কোনো চিহ্নই বাকি থাকবে না।',
    en: 'O Allah, You are my Lord. I return to You in repentance and submission. I beg You to forgive my sins completely, leaving no trace.',
  );

  static const _s11d2 = UmrahAudioMeaning(
    arabic: 'اغْفِرْ لِي مَعْصِيَتِي لِأَمْرِكَ وَتَعَدِّيَّ عَلَى حُقُوقِ النَّاسِ، وَانْصُرْنِي عَلَى ضَعْفِ نَفْسِي فِي رَمَضَانَ وَبَعْدَهُ. اللَّهُمَّ أَصْلِحْ لِي حَالِي وَحَسِّنْهُ، وَتَقَبَّلْ دُعَائِي وَعِبَادَتِي وَعَمَلِي',
    bn: 'আপনার আদেশ অমান্য করা এবং মানুষের অধিকার লঙ্ঘন করার অপরাধ আমাকে ক্ষমা করুন। রমজানে ও তার পরে আমার নফসের দুর্বলতার বিরুদ্ধে আমাকে সাহায্য করুন। হে আল্লাহ, আমার অবস্থা সংশোধন করে দিন ও উন্নত করুন, আর আমার দোয়া, ইবাদত ও আমল কবুল করুন।',
    en: "Forgive my transgressions against Your commands and my violations of people's rights. Help me overcome my shortcomings during Ramadan and afterward. O Allah, reform and improve me, and accept my supplications, worship, and deeds.",
  );

  static const _s11d3 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَكْرِمْنِي بِبُلُوغِ لَيْلَةِ الْقَدْرِ',
    bn: 'হে আল্লাহ, লাইলাতুল কদর পাওয়ার সম্মান দিয়ে আমাকে ধন্য করুন।',
    en: 'O Allah, bless me with witnessing Laylat al-Qadr.',
  );

  static const _s11d4 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَلْهِمْنِي صَالِحَ الْأَعْمَالِ ابْتِغَاءَ وَجْهِكَ وَحْدَكَ، وَأَعِنِّي عَلَى بُلُوغِ الْخُشُوعِ وَالْإِخْلَاصِ فِي عِبَادَتِكَ',
    bn: 'হে আল্লাহ, কেবল আপনার সন্তুষ্টি লাভের উদ্দেশ্যে আমাকে এমন নেক আমলের তাওফিক দিন যা কবুল হয়। আর আপনার ইবাদতে বিনয় ও ইখলাস অর্জনে আমাকে সাহায্য করুন।',
    en: 'O Allah, guide me to perform righteous, accepted deeds solely for Your sake. Help me attain humility and sincerity in worship.',
  );

  static const _s11d5 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ قَرِّبْنِي إِلَيْكَ كُلَّمَا اقْتَرَبَتْ خَاتِمَتِي',
    bn: 'হে আল্লাহ, আমার জীবনের শেষ সময় যত ঘনিয়ে আসবে, আমাকে আপনার তত কাছে টেনে নিন।',
    en: 'Draw me closer to You as my end approaches.',
  );

  static const _s11d6 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ امْلَأْ قَلْبِي بِحُبِّكَ، وَحُبِّ نَبِيِّكَ، وَحُبِّ دِينِكَ، وَحُبِّ كِتَابِكَ كَمَا يَنْبَغِي',
    bn: 'হে আল্লাহ, আমার অন্তর ভরে দিন আপনার ভালোবাসায়, আপনার নবীর ভালোবাসায়, আপনার দ্বীনের ভালোবাসায় এবং আপনার কিতাবের ভালোবাসায়— যেভাবে ভালোবাসা উচিত।',
    en: "Make me love You, Your Prophet, Your religion, and Your Qur'an as they deserve to be loved.",
  );

  static const _s11d7 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ قَوِّ إِيمَانِي بِكَ، وَتَوَكُّلِي عَلَيْكَ، وَيَقِينِي بِكَ، وَزِدْنِي تَقْوَى',
    bn: 'হে আল্লাহ, আপনার প্রতি আমার ঈমান, আপনার ওপর আমার তাওয়াক্কুল এবং আপনার প্রতি আমার দৃঢ় বিশ্বাস মজবুত করুন, আর আমার তাকওয়া বাড়িয়ে দিন।',
    en: 'O Allah, strengthen my faith in You, my trust in You, and my certainty in You, and increase me in piety.',
  );

  static const _s11d8 = UmrahAudioMeaning(
    arabic: 'وَاجْعَلْنِي مِنْ عِبَادِكَ الشَّاكِرِينَ',
    bn: 'আর আমাকে আপনার কৃতজ্ঞ বান্দাদের অন্তর্ভুক্ত করুন।',
    en: 'Make me one of Your grateful servants.',
  );

  static const _s11d9 = UmrahAudioMeaning(
    arabic: 'قَوِّنِي وَثَبِّتْنِي فِي الْمِحَنِ الَّتِي تُوَاجِهُنِي',
    bn: 'আমাকে শক্তি দিন এবং আমার সামনে আসা পরীক্ষা ও বিপদের সময় আমাকে অবিচল রাখুন।',
    en: 'Give me strength and steadfastness throughout the trials I encounter.',
  );

  static const _s11d10 = UmrahAudioMeaning(
    arabic: 'ارْزُقْنِي لِينًا فِي قَلْبِي وَرِضًا بِأَوَامِرِكَ',
    bn: 'আমাকে কোমল হৃদয় দান করুন এবং আপনার আদেশসমূহে সন্তুষ্টি দান করুন।',
    en: 'Grant me a gentle heart that is content with Your commands.',
  );

  static const _s11d11 = UmrahAudioMeaning(
    arabic: 'وَاجْعَلِ الْقُرْآنَ رَفِيقِي فِي الدُّنْيَا وَالْآخِرَةِ',
    bn: 'আর কুরআনকে দুনিয়া ও আখিরাতে আমার সঙ্গী বানিয়ে দিন।',
    en: "Make the Qur'an my companion in this world and the Hereafter.",
  );

  static const _s11d12 = UmrahAudioMeaning(
    arabic: 'اهْدِنِي إِلَى الصِّرَاطِ الْمُسْتَقِيمِ حَتَّى يَأْتِيَنِي الْيَقِينُ، وَأَعُوذُ بِكَ مِنَ الْكُفْرِ وَالشِّرْكِ وَالْبِدَعِ، صَغِيرِهَا وَكَبِيرِهَا',
    bn: 'মৃত্যু আসা পর্যন্ত আমাকে সরল পথে পরিচালিত করুন। আর আমি আপনার কাছে আশ্রয় চাই কুফর, শিরক ও বিদআত থেকে— তা ছোট হোক বা বড়।',
    en: 'Guide me to the straight path until my final breath, and protect me from disbelief, associating partners with You, and religious innovations, whether small or great.',
  );

  static const _s11d13 = UmrahAudioMeaning(
    arabic: 'وَاجْعَلْنِي مِنَ الْمُحْسِنِينَ وَالْمُتَّقِينَ وَالْمُخْلِصِينَ وَالسَّابِقِينَ فِي الْعِلْمِ',
    bn: 'আর আমাকে সৎকর্মশীল, মুত্তাকি, একনিষ্ঠ (মুখলিস) এবং উপকারী ইলমে অগ্রগামীদের অন্তর্ভুক্ত করুন।',
    en: 'Make me among those who do good, the pious, the sincere, and those foremost in beneficial knowledge.',
  );

  static const _s11d14 = UmrahAudioMeaning(
    arabic: 'وَزِدْنِي عِلْمًا نَافِعًا',
    bn: 'আর আমাকে উপকারী ইলম আরও বাড়িয়ে দিন।',
    en: 'Increase me in beneficial knowledge.',
  );

  static const _s11d15 = UmrahAudioMeaning(
    arabic: 'وَارْزُقْنِي الرِّضَا بِقَضَائِكَ',
    bn: 'আর আপনার ফয়সালায় আমাকে সন্তুষ্ট থাকার তাওফিক দিন।',
    en: 'Make me content with what You have decreed for me.',
  );

  static const _s11d16 = UmrahAudioMeaning(
    arabic: 'وَاحْمِنِي مِنْ أَمْرَاضِ الْقُلُوبِ',
    bn: 'আর আমাকে অন্তরের রোগ থেকে রক্ষা করুন।',
    en: 'Protect me from diseases of the heart.',
  );

  static const _s11d17 = UmrahAudioMeaning(
    arabic: 'ارْزُقْنِي السَّعَادَةَ فِي الدُّنْيَا وَالْآخِرَةِ، وَاحْمِنِي مِنَ الْحُزْنِ وَالِاكْتِئَابِ',
    bn: 'আমাকে দুনিয়া ও আখিরাতে সুখ-সৌভাগ্য দান করুন এবং দুঃখ ও বিষণ্নতা থেকে রক্ষা করুন।',
    en: 'Bless me with happiness in this world and the Hereafter, and protect me from sadness and depression.',
  );

  static const _s11d18 = UmrahAudioMeaning(
    arabic: 'وَتَفَضَّلْ عَلَيَّ بِتَزْكِيَةِ رُوحِي طِوَالَ حَيَاتِي',
    bn: 'আর আমার সারা জীবন আমার রূহকে পরিশুদ্ধ করে আমার প্রতি অনুগ্রহ করুন।',
    en: 'Purify my soul throughout my life.',
  );

  static const _s11d19 = UmrahAudioMeaning(
    arabic: 'امْحُ حُبَّ الدُّنْيَا بِدَرَجَاتِهِ وَأَشْكَالِهِ مِنْ قَلْبِي',
    bn: 'আমার অন্তর থেকে দুনিয়ার ভালোবাসা মুছে দিন— তার সব স্তর ও সব রূপসহ।',
    en: 'Remove from my heart every degree and form of love for this worldly life.',
  );

  static const _s11d20 = UmrahAudioMeaning(
    arabic: 'مُنَّ عَلَيَّ بِدَعْوَةٍ إِلَى بَيْتِكَ أَتَعَبَّدُ فِيهَا لَكَ',
    bn: 'আপনার ঘরে আসার আমন্ত্রণ দিয়ে আমার প্রতি অনুগ্রহ করুন, যেন সেখানে আমি আপনার ইবাদত করতে পারি।',
    en: 'Honor me with an invitation to Your House so that I may worship You there.',
  );

  static const _s11d21 = UmrahAudioMeaning(
    arabic: 'ارْزُقْنِي خَاتِمَةً حَسَنَةً',
    bn: 'হে আমার রব, আমাকে উত্তম পরিণতি (হুসনুল খাতিমা) দান করুন।',
    en: 'My Lord, grant me a good ending.',
  );

  static const _s11d22 = UmrahAudioMeaning(
    arabic: 'حَبِّبْ إِلَى قَلْبِي لِقَاءَكَ',
    bn: 'আমার অন্তরে আপনার সাক্ষাতের প্রতি ভালোবাসা ও আগ্রহ সৃষ্টি করে দিন।',
    en: 'Make my heart long to meet You.',
  );

  static const _s11d23 = UmrahAudioMeaning(
    arabic: 'اجْعَلْ قَبْرِي وَبَرْزَخِي بَرْدًا وَسَلَامًا',
    bn: 'আমার কবর ও বারযাখের জীবনকে শীতল ও শান্তিময় করে দিন।',
    en: 'Make my grave and my life in the Barzakh cool and peaceful.',
  );

  static const _s11d24 = UmrahAudioMeaning(
    arabic: 'ارْزُقْنِي ظِلَّ عَرْشِكَ يَوْمَ الْقِيَامَةِ',
    bn: 'কিয়ামতের দিন আমাকে আপনার আরশের ছায়া দান করুন।',
    en: 'Grant me the shade of Your Throne on the Day of Judgment.',
  );

  static const _s11d25 = UmrahAudioMeaning(
    arabic: 'سَلِّمْنِي كِتَابِي بِيَمِينِي، وَثَقِّلْ مِيزَانِي بِالْحَسَنَاتِ',
    bn: 'আমার আমলনামা আমার ডান হাতে দিন এবং নেক আমল দিয়ে আমার পাল্লা ভারী করে দিন।',
    en: 'Place my record of deeds in my right hand and make my scale heavy with good deeds.',
  );

  static const _s11d26 = UmrahAudioMeaning(
    arabic: 'ارْزُقْنِي شَرْبَةً مِنْ حَوْضِ الْكَوْثَرِ',
    bn: 'আমাকে হাউযে কাউসার থেকে এক ঢোক পান করার সৌভাগ্য দান করুন।',
    en: 'Grant me a drink from the Pool of al-Kawthar.',
  );

  static const _s11d27 = UmrahAudioMeaning(
    arabic: 'سَهِّلْ لِي عُبُورِي عَلَى الصِّرَاطِ وَالْقَنْطَرَةِ',
    bn: 'সিরাত ও কানতারা পার হওয়া আমার জন্য সহজ করে দিন।',
    en: 'Make my crossing of the Sirat and the Qantarah easy.',
  );

  static const _s11d28 = UmrahAudioMeaning(
    arabic: 'تَفَضَّلْ عَلَيَّ يَا رَبِّ بِفَضْلِكَ الْأَعْظَمِ، وَارْزُقْنِي رُؤْيَتَكَ فِي الْآخِرَةِ',
    bn: 'হে আমার রব, আপনার মহান অনুগ্রহে আমার প্রতি দয়া করুন এবং আখিরাতে আপনার দর্শন লাভের সৌভাগ্য দান করুন।',
    en: 'My Lord, favor me with the supreme bliss of seeing You in the Hereafter.',
  );

  static const _s11d29 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ حَصِّنِ الْمَحَبَّةَ وَالرَّحْمَةَ وَالْبَرَكَةَ بَيْنِي وَبَيْنَ زَوْجِي، وَزِدْهَا مِنْ فَضْلِكَ طِوَالَ حَيَاتِنَا',
    bn: 'হে আল্লাহ, আমার ও আমার জীবনসঙ্গীর মধ্যকার ভালোবাসা, দয়া ও বরকত সুরক্ষিত রাখুন এবং আপনার অনুগ্রহে আমাদের সারা জীবন তা বাড়িয়ে দিন।',
    en: 'O Allah, protect and increase the love, mercy, and blessings between my spouse and me throughout our lives.',
  );

  static const _s11d30 = UmrahAudioMeaning(
    arabic: 'حَسِّنْ أَخْلَاقَنَا تِجَاهَ بَعْضِنَا بَعْضًا',
    bn: 'আমাদের একে অপরের প্রতি আমাদের আচরণ ও চরিত্র সুন্দর করে দিন।',
    en: 'Improve our conduct toward one another.',
  );

  static const _s11d31 = UmrahAudioMeaning(
    arabic: 'جَازِ زَوْجِي أَوْ زَوْجَتِي خَيْرَ جَزَائِكَ عَلَى كِفَاحِهِ أَوْ كِفَاحِهَا لِصَالِحِ عَائِلَتِنَا',
    bn: 'আমাদের পরিবারের কল্যাণে আমার স্বামী বা স্ত্রীর পরিশ্রম ও সংগ্রামের জন্য তাকে আপনার উত্তম প্রতিদান দিন।',
    en: 'Grant my spouse Your best reward for striving for our family.',
  );

  static const _s11d32 = UmrahAudioMeaning(
    arabic: 'اجْعَلْ قُرْآنَكَ وَأَوَامِرَكَ مُرْشِدَنَا فِي كُلِّ أُمُورِنَا',
    bn: 'আপনার কুরআন ও আপনার আদেশসমূহকে আমাদের সব কাজে পথপ্রদর্শক বানিয়ে দিন।',
    en: "Make the Qur'an and Your commands our guide in every matter.",
  );

  static const _s11d33 = UmrahAudioMeaning(
    arabic: 'قَوِّنَا مَعًا عَلَى الْقِيَامِ بِأُمُورِ دِينِنَا',
    bn: 'আমাদের দ্বীনের কাজগুলো পালনে আমাদের উভয়কে একসাথে শক্তি দান করুন।',
    en: 'Strengthen us together in practicing our religion.',
  );

  static const _s11d34 = UmrahAudioMeaning(
    arabic: 'أَدْخِلْنَا مَعًا فِي رَحْمَتِكَ، وَاجْمَعْنَا فِي جَنَّةِ الْفِرْدَوْسِ',
    bn: 'আমাদের উভয়কে একসাথে আপনার রহমতে প্রবেশ করান এবং জান্নাতুল ফিরদাউসে আমাদের একত্র করুন।',
    en: 'Admit us together into Your mercy and unite us in Jannat al-Firdaws.',
  );

  static const _s11d35 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَعِنَّا بِقُوَّةٍ فِي الْجَسَدِ وَالنَّفْسِ لِنَكُونَ أَبَوَيْنِ صَالِحَيْنِ وَقُدْوَةً صَالِحَةً لِذُرِّيَّتِنَا',
    bn: 'হে আল্লাহ, শরীর ও মনের শক্তি দিয়ে আমাদের সাহায্য করুন, যেন আমরা সৎ পিতা-মাতা হতে পারি এবং আমাদের সন্তানদের জন্য উত্তম আদর্শ হতে পারি।',
    en: 'O Allah, grant us physical and emotional strength to be good parents and role models for our children.',
  );

  static const _s11d36 = UmrahAudioMeaning(
    arabic: 'احْفَظْ ذُرِّيَّتَنَا مِنْ آثَارِ أَخْطَائِنَا فِي حَيَاتِهِمْ',
    bn: 'আমাদের সন্তানদের জীবনে আমাদের ভুলত্রুটির কুপ্রভাব থেকে তাদের রক্ষা করুন।',
    en: 'Protect our children from the effects of our mistakes in their lives.',
  );

  static const _s11d37 = UmrahAudioMeaning(
    arabic: 'اجْعَلْ أَبْنَاءَنَا قُرَّةَ أَعْيُنٍ لَنَا، وَاجْعَلْهُمْ ثَوَابًا جَارِيًا لِي وَلِزَوْجِي',
    bn: 'আমাদের সন্তানদের আমাদের চোখের শীতলতা বানিয়ে দিন এবং আমার ও আমার জীবনসঙ্গীর জন্য তাদের সদকায়ে জারিয়া (চলমান সওয়াবের উৎস) করে দিন।',
    en: 'Make our children the comfort of our eyes and an ongoing source of reward for my spouse and me.',
  );

  static const _s11d38 = UmrahAudioMeaning(
    arabic: 'اجْعَلْهُمْ مِنَ الْمُصْلِحِينَ وَالسَّاجِدِينَ لَكَ وَحْدَكَ',
    bn: 'তাদের সংস্কারক এবং একমাত্র আপনার প্রতি সিজদাকারীদের অন্তর্ভুক্ত করুন।',
    en: 'Make them reformers and among those who prostrate to You alone.',
  );

  static const _s11d39 = UmrahAudioMeaning(
    arabic: 'احْمِ عَائِلَتِي مِنَ الشَّرِّ وَالْمَصَائِبِ وَالْحَسَدِ وَمِنْ شَيَاطِينِ الْإِنْسِ وَالْجِنِّ',
    bn: 'আমার পরিবারকে অনিষ্ট, বিপদ-আপদ, হিংসা এবং মানুষ ও জিনের শয়তানদের থেকে রক্ষা করুন।',
    en: 'Protect my family from evil, calamities, envy, and the devils among humankind and jinn.',
  );

  static const _s11d40 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ احْمِ أَبْنَاءَنَا مِنَ الْأَذَى وَالْمَرَضِ وَالْكُفْرِ وَالْحَرَامِ وَالدَّمَارِ',
    bn: 'হে আল্লাহ, আমাদের সন্তানদের কষ্ট, অসুস্থতা, কুফর, হারাম এবং ধ্বংস থেকে রক্ষা করুন।',
    en: 'O Allah, protect our children from harm, illness, disbelief, what is unlawful, and destruction.',
  );

  static const _s11d41 = UmrahAudioMeaning(
    arabic: 'ارْزُقْ ذُرِّيَّتَنَا الْفَلَاحَ فِي الدِّينِ وَالدُّنْيَا وَالْآخِرَةِ',
    bn: 'আমাদের সন্তানদের দ্বীন, দুনিয়া ও আখিরাতে সফলতা দান করুন।',
    en: 'Grant our children success in religion, this world, and the Hereafter.',
  );

  static const _s11d42 = UmrahAudioMeaning(
    arabic: 'أَصْلِحْ لَنَا ذُرِّيَّتَنَا حَتَّى يَوْمِ الْقِيَامَةِ',
    bn: 'কিয়ামত পর্যন্ত আমাদের বংশধরদের সংশোধন করে দিন (নেককার করে দিন)।',
    en: 'Make our descendants righteous through the Day of Judgment.',
  );

  static const _s11d43 = UmrahAudioMeaning(
    arabic: 'اجْمَعْ ذُرِّيَّتَنَا جَمِيعًا فِي جَنَّةِ الْفِرْدَوْسِ',
    bn: 'আমাদের সমস্ত বংশধরকে জান্নাতুল ফিরদাউসে একত্র করুন।',
    en: 'Unite our entire lineage in Jannat al-Firdaws.',
  );

  static const _s11d44 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اجْعَلْ أَبْنَاءَنَا عَامِلِينَ لِدِينِكَ، حَافِظِينَ لِقُرْآنِكَ، دُعَاةً إِلَيْكَ، وَأَئِمَّةً وَعُلَمَاءَ وَشُهَدَاءَ',
    bn: 'হে আল্লাহ, আমাদের সন্তানদের আপনার দ্বীনের খাদেম, আপনার কুরআনের হাফেজ, আপনার দিকে আহ্বানকারী এবং ইমাম, আলেম ও শহীদ বানিয়ে দিন।',
    en: "Make our children servants of Your religion, memorizers of Your Qur'an, callers to You, imams, scholars, and martyrs.",
  );

  static const _s11d45 = UmrahAudioMeaning(
    arabic: 'اجْعَلْهُمْ سَبَبًا لِدُخُولِنَا الْجَنَّةَ وَوِقَايَةً لَنَا مِنَ النَّارِ',
    bn: 'তাদের আমাদের জান্নাতে প্রবেশের কারণ এবং জাহান্নামের আগুন থেকে আমাদের রক্ষার ঢাল বানিয়ে দিন।',
    en: 'Make them a reason for our entrance into Paradise and a shield for us from the Fire.',
  );

  static const _s11d46 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ أَجِرْنِي وَأَهْلِي مِنَ النَّارِ، وَأَدْخِلْنَا جَنَّةَ الْفِرْدَوْسِ الْأَعْلَى دُونَ حِسَابٍ',
    bn: 'হে আল্লাহ, আমাকে ও আমার পরিবারের সবাইকে জাহান্নামের আগুন থেকে রক্ষা করুন এবং বিনা হিসাবে আমাদের সর্বোচ্চ জান্নাতুল ফিরদাউসে প্রবেশ করান।',
    en: 'O Allah, save me and my entire family from the Fire and admit us to the highest Firdaws without reckoning.',
  );

  static const _s11d47 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ يَا غَفَّارُ، اغْفِرْ لِأَهْلِي',
    bn: 'হে আল্লাহ, হে পরম ক্ষমাশীল, আমার পরিবারকে ক্ষমা করে দিন।',
    en: 'O Allah, the Ever-Forgiving, forgive my family.',
  );

  static const _s11d48 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ جَازِهِمَا خَيْرَ الْجَزَاءِ فِي الدُّنْيَا وَالْآخِرَةِ',
    bn: 'হে আল্লাহ, তাদের উভয়কে দুনিয়া ও আখিরাতে সর্বোত্তম প্রতিদান দিন।',
    en: 'Reward them with the greatest reward in this world and the Hereafter.',
  );

  static const _s11d49 = UmrahAudioMeaning(
    arabic: 'ارْفَعْ دَرَجَاتِهِمَا وَارْزُقْهُمَا جَنَّةَ الْفِرْدَوْسِ، وَاجْعَلْنِي قُرَّةَ عَيْنٍ لَهُمَا فِي كِبَرِهِمَا',
    bn: 'তাদের মর্যাদা উঁচু করে দিন, তাদের জান্নাতুল ফিরদাউস দান করুন এবং তাদের বার্ধক্যে আমাকে তাদের চোখের শীতলতা বানিয়ে দিন।',
    en: 'Raise their ranks, grant them Jannat al-Firdaws, and make me a comfort to their eyes in their old age.',
  );

  static const _s11d50 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ ارْزُقْ إِخْوَتِي النَّجَاحَ فِي الدُّنْيَا وَالْآخِرَةِ',
    bn: 'হে আল্লাহ, আমার ভাইবোনদের দুনিয়া ও আখিরাতে সফলতা দান করুন।',
    en: 'O Allah, grant my siblings success in this world and the Hereafter.',
  );

  static const _s11d51 = UmrahAudioMeaning(
    arabic: 'ارْفَعْ دَرَجَاتِ وَالِدَيْ زَوْجِي أَوْ زَوْجَتِي، وَشُيُوخِي، وَأُمَّتِي',
    bn: 'আমার স্বামী বা স্ত্রীর পিতা-মাতার, আমার বয়োজ্যেষ্ঠ ও শিক্ষকদের এবং আমার উম্মাহর মর্যাদা উঁচু করে দিন।',
    en: "Raise the ranks of my spouse's parents, my elders, and my Ummah.",
  );

  static const _s11d52 = UmrahAudioMeaning(
    arabic: 'احْمِهِمْ مِنَ الْمَرَضِ وَصُعُوبَاتِ الشَّيْخُوخَةِ',
    bn: 'তাদের অসুস্থতা ও বার্ধক্যের কষ্ট থেকে রক্ষা করুন।',
    en: 'Protect them from illness and the hardships of old age.',
  );

  static const _s11d53 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اغْفِرْ خَطَايَا مَوْتَى عَائِلَتِي وَمَوْتَى الْأُمَّةِ، صَغِيرِهِمْ وَكَبِيرِهِمْ',
    bn: 'হে আল্লাহ, আমার পরিবারের মৃতদের এবং উম্মাহর মৃতদের— ছোট-বড় সবার গুনাহ ক্ষমা করে দিন।',
    en: 'O Allah, forgive the sins of the deceased in my family and Ummah, young and old.',
  );

  static const _s11d54 = UmrahAudioMeaning(
    arabic: 'أَنْزِلْ عَلَيْهِمُ السَّكِينَةَ فِي الْبَرْزَخِ حَتَّى يَلْقَوْكَ',
    bn: 'বারযাখে তাদের ওপর প্রশান্তি নাযিল করুন, যতক্ষণ না তারা আপনার সাক্ষাৎ লাভ করে।',
    en: 'Grant them peace in the Barzakh until they meet You.',
  );

  static const _s11d55 = UmrahAudioMeaning(
    arabic: 'نَجِّنَا مِنْ فِتْنَةِ الدَّجَّالِ وَيَأْجُوجَ وَمَأْجُوجَ وَفِتَنِ الْيَوْمِ الْآخِرِ',
    bn: 'আমাদের দাজ্জালের ফিতনা, ইয়াজুজ-মাজুজ এবং আখিরাতের দিনের সব ফিতনা থেকে রক্ষা করুন।',
    en: 'Save us from the trials of the Dajjal, Gog and Magog, and from the trials of the Last Day.',
  );

  static const _s11d56 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ ارْزُقْ عَائِلَتِي وَأَصْدِقَائِي الْمُنْتَظِرِينَ نِعْمَةَ الْأَطْفَالِ',
    bn: 'হে আল্লাহ, আমার পরিবারের সদস্য ও বন্ধুদের, যারা সন্তানের নেয়ামতের অপেক্ষায় আছে, তাদের সন্তান দান করুন।',
    en: 'O Allah, bless my family members and friends who are waiting for the gift of children.',
  );

  static const _s11d57 = UmrahAudioMeaning(
    arabic: 'وَحِّدْ قُلُوبَ رِفَاقِي فِي الدُّنْيَا السَّاعِينَ لِرِضَاكَ، وَقَوِّ أُخُوَّتَنَا',
    bn: 'দুনিয়াতে আপনার সন্তুষ্টির জন্য চেষ্টাকারী আমার সঙ্গীদের অন্তর এক করে দিন এবং আমাদের ভ্রাতৃত্বের বন্ধন মজবুত করুন।',
    en: 'Unite the hearts of my companions who strive for Your sake, and strengthen our brotherhood and sisterhood.',
  );

  static const _s11d58 = UmrahAudioMeaning(
    arabic: 'وَحِّدْ قُلُوبَ كُلِّ مَنْ يَمُرُّ بِصُعُوبَاتٍ عَائِلِيَّةٍ أَوْ زَوْجِيَّةٍ',
    bn: 'পারিবারিক বা দাম্পত্য সমস্যায় থাকা সবার অন্তর এক করে দিন (তাদের মধ্যে মিল ও ভালোবাসা দিন)।',
    en: 'Unite the hearts of everyone experiencing family or marital difficulties.',
  );

  static const _s11d59 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ ارْزُقِ الْمَرْضَى شِفَاءَكَ الَّذِي لَا يُغَادِرُ سَقَمًا',
    bn: 'হে আল্লাহ, অসুস্থদের আপনার সেই শিফা (আরোগ্য) দান করুন, যা কোনো রোগ বাকি রাখে না।',
    en: 'O Allah, grant the sick a cure that leaves no illness behind.',
  );

  static const _s11d60 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ احْفَظْ إِخْوَتِي وَأَخَوَاتِي فِي مَنَاطِقِ الْحُرُوبِ مِنَ الِاضْطِهَادِ وَالِاغْتِصَابِ وَالذَّبْحِ وَالْخِزْيِ، وَخَفِّفْ مُعَانَاتَهُمْ وَارْفَعْ دَرَجَاتِهِمْ',
    bn: 'হে আল্লাহ, যুদ্ধকবলিত এলাকায় থাকা আমার ভাই-বোনদের নির্যাতন, ধর্ষণ, হত্যাযজ্ঞ ও লাঞ্ছনা থেকে রক্ষা করুন, তাদের কষ্ট লাঘব করুন এবং তাদের মর্যাদা উঁচু করে দিন।',
    en: 'O Allah, protect my brothers and sisters in war zones from persecution, sexual violence, slaughter, and humiliation. Ease their suffering and raise their ranks.',
  );

  static const _s11d61 = UmrahAudioMeaning(
    arabic: 'أَسْقِطْ أُولَئِكَ الظَّالِمِينَ كَمَا أَسْقَطْتَ فِرْعَوْنَ',
    bn: 'সেই জালিমদের পতন ঘটান, যেভাবে আপনি ফিরআউনের পতন ঘটিয়েছিলেন।',
    en: 'Bring down those oppressors as You brought down Pharaoh.',
  );

  static const _s11d62 = UmrahAudioMeaning(
    arabic: 'خَفِّفْ عَنِ الْمَحْرُومِينَ وَالْمَهْمُومِينَ وَالْمَظْلُومِينَ وَالْمَدِينِينَ',
    bn: 'বঞ্চিত, দুশ্চিন্তাগ্রস্ত, নির্যাতিত ও ঋণগ্রস্তদের কষ্ট দূর করে স্বস্তি দিন।',
    en: 'Bring relief to the deprived, distressed, oppressed, and indebted.',
  );

  static const _s11d63 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ اسْتَجِبْ دُعَاءَنَا فِي رَمَضَانَ هَذَا',
    bn: 'হে আল্লাহ, এই রমজানে আমাদের দোয়া কবুল করুন।',
    en: 'O Allah, answer our supplications in this Ramadan.',
  );

  static const _s11d64 = UmrahAudioMeaning(
    arabic: 'إِنَّكَ أَنْتَ السَّمِيعُ الْعَلِيمُ',
    bn: 'নিশ্চয়ই আপনিই সর্বশ্রোতা, সর্বজ্ঞ।',
    en: 'Indeed, You are the All-Hearing, the All-Knowing.',
  );

  static const _s11d65 = UmrahAudioMeaning(
    arabic: 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ عَلَى سَيِّدِنَا مُحَمَّدٍ وَعَلَى آلِهِ وَصَحْبِهِ أَجْمَعِينَ',
    bn: 'হে আল্লাহ, আমাদের নেতা মুহাম্মাদ ﷺ এবং তাঁর পরিবার ও সমস্ত সাহাবির ওপর রহমত, শান্তি ও বরকত বর্ষণ করুন।',
    en: 'O Allah, send Your blessings, peace, and grace upon our master Muhammad and upon all his family and Companions.',
  );

  static const _s11d66 = UmrahAudioMeaning(
    arabic: 'آمِينَ يَا رَبَّ الْعَالَمِينَ',
    bn: 'আমীন, হে বিশ্বজগতের প্রতিপালক।',
    en: 'Amen, Lord of all worlds.',
  );

  // ───────────── ধাপ ১২: হারাম থেকে বের হওয়া (sec311, ১টি) ─────────────
  static const _s12d1 = UmrahAudioMeaning(
    arabic: 'بِسْمِ اللهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللهِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    bn: 'আল্লাহর নামে (বের হচ্ছি), আল্লাহর রাসূলের ওপর দরূদ ও সালাম বর্ষিত হোক। হে আল্লাহ, আমি আপনার অনুগ্রহ প্রার্থনা করছি।',
    en: 'In the Name of Allah, and peace and blessings be upon the Messenger of Allah. O Allah, I ask for Your favor',
  );

  /// ধাপ নম্বর → (ফাইলের sec নম্বর → দোয়া)
  static const Map<int, Map<int, UmrahAudioMeaning>> bySection = {
    1: {14: _d1, 15: _d2, 16: _d3, 19: _d4, 20: _d5},
    2: {22: _s2d1, 23: _s2d2, 27: _s2d3, 28: _s2d4, 29: _s2d5, 30: _s2d6},
    3: {32: _s3d1, 34: _s3d2},
    4: {37: _s4d1, 39: _s4d2, 40: _s4d3},
    5: {
      45: _s5r1d1,
      46: _s5r1d2,
      47: _s5r1d3,
      48: _s5r1d4,
      49: _s5r1d5,
      50: _s5r1d6,
      51: _s5r1d7,
      52: _s5r1d8,
      53: _s5r1d9,
      54: _s5r2d1,
      55: _s5r2d2,
      56: _s5r2d3,
      57: _s5r1d6,
      58: _s5r1d7,
      59: _s5r1d8,
      60: _s5r1d9,
      61: _s5r3d1,
      62: _s5r3d2,
      63: _s5r3d3,
      65: _s5r1d6,
      66: _s5r1d7,
      67: _s5r1d8,
      68: _s5r1d9,
      69: _s5r4d1,
      70: _s5r4d2,
      71: _s5r4d3,
      72: _s5r4d4,
      73: _s5r1d6,
      74: _s5r1d7,
      75: _s5r1d8,
      76: _s5r1d9,
      77: _s5r5d1,
      78: _s5r5d2,
      79: _s5r5d3,
      80: _s5r1d6,
      81: _s5r1d7,
      82: _s5r1d8,
      83: _s5r1d9,
      84: _s5r6d1,
      85: _s5r6d2,
      86: _s5r6d3,
      87: _s5r6d4,
      88: _s5r6d5,
      89: _s5r1d6,
      90: _s5r1d7,
      91: _s5r1d8,
      92: _s5r1d9,
      93: _s5r7d1,
      94: _s5r7d2,
      95: _s5r7d3,
      96: _s5r7d4,
      97: _s5r1d6,
      98: _s5r1d7,
      99: _s5r1d8,
      100: _s5r1d9,
    },
    7: {
      103: _s7d1,
      104: _s7d2,
      105: _s7d3,
      106: _s7d4,
      107: _s7d5,
      108: _s7d6,
      109: _s7d7,
      110: _s7d8,
      111: _s7d9,
      112: _s7d10,
      114: _s7d11,
      115: _s7d12,
      116: _s7d13,
      117: _s7d14,
      118: _s7d15,
      119: _s7d16,
      120: _s7d17,
      121: _s7d18,
      122: _s7d19,
      123: _s7d20,
      124: _s7d21,
      125: _s7d22,
      126: _s7d23,
      127: _s7d24,
      128: _s7d25,
      129: _s7d26,
      130: _s7d27,
      131: _s7d28,
      132: _s7d29,
      133: _s7d30,
      134: _s7d31,
      135: _s7d32,
      136: _s7d33,
      137: _s7d34,
      138: _s7d35,
      139: _s7d36,
      140: _s7d37,
    },
    8: {141: _s8d1},
    // ধাপ ৯ (সাঈ) — রাউন্ড ১: sec152–165 (অ্যাপের স্ক্রিনশটে sec152–157 নিশ্চিত দেখা গেছে)
    9: {
      152: _s9r1d1,
      153: _s9r1d2,
      154: _s9r1d3,
      155: _s9r1d4,
      156: _s9r1d5,
      157: _s9r1d6,
      158: _s9r1d7,
      159: _s9r1d8,
      160: _s9r1d9,
      161: _s9r1d10,
      162: _s9r1d11,
      163: _s9r1d12,
      164: _s9r1d13,
      165: _s9r1d14,
      // রাউন্ড ২: sec167–177
      167: _s9r2d1,
      168: _s9r2d2,
      169: _s9r2d3,
      170: _s9r2d4,
      171: _s9r2d5,
      172: _s9r2d6,
      173: _s9r2d7,
      174: _s9r2d8,
      175: _s9r2d9,
      176: _s9r2d10,
      177: _s9r2d11,
      // রাউন্ড ৩: sec179–189
      179: _s9r3d1,
      180: _s9r3d2,
      181: _s9r3d3,
      182: _s9r3d4,
      183: _s9r3d5,
      184: _s9r3d6,
      185: _s9r3d7,
      186: _s9r3d8,
      187: _s9r3d9,
      188: _s9r3d10,
      189: _s9r3d11,
      // রাউন্ড ৪: sec191–201
      191: _s9r4d1,
      192: _s9r4d2,
      193: _s9r4d3,
      194: _s9r4d4,
      195: _s9r4d5,
      196: _s9r4d6,
      197: _s9r4d7,
      198: _s9r4d8,
      199: _s9r4d9,
      200: _s9r4d10,
      201: _s9r4d11,
      // রাউন্ড ৫: sec203–216
      203: _s9r5d1,
      204: _s9r5d2,
      205: _s9r5d3,
      206: _s9r5d4,
      207: _s9r5d5,
      208: _s9r5d6,
      209: _s9r5d7,
      210: _s9r5d8,
      211: _s9r5d9,
      212: _s9r5d10,
      213: _s9r5d11,
      214: _s9r5d12,
      215: _s9r5d13,
      216: _s9r5d14,
      // রাউন্ড ৬: sec218–227
      218: _s9r6d1,
      219: _s9r6d2,
      220: _s9r6d3,
      221: _s9r6d4,
      222: _s9r6d5,
      223: _s9r6d6,
      224: _s9r6d7,
      225: _s9r6d8,
      226: _s9r6d9,
      227: _s9r6d10,
      // রাউন্ড ৭: sec229–241
      229: _s9r7d1,
      230: _s9r7d2,
      231: _s9r7d3,
      232: _s9r7d4,
      233: _s9r7d5,
      234: _s9r7d6,
      235: _s9r7d7,
      236: _s9r7d8,
      237: _s9r7d9,
      238: _s9r7d10,
      239: _s9r7d11,
      240: _s9r7d12,
      241: _s9r7d13,
    },
    11: {
      245: _s11d1,
      246: _s11d2,
      247: _s11d3,
      248: _s11d4,
      249: _s11d5,
      250: _s11d6,
      251: _s11d7,
      252: _s11d8,
      253: _s11d9,
      254: _s11d10,
      255: _s11d11,
      256: _s11d12,
      257: _s11d13,
      258: _s11d14,
      259: _s11d15,
      260: _s11d16,
      261: _s11d17,
      262: _s11d18,
      263: _s11d19,
      264: _s11d20,
      265: _s11d21,
      266: _s11d22,
      267: _s11d23,
      268: _s11d24,
      269: _s11d25,
      270: _s11d26,
      271: _s11d27,
      272: _s11d28,
      273: _s11d29,
      274: _s11d30,
      275: _s11d31,
      276: _s11d32,
      277: _s11d33,
      278: _s11d34,
      279: _s11d35,
      280: _s11d36,
      281: _s11d37,
      282: _s11d38,
      283: _s11d39,
      284: _s11d40,
      285: _s11d41,
      286: _s11d42,
      287: _s11d43,
      288: _s11d44,
      289: _s11d45,
      290: _s11d46,
      291: _s11d47,
      292: _s11d48,
      293: _s11d49,
      294: _s11d50,
      295: _s11d51,
      296: _s11d52,
      297: _s11d53,
      298: _s11d54,
      299: _s11d55,
      300: _s11d56,
      301: _s11d57,
      302: _s11d58,
      303: _s11d59,
      304: _s11d60,
      305: _s11d61,
      306: _s11d62,
      307: _s11d63,
      308: _s11d64,
      309: _s11d65,
      310: _s11d66,
    },
    12: {311: _s12d1},
  };

  /// ধাপ নম্বর → ক্রম অনুযায়ী দোয়া (ফাইলের নাম না মিললে এটি কাজ করে)
  /// (ধাপ ৫-এ একাধিক রাউন্ড থাকায় এখানে দেওয়া হয়নি; সেখানে শুধু sec নম্বর দিয়ে মেলে)
  static const Map<int, List<UmrahAudioMeaning>> byStepOrder = {
    1: [_d1, _d2, _d3, _d4, _d5],
    2: [_s2d1, _s2d2, _s2d3, _s2d4, _s2d5, _s2d6],
    3: [_s3d1, _s3d2],
    4: [_s4d1, _s4d2, _s4d3],
    8: [_s8d1],
  };

  static UmrahAudioMeaning? find(int stepNo, String fileName, int orderInStep) {
    final m = RegExp(r'sec[\s_\-]*(\d+)', caseSensitive: false).firstMatch(fileName);
    if (m != null) {
      final hit = bySection[stepNo]?[int.parse(m.group(1)!)];
      if (hit != null) return hit;
    }
    final list = byStepOrder[stepNo];
    if (list != null && orderInStep >= 0 && orderInStep < list.length) {
      return list[orderInStep];
    }
    return null;
  }
}
