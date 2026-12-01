// Dart port of ml/features.py.
//
// IMPORTANT: this file must stay identical in behaviour to the Python code
// used for training. test/ml_parity_test.dart checks this with test vectors
// exported from Python (assets/data/test_vectors.json).
import 'dart:math' as math;

/// Configuration shared with the Python training code
/// (assets/data/shared_config.json).
class SharedConfig {
  SharedConfig({
    required this.knownTlds,
    required this.suspiciousTlds,
    required this.shorteners,
    required this.urlKeywords,
    required this.urlFileExts,
  });

  factory SharedConfig.fromJson(Map<String, dynamic> json) {
    List<String> list(String k) => (json[k] as List).cast<String>();
    return SharedConfig(
      knownTlds: list('known_tlds'),
      suspiciousTlds: list('suspicious_tlds').toSet(),
      shorteners: list('url_shorteners').toSet(),
      urlKeywords: list('url_keywords'),
      urlFileExts: list('url_file_exts'),
    );
  }

  final List<String> knownTlds;
  final Set<String> suspiciousTlds;
  final Set<String> shorteners;
  final List<String> urlKeywords;
  final List<String> urlFileExts;
}

class UrlParts {
  const UrlParts(this.host, this.rest, this.hasPort);
  final String host;
  final String rest;
  final bool hasPort;
}

class FeatureExtractor {
  FeatureExtractor(this.config) {
    final tlds = config.knownTlds.toSet().toList()
      ..sort((a, b) {
        final c = b.length.compareTo(a.length);
        return c != 0 ? c : a.compareTo(b);
      });
    final alt = tlds.map(RegExp.escape).join('|');
    _reDomain = RegExp(
        r'\b[a-z0-9][a-z0-9-]*(?:\.[a-z0-9-]+)*\.(?:' + alt + r')\b(?:/[^\s]*)?');
  }

  final SharedConfig config;
  late final RegExp _reDomain;

  // ---------------------------------------------------------------- Arabic
  static const Map<String, String> _arabicMap = {
    'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', //
    'ة': 'ه', 'ى': 'ي', 'ؤ': 'و', 'ئ': 'ي',
  };
  static final RegExp _reTashkeel = RegExp('[ً-ْـ]');

  static String normalizeArabic(String text) {
    final sb = StringBuffer();
    for (final rune in text.runes) {
      // Arabic-Indic digits ٠-٩ (U+0660..U+0669) and Persian ۰-۹ (U+06F0..U+06F9)
      if (rune >= 0x0660 && rune <= 0x0669) {
        sb.write(rune - 0x0660);
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        sb.write(rune - 0x06F0);
      } else {
        final ch = String.fromCharCode(rune);
        sb.write(_arabicMap[ch] ?? ch);
      }
    }
    return sb.toString().replaceAll(_reTashkeel, '');
  }

  // --------------------------------------------------------------- Message
  static final RegExp _reUrlScheme = RegExp(r'(?:https?://|www\.)[^\s]+');
  static final RegExp _reEmail =
      RegExp(r'[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}');
  static final RegExp _rePhone = RegExp(r'\+?[0-9][0-9 ()-]{6,}[0-9]');
  static final RegExp _reCurrency = RegExp('[\$€£¥₦₹]');
  static final RegExp _reDigits = RegExp(r'[0-9]+');
  static final RegExp _reToken = RegExp('[a-zء-ي]+');

  static const List<List<String>> _placeholders = [
    ['<url>', ' xurl '],
    ['<email_address>', ' xemail '],
    ['<phone_number>', ' xphone '],
    ['<number>', ' xnum '],
  ];

  String normalizeMessage(String text) {
    var t = normalizeArabic(text.toLowerCase());
    for (final p in _placeholders) {
      t = t.replaceAll(p[0], p[1]);
    }
    t = t.replaceAll(_reUrlScheme, ' xurl ');
    t = t.replaceAll(_reEmail, ' xemail ');
    t = t.replaceAll(_reDomain, ' xurl ');
    t = t.replaceAll(_rePhone, ' xphone ');
    t = t.replaceAll(_reCurrency, ' xcur ');
    t = t.replaceAll(_reDigits, ' xnum ');
    t = t.replaceAll('!', ' xexcl ');
    return t;
  }

  List<String> messageTokens(String text) => _reToken
      .allMatches(normalizeMessage(text))
      .map((m) => m.group(0)!)
      .where((t) => t.length >= 2)
      .toList();

  static List<String> charGrams(String token, [int nMin = 3, int nMax = 5]) {
    final padded = ' $token ';
    final grams = <String>[];
    for (var n = nMin; n <= nMax; n++) {
      for (var i = 0; i + n <= padded.length; i++) {
        grams.add('#${padded.substring(i, i + n)}');
      }
    }
    return grams;
  }

  /// Word unigrams + bigrams (+ optional char 3-5 grams prefixed with '#').
  List<String> messageFeatures(String text, {bool useChars = true}) {
    final toks = messageTokens(text);
    final feats = <String>[...toks];
    for (var i = 0; i < toks.length - 1; i++) {
      feats.add('${toks[i]} ${toks[i + 1]}');
    }
    if (useChars) {
      for (final t in toks) {
        feats.addAll(charGrams(t));
      }
    }
    return feats;
  }

