import '../../data/models/models.dart';

/// Mock Qur'an corpus used when [AppConfig.useLiveApis] is false.
///
/// Text is Uthmani script. In production this is replaced by
/// `GET /content/api/v4/verses/by_page/{page}` on the Quran Foundation API
/// (https://api-docs.quran.foundation/docs/quickstart/) and the 15-line
/// Madinah Mushaf page images from QUL (https://qul.tarteel.ai/resources).
class MockQuran {
  MockQuran._();

  static const List<Surah> surahs = [
    Surah(number: 1, nameArabic: 'الفاتحة', nameEnglish: 'Al-Fatihah', meaning: 'The Opening', ayahCount: 7, revelationPlace: 'makkah', startPage: 1),
    Surah(number: 67, nameArabic: 'الملك', nameEnglish: 'Al-Mulk', meaning: 'The Sovereignty', ayahCount: 30, revelationPlace: 'makkah', startPage: 562),
    Surah(number: 78, nameArabic: 'النبأ', nameEnglish: 'An-Naba', meaning: 'The Tidings', ayahCount: 40, revelationPlace: 'makkah', startPage: 582),
    Surah(number: 87, nameArabic: 'الأعلى', nameEnglish: "Al-A'la", meaning: 'The Most High', ayahCount: 19, revelationPlace: 'makkah', startPage: 591),
    Surah(number: 93, nameArabic: 'الضحى', nameEnglish: 'Ad-Duha', meaning: 'The Morning Hours', ayahCount: 11, revelationPlace: 'makkah', startPage: 596),
    Surah(number: 97, nameArabic: 'القدر', nameEnglish: 'Al-Qadr', meaning: 'The Power', ayahCount: 5, revelationPlace: 'makkah', startPage: 598),
    Surah(number: 99, nameArabic: 'الزلزلة', nameEnglish: 'Az-Zalzalah', meaning: 'The Earthquake', ayahCount: 8, revelationPlace: 'madinah', startPage: 599),
    Surah(number: 100, nameArabic: 'العاديات', nameEnglish: "Al-'Adiyat", meaning: 'The Courser', ayahCount: 11, revelationPlace: 'makkah', startPage: 599),
    Surah(number: 101, nameArabic: 'القارعة', nameEnglish: "Al-Qari'ah", meaning: 'The Calamity', ayahCount: 11, revelationPlace: 'makkah', startPage: 600),
    Surah(number: 102, nameArabic: 'التكاثر', nameEnglish: 'At-Takathur', meaning: 'The Rivalry', ayahCount: 8, revelationPlace: 'makkah', startPage: 600),
    Surah(number: 103, nameArabic: 'العصر', nameEnglish: 'Al-Asr', meaning: 'The Declining Day', ayahCount: 3, revelationPlace: 'makkah', startPage: 601),
    Surah(number: 105, nameArabic: 'الفيل', nameEnglish: 'Al-Fil', meaning: 'The Elephant', ayahCount: 5, revelationPlace: 'makkah', startPage: 601),
    Surah(number: 106, nameArabic: 'قريش', nameEnglish: 'Quraysh', meaning: 'Quraysh', ayahCount: 4, revelationPlace: 'makkah', startPage: 602),
    Surah(number: 107, nameArabic: 'الماعون', nameEnglish: "Al-Ma'un", meaning: 'The Small Kindnesses', ayahCount: 7, revelationPlace: 'makkah', startPage: 602),
    Surah(number: 108, nameArabic: 'الكوثر', nameEnglish: 'Al-Kawthar', meaning: 'The Abundance', ayahCount: 3, revelationPlace: 'makkah', startPage: 602),
    Surah(number: 109, nameArabic: 'الكافرون', nameEnglish: 'Al-Kafirun', meaning: 'The Disbelievers', ayahCount: 6, revelationPlace: 'makkah', startPage: 603),
    Surah(number: 110, nameArabic: 'النصر', nameEnglish: 'An-Nasr', meaning: 'The Divine Support', ayahCount: 3, revelationPlace: 'madinah', startPage: 603),
    Surah(number: 112, nameArabic: 'الإخلاص', nameEnglish: 'Al-Ikhlas', meaning: 'Sincerity', ayahCount: 4, revelationPlace: 'makkah', startPage: 604),
    Surah(number: 113, nameArabic: 'الفلق', nameEnglish: 'Al-Falaq', meaning: 'The Daybreak', ayahCount: 5, revelationPlace: 'makkah', startPage: 604),
    Surah(number: 114, nameArabic: 'الناس', nameEnglish: 'An-Nas', meaning: 'Mankind', ayahCount: 6, revelationPlace: 'makkah', startPage: 604),


  ];

