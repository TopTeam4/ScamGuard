// The detection engine: combines the AI models (on-device machine learning)
// with the expert rules and produces one explainable AnalysisResult.
//
//   input ──► type detection ──► message model (safe/spam/scam) ─┐
//                    │        └► message rules (AR + EN)          ├─► risk score
//                    └► links ─► URL model + URL rules ───────────┘   + reasons
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;

import '../ml/feature_extractor.dart';
import '../ml/models.dart';
import 'analysis_models.dart';
import 'message_rules.dart';
import 'url_rules.dart';

/// Percentage shown to the user; a statistical model is never 100% sure.
String _pct(double p) => (p * 100).round().clamp(1, 99).toString();

const Set<String> _stopwords = {
  'the', 'be', 'to', 'of', 'and', 'a', 'in', 'is', 'it', 'you', 'that', 'he', 'was', 'for', 'on', 'are',
  'as', 'with', 'his', 'they', 'at', 'this', 'have', 'from', 'or', 'by', 'not', 'but', 'what', 'all',
  'were', 'we', 'when', 'your', 'can', 'said', 'there', 'an', 'which', 'she', 'do', 'how', 'their', 'if',
  'will', 'up', 'out', 'them', 'then', 'so', 'some', 'her', 'would', 'make', 'like', 'him', 'into', 'has',
  'two', 'more', 'no', 'my', 'than', 'been', 'who', 'its', 'now', 'did', 'get', 'me', 'our', 'us', 'just',
  'due', 'here', 'am', 'any', 'may', 'xurl', 'xnum', 'xphone', 'xemail', 'xcur', 'xexcl',
};

/// Maps an AI probability to a 0-100 risk score so that the AI alone only
/// reaches "suspicious" (30+) when it actually predicts the harmful class:
/// p 0.0-0.5 -> 0-29, p 0.5-1.0 -> 30-100.
double _aiRisk(double p) => p < 0.5 ? p * 58 : 30 + (p - 0.5) * 140;

int _noisyOr(num a, num b) =>
    (100 * (1 - (1 - a.clamp(0, 100) / 100) * (1 - b.clamp(0, 100) / 100))).round();

class ModelInfo {
  const ModelInfo({required this.messageVocabulary, required this.urlVocabulary, required this.metrics});
  final int messageVocabulary;
  final int urlVocabulary;
  final Map<String, dynamic> metrics;
}

class ScamAnalyzer {
  ScamAnalyzer._(this.fx, this.messageModel, this.categoryModel, this.urlModel, this.metrics)
      : urlRules = UrlRuleEngine(fx.config),
        messageRules = MessageRuleEngine();

  static Future<ScamAnalyzer> load() async {
    Future<Map<String, dynamic>> json(String path) async =>
        jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
    final config = SharedConfig.fromJson(await json('assets/data/shared_config.json'));
    final fx = FeatureExtractor(config);
    return ScamAnalyzer._(
      fx,
      TextClassifier.fromJson(await json('assets/models/message_model.json'), fx),
      TextClassifier.fromJson(await json('assets/models/category_model.json'), fx),
      UrlClassifier.fromJson(await json('assets/models/url_model.json'), fx),
      await json('assets/models/metrics_summary.json').catchError((_) => <String, dynamic>{}),
    );
  }

  /// Used by unit tests (no Flutter asset bundle).
  factory ScamAnalyzer.fromJson({
    required Map<String, dynamic> config,
    required Map<String, dynamic> message,
    required Map<String, dynamic> category,
    required Map<String, dynamic> url,
    Map<String, dynamic> metrics = const {},
  }) {
    final fx = FeatureExtractor(SharedConfig.fromJson(config));
    return ScamAnalyzer._(
      fx,
      TextClassifier.fromJson(message, fx),
      TextClassifier.fromJson(category, fx),
      UrlClassifier.fromJson(url, fx),
      metrics,
    );
  }

  final FeatureExtractor fx;
  final TextClassifier messageModel;
  final TextClassifier categoryModel;
  final UrlClassifier urlModel;
  final UrlRuleEngine urlRules;
  final MessageRuleEngine messageRules;
  final Map<String, dynamic> metrics;

