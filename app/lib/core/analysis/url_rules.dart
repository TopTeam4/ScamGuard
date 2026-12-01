// Expert rules (heuristics) for links. They complement the AI model and
// make the verdict explainable: every rule produces a Finding with a code
// that the UI translates into a human readable reason.
import 'dart:math' as math;

import '../ml/feature_extractor.dart';
import 'analysis_models.dart';
import 'domain_data.dart';

class ParsedUrl {
  ParsedUrl({
    required this.original,
    required this.scheme,
    required this.host,
    required this.rest,
    required this.registeredDomain,
    required this.suffix,
    required this.hasUserInfo,
    required this.hasPort,
  });

  final String original;
  final String scheme; // '' when the user typed no scheme
  final String host;
  final String rest;
  final String registeredDomain;
  final String suffix;
  final bool hasUserInfo;
  final bool hasPort;

  List<String> get labels => host.split('.').where((l) => l.isNotEmpty).toList();

  /// Main label of the registered domain: "paypal" for "www.paypal.com".
  String get mainLabel => registeredDomain.split('.').first;

  /// Labels before the registered domain ("secure.login" in secure.login.x.com).
  List<String> get subdomainLabels {
    final all = labels;
    final n = registeredDomain.split('.').length;
    return all.length > n ? all.sublist(0, all.length - n) : <String>[];
  }
}

final RegExp _schemeRe = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.-]*):(//)?');
final RegExp _ipv4Re = RegExp(r'^[0-9]{1,3}(\.[0-9]{1,3}){3}$');
final RegExp _hexIpRe = RegExp(r'^(0x[0-9a-f]+|[0-9]{8,10})$');
final RegExp _nonAsciiRe = RegExp(r'[^\x00-\x7F]');

ParsedUrl parseUrl(String raw) {
  var s = raw.trim();
  var scheme = '';
  final m = _schemeRe.firstMatch(s);
  if (m != null && (m.group(2) != null || m.group(1)!.toLowerCase() == 'javascript' || m.group(1)!.toLowerCase() == 'data')) {
    scheme = m.group(1)!.toLowerCase();
    s = s.substring(m.end);
  }
  var cut = s.length;
  for (final ch in ['/', '?', '#']) {
    final i = s.indexOf(ch);
    if (i != -1 && i < cut) cut = i;
  }
  var authority = s.substring(0, cut);
  final rest = s.substring(cut);
  var hasUserInfo = false;
  if (authority.contains('@')) {
    hasUserInfo = true;
    authority = authority.substring(authority.lastIndexOf('@') + 1);
  }
  var hasPort = false;
  final portMatch = RegExp(r':[0-9]*$').firstMatch(authority);
  if (portMatch != null) {
    hasPort = true;
    authority = authority.substring(0, portMatch.start);
  }
  final host = authority.toLowerCase().replaceAll(RegExp(r'\.+$'), '');
  final reg = registeredDomainOf(host);
  return ParsedUrl(
    original: raw.trim(),
    scheme: scheme,
    host: host,
    rest: rest,
    registeredDomain: reg.$1,
    suffix: reg.$2,
    hasUserInfo: hasUserInfo,
    hasPort: hasPort,
  );
}

/// Returns (registered domain, public suffix).
(String, String) registeredDomainOf(String host) {
  final labels = host.split('.').where((l) => l.isNotEmpty).toList();
  if (labels.length <= 1 || _ipv4Re.hasMatch(host)) return (host, '');
  for (var i = 0; i < labels.length; i++) {
    final candidate = labels.sublist(i).join('.');
    if (i > 0 && multiLevelSuffixes.contains(candidate)) {
      return (labels.sublist(i - 1).join('.'), candidate);
    }
  }
  return (labels.sublist(labels.length - 2).join('.'), labels.last);
}

int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0);
    cur[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      cur[j] = math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
    }
    prev = cur;
  }
  return prev[b.length];
}

String deLeet(String s) {
  final sb = StringBuffer();
  for (final ch in s.split('')) {
    sb.write(leetMap[ch] ?? ch);
  }
  return sb.toString().replaceAll('rn', 'm').replaceAll('vv', 'w');
}

bool isTrustedDomain(String registered, String suffix) =>
    trustedDomains.contains(registered) || institutionalSuffixes.contains(suffix);

bool _isOfficialFor(String brand, ParsedUrl p) {
  final official = brandDomains[brand] ?? const [];
  if (official.contains(p.registeredDomain)) return true;
  return institutionalSuffixes.contains(p.suffix);
}