  static Surah surahByNumber(int n) =>
      surahs.firstWhere((s) => s.number == n, orElse: () => surahs.first);

  // ---------------------------------------------------------------------------
  // Ayah text
  // ---------------------------------------------------------------------------

  static const Map<int, List<String>> _text = {
    1: [
      'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ',
      'ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      'مَٰلِكِ يَوْمِ ٱلدِّينِ',
      'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      'ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ',
      'صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ',
    ],
    67: [
      'تَبَٰرَكَ ٱلَّذِى بِيَدِهِ ٱلْمُلْكُ وَهُوَ عَلَىٰ كُلِّ شَىْءٍ قَدِيرٌ',
      'ٱلَّذِى خَلَقَ ٱلْمَوْتَ وَٱلْحَيَٰوةَ لِيَبْلُوَكُمْ أَيُّكُمْ أَحْسَنُ عَمَلًا ۚ وَهُوَ ٱلْعَزِيزُ ٱلْغَفُورُ',
      'ٱلَّذِى خَلَقَ سَبْعَ سَمَٰوَٰتٍ طِبَاقًا ۖ مَّا تَرَىٰ فِى خَلْقِ ٱلرَّحْمَٰنِ مِن تَفَٰوُتٍ ۖ فَٱرْجِعِ ٱلْبَصَرَ هَلْ تَرَىٰ مِن فُطُورٍ',
      'ثُمَّ ٱرْجِعِ ٱلْبَصَرَ كَرَّتَيْنِ يَنقَلِبْ إِلَيْكَ ٱلْبَصَرُ خَاسِئًا وَهُوَ حَسِيرٌ',
      'وَلَقَدْ زَيَّنَّا ٱلسَّمَآءَ ٱلدُّنْيَا بِمَصَٰبِيحَ وَجَعَلْنَٰهَا رُجُومًا لِّلشَّيَٰطِينِ ۖ وَأَعْتَدْنَا لَهُمْ عَذَابَ ٱلسَّعِيرِ',
    ],
    97: [
      'إِنَّآ أَنزَلْنَٰهُ فِى لَيْلَةِ ٱلْقَدْرِ',
      'وَمَآ أَدْرَىٰكَ مَا لَيْلَةُ ٱلْقَدْرِ',
      'لَيْلَةُ ٱلْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ',
      'تَنَزَّلُ ٱلْمَلَٰٓئِكَةُ وَٱلرُّوحُ فِيهَا بِإِذْنِ رَبِّهِم مِّن كُلِّ أَمْرٍ',
      'سَلَٰمٌ هِىَ حَتَّىٰ مَطْلَعِ ٱلْفَجْرِ',
    ],
    99: [
      'إِذَا زُلْزِلَتِ ٱلْأَرْضُ زِلْزَالَهَا',
      'وَأَخْرَجَتِ ٱلْأَرْضُ أَثْقَالَهَا',
      'وَقَالَ ٱلْإِنسَٰنُ مَا لَهَا',
      'يَوْمَئِذٍ تُحَدِّثُ أَخْبَارَهَا',
      'بِأَنَّ رَبَّكَ أَوْحَىٰ لَهَا',
      'يَوْمَئِذٍ يَصْدُرُ ٱلنَّاسُ أَشْتَاتًا لِّيُرَوْا أَعْمَٰلَهُمْ',
      'فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُۥ',
      'وَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ شَرًّا يَرَهُۥ',
    ],
    100: [
      'وَٱلْعَٰدِيَٰتِ ضَبْحًا',
      'فَٱلْمُورِيَٰتِ قَدْحًا',
      'فَٱلْمُغِيرَٰتِ صُبْحًا',
      'فَأَثَرْنَ بِهِۦ نَقْعًا',
      'فَوَسَطْنَ بِهِۦ جَمْعًا',
      'إِنَّ ٱلْإِنسَٰنَ لِرَبِّهِۦ لَكَنُودٌ',
      'وَإِنَّهُۥ عَلَىٰ ذَٰلِكَ لَشَهِيدٌ',
      'وَإِنَّهُۥ لِحُبِّ ٱلْخَيْرِ لَشَدِيدٌ',
      'أَفَلَا يَعْلَمُ إِذَا بُعْثِرَ مَا فِى ٱلْقُبُورِ',
      'وَحُصِّلَ مَا فِى ٱلصُّدُورِ',
      'إِنَّ رَبَّهُم بِهِمْ يَوْمَئِذٍ لَّخَبِيرٌ',
    ],
    101: [
      'ٱلْقَارِعَةُ',
      'مَا ٱلْقَارِعَةُ',
      'وَمَآ أَدْرَىٰكَ مَا ٱلْقَارِعَةُ',
      'يَوْمَ يَكُونُ ٱلنَّاسُ كَٱلْفَرَاشِ ٱلْمَبْثُوثِ',
      'وَتَكُونُ ٱلْجِبَالُ كَٱلْعِهْنِ ٱلْمَنفُوشِ',
      'فَأَمَّا مَن ثَقُلَتْ مَوَٰزِينُهُۥ',
      'فَهُوَ فِى عِيشَةٍ رَّاضِيَةٍ',
      'وَأَمَّا مَنْ خَفَّتْ مَوَٰزِينُهُۥ',
      'فَأُمُّهُۥ هَاوِيَةٌ',
      'وَمَآ أَدْرَىٰكَ مَا هِيَهْ',
      'نَارٌ حَامِيَةٌ',
    ],
    102: [
      'أَلْهَىٰكُمُ ٱلتَّكَاثُرُ',
      'حَتَّىٰ زُرْتُمُ ٱلْمَقَابِرَ',
      'كَلَّا سَوْفَ تَعْلَمُونَ',
      'ثُمَّ كَلَّا سَوْفَ تَعْلَمُونَ',
      'كَلَّا لَوْ تَعْلَمُونَ عِلْمَ ٱلْيَقِينِ',
      'لَتَرَوُنَّ ٱلْجَحِيمَ',
      'ثُمَّ لَتَرَوُنَّهَا عَيْنَ ٱلْيَقِينِ',
      'ثُمَّ لَتُسْـَٔلُنَّ يَوْمَئِذٍ عَنِ ٱلنَّعِيمِ',
    ],
    103: [
      'وَٱلْعَصْرِ',
      'إِنَّ ٱلْإِنسَٰنَ لَفِى خُسْرٍ',
      'إِلَّا ٱلَّذِينَ آمَنُوا وَعَمِلُوا ٱلصَّٰلِحَٰتِ وَتَوَاصَوْا بِٱلْحَقِّ وَتَوَاصَوْا بِٱلصَّبْرِ',
    ],
    105: [
      'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَٰبِ ٱلْفِيلِ',
      'أَلَمْ يَجْعَلْ كَيْدَهُمْ فِى تَضْلِيلٍ',
      'وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيلَ',
      'تَرْمِيهِم بِحِجَارَةٍ مِّن سِجِّيلٍ',
      'فَجَعَلَهُمْ كَعَصْفٍ مَّأْكُولٍ',
    ],
    106: [
      'لِإِيلَٰفِ قُرَيْشٍ',
      'إِيلَٰفِهِمْ رِحْلَةَ ٱلشِّتَآءِ وَٱلصَّيْفِ',
      'فَلْيَعْبُدُوا رَبَّ هَٰذَا ٱلْبَيْتِ',
      'ٱلَّذِى أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ',
    ],
    107: [
      'أَرَأَيْتَ ٱلَّذِى يُكَذِّبُ بِٱلدِّينِ',
      'فَذَٰلِكَ ٱلَّذِى يَدُعُّ ٱلْيَتِيمَ',
      'وَلَا يَحُضُّ عَلَىٰ طَعَامِ ٱلْمِسْكِينِ',
      'فَوَيْلٌ لِّلْمُصَلِّينَ',
      'ٱلَّذِينَ هُمْ عَن صَلَاتِهِمْ سَاهُونَ',
      'ٱلَّذِينَ هُمْ يُرَآءُونَ',
      'وَيَمْنَعُونَ ٱلْمَاعُونَ',
    ],
    108: [
      'إِنَّآ أَعْطَيْنَٰكَ ٱلْكَوْثَرَ',
      'فَصَلِّ لِرَبِّكَ وَٱنْحَرْ',
      'إِنَّ شَانِئَكَ هُوَ ٱلْأَبْتَرُ',
    ],
    109: [
      'قُلْ يَٰٓأَيُّهَا ٱلْكَٰفِرُونَ',
      'لَآ أَعْبُدُ مَا تَعْبُدُونَ',
      'وَلَآ أَنتُمْ عَٰبِدُونَ مَآ أَعْبُدُ',
      'وَلَآ أَنَا۠ عَابِدٌ مَّا عَبَدتُّمْ',
      'وَلَآ أَنتُمْ عَٰبِدُونَ مَآ أَعْبُدُ',
      'لَكُمْ دِينُكُمْ وَلِىَ دِينِ',
    ],
    110: [
      'إِذَا جَآءَ نَصْرُ ٱللَّهِ وَٱلْفَتْحُ',
      'وَرَأَيْتَ ٱلنَّاسَ يَدْخُلُونَ فِى دِينِ ٱللَّهِ أَفْوَاجًا',
      'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَٱسْتَغْفِرْهُ ۚ إِنَّهُۥ كَانَ تَوَّابًا',
    ],
    112: [
      'قُلْ هُوَ ٱللَّهُ أَحَدٌ',
      'ٱللَّهُ ٱلصَّمَدُ',
      'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      'وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌ',
    ],
    113: [
      'قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ',
      'مِن شَرِّ مَا خَلَقَ',
      'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
      'وَمِن شَرِّ ٱلنَّفَّٰثَٰتِ فِى ٱلْعُقَدِ',
      'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
    ],
    114: [
      'قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ',
      'مَلِكِ ٱلنَّاسِ',
      'إِلَٰهِ ٱلنَّاسِ',
      'مِن شَرِّ ٱلْوَسْوَاسِ ٱلْخَنَّاسِ',
      'ٱلَّذِى يُوَسْوِسُ فِى صُدُورِ ٱلنَّاسِ',
      'مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ',
    ],
  };