  /// Finds links inside free text (used to analyse every link of a message).
  List<String> extractUrls(String text) {
    final lower = text.toLowerCase();
    final found = <String>[];
    final taken = <List<int>>[];
    void addMatches(RegExp re) {
      for (final m in re.allMatches(lower)) {
        final overlaps = taken.any((r) => m.start < r[1] && m.end > r[0]);
        if (overlaps) continue;
        taken.add([m.start, m.end]);
        var url = text.substring(m.start, m.end);
        url = url.replaceAll(RegExp(r'''[).,;:!?'"»\]]+$'''), '');
        if (url.length > 3) found.add(url);
      }
    }

    addMatches(_reUrlScheme);
    // e-mail addresses are not links; mark them as taken first.
    for (final m in _reEmail.allMatches(lower)) {
      taken.add([m.start, m.end]);
    }
    addMatches(_reDomain);
    return found.toSet().toList();
  }

  // ------------------------------------------------------------------- URL
  static final RegExp _reScheme = RegExp(r'^[a-z][a-z0-9+.-]*://');
  static final RegExp _reIpv4 =
      RegExp(r'^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$');
  static final RegExp _rePort = RegExp(r':[0-9]+$');

  static String normalizeUrl(String url) {
    var u = url.trim().toLowerCase();
    u = u.replaceFirst(_reScheme, '');
    if (u.startsWith('www.')) u = u.substring(4);
    if (u.endsWith('/')) u = u.substring(0, u.length - 1);
    return u;
  }

  static UrlParts splitUrl(String u) {
    var cut = u.length;
    for (final ch in ['/', '?', '#']) {
      final idx = u.indexOf(ch);
      if (idx != -1 && idx < cut) cut = idx;
    }
    var host = u.substring(0, cut);
    final rest = u.substring(cut);
    if (host.contains('@')) host = host.substring(host.lastIndexOf('@') + 1);
    final bare = host.replaceFirst(_rePort, '');
    return UrlParts(bare, rest, bare != host);
  }

  static double shannonEntropy(String s) {
    final runes = s.runes.toList();
    if (runes.isEmpty) return 0;
    final counts = <int, int>{};
    for (final r in runes) {
      counts[r] = (counts[r] ?? 0) + 1;
    }
    final n = runes.length;
    var h = 0.0;
    for (final c in counts.values) {
      final p = c / n;
      h -= p * math.log(p) / math.ln2;
    }
    return h;
  }

  static int _countChar(String s, String ch) => ch.allMatches(s).length;

  static int _digits(String s) =>
      s.codeUnits.where((c) => c >= 0x30 && c <= 0x39).length;

  static int _len(String s) => s.runes.length;

  static double _log1p(num x) => math.log(1 + x);

  List<double> urlDenseFeatures(String rawUrl) {
    final u = normalizeUrl(rawUrl);
    final parts = splitUrl(u);
    final host = parts.host;
    final rest = parts.rest;
    final labels = host.split('.').where((l) => l.isNotEmpty).toList();
    final tld = labels.isNotEmpty ? labels.last : '';
    final nUrl = math.max(_len(u), 1);
    final nHost = math.max(_len(host), 1);
    final keywordCount = config.urlKeywords.where(u.contains).length;
    final riskyExt = config.urlFileExts.any(rest.contains) ? 1.0 : 0.0;
    final longest = labels.isEmpty
        ? 0
        : labels.map(_len).reduce((a, b) => a > b ? a : b);
    return [
      _log1p(_len(u)),
      _log1p(_len(host)),
      _log1p(_len(rest)),
      _countChar(host, '.').toDouble(),
      _countChar(host, '-').toDouble(),
      _digits(host) / nHost,
      _digits(u) / nUrl,
      _reIpv4.hasMatch(host) ? 1.0 : 0.0,
      u.contains('@') ? 1.0 : 0.0,
      _countChar(rest, '/').toDouble(),
      _countChar(u, '?').toDouble(),
      _countChar(u, '=').toDouble(),
      _countChar(u, '&').toDouble(),
      _countChar(u, '%').toDouble(),
      _countChar(u, '~').toDouble(),
      _countChar(u, '_').toDouble(),
      host.contains('xn--') ? 1.0 : 0.0,
      parts.hasPort ? 1.0 : 0.0,
      config.suspiciousTlds.contains(tld) ? 1.0 : 0.0,
      _len(tld).toDouble(),
      keywordCount.toDouble(),
      config.shorteners.contains(host) ? 1.0 : 0.0,
      shannonEntropy(host),
      riskyExt,
      longest.toDouble(),
    ];
  }

  static List<String> urlCharGrams(String rawUrl) {
    final runes = '^${normalizeUrl(rawUrl)}\$'.runes.toList();
    final grams = <String>[];
    for (var n = 3; n <= 5; n++) {
      for (var i = 0; i + n <= runes.length; i++) {
        grams.add(String.fromCharCodes(runes.sublist(i, i + n)));
      }
    }
    return grams;
  }
}
