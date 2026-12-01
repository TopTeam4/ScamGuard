// Data classes describing the result of a scan.

enum RiskLevel { safe, suspicious, dangerous }

RiskLevel levelForScore(int score) {
  if (score >= 65) return RiskLevel.dangerous;
  if (score >= 30) return RiskLevel.suspicious;
  return RiskLevel.safe;
}

enum Severity { positive, info, low, medium, high, critical }

enum InputKind { message, url, qr }

/// One reason ("red flag" or reassuring sign) behind the verdict.
/// [code] is used to look up the localized title/description.
class Finding {
  const Finding({
    required this.code,
    required this.severity,
    required this.points,
    this.params = const {},
    this.source = 'rules',
  });

  factory Finding.fromJson(Map<String, dynamic> j) => Finding(
        code: j['code'] as String,
        severity: Severity.values.byName(j['severity'] as String),
        points: (j['points'] as num).toInt(),
        params: (j['params'] as Map?)?.cast<String, String>() ?? const {},
        source: j['source'] as String? ?? 'rules',
      );

  final String code;
  final Severity severity;

  /// Contribution to the risk score (negative for reassuring signs).
  final int points;
  final Map<String, String> params;

  /// 'rules', 'ai' or 'online'.
  final String source;

  Map<String, dynamic> toJson() => {
        'code': code,
        'severity': severity.name,
        'points': points,
        'params': params,
        'source': source,
      };
}

class UrlReport {
  UrlReport({
    required this.url,
    required this.host,
    required this.registeredDomain,
    required this.aiProbability,
    required this.score,
    required this.findings,
    this.trusted = false,
    this.expandedUrl,
    this.domainAgeDays,
  });

  factory UrlReport.fromJson(Map<String, dynamic> j) => UrlReport(
        url: j['url'] as String,
        host: j['host'] as String,
        registeredDomain: j['registeredDomain'] as String,
        aiProbability: (j['aiProbability'] as num).toDouble(),
        score: (j['score'] as num).toInt(),
        findings: (j['findings'] as List)
            .map((e) => Finding.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        trusted: j['trusted'] as bool? ?? false,
        expandedUrl: j['expandedUrl'] as String?,
        domainAgeDays: (j['domainAgeDays'] as num?)?.toInt(),
      );

  final String url;
  final String host;
  final String registeredDomain;
  final double aiProbability;
  int score;
  final List<Finding> findings;
  final bool trusted;
  String? expandedUrl;
  int? domainAgeDays;

  RiskLevel get level => levelForScore(score);

  Map<String, dynamic> toJson() => {
        'url': url,
        'host': host,
        'registeredDomain': registeredDomain,
        'aiProbability': aiProbability,
        'score': score,
        'findings': findings.map((f) => f.toJson()).toList(),
        'trusted': trusted,
        'expandedUrl': expandedUrl,
        'domainAgeDays': domainAgeDays,
      };
}

/// Character range of the analysed text to highlight in the result screen.
class Highlight {
  const Highlight(this.start, this.end, this.severity);

  factory Highlight.fromJson(Map<String, dynamic> j) => Highlight(
        (j['s'] as num).toInt(),
        (j['e'] as num).toInt(),
        Severity.values.byName(j['v'] as String),
      );

  final int start;
  final int end;
  final Severity severity;

  Map<String, dynamic> toJson() => {'s': start, 'e': end, 'v': severity.name};
}

class AnalysisResult {
  AnalysisResult({
    required this.id,
    required this.createdAt,
    required this.input,
    required this.kind,
    required this.score,
    required this.findings,
    required this.urls,
    required this.highlights,
    this.category,
    this.aiProbabilities,
    this.aiReliable = false,
    this.aiKeywords = const [],
    this.language = 'en',
    this.onlineChecked = false,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> j) => AnalysisResult(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        input: j['input'] as String,
        kind: InputKind.values.byName(j['kind'] as String),
        score: (j['score'] as num).toInt(),
        findings: (j['findings'] as List)
            .map((e) => Finding.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        urls: (j['urls'] as List)
            .map((e) => UrlReport.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        highlights: (j['highlights'] as List? ?? [])
            .map((e) => Highlight.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        category: j['category'] as String?,
        aiProbabilities: (j['ai'] as Map?)?.map(
            (k, v) => MapEntry(k as String, (v as num).toDouble())),
        aiReliable: j['aiReliable'] as bool? ?? false,
        aiKeywords: (j['aiKeywords'] as List?)?.cast<String>() ?? const [],
        language: j['language'] as String? ?? 'en',
        onlineChecked: j['onlineChecked'] as bool? ?? false,
      );

  final String id;
  final DateTime createdAt;
  final String input;
  final InputKind kind;
  int score;
  final List<Finding> findings;
  final List<UrlReport> urls;
  final List<Highlight> highlights;

  /// Scam type predicted by the category model (e.g. 'banking').
  String? category;

  /// safe / spam / scam probabilities from the message model.
  final Map<String, double>? aiProbabilities;
  final bool aiReliable;
  final List<String> aiKeywords;

  /// 'ar', 'en' or 'mixed'.
  final String language;
  bool onlineChecked;

  RiskLevel get level => levelForScore(score);

  /// All findings (message level + every link), most important first.
  List<Finding> get allFindings {
    final list = <Finding>[...findings];
    for (final u in urls) {
      list.addAll(u.findings);
    }
    list.sort((a, b) {
      final c = b.severity.index.compareTo(a.severity.index);
      return c != 0 ? c : b.points.compareTo(a.points);
    });
    return list;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'input': input,
        'kind': kind.name,
        'score': score,
        'findings': findings.map((f) => f.toJson()).toList(),
        'urls': urls.map((u) => u.toJson()).toList(),
        'highlights': highlights.map((h) => h.toJson()).toList(),
        'category': category,
        'ai': aiProbabilities,
        'aiReliable': aiReliable,
        'aiKeywords': aiKeywords,
        'language': language,
        'onlineChecked': onlineChecked,
      };
}
