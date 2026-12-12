/// Domain models for Mutqin.
library;

class Surah {
  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.meaning,
    required this.ayahCount,
    required this.revelationPlace,
    required this.startPage,
  });

  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String meaning;
  final int ayahCount;
  final String revelationPlace;
  final int startPage;

  String get label => '$number. $nameEnglish';

  factory Surah.fromJson(Map<String, dynamic> json) => Surah(
        number: json['id'] as int? ?? json['number'] as int? ?? 0,
        nameArabic: json['name_arabic'] as String? ?? '',
        nameEnglish: json['name_simple'] as String? ?? '',
        meaning: json['translated_name'] is Map
            ? (json['translated_name']['name'] as String? ?? '')
            : (json['translated_name'] as String? ?? ''),
        ayahCount: json['verses_count'] as int? ?? 0,
        revelationPlace: json['revelation_place'] as String? ?? 'makkah',
        startPage: json['pages'] is List && (json['pages'] as List).isNotEmpty
            ? (json['pages'] as List).first as int
            : 1,
      );
}

class Ayah {
  const Ayah({
    required this.surahNumber,
    required this.numberInSurah,
    required this.textUthmani,
    required this.page,
    required this.juz,
    this.translation,
    this.transliteration,
  });

  final int surahNumber;
  final int numberInSurah;
  final String textUthmani;
  final int page;
  final int juz;
  final String? translation;
  final String? transliteration;

  String get key => '$surahNumber:$numberInSurah';

  factory Ayah.fromJson(Map<String, dynamic> json, {int surahNumber = 0}) => Ayah(
        surahNumber: surahNumber,
        numberInSurah: json['verse_number'] as int? ?? json['numberInSurah'] as int? ?? 0,
        textUthmani: json['text_uthmani'] as String? ?? json['text'] as String? ?? '',
        page: json['page_number'] as int? ?? json['page'] as int? ?? 1,
        juz: json['juz_number'] as int? ?? json['juz'] as int? ?? 1,
        translation: json['translation'] as String?,
        transliteration: json['transliteration'] as String?,
      );
}

/// One rendered page of the Madinah Mushaf.
class MushafPage {
  const MushafPage({
    required this.pageNumber,
    required this.juz,
    required this.surahName,
    required this.surahNameArabic,
    required this.ayahs,
  });

  final int pageNumber;
  final int juz;
  final String surahName;
  final String surahNameArabic;
  final List<Ayah> ayahs;

  bool get isAvailable => ayahs.isNotEmpty;
}

class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.style,
    required this.accent,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String arabicName;
  final String style;
  final int accent;
  final String? imageUrl;
}

class AudioTrack {
  const AudioTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.url,
    this.reciterId,
  });

  final String id;
  final String title;
  final String subtitle;
  final Duration duration;
  final String? url;
  final int? reciterId;

  String get durationLabel {
    final m = duration.inMinutes;
    final s = duration.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class Goal {
  Goal({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.current,
    required this.target,
    required this.unit,
    required this.icon,
    this.completed = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final int current;
  final int target;
  final String unit;
  final String icon;
  bool completed;

  double get progress => target == 0 ? 0 : (current / target).clamp(0.0, 1.0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'current': current,
        'target': target,
        'unit': unit,
        'icon': icon,
        'completed': completed,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        current: json['current'] as int? ?? 0,
        target: json['target'] as int? ?? 1,
        unit: json['unit'] as String? ?? '',
        icon: json['icon'] as String? ?? 'target',
        completed: json['completed'] as bool? ?? false,
      );
}

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.icon,
    this.unlocked = false,
  });

  final String id;
  final String title;
  final String description;
  final double progress;
  final String icon;
  final bool unlocked;
}

enum NoteKind { note, highlight, bookmark }

class NoteItem {
  NoteItem({
    required this.id,
    required this.surahName,
    required this.ayahNumber,
    required this.body,
    required this.kind,
    required this.page,
    required this.createdAt,
  });

  final String id;
  final String surahName;
  final int ayahNumber;
  final String body;
  final NoteKind kind;
  final int page;
  final DateTime createdAt;

  String get reference => '$surahName • Ayah $ayahNumber';

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'body': body,
        'kind': kind.name,
        'page': page,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
        id: json['id'] as String,
        surahName: json['surahName'] as String,
        ayahNumber: json['ayahNumber'] as int,
        body: json['body'] as String? ?? '',
        kind: NoteKind.values.firstWhere(
          (k) => k.name == json['kind'],
          orElse: () => NoteKind.note,
        ),
        page: json['page'] as int? ?? 1,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.mode,
    required this.date,
    required this.correct,
    required this.total,
    required this.duration,
  });

  final String id;
  final String mode;
  final DateTime date;
  final int correct;
  final int total;
  final Duration duration;

  double get accuracy => total == 0 ? 0 : correct / total;
}

class Playlist {
  Playlist({required this.id, required this.name, required this.trackIds, this.coverAccent = 0});

  final String id;
  final String name;
  final List<String> trackIds;
  final int coverAccent;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'trackIds': trackIds,
        'coverAccent': coverAccent,
      };

  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        id: json['id'] as String,
        name: json['name'] as String,
        trackIds: (json['trackIds'] as List?)?.cast<String>() ?? const [],
        coverAccent: json['coverAccent'] as int? ?? 0,
      );
}

class TafseerEntry {
  const TafseerEntry({
    required this.id,
    required this.title,
    required this.scholar,
    required this.scholarBio,
    required this.surahName,
    required this.ayahRange,
    required this.body,
    required this.references,
    this.readingMinutes = 4,
  });

  final String id;
  final String title;
  final String scholar;
  final String scholarBio;
  final String surahName;
  final String ayahRange;
  final String body;
  final List<String> references;
  final int readingMinutes;
}

class VideoLesson {
  const VideoLesson({
    required this.id,
    required this.title,
    required this.scholar,
    required this.duration,
    required this.topic,
  });

  final String id;
  final String title;
  final String scholar;
  final Duration duration;
  final String topic;
}

class Translation {
  const Translation({required this.id, required this.name, required this.language, required this.author});

  final String id;
  final String name;
  final String language;
  final String author;
}