  static const Map<int, List<String>> _translation = {
    1: [
      'In the name of Allah, the Entirely Merciful, the Especially Merciful.',
      'All praise is due to Allah, Lord of the worlds.',
      'The Entirely Merciful, the Especially Merciful.',
      'Sovereign of the Day of Recompense.',
      'It is You we worship and You we ask for help.',
      'Guide us to the straight path.',
      'The path of those upon whom You have bestowed favour, not of those who have earned Your anger, nor of those who went astray.',
    ],
    67: [
      'Blessed is He in whose hand is dominion, and He is over all things competent.',
      'He who created death and life to test you as to which of you is best in deed, and He is the Exalted in Might, the Forgiving.',
      'He who created seven heavens in layers. You do not see in the creation of the Most Merciful any inconsistency. So return your vision; do you see any breaks?',
      'Then return your vision twice again. Your vision will return to you humbled while it is fatigued.',
      'And We have certainly beautified the nearest heaven with lamps and made them missiles against the devils, and We have prepared for them the punishment of the Blaze.',
    ],
    103: [
      'By time.',
      'Indeed, mankind is in loss.',
      'Except for those who have believed and done righteous deeds and advised each other to truth and advised each other to patience.',
    ],
    112: [
      'Say, He is Allah, the One.',
      'Allah, the Eternal Refuge.',
      'He neither begets nor is born.',
      'Nor is there to Him any equivalent.',
    ],
  };

