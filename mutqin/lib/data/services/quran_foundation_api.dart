import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';

/// Client for the Quran Foundation API.
///
/// Reference: https://api-docs.quran.foundation/docs/quickstart/
///
/// Auth flow (OAuth2 client credentials):
///   1. Create an app at https://api-docs.quran.foundation/
///   2. Exchange client id + secret at [AppConfig.qfAuthUrl] for a bearer token
///   3. Send `Authorization: Bearer <token>` on every content request
///
/// Endpoints used:
///   GET /content/api/v4/chapters
///   GET /content/api/v4/verses/by_chapter/{id}?fields=text_uthmani
///   GET /content/api/v4/verses/by_page/{page}?fields=text_uthmani
///   GET /content/api/v4/resources/recitations
///   GET /content/api/v4/audio/reciters
class QuranFoundationApi {
  QuranFoundationApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _token;
  DateTime? _tokenExpiry;

  bool get isConfigured =>
      AppConfig.qfClientId.isNotEmpty && AppConfig.qfClientSecret.isNotEmpty;

  Future<String?> _accessToken() async {
    if (_token != null && _tokenExpiry != null && DateTime.now().isBefore(_tokenExpiry!)) {
      return _token;
    }
    if (!isConfigured) return null;

    final resp = await _client.post(
      Uri.parse(AppConfig.qfAuthUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'grant_type': 'client_credentials',
        'client_id': AppConfig.qfClientId,
        'client_secret': AppConfig.qfClientSecret,
      },
    );
    if (resp.statusCode != 200) return null;

    final json = jsonDecode(resp.body) as Map<String, dynamic>;
    _token = json['access_token'] as String?;
    final ttl = (json['expires_in'] as num?)?.toInt() ?? 3600;
    _tokenExpiry = DateTime.now().add(Duration(seconds: ttl > 120 ? ttl - 60 : ttl));
    return _token;
  }

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? query]) async {
    final token = await _accessToken();
    final uri = Uri.parse('${AppConfig.qfBaseUrl}$path').replace(queryParameters: query);
    final resp = await _client.get(uri, headers: {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    if (resp.statusCode != 200) {
      throw Exception('Quran Foundation API ${resp.statusCode} for $path');
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> getChapters() async {
    final json = await _get('/content/api/v4/chapters');
    return ((json['chapters'] as List?) ?? const []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getVersesByChapter(int chapter) async {
    final json = await _get('/content/api/v4/verses/by_chapter/$chapter', {
      'fields': 'text_uthmani',
      'per_page': '300',
    });
    return ((json['verses'] as List?) ?? const []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getVersesByPage(int page) async {
    final json = await _get('/content/api/v4/verses/by_page/$page', {
      'fields': 'text_uthmani',
      'per_page': '60',
    });
    return ((json['verses'] as List?) ?? const []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getReciters() async {
    final json = await _get('/content/api/v4/resources/recitations');
    return ((json['recitations'] as List?) ?? const []).cast<Map<String, dynamic>>();
  }

  /// Ayah-by-ayah audio URL served from the QUL / Quran CDN.
  ///
  /// Layout: {qulAudioBase}/{reciterFolder}/{surah:3}{ayah:3}.mp3
  String ayahAudioUrl({required int surah, required int ayah, String folder = 'Alafasy/mp3_128'}) {
    final s = surah.toString().padLeft(3, '0');
    final a = ayah.toString().padLeft(3, '0');
    return '${AppConfig.qulAudioBase}/$folder/$s$a.mp3';
  }
}
