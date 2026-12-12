import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/models.dart';
import '../data/services/supabase_service.dart';

/// Single source of truth for everything that isn't audio or the Mushaf.
///
/// Guest-first: all state persists locally through SharedPreferences. When the
/// user signs in (optional) the same snapshot is pushed to Supabase.
class AppState extends ChangeNotifier {
  AppState();

  static const _kOnboarding = 'mutqin.onboarding';
  static const _kTheme = 'mutqin.theme';
  static const _kUsername = 'mutqin.username';
  static const _kGuest = 'mutqin.guest';
  static const _kGoals = 'mutqin.goals';
  static const _kNotes = 'mutqin.notes';
  static const _kSessions = 'mutqin.sessions';
  static const _kPlaylists = 'mutqin.playlists';
  static const _kStats = 'mutqin.stats';
  static const _kBookmarks = 'mutqin.bookmarks';
  static const _kLastPage = 'mutqin.lastPage';

  SharedPreferences? _prefs;

  // ---------------------------------------------------------------------------
  // Identity
  // ---------------------------------------------------------------------------
  bool onboardingComplete = false;
  bool isGuest = true;
  String? username;

  String get displayName => (username == null || username!.isEmpty) ? 'Friend' : username!;

  // ---------------------------------------------------------------------------
  // Appearance
  // ---------------------------------------------------------------------------
  ThemeMode themeMode = ThemeMode.system;
  bool get isDark => themeMode == ThemeMode.dark;

  // ---------------------------------------------------------------------------
  // Core stats (mirrors the Home screen in the concept)
  // ---------------------------------------------------------------------------
  int streakDays = 12;
  int pagesRead = 304;
  double hoursRecited = 12.4;
  int revisionSessions = 87;
  int lessonsCompleted = 36;

  int khatmahPagesRead = 204;
  int khatmahTotalPages = 604;
  double get khatmahProgress => khatmahTotalPages == 0 ? 0 : khatmahPagesRead / khatmahTotalPages;

  int lastReadPage = 579;
  String lastReadJuz = 'Juz 29';
  String lastReadSurah = 'Al-Mulk';

  // ---------------------------------------------------------------------------
  // Collections
  // ---------------------------------------------------------------------------
  List<Goal> goals = [];
  List<NoteItem> notes = [];
  List<SessionRecord> sessions = [];
  List<Playlist> playlists = [];
  Set<int> bookmarkedPages = {};

