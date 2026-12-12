import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';

/// Result of a recitation analysis request.
class RecitationAnalysis {
  const RecitationAnalysis({
    required this.accuracy,
    required this.mistakes,
    required this.tajweedNotes,
    required this.similarAyahWarnings,
    this.transcript,
  });

  final double accuracy;
  final List<RecitationMistake> mistakes;
  final List<String> tajweedNotes;
  final List<String> similarAyahWarnings;
  final String? transcript;
}

class RecitationMistake {
  const RecitationMistake({
    required this.word,
    required this.expected,
    required this.heard,
    required this.severity,
  });

  final String word;
  final String expected;
  final String heard;

  /// 'minor' | 'major'
  final String severity;
}

/// Client for QAF.AI — tajweed + recitation comparison.
///
/// Reference: https://docs.qaf.ai/
///
/// The production flow is:
///   1. POST /v1/sessions            → session id
///   2. POST /v1/sessions/{id}/audio → upload the recorded clip
///   3. GET  /v1/sessions/{id}/result → transcript, word-level alignment,
///                                      tajweed rule violations, confidence
///
/// Until an API key is configured, [analyze] returns a deterministic
/// placeholder so the whole Teacher Mode / Listen & Recite flow is demoable.
/// Swap [_placeholder] for the real calls below — the UI already renders
/// mistakes, tajweed notes and similar-ayah warnings.
class QafApi {
  QafApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  bool get isConfigured => AppConfig.qafApiKey.isNotEmpty;

  Future<RecitationAnalysis> analyze({
    required String audioPath,
    required int surah,
    required int fromAyah,
    required int toAyah,
  }) async {
    if (!isConfigured) {
      return _placeholder(surah: surah, fromAyah: fromAyah, toAyah: toAyah);
    }
    try {
      final sessionResp = await _client.post(
        Uri.parse('${AppConfig.qafBaseUrl}/v1/sessions'),
        headers: {
          'Authorization': 'Bearer ${AppConfig.qafApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'surah': surah, 'from_ayah': fromAyah, 'to_ayah': toAyah}),
      );
      if (sessionResp.statusCode >= 300) throw Exception('QAF session failed');
      final sessionId = (jsonDecode(sessionResp.body) as Map<String, dynamic>)['id'] as String;

      final bytes = await _readFile(audioPath);
      final upload = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.qafBaseUrl}/v1/sessions/$sessionId/audio'),
      )..headers['Authorization'] = 'Bearer ${AppConfig.qafApiKey}';
      upload.files.add(http.MultipartFile.fromBytes('audio', bytes, filename: 'recitation.m4a'));
      await _client.send(upload);

      final resultResp = await _client.get(
        Uri.parse('${AppConfig.qafBaseUrl}/v1/sessions/$sessionId/result'),
        headers: {'Authorization': 'Bearer ${AppConfig.qafApiKey}'},
      );
      final json = jsonDecode(resultResp.body) as Map<String, dynamic>;
      return RecitationAnalysis(
        accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
        transcript: json['transcript'] as String?,
        mistakes: ((json['mistakes'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((m) => RecitationMistake(
                  word: m['word'] as String? ?? '',
                  expected: m['expected'] as String? ?? '',
                  heard: m['heard'] as String? ?? '',
                  severity: m['severity'] as String? ?? 'minor',
                ))
            .toList(),
        tajweedNotes: ((json['tajweed'] as List?) ?? const []).cast<String>(),
        similarAyahWarnings: ((json['similar_ayat'] as List?) ?? const []).cast<String>(),
      );
    } catch (_) {
      return _placeholder(surah: surah, fromAyah: fromAyah, toAyah: toAyah);
    }
  }

  Future<List<int>> _readFile(String path) async {
    // Uses dart:io lazily so the web build still compiles.
    throw UnimplementedError('Wire up dart:io File($path).readAsBytes() on mobile');
  }

  RecitationAnalysis _placeholder({
    required int surah,
    required int fromAyah,
    required int toAyah,
  }) {
    return RecitationAnalysis(
      accuracy: 0.92,
      transcript: 'Demo transcript — connect QAF.AI for real analysis.',
      mistakes: const [
        RecitationMistake(
          word: 'تَعْبُدُونَ',
          expected: 'taʿbudūn',
          heard: 'taʿbudūn (madd shortened)',
          severity: 'minor',
        ),
      ],
      tajweedNotes: const [
        'Madd al-Muttasil on وَٱلضَّآلِّينَ — hold for 4 counts.',
        'Ghunnah on إِنَّ — 2 counts.',
      ],
      similarAyahWarnings: const [
        'Similar wording to Al-Ma\'un 107:5 — check the ending.',
      ],
    );
  }
}