/// Detects a brand name used in a domain that does not belong to the brand.
/// Leet-speak is undone first, so "paypa1-login.top" is caught as PayPal.
String? impersonatedBrand(ParsedUrl p) {
  final tokens = p.host.split(RegExp(r'[.\-_]')).where((t) => t.isNotEmpty).toList();
  final variants = {...tokens, ...tokens.map(deLeet)};
  for (final brand in brandDomains.keys) {
    // Short names (apple, zain, visa...) must match a whole token to avoid
    // false alarms such as "pineapple".
    final short = brand.length <= 5;
    final inHost = variants.any((t) => short ? t == brand : t.contains(brand));
    if (inHost && !_isOfficialFor(brand, p)) return brand;
  }
  return null;
}

/// Brand name used inside the path of an unrelated site (evil.com/paypal/login).
String? brandInPath(ParsedUrl p) {
  final path = p.rest.toLowerCase();
  if (path.length < 4) return null;
  final tokens = path.split(RegExp(r'[^a-z0-9]+')).where((t) => t.isNotEmpty).toSet();
  for (final brand in brandDomains.keys) {
    if (brand.length < 5) continue;
    if (tokens.any((t) => t == brand || (brand.length >= 6 && t.contains(brand))) &&
        !_isOfficialFor(brand, p)) {
      return brand;
    }
  }
  return null;
}

/// Detects look-alike domains such as paypa1.com, g00gle.com, rnicrosoft.com,
/// faceboook-security.net (every label / hyphen-separated part is checked).
String? typosquatTarget(ParsedUrl p) {
  if (trustedDomains.contains(p.registeredDomain)) return null;
  final regLabels = p.registeredDomain.split('.');
  final candidates = <String>{p.mainLabel};
  for (final label in [...p.subdomainLabels, ...regLabels.take(regLabels.length > 1 ? regLabels.length - 1 : 1)]) {
    candidates.addAll(label.split(RegExp(r'[-_]')));
  }
  for (final token in candidates) {
    if (token.length < 4) continue;
    final cleaned = deLeet(token);
    for (final target in typosquatTargets) {
      if (token == target) continue; // exact brand names are handled by impersonation
      if (cleaned == target) return target;
      final d = levenshtein(token, target);
      final limit = target.length >= 7 ? 2 : 1;
      if (d > 0 && d <= limit && (token.length - target.length).abs() <= 2) return target;
    }
  }
  return null;
}

class UrlRuleEngine {
  UrlRuleEngine(this.config);

  final SharedConfig config;

  static const Set<String> _dangerousExt = {
    '.apk', '.exe', '.scr', '.bat', '.cmd', '.msi', '.jar', '.vbs', '.ps1', '.dll', '.bin',
  };
  static const Set<String> _archiveExt = {'.zip', '.rar', '.7z', '.iso', '.img', '.dmg'};