  ModelInfo get info => ModelInfo(
        messageVocabulary: messageModel.vocabularySize,
        urlVocabulary: urlModel.vocabularySize,
        metrics: metrics,
      );

  static final RegExp _arabicLetter = RegExp('[ء-ي]');
  static final RegExp _latinLetter = RegExp('[A-Za-z]');

  static String detectLanguage(String text) {
    final ar = _arabicLetter.allMatches(text).length;
    final en = _latinLetter.allMatches(text).length;
    if (ar == 0 && en == 0) return 'en';
    if (ar > en * 2) return 'ar';
    if (en > ar * 2) return 'en';
    return 'mixed';
  }

  /// True when the whole input is a single link (no spaces).
  bool looksLikeUrl(String text) {
    final t = text.trim();
    if (t.isEmpty || t.contains(RegExp(r'\s'))) return false;
    if (RegExp(r'^(https?|ftp|javascript|data):', caseSensitive: false).hasMatch(t)) return true;
    if (t.toLowerCase().startsWith('www.')) return true;
    final urls = fx.extractUrls(t);
    return urls.isNotEmpty && urls.first.length >= t.length - 2;
  }

  /// Analyses one link: AI probability + rules -> score 0..100.
  UrlReport analyzeUrl(String url) {
    final parsed = parseUrl(url);
    final findings = urlRules.evaluate(parsed);
    final aiProb = urlModel.predict(url);
    final trusted = findings.any((f) => f.code == 'url_trusted_domain');
    final critical = findings.any((f) => f.severity == Severity.critical || f.severity == Severity.high);

    final aiScore = _aiRisk(aiProb);
    final rulePoints = findings.where((f) => f.points > 0).fold<int>(0, (s, f) => s + f.points);
    var score = _noisyOr(aiScore, math.min(rulePoints, 100));
    if (trusted && !critical) {
      score = math.min(score, 8);
    }
    if (findings.any((f) => f.severity == Severity.critical)) {
      score = math.max(score, 80);
    }
    if (findings.any((f) => f.code == 'url_invalid')) score = math.min(score, 20);

    final aiFinding = aiProb >= 0.5
        ? Finding(
            code: 'ai_url_malicious',
            severity: aiProb >= 0.8 ? Severity.high : Severity.medium,
            points: 0,
            params: {'p': _pct(aiProb)},
            source: 'ai')
        : Finding(
            code: 'ai_url_benign',
            severity: Severity.positive,
            points: 0,
            params: {'p': _pct(1 - aiProb)},
            source: 'ai');
    return UrlReport(
      url: url.trim(),
      host: parsed.host,
      registeredDomain: parsed.registeredDomain,
      aiProbability: aiProb,
      score: score.clamp(0, 100),
      findings: [aiFinding, ...findings],
      trusted: trusted && !critical,
    );
  }