  List<Achievement> get achievements => [
        Achievement(
          id: 'streak7',
          title: '7-Day Consistency',
          description: 'Completed 7 days of Qur\'an activity',
          progress: (streakDays / 7).clamp(0.0, 1.0),
          icon: 'flame',
          unlocked: streakDays >= 7,
        ),
        Achievement(
          id: 'pages100',
          title: '100 Pages Read',
          description: 'You\'ve read 100 pages in Mutqin',
          progress: (pagesRead / 100).clamp(0.0, 1.0),
          icon: 'book',
          unlocked: pagesRead >= 100,
        ),
        Achievement(
          id: 'firstRevision',
          title: 'First Revision Milestone',
          description: 'Completed 10 revision sessions',
          progress: (revisionSessions / 10).clamp(0.0, 1.0),
          icon: 'award',
          unlocked: revisionSessions >= 10,
        ),
        Achievement(
          id: 'khatmah',
          title: 'Khatmah Journey',
          description: 'Reach 50% of the Qur\'an',
          progress: (khatmahProgress / 0.5).clamp(0.0, 1.0),
          icon: 'target',
          unlocked: khatmahProgress >= 0.5,
        ),
      ];

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    onboardingComplete = p.getBool(_kOnboarding) ?? false;
    isGuest = p.getBool(_kGuest) ?? true;
    username = p.getString(_kUsername);
    themeMode = switch (p.getString(_kTheme)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    streakDays = p.getInt('${_kStats}streak') ?? streakDays;
    pagesRead = p.getInt('${_kStats}pages') ?? pagesRead;
    hoursRecited = p.getDouble('${_kStats}hours') ?? hoursRecited;
    revisionSessions = p.getInt('${_kStats}revisions') ?? revisionSessions;
    lessonsCompleted = p.getInt('${_kStats}lessons') ?? lessonsCompleted;
    khatmahPagesRead = p.getInt('${_kStats}khatmah') ?? khatmahPagesRead;
    lastReadPage = p.getInt(_kLastPage) ?? lastReadPage;

    goals = _decodeList(p.getString(_kGoals), Goal.fromJson);
    notes = _decodeList(p.getString(_kNotes), NoteItem.fromJson);
    playlists = _decodeList(p.getString(_kPlaylists), Playlist.fromJson);
    bookmarkedPages = (p.getStringList(_kBookmarks) ?? const []).map(int.parse).toSet();

    if (goals.isEmpty) goals = _defaultGoals();
    if (notes.isEmpty) notes = _defaultNotes();
    if (playlists.isEmpty) playlists = _defaultPlaylists();
    if (sessions.isEmpty) sessions = _defaultSessions();

    notifyListeners();
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) fromJson) {
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _persist() async {
    final p = _prefs;
    if (p == null) return;
    await p.setBool(_kOnboarding, onboardingComplete);
    await p.setBool(_kGuest, isGuest);
    if (username != null) await p.setString(_kUsername, username!);
    await p.setString(_kTheme, themeMode.name);
    await p.setInt('${_kStats}streak', streakDays);
    await p.setInt('${_kStats}pages', pagesRead);
    await p.setDouble('${_kStats}hours', hoursRecited);
    await p.setInt('${_kStats}revisions', revisionSessions);
    await p.setInt('${_kStats}lessons', lessonsCompleted);
    await p.setInt('${_kStats}khatmah', khatmahPagesRead);
    await p.setInt(_kLastPage, lastReadPage);
    await p.setString(_kGoals, jsonEncode(goals.map((g) => g.toJson()).toList()));
    await p.setString(_kNotes, jsonEncode(notes.map((n) => n.toJson()).toList()));
    await p.setString(_kPlaylists, jsonEncode(playlists.map((p) => p.toJson()).toList()));
    await p.setStringList(_kBookmarks, bookmarkedPages.map((e) => e.toString()).toList());
    await SupabaseService.instance.sync(snapshot());
  }

  Map<String, dynamic> snapshot() => {
        'username': username,
        'streak': streakDays,
        'pagesRead': pagesRead,
        'hoursRecited': hoursRecited,
        'revisionSessions': revisionSessions,
        'lessonsCompleted': lessonsCompleted,
        'khatmahPagesRead': khatmahPagesRead,
        'goals': goals.map((g) => g.toJson()).toList(),
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------
  Future<void> completeOnboarding({bool guest = true, String? name}) async {
    onboardingComplete = true;
    isGuest = guest;
    username = name;
    notifyListeners();
    await _persist();
  }

  Future<void> setUsername(String name) async {
    username = name;
    notifyListeners();
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setLastRead({required int page, required String juz, required String surah}) async {
    lastReadPage = page;
    lastReadJuz = juz;
    lastReadSurah = surah;
    notifyListeners();
    await _persist();
  }

  Future<void> addGoal(Goal goal) async {
    goals = [...goals, goal];
    notifyListeners();
    await _persist();
  }

  Future<void> updateGoalProgress(String id, int current) async {
    goals = goals.map((g) {
      if (g.id != id) return g;
      return Goal(
        id: g.id,
        title: g.title,
        subtitle: g.subtitle,
        current: current.clamp(0, g.target),
        target: g.target,
        unit: g.unit,
        icon: g.icon,
        completed: current >= g.target,
      );
    }).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> removeGoal(String id) async {
    goals = goals.where((g) => g.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> addNote(NoteItem note) async {
    notes = [note, ...notes];
    notifyListeners();
    await _persist();
  }

  Future<void> removeNote(String id) async {
    notes = notes.where((n) => n.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> toggleBookmark(int page) async {
    if (bookmarkedPages.contains(page)) {
      bookmarkedPages = {...bookmarkedPages}..remove(page);
    } else {
      bookmarkedPages = {...bookmarkedPages, page};
    }
    notifyListeners();
    await _persist();
  }

  bool isBookmarked(int page) => bookmarkedPages.contains(page);

  /// Called at the end of a Revision / Teacher / Listen session.
  Future<void> recordSession({
    required String mode,
    required int correct,
    required int total,
    required Duration duration,
    int pagesAdvanced = 0,
  }) async {
    sessions = [
      SessionRecord(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        mode: mode,
        date: DateTime.now(),
        correct: correct,
        total: total,
        duration: duration,
      ),
      ...sessions,
    ];
    if (mode == 'Revision') revisionSessions += 1;
    if (mode == 'Teacher') lessonsCompleted += 1;
    pagesRead += pagesAdvanced;
    khatmahPagesRead = (khatmahPagesRead + pagesAdvanced).clamp(0, khatmahTotalPages);
    hoursRecited += duration.inSeconds / 3600;
    notifyListeners();
    await _persist();
  }

  Future<void> addPlaylist(Playlist playlist) async {
    playlists = [...playlists, playlist];
    notifyListeners();
    await _persist();
  }

  Future<void> togglePlaylistTrack(String playlistId, String trackId) async {
    playlists = playlists.map((p) {
      if (p.id != playlistId) return p;
      final ids = [...p.trackIds];
      if (ids.contains(trackId)) {
        ids.remove(trackId);
      } else {
        ids.add(trackId);
      }
      return Playlist(id: p.id, name: p.name, trackIds: ids, coverAccent: p.coverAccent);
    }).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> resetProgress() async {
    streakDays = 0;
    pagesRead = 0;
    hoursRecited = 0;
    revisionSessions = 0;
    lessonsCompleted = 0;
    khatmahPagesRead = 0;
    notes = [];
    goals = _defaultGoals();
    notifyListeners();
    await _persist();
  }

  // ---------------------------------------------------------------------------
  // Seed data (first launch)
  // ---------------------------------------------------------------------------
  List<Goal> _defaultGoals() => [
        Goal(
          id: 'daily',
          title: 'Daily Reading',
          subtitle: '7 pages per day',
          current: 5,
          target: 7,
          unit: 'pages',
          icon: 'book',
        ),
        Goal(
          id: 'memorization',
          title: 'Memorization',
          subtitle: 'Al-Mulk (full)',
          current: 12,
          target: 30,
          unit: 'ayat',
          icon: 'sparkle',
        ),
        Goal(
          id: 'revision',
          title: 'Revision',
          subtitle: 'Juz 29',
          current: 3,
          target: 5,
          unit: 'sessions',
          icon: 'refresh',
        ),
      ];

  List<NoteItem> _defaultNotes() => [
        NoteItem(
          id: 'n1',
          surahName: 'Al-Baqarah',
          ayahNumber: 5,
          body: 'Key meaning and reflection — the guidance is for those who believe in the unseen.',
          kind: NoteKind.note,
          page: 2,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        NoteItem(
          id: 'n2',
          surahName: 'Al-Kahf',
          ayahNumber: 10,
          body: 'Similar verse with Maryam — compare the openings.',
          kind: NoteKind.highlight,
          page: 294,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
        NoteItem(
          id: 'n3',
          surahName: 'Ya-Sin',
          ayahNumber: 36,
          body: 'Reflection on Allah\'s power — bookmark for Friday recitation.',
          kind: NoteKind.bookmark,
          page: 442,
          createdAt: DateTime.now().subtract(const Duration(days: 9)),
        ),
      ];

  List<Playlist> _defaultPlaylists() => [
        Playlist(id: 'p1', name: 'Morning Recitation', trackIds: const ['67-7', '78-7', '36-7'], coverAccent: 0),
        Playlist(id: 'p2', name: 'Juz 29 Focus', trackIds: const ['67-7', '68-7'], coverAccent: 1),
      ];

  List<SessionRecord> _defaultSessions() => List.generate(7, (i) {
        return SessionRecord(
          id: 'seed$i',
          mode: i.isEven ? 'Revision' : 'Teacher',
          date: DateTime.now().subtract(Duration(days: 6 - i)),
          correct: 7 + (i % 3),
          total: 10,
          duration: Duration(minutes: 6 + i),
        );
      });
}