  /// Page → surah number(s) present on that page (Madinah Mushaf, Juz 29–30).
  static const Map<int, List<int>> _pageMap = {
    562: [67],
    582: [78],
    591: [87],
    596: [93],
    598: [97],
    599: [99, 100],
    600: [101, 102],
    601: [103, 105],
    602: [106, 107, 108],
    603: [109, 110],
    604: [112, 113, 114],
  };

  static List<Ayah> ayahsForSurah(int surahNumber) {
    final texts = _text[surahNumber] ?? const <String>[];
    final translations = _translation[surahNumber];
    final surah = surahByNumber(surahNumber);
    return List.generate(texts.length, (i) {
      return Ayah(
        surahNumber: surahNumber,
        numberInSurah: i + 1,
        textUthmani: texts[i],
        page: surah.startPage,
        juz: surah.startPage >= 582 ? 30 : 29,
        translation: translations != null && i < translations.length ? translations[i] : null,
      );
    });
  }

  static MushafPage page(int pageNumber) {
    final surahNumbers = _pageMap[pageNumber] ?? const <int>[];
    final ayahs = <Ayah>[];
    for (final n in surahNumbers) {
      ayahs.addAll(ayahsForSurah(n));
    }
    final first = surahNumbers.isEmpty ? null : surahByNumber(surahNumbers.first);
    return MushafPage(
      pageNumber: pageNumber,
      juz: pageNumber >= 582 ? 30 : (pageNumber >= 562 ? 29 : 1),
      surahName: first?.nameEnglish ?? '—',
      surahNameArabic: first?.nameArabic ?? '—',
      ayahs: ayahs,
    );
  }