  AnalysisResult analyze(String input, {InputKind? kind}) {
    final text = input.trim();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final language = detectLanguage(text);

    // ------------------------------------------------------------ link only
    if (looksLikeUrl(text)) {
      final report = analyzeUrl(text);
      return AnalysisResult(
        id: id,
        createdAt: DateTime.now(),
        input: text,
        kind: kind ?? InputKind.url,
        score: report.score,
        findings: const [],
        urls: [report],
        highlights: const [],
        category: report.score >= 30 ? _categoryFromFindings(report.findings) : null,
        language: language,
      );
    }

    // -------------------------------------------------------------- message
    final findings = <Finding>[];
    final highlights = <Highlight>[];

    // 1) AI message model
    final pred = messageModel.predict(text, explainLabel: 'scam', againstLabel: 'safe');
    final pScam = pred.prob('scam');
    final pSpam = pred.prob('spam');
    final pSafe = pred.prob('safe');
    var aiScore = 0.0;
    if (pred.isReliable) {
      // Harmful probability (spam counts less than scam), calibrated like URLs.
      aiScore = pSafe >= 0.5 ? (100 * pScam + 45 * pSpam) * 0.58 : 100 * pScam + 45 * pSpam;
      if (pScam >= 0.5) {
        findings.add(Finding(
            code: 'ai_message_scam',
            severity: pScam >= 0.8 ? Severity.high : Severity.medium,
            points: 0,
            params: {'p': _pct(pScam)},
            source: 'ai'));
      } else if (pSpam >= 0.5) {
        findings.add(Finding(
            code: 'ai_message_spam',
            severity: Severity.low,
            points: 0,
            params: {'p': _pct(pSpam)},
            source: 'ai'));
      } else {
        findings.add(Finding(
            code: 'ai_message_safe',
            severity: Severity.positive,
            points: 0,
            params: {'p': _pct(pSafe)},
            source: 'ai'));
      }
    } else {
      findings.add(const Finding(code: 'ai_language_limited', severity: Severity.info, points: 0, source: 'ai'));
    }

    // 2) Expert rules
    final ruleMatches = messageRules.evaluate(text);
    var rulePoints = 0;
    var negativePoints = 0;
    String? ruleCategory;
    var bestCategoryPoints = 0;
    for (final m in ruleMatches) {
      findings.add(Finding(
          code: m.rule.code,
          severity: m.rule.severity,
          points: m.rule.points,
          params: {'phrase': m.phrase}));
      if (m.rule.points > 0) {
        rulePoints += m.rule.points;
        for (final s in m.spans) {
          highlights.add(Highlight(s.$1, s.$2, m.rule.severity));
        }
        if (m.rule.category != null && m.rule.points > bestCategoryPoints) {
          bestCategoryPoints = m.rule.points;
          ruleCategory = m.rule.category;
        }
      } else {
        negativePoints += m.rule.points;
      }
    }
    for (final f in messageRules.styleFindings(text)) {
      findings.add(f);
      rulePoints += f.points;
    }

    // 3) Links inside the message
    final urls = fx.extractUrls(text).take(8).map(analyzeUrl).toList();
    final lowerText = text.toLowerCase();
    for (final u in urls) {
      final start = lowerText.indexOf(u.url.toLowerCase());
      if (start >= 0) {
        final sev = u.level == RiskLevel.dangerous
            ? Severity.critical
            : u.level == RiskLevel.suspicious
                ? Severity.medium
                : Severity.positive;
        highlights.add(Highlight(start, start + u.url.length, sev));
      }
    }
    final maxUrl = urls.isEmpty ? 0 : urls.map((u) => u.score).reduce(math.max);

    // 4) Combine
    var msgScore = _noisyOr(aiScore, math.min(rulePoints, 100));
    var score = math.max(msgScore, maxUrl);
    if (msgScore >= 30 && maxUrl >= 30) score = _noisyOr(msgScore, maxUrl);
    score = (score + negativePoints).clamp(0, 100);

    // 5) Scam category
    String? category;
    if (score >= 30) {
      if (pred.isReliable && pScam >= 0.5) {
        category = categoryModel.predict(text).bestLabel;
      } else {
        category = ruleCategory ??
            (urls.isNotEmpty ? _categoryFromFindings(urls.expand((u) => u.findings).toList()) : null);
      }
    }

    return AnalysisResult(
      id: id,
      createdAt: DateTime.now(),
      input: text,
      kind: kind ?? InputKind.message,
      score: score,
      findings: findings,
      urls: urls,
      highlights: highlights,
      category: category,
      aiProbabilities: {'safe': pSafe, 'spam': pSpam, 'scam': pScam},
      aiReliable: pred.isReliable,
      aiKeywords: pred.isReliable
          ? pred.topTokens.map((t) => t.token).where((t) => t.length >= 3 && !_stopwords.contains(t)).take(5).toList()
          : const [],
      language: language,
    );
  }

  String? _categoryFromFindings(List<Finding> findings) {
    final codes = findings.map((f) => f.code).toSet();
    if (codes.contains('url_brand_impersonation') || codes.contains('url_typosquat')) return 'account';
    if (codes.contains('url_dangerous_file')) return 'malware';
    if (codes.isNotEmpty) return 'phishing';
    return null;
  }

  /// Re-computes the score of a result after online checks changed links.
  void rescore(AnalysisResult r) {
    if (r.urls.isEmpty) return;
    final maxUrl = r.urls.map((u) => u.score).reduce(math.max);
    if (r.kind == InputKind.url || (r.kind == InputKind.qr && r.findings.isEmpty)) {
      r.score = maxUrl;
    } else {
      r.score = math.max(r.score, maxUrl);
    }
  }
}
