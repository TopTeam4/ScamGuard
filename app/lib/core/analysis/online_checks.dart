// Optional online checks (can be disabled in Settings):
//  * domain age through RDAP (the official successor of WHOIS, free, no key);
//    phishing sites usually live on domains registered a few days ago.
//  * expansion of shortened links (bit.ly, tinyurl...) to reveal where they go.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import 'analysis_models.dart';
import 'scam_analyzer.dart';
import 'url_rules.dart';

class OnlineChecker {
  OnlineChecker(this.analyzer, {http.Client? client}) : _client = client ?? http.Client();

  final ScamAnalyzer analyzer;
  final http.Client _client;
  static const _timeout = Duration(seconds: 8);
  final Map<String, int?> _ageCache = {};

  /// Days since the domain was registered, or null when unknown.
  Future<int?> domainAgeDays(String registeredDomain) async {
    if (_ageCache.containsKey(registeredDomain)) return _ageCache[registeredDomain];
    int? days;
    try {
      final res = await _client
          .get(Uri.parse('https://rdap.org/domain/$registeredDomain'),
              headers: {'Accept': 'application/rdap+json, application/json'})
          .timeout(_timeout);
      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;
        final events = (body['events'] as List?) ?? const [];
        for (final e in events) {
          final m = (e as Map).cast<String, dynamic>();
          if (m['eventAction'] == 'registration' && m['eventDate'] != null) {
            final date = DateTime.tryParse(m['eventDate'] as String);
            if (date != null) days = DateTime.now().toUtc().difference(date.toUtc()).inDays;
          }
        }
      }
    } catch (_) {
      days = null;
    }
    _ageCache[registeredDomain] = days;
    return days;
  }

  /// Follows one redirect of a short link without opening the page.
  Future<String?> expandShortLink(String url) async {
    if (kIsWeb) return null; // browsers hide redirects (CORS)
    try {
      var uri = Uri.parse(url.contains('://') ? url : 'https://$url');
      for (var hop = 0; hop < 5; hop++) {
        final req = http.Request('HEAD', uri)..followRedirects = false;
        final res = await _client.send(req).timeout(_timeout);
        final loc = res.headers['location'];
        if (res.statusCode >= 300 && res.statusCode < 400 && loc != null) {
          uri = uri.resolve(loc);
          final host = uri.host.toLowerCase();
          if (!analyzer.fx.config.shorteners.contains(host)) return uri.toString();
        } else {
          return hop == 0 ? null : uri.toString();
        }
      }
      return uri.toString();
    } catch (_) {
      return null;
    }
  }

  /// Runs the online checks on every link of [result] and updates it.
  Future<void> enrich(AnalysisResult result) async {
    final extra = <UrlReport>[];
    for (final report in List<UrlReport>.from(result.urls)) {
      final parsed = parseUrl(report.url);
      final isShort = analyzer.fx.config.shorteners.contains(parsed.host);
      if (isShort) {
        final target = await expandShortLink(report.url);
        if (target != null) {
          report.expandedUrl = target;
          report.findings.add(Finding(
              code: 'online_expanded', severity: Severity.info, points: 0,
              params: {'target': target}, source: 'online'));
          final targetReport = analyzeUrl(target);
          extra.add(targetReport);
          report.score = math.max(report.score, targetReport.score);
        }
        continue;
      }
      if (report.trusted || parsed.registeredDomain.isEmpty || !parsed.registeredDomain.contains('.')) {
        continue;
      }
      final days = await domainAgeDays(parsed.registeredDomain);
      if (days == null) continue;
      report.domainAgeDays = days;
      final severe = report.findings.any((f) => f.severity == Severity.critical || f.severity == Severity.high);
      if (days < 30) {
        report.findings.add(Finding(code: 'online_new_domain', severity: Severity.high, points: 35,
            params: {'days': '$days'}, source: 'online'));
        report.score = _or(report.score, 45);
      } else if (days < 180) {
        report.findings.add(Finding(code: 'online_young_domain', severity: Severity.medium, points: 15,
            params: {'days': '$days'}, source: 'online'));
        report.score = _or(report.score, 20);
      } else if (days >= 730 && !severe) {
        report.findings.add(Finding(code: 'online_old_domain', severity: Severity.positive, points: -10,
            params: {'years': '${days ~/ 365}'}, source: 'online'));
        report.score = math.max(0, report.score - 10);
      }
    }
    result.urls.addAll(extra);
    result.onlineChecked = true;
    analyzer.rescore(result);
  }

  UrlReport analyzeUrl(String url) => analyzer.analyzeUrl(url);

  static int _or(int a, int b) => (100 * (1 - (1 - a / 100) * (1 - b / 100))).round().clamp(0, 100);
}
