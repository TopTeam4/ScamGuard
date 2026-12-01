import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show ScamAnalyzerDirection;

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.result, this.fromHistory = false});

  final AnalysisResult result;
  final bool fromHistory;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _onlineRunning = false;
  bool _onlineFinishedNothing = false;

  AnalysisResult get r => widget.result;

  bool get _hasCheckableLinks => r.urls.any((u) => !u.trusted);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppScope.read(context);
      if (!widget.fromHistory && app.onlineChecks && !r.onlineChecked && _hasCheckableLinks) {
        _runOnline();
      }
    });
  }

  Future<void> _runOnline() async {
    final app = AppScope.read(context);
    setState(() => _onlineRunning = true);
    final before = r.urls.fold<int>(0, (n, u) => n + u.findings.length) + r.urls.length;
    await app.online.enrich(r);
    if (!mounted) return;
    final after = r.urls.fold<int>(0, (n, u) => n + u.findings.length) + r.urls.length;
    setState(() {
      _onlineRunning = false;
      _onlineFinishedNothing = after == before;
    });
    app.addOrUpdate(r);
  }

  String _report(S s) {
    final b = StringBuffer()
      ..writeln('🛡️ ${s.t('report_header')}')
      ..writeln('${s.t('report_verdict')}: ${s.t('level_${r.level.name}')} (${r.score}/100)');
    if (r.category != null) b.writeln('${s.t('result_category')}: ${s.category(r.category!)}');
    b.writeln();
    for (final f in r.allFindings.where((f) => f.severity != Severity.positive && f.severity != Severity.info).take(8)) {
      b.writeln('• ${s.findingTitle(f.code, f.params)}');
    }
    b
      ..writeln()
      ..writeln('— ${s.t('result_text')}:')
      ..writeln(r.input.length > 400 ? '${r.input.substring(0, 400)}…' : r.input);
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final level = r.level;
    final color = AppColors.level(level);
    final reasons = r.allFindings;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('result_title')),
        actions: [
          IconButton(
            tooltip: s.t('result_copy'),
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _report(s)));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('result_copied'))));
            },
          ),
          IconButton(
            tooltip: s.t('result_share'),
            icon: const Icon(Icons.share_rounded),
            onPressed: () => SharePlus.instance.share(ShareParams(text: _report(s))),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            // ---------------------------------------------------- verdict
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
              child: Column(
                children: [
                  RiskGauge(score: r.score),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(AppColors.levelIcon(level), color: color, size: 30),
                      const SizedBox(width: 8),
                      Text(levelLabel(context, level),
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.t('level_${level.name}_desc'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45),
                  ),
                  if (r.category != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: color.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.category_rounded, size: 18, color: color),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${s.t('result_category')}: ${s.category(r.category!)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // ------------------------------------------------- AI analysis
            if (r.aiProbabilities != null) ...[
              SectionTitle(s.t('result_ai_title'), icon: Icons.auto_awesome),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (r.aiReliable) ...[
                      ProbabilityBar(label: s.t('ai_scam'), value: r.aiProbabilities!['scam']!, color: AppColors.dangerous),
                      ProbabilityBar(label: s.t('ai_spam'), value: r.aiProbabilities!['spam']!, color: AppColors.suspicious),
                      ProbabilityBar(label: s.t('ai_safe'), value: r.aiProbabilities!['safe']!, color: AppColors.safe),
                      if (r.aiKeywords.isNotEmpty && r.score >= 30) ...[
                        const SizedBox(height: 12),
                        Text(s.t('ai_keywords'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: r.aiKeywords
                              .map((k) => Chip(
                                    label: Text(k),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: AppColors.dangerous.withValues(alpha: 0.08),
                                    side: BorderSide(color: AppColors.dangerous.withValues(alpha: 0.3)),
                                  ))
                              .toList(),
                        ),
                      ],
                    ] else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.translate_rounded, color: Color(0xFF7C3AED)),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s.t('ai_not_reliable'), style: const TextStyle(height: 1.45))),
                        ],
                      ),
                  ],
                ),
              ),
            ],

            // ----------------------------------------------------- reasons
            SectionTitle(s.t('result_reasons'), icon: Icons.fact_check_rounded),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: reasons.isEmpty
                  ? Padding(padding: const EdgeInsets.all(8), child: Text(s.t('result_no_reasons')))
                  : Column(children: [for (final f in reasons) FindingTile(finding: f)]),
            ),

            // ------------------------------------------------------- links
            if (r.urls.isNotEmpty) ...[
              SectionTitle(s.t('result_links'), icon: Icons.link_rounded),
              ...r.urls.map((u) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _UrlCard(report: u))),
            ],

            // ------------------------------------------------ online check
            if (r.urls.isNotEmpty) ...[
              SectionTitle(s.t('result_online_title'), icon: Icons.travel_explore_rounded),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('online_desc'),
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4)),
                    const SizedBox(height: 12),
                    if (_onlineRunning)
                      Row(children: [
                        const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(s.t('online_running'))),
                      ])
                    else if (r.onlineChecked)
                      Row(children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.safe),
                        const SizedBox(width: 10),
                        Expanded(child: Text(s.t(_onlineFinishedNothing ? 'online_nothing' : 'online_done'))),
                      ])
                    else
                      OutlinedButton.icon(
                        onPressed: _runOnline,
                        icon: const Icon(Icons.public_rounded),
                        label: Text(s.t('online_run')),
                      ),
                  ],
                ),
              ),
            ],

            // -------------------------------------------------------- text
            if (r.kind != InputKind.url || r.input.contains(' ')) ...[
              SectionTitle(s.t('result_text'), icon: Icons.notes_rounded),
              AppCard(
                child: Directionality(
                  textDirection: ScamAnalyzerDirection.of(r.input),
                  child: HighlightedText(text: r.input, highlights: r.highlights),
                ),
              ),
            ],

            // ----------------------------------------------------- actions
            SectionTitle(s.t('result_actions'), icon: Icons.health_and_safety_rounded),
            AppCard(
              color: color.withValues(alpha: 0.07),
              child: Column(
                children: [
                  for (final key in _recommendations(level))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_outline_rounded, color: color, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s.t(key), style: const TextStyle(height: 1.4))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(s.t('scan_another')),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _recommendations(RiskLevel level) => switch (level) {
        RiskLevel.dangerous => ['rec_dangerous_1', 'rec_dangerous_2', 'rec_dangerous_3', 'rec_dangerous_4'],
        RiskLevel.suspicious => ['rec_suspicious_1', 'rec_suspicious_2', 'rec_suspicious_3'],
        RiskLevel.safe => ['rec_safe_1', 'rec_safe_2'],
      };
}

class _UrlCard extends StatelessWidget {
  const _UrlCard({required this.report});

  final UrlReport report;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final color = AppColors.level(report.level);
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScoreBubble(score: report.score, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.registeredDomain.isEmpty ? report.url : report.registeredDomain,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      report.url,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              if (report.trusted) ...[
                const SizedBox(width: 6),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: const Icon(Icons.verified_rounded, size: 16, color: AppColors.safe),
                  label: Text(s.t('trusted_badge')),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _MiniTag(
                icon: Icons.auto_awesome,
                text: s.t('link_ai', {'p': (report.aiProbability * 100).round().clamp(1, 99).toString()}),
                color: const Color(0xFF7C3AED),
              ),
              if (report.domainAgeDays != null)
                _MiniTag(
                  icon: Icons.calendar_month_rounded,
                  text: s.t('domain_age', {'days': '${report.domainAgeDays}'}),
                  color: const Color(0xFF0891B2),
                ),
              LevelBadge(level: report.level, compact: true),
            ],
          ),
          if (report.expandedUrl != null) ...[
            const SizedBox(height: 8),
            Text(
              s.t('expanded_to', {'target': report.expandedUrl!}),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
