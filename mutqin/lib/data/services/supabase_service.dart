import '../../core/config/app_config.dart';

/// Optional account layer.
///
/// Mutqin is **guest-first**: nothing here runs unless the user explicitly
/// signs in. When [AppConfig.useSupabase] is false (the default) the app is
/// fully functional offline and all progress lives in SharedPreferences.
///
/// To enable sync:
///   1. Create a Supabase project and run `supabase/schema.sql`
///   2. `flutter run --dart-define=MUTQIN_SUPABASE=true \
///        --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
///
/// Tables expected: profiles, goals, notes, sessions, playlists, khatmah.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  bool _initialized = false;
  bool get isEnabled => AppConfig.useSupabase;
  bool get isSignedIn => _initialized && _userId != null;

  String? _userId;
  String? get userId => _userId;

  /// Call once from `main()`.
  Future<void> init() async {
    if (!AppConfig.useSupabase) return;
    if (AppConfig.supabaseUrl.isEmpty || AppConfig.supabaseAnonKey.isEmpty) return;
    // Uncomment once supabase_flutter is configured:
    //
    // await Supabase.initialize(
    //   url: AppConfig.supabaseUrl,
    //   anonKey: AppConfig.supabaseAnonKey,
    // );
    // Supabase.instance.client.auth.onAuthStateChange.listen((state) {
    //   _userId = state.session?.user.id;
    // });
    _initialized = true;
  }

  Future<bool> signInWithEmail(String email, String password) async {
    if (!isEnabled) return false;
    // final res = await Supabase.instance.client.auth
    //     .signInWithPassword(email: email, password: password);
    // _userId = res.user?.id;
    return false;
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    if (!isEnabled) return false;
    // final res = await Supabase.instance.client.auth
    //     .signUp(email: email, password: password);
    // _userId = res.user?.id;
    return false;
  }

  Future<void> signOut() async {
    // await Supabase.instance.client.auth.signOut();
    _userId = null;
  }

  /// Pushes the local snapshot to the cloud. No-op in guest mode.
  Future<void> sync(Map<String, dynamic> snapshot) async {
    if (!isSignedIn) return;
    // await Supabase.instance.client.from('profiles').upsert({
    //   'id': _userId,
    //   'snapshot': snapshot,
    //   'updated_at': DateTime.now().toIso8601String(),
    // });
  }
}
