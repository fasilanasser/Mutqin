import '../../data/models/models.dart';

/// Mock study content. In production these come from the Quran Foundation
/// tafsir resources (`/content/api/v4/resources/tafsirs` +
/// `/content/api/v4/tafsirs/{id}/by_ayah/{key}`) and the QUL translation
/// catalogue.
class StudyData {
  StudyData._();

  static const List<TafseerEntry> tafseer = [
    TafseerEntry(
      id: 't1',
      title: 'The Opening of the Book',
      scholar: 'Ibn Kathir',
      scholarBio: 'Ismaʿil ibn ʿUmar ibn Kathir (d. 774 AH) — Damascene mufassir known for his '
          'narrative tafsir combining hadith, Companion reports and linguistic analysis.',
      surahName: 'Al-Fatihah',
      ayahRange: '1–7',
      readingMinutes: 6,
      body: 'Al-Fatihah is the greatest surah of the Qur\'an. It opens with the praise of Allah, '
          'moves to the servant\'s declaration of exclusive worship, and closes with the request '
          'for guidance upon the straight path. The scholars note that the entire Qur\'an is '
          'summarised within it: praise, worship, and supplication.\n\n'
          'The phrase "Guide us to the straight path" is a request for steadfastness upon what '
          'has already been known — a prayer the believer repeats in every unit of prayer.',
      references: [
        'Sahih al-Bukhari 4474',
        'Tafsir Ibn Kathir, vol. 1, p. 24',
        'Al-Tabari, Jamiʿ al-Bayan 1/55',
      ],
    ),
    TafseerEntry(
      id: 't2',
      title: 'Sovereignty and Trial',
      scholar: 'Al-Tabari',
      scholarBio: 'Abu Jaʿfar Muhammad ibn Jarir al-Tabari (d. 310 AH) — author of the earliest '
          'surviving comprehensive tafsir, renowned for transmitting chains of interpretation.',
      surahName: 'Al-Mulk',
      ayahRange: '1–5',
      readingMinutes: 5,
      body: 'The surah opens by declaring the absolute sovereignty of Allah, then immediately '
          'explains the purpose of creation: "that He may test you as to which of you is best in '
          'deed." Life and death are framed as instruments of examination rather than ends in '
          'themselves.\n\nThe repeated command to "return your vision" is a rhetorical challenge — '
          'look again, and again, and you will find no flaw in the creation of the Most Merciful.',
      references: [
        'Jamiʿ al-Bayan 29/3',
        'Sunan al-Tirmidhi 2891 (virtues of Al-Mulk)',
      ],
    ),
    TafseerEntry(
      id: 't3',
      title: 'The Night of Decree',
      scholar: 'Al-Qurtubi',
      scholarBio: 'Abu ʿAbdullah al-Qurtubi (d. 671 AH) — Andalusian scholar whose tafsir is '
          'celebrated for its legal and linguistic precision.',
      surahName: 'Al-Qadr',
      ayahRange: '1–5',
      readingMinutes: 4,
      body: 'The surah honours the night in which the Qur\'an was sent down, describing it as '
          'better than a thousand months. The descent of the angels and the Spirit "by permission '
          'of their Lord for every matter" indicates the density of divine decree on that night.\n\n'
          'It closes with "Peace it is until the emergence of dawn" — a peace that is not merely '
          'the absence of conflict, but an active, encompassing tranquillity.',
      references: [
        'Al-Jamiʿ li Ahkam al-Qur\'an 20/130',
        'Sahih Muslim 762',
      ],
    ),
  ];

  static const List<VideoLesson> videos = [
    VideoLesson(
      id: 'v1',
      title: 'Tajweed Foundations: Makharij',
      scholar: 'Sh. Ahmed Al-Yusuf',
      duration: Duration(minutes: 18),
      topic: 'Tajweed',
    ),
    VideoLesson(
      id: 'v2',
      title: 'Memorization Method That Sticks',
      scholar: 'Sh. Fatima Rahman',
      duration: Duration(minutes: 24),
      topic: 'Memorization',
    ),
    VideoLesson(
      id: 'v3',
      title: 'Understanding Juz 29',
      scholar: 'Sh. Omar Haddad',
      duration: Duration(minutes: 31),
      topic: 'Tafseer',
    ),
  ];

  static const List<Translation> translations = [
    Translation(id: 'en-sahih', name: 'Sahih International', language: 'English', author: 'Saheeh International'),
    Translation(id: 'en-clear', name: 'The Clear Quran', language: 'English', author: 'Dr. Mustafa Khattab'),
    Translation(id: 'fr-hamidullah', name: 'Le Saint Coran', language: 'French', author: 'Muhammad Hamidullah'),
    Translation(id: 'id-kemenag', name: 'Al-Qur\'an Kemenag', language: 'Indonesian', author: 'Kemenag RI'),
    Translation(id: 'ur-jalandhry', name: 'Tafsir-e-Usmani', language: 'Urdu', author: 'Shabbir Ahmed Usmani'),
  ];

  static const List<Scholar> scholars = [
    Scholar(name: 'Ibn Kathir', specialty: 'Narrative Tafsir', era: '774 AH'),
    Scholar(name: 'Al-Tabari', specialty: 'Transmitted Tafsir', era: '310 AH'),
    Scholar(name: 'Al-Qurtubi', specialty: 'Legal Tafsir', era: '671 AH'),
    Scholar(name: 'Ar-Razi', specialty: 'Theological Tafsir', era: '606 AH'),
  ];
}

class Scholar {
  const Scholar({required this.name, required this.specialty, required this.era});

  final String name;
  final String specialty;
  final String era;
}
