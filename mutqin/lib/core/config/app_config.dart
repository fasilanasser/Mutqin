/// Central configuration for Mutqin.
///
/// Every external service is behind a flag so the demo runs fully offline with
/// mock data, and flips to live APIs by setting the values below (or by
/// `--dart-define`).
///
/// Reference documentation used for these integrations:
///   • Quran Foundation API  — https://api-docs.quran.foundation/docs/quickstart/
///   • QAF.AI (recitation AI) — https://docs.qaf.ai/
///   • QUL (Mushaf / fonts / layouts) — https://qul.tarteel.ai/docs
///                                      https://qul.tarteel.ai/resources
class AppConfig {
  AppConfig._();

  // ---------------------------------------------------------------------------
  // Feature flags
  // ---------------------------------------------------------------------------

  /// When false the app uses [MockQuranRepository] / [MockTafseerRepository].
  /// Set to true once credentials are configured below.
  static const bool useLiveApis = bool.fromEnvironment('MUTQIN_LIVE', defaultValue: false);

  /// Enables real audio streaming through just_audio. When false a simulated
  /// player is used so the demo works with no network.
  static const bool useRealAudio = bool.fromEnvironment('MUTQIN_AUDIO', defaultValue: false);

  /// Enables Supabase auth + cloud sync. Guest mode always works.
  static const bool useSupabase = bool.fromEnvironment('MUTQIN_SUPABASE', defaultValue: false);

  // ---------------------------------------------------------------------------
  // Quran Foundation API  (https://api-docs.quran.foundation/docs/quickstart/)
  // ---------------------------------------------------------------------------
  // Auth is OAuth2 client-credentials. Create an app at
  // https://api-docs.quran.foundation/ then exchange client id/secret for a
  // bearer token (see lib/data/services/quran_foundation_api.dart).
  static const String qfBaseUrl = 'https://api.quran.foundation';
  static const String qfAuthUrl = 'https://prelive-oauth2.quran.foundation/oauth2/token';
  static const String qfClientId = String.fromEnvironment('QF_CLIENT_ID');
  static const String qfClientSecret = String.fromEnvironment('QF_CLIENT_SECRET');

  // ---------------------------------------------------------------------------
  // QAF.AI  (https://docs.qaf.ai/)  — tajweed / recitation analysis
  // ---------------------------------------------------------------------------
  static const String qafBaseUrl = 'https://api.qaf.ai';
  static const String qafApiKey = String.fromEnvironment('QAF_API_KEY');

  // ---------------------------------------------------------------------------
  // QUL  (https://qul.tarteel.ai/docs) — Mushaf layouts, fonts, page images
  // ---------------------------------------------------------------------------
  /// Base URL of the 15-line Madinah Mushaf page images you downloaded from
  /// https://qul.tarteel.ai/resources/mushaf-layout/15
  /// e.g. 'https://your-cdn.example.com/mushaf/15-lines'
  static const String qulPageImageBase = String.fromEnvironment('QUL_IMAGE_BASE');

  /// QUL audio CDN for ayah-by-ayah recitations.
  static const String qulAudioBase = 'https://audio.qurancdn.com';

  // ---------------------------------------------------------------------------
  // Supabase (optional accounts / sync)
  // ---------------------------------------------------------------------------
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  // ---------------------------------------------------------------------------
  // Mushaf constants
  // ---------------------------------------------------------------------------
  static const int totalPages = 604;
  static const int linesPerPage = 15;
  static const int totalJuz = 30;

  /// First page of each juz in the Madinah Mushaf.
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static int juzForPage(int page) {
    for (var i = juzStartPages.length - 1; i >= 0; i--) {
      if (page >= juzStartPages[i]) return i + 1;
    }
    return 1;
  }
}