  List<Finding> evaluate(ParsedUrl p) {
    final f = <Finding>[];
    final host = p.host;
    final lowerRest = p.rest.toLowerCase();
    final lowerAll = p.original.toLowerCase();
    final trusted = isTrustedDomain(p.registeredDomain, p.suffix);

    if (p.scheme == 'javascript' || p.scheme == 'data') {
      f.add(Finding(code: 'url_script_scheme', severity: Severity.critical, points: 60, params: {'scheme': p.scheme}));
      return f;
    }
    if (host.isEmpty) {
      f.add(const Finding(code: 'url_invalid', severity: Severity.info, points: 0));
      return f;
    }
    if (_ipv4Re.hasMatch(host) || _hexIpRe.hasMatch(host) || host.startsWith('[')) {
      f.add(Finding(code: 'url_ip_host', severity: Severity.high, points: 30, params: {'host': host}));
    }
    if (p.hasUserInfo) {
      f.add(Finding(code: 'url_at_symbol', severity: Severity.high, points: 30, params: {'host': host}));
    }
    if (host.contains('xn--') || _nonAsciiRe.hasMatch(host)) {
      f.add(Finding(code: 'url_homograph', severity: Severity.high, points: 32, params: {'host': host}));
    }
    final brand = impersonatedBrand(p);
    if (brand != null) {
      f.add(Finding(code: 'url_brand_impersonation', severity: Severity.critical, points: 45,
          params: {'brand': _brandName(brand), 'domain': p.registeredDomain}));
    }
    final typo = brand == null ? typosquatTarget(p) : null;
    if (typo != null) {
      f.add(Finding(code: 'url_typosquat', severity: Severity.critical, points: 45,
          params: {'brand': _brandName(typo), 'domain': p.registeredDomain}));
    }
    if (brand == null && typo == null && !trusted) {
      final pathBrand = brandInPath(p);
      if (pathBrand != null) {
        f.add(Finding(code: 'url_brand_in_path', severity: Severity.high, points: 25,
            params: {'brand': _brandName(pathBrand), 'domain': p.registeredDomain}));
      }
    }
    if (config.shorteners.contains(host) || config.shorteners.contains(p.registeredDomain)) {
      f.add(Finding(code: 'url_shortener', severity: Severity.medium, points: 15, params: {'host': host}));
    }
    final tld = p.labels.isNotEmpty ? p.labels.last : '';
    if (config.suspiciousTlds.contains(tld) && !trusted) {
      f.add(Finding(code: 'url_suspicious_tld', severity: Severity.medium, points: 14, params: {'tld': '.$tld'}));
    }
    if (freeHostingSuffixes.contains(p.suffix)) {
      f.add(Finding(code: 'url_free_hosting', severity: Severity.medium, points: 14, params: {'host': p.suffix}));
    }
    if (p.subdomainLabels.length >= 3) {
      f.add(Finding(code: 'url_many_subdomains', severity: Severity.medium, points: 12,
          params: {'count': '${p.subdomainLabels.length}'}));
    }
    if ('-'.allMatches(p.registeredDomain).length >= 2 && !trusted) {
      f.add(const Finding(code: 'url_many_hyphens', severity: Severity.low, points: 8));
    }
    if (p.hasPort) {
      f.add(const Finding(code: 'url_port', severity: Severity.medium, points: 10));
    }
    if (p.scheme == 'http') {
      f.add(const Finding(code: 'url_no_https', severity: Severity.low, points: 8));
    }
    final path = lowerRest.split('?').first;
    if (_dangerousExt.any(path.endsWith)) {
      f.add(Finding(code: 'url_dangerous_file', severity: Severity.high, points: 30,
          params: {'ext': _dangerousExt.firstWhere(path.endsWith)}));
    } else if (_archiveExt.any(path.endsWith)) {
      f.add(Finding(code: 'url_archive_file', severity: Severity.medium, points: 14,
          params: {'ext': _archiveExt.firstWhere(path.endsWith)}));
    }
    final keywords = config.urlKeywords
        .where((k) => k.length >= 4 && lowerAll.contains(k))
        .take(4)
        .toList();
    if (keywords.length >= 2 && !trusted) {
      f.add(Finding(code: 'url_sensitive_words', severity: Severity.medium, points: 12,
          params: {'words': keywords.join(', ')}));
    } else if (keywords.length == 1 && !trusted) {
      f.add(Finding(code: 'url_sensitive_words', severity: Severity.low, points: 6,
          params: {'words': keywords.first}));
    }
    if (p.original.length > 120) {
      f.add(Finding(code: 'url_very_long', severity: Severity.low, points: 5,
          params: {'length': '${p.original.length}'}));
    }
    if (RegExp(r'//').hasMatch(p.rest) || RegExp(r'https?%3a', caseSensitive: false).hasMatch(p.rest)) {
      f.add(const Finding(code: 'url_redirect_param', severity: Severity.low, points: 8));
    }
    if (trusted && brand == null && typo == null) {
      f.add(Finding(code: 'url_trusted_domain', severity: Severity.positive, points: -40,
          params: {'domain': p.registeredDomain}));
    }
    return f;
  }

  static String _brandName(String key) {
    const names = {
      'paypal': 'PayPal', 'icloud': 'iCloud', 'office365': 'Office 365',
      'youtube': 'YouTube', 'whatsapp': 'WhatsApp', 'tiktok': 'TikTok',
      'linkedin': 'LinkedIn', 'aliexpress': 'AliExpress', 'metamask': 'MetaMask',
      'trustwallet': 'Trust Wallet', 'dhl': 'DHL', 'usps': 'USPS', 'fedex': 'FedEx',
      'westernunion': 'Western Union', 'pubg': 'PUBG', 'freefire': 'Free Fire',
      'docusign': 'DocuSign', 'asiacell': 'Asiacell', 'zaincash': 'ZainCash',
      'zain': 'Zain', 'korek': 'Korek', 'korektel': 'Korek', 'qicard': 'Qi Card',
      'rafidain': 'Rafidain Bank', 'rasheed': 'Rasheed Bank', 'fastpay': 'FastPay',
      'steampowered': 'Steam', 'steamcommunity': 'Steam', 'mastercardiq': 'MasterCard',
    };
    return names[key] ?? (key[0].toUpperCase() + key.substring(1));
  }
}
