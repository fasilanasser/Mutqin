import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:qvp_flutter/qvp_flutter.dart';

/// Holds the QVP engine, the ornament set and the loaded pages.
class MushafQvp {
  MushafQvp._();
  static final MushafQvp instance = MushafQvp._();

  static const String _cdn = 'https://cdn.quran.ws/qvp/v0.7.0';

  /// Pinned to Hafs, Madinah large — the green print.
  /// The set also carries mumtaza (blue), adi, warsh, qalon, shubah, sousi, douri.
static const String style = 'mushaf-hafs-adi';

  QvpEngine? _engine;
  QvpOrnaments? _ornaments;
  final Map<int, QvpPage> _pages = {};

  Future<QvpEngine> engine() async {
    final existing = _engine;
    if (existing != null) return existing;
    final e = kIsWeb ? await QvpEngine.initWeb() : QvpEngine.open();
    _engine = e;
    return e;
  }

  Future<QvpOrnaments> ornaments() async {
    final existing = _ornaments;
    if (existing != null) return existing;

    final e = await engine();
    final data = await rootBundle.load('assets/qvp/ornaments.qvo');
    final loaded = e.loadOrnaments(data.buffer.asUint8List());
    _ornaments = loaded;
    return loaded;
  }

  Future<QvpPage> page(int pageNumber) async {
    final cached = _pages[pageNumber];
    if (cached != null) return cached;

    final e = await engine();
    final url = '$_cdn/${pageNumber.toString().padLeft(3, '0')}.qvp';
    final resp = await http.get(Uri.parse(url));
    if (resp.statusCode != 200) {
      throw Exception('QVP page $pageNumber: HTTP ${resp.statusCode}');
    }

    final loadedPage = e.loadPage(resp.bodyBytes);

    final ornamentSet = await ornaments();
    loadedPage.dress(ornamentSet, const QvpDressSpec(style: style));

    _pages[pageNumber] = loadedPage;
    return loadedPage;
  }

  void disposePage(int pageNumber) {
    _pages.remove(pageNumber)?.dispose();
  }
}