  /// All ayahs the demo knows about — used by Revision Mode's random picker.
  static List<Ayah> get allAyahs {
    final list = <Ayah>[];
    for (final n in _text.keys) {
      list.addAll(ayahsForSurah(n));
    }
    return list;
  }

  static List<Ayah> ayahsInRange({required int fromSurah, required int toSurah}) {
    final list = <Ayah>[];
    for (final s in surahs) {
      if (s.number >= fromSurah && s.number <= toSurah) {
        list.addAll(ayahsForSurah(s.number));
      }
    }
    return list;
  }

  // ---------------------------------------------------------------------------
  // Reciters
  // ---------------------------------------------------------------------------

  static const List<Reciter> reciters = [
    Reciter(id: 7, name: 'Mishary Alafasy', arabicName: 'مشاري العفاسي', style: 'Murattal', accent: 0xFF2F7CF6),
    Reciter(id: 2, name: 'Abdul Basit', arabicName: 'عبد الباسط', style: 'Mujawwad', accent: 0xFF1FA97A),
    Reciter(id: 5, name: 'Saad Al-Ghamdi', arabicName: 'سعد الغامدي', style: 'Murattal', accent: 0xFF7C5CF6),
    Reciter(id: 9, name: 'Maher Al-Muaiqly', arabicName: 'ماهر المعيقلي', style: 'Murattal', accent: 0xFFF2994A),
    Reciter(id: 3, name: 'Abdur-Rahman As-Sudais', arabicName: 'عبدالرحمن السديس', style: 'Murattal', accent: 0xFFE5484D),
    Reciter(id: 12, name: 'Yasser Al-Dosari', arabicName: 'ياسر الدوسري', style: 'Murattal', accent: 0xFF0EA5A5),
  ];

  static Reciter reciterById(int id) =>
      reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
}
