// App-wide state: settings and scan history, persisted with
// shared_preferences (works on Android, iOS and web).
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analysis/analysis_models.dart';
import '../analysis/online_checks.dart';
import '../analysis/scam_analyzer.dart';
import '../ml/feature_extractor.dart';

class AppState extends ChangeNotifier {
  AppState._(this._prefs, this.analyzer) : online = OnlineChecker(analyzer) {
    _languageCode = _prefs.getString(_kLang) ?? 'system';
    _themeMode = _prefs.getString(_kTheme) ?? 'system';
    _onlineChecks = _prefs.getBool(_kOnline) ?? true;
    _saveHistory = _prefs.getBool(_kSaveHistory) ?? true;
    _onboardingDone = _prefs.getBool(_kOnboarding) ?? false;
    final raw = _prefs.getString(_kHistory);
    if (raw != null) {
      try {
        _history = (jsonDecode(raw) as List)
            .map((e) => AnalysisResult.fromJson((e as Map).cast<String, dynamic>()))
            .toList();
      } catch (_) {
        _history = [];
      }
      // Older versions stored the same link several times: keep only the newest.
      final seen = <String>{};
      final before = _history.length;
      _history = _history.where((h) => seen.add(historyKey(h.input))).toList();
      if (_history.length != before) _persist();
    }
  }

  static Future<AppState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final analyzer = await ScamAnalyzer.load();
    return AppState._(prefs, analyzer);
  }

  static const _kLang = 'lang';
  static const _kTheme = 'theme';
  static const _kOnline = 'online_checks';
  static const _kSaveHistory = 'save_history';
  static const _kOnboarding = 'onboarding_done';
  static const _kHistory = 'history_v1';
  static const maxHistory = 300;

  final SharedPreferences _prefs;
  final ScamAnalyzer analyzer;
  final OnlineChecker online;

  late String _languageCode;
  late String _themeMode;
  late bool _onlineChecks;
  late bool _saveHistory;
  late bool _onboardingDone;
  List<AnalysisResult> _history = [];

  String get languageCode => _languageCode;
  String get themeMode => _themeMode;
  bool get onlineChecks => _onlineChecks;
  bool get saveHistory => _saveHistory;
  bool get onboardingDone => _onboardingDone;
  List<AnalysisResult> get history => List.unmodifiable(_history);

  Locale? get locale => _languageCode == 'system' ? null : Locale(_languageCode);

  set languageCode(String v) {
    _languageCode = v;
    _prefs.setString(_kLang, v);
    notifyListeners();
  }

  set themeMode(String v) {
    _themeMode = v;
    _prefs.setString(_kTheme, v);
    notifyListeners();
  }

  set onlineChecks(bool v) {
    _onlineChecks = v;
    _prefs.setBool(_kOnline, v);
    notifyListeners();
  }

  set saveHistory(bool v) {
    _saveHistory = v;
    _prefs.setBool(_kSaveHistory, v);
    notifyListeners();
  }

  set onboardingDone(bool v) {
    _onboardingDone = v;
    _prefs.setBool(_kOnboarding, v);
    notifyListeners();
  }

  // -------------------------------------------------------------- history
  void _persist() {
    _prefs.setString(_kHistory, jsonEncode(_history.map((r) => r.toJson()).toList()));
  }

  /// Identity of a scan in the history: the same link (with or without
  /// https://, www. or a trailing /) or the same message text counts once.
  String historyKey(String input) {
    final t = input.trim();
    if (analyzer.looksLikeUrl(t)) return 'u:${FeatureExtractor.normalizeUrl(t)}';
    return 'm:${t.replaceAll(RegExp(r'\s+'), ' ').toLowerCase()}';
  }

  /// Saves a scan. Scanning something already in the history does not add a
  /// second entry: the old one is replaced and moved to the top.
  void addOrUpdate(AnalysisResult r) {
    if (!_saveHistory) return;
    final key = historyKey(r.input);
    _history.removeWhere((h) => h.id == r.id || historyKey(h.input) == key);
    _history.insert(0, r);
    if (_history.length > maxHistory) _history = _history.sublist(0, maxHistory);
    _persist();
    notifyListeners();
  }

  void remove(String id) {
    _history.removeWhere((h) => h.id == id);
    _persist();
    notifyListeners();
  }

  void insertAt(int index, AnalysisResult r) {
    _history.insert(index.clamp(0, _history.length), r);
    _persist();
    notifyListeners();
  }

  void clearHistory() {
    _history.clear();
    _persist();
    notifyListeners();
  }

  Map<RiskLevel, int> get levelCounts {
    final m = {for (final l in RiskLevel.values) l: 0};
    for (final h in _history) {
      m[h.level] = m[h.level]! + 1;
    }
    return m;
  }

  /// Analyse [text] and store the result.
  AnalysisResult analyze(String text, {InputKind? kind}) {
    final r = analyzer.analyze(text, kind: kind);
    addOrUpdate(r);
    return r;
  }
}

/// Gives every widget access to [AppState] and rebuilds on changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
