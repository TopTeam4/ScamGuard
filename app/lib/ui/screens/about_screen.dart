import 'package:material_ui/material_ui.dart';

import '../../config/project_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final info = AppScope.of(context).analyzer.info;
    final m = info.metrics;
    final msg = (m['message'] as Map?)?.cast<String, dynamic>() ?? {};
    final url = (m['url'] as Map?)?.cast<String, dynamic>() ?? {};
    final cat = (m['category'] as Map?)?.cast<String, dynamic>() ?? {};

    return Scaffold(
      appBar: AppBar(title: Text(s.t('about'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          AppCard(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [AppColors.brandDark, AppColors.brand]),
                  ),
                  child: const Icon(Icons.shield_rounded, color: Colors.white, size: 46),
                ),
                const SizedBox(height: 10),
                Text(s.t('app_name'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                Text(s.t('app_tagline'), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                Text(s.t('about_desc'), textAlign: TextAlign.center, style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
          SectionTitle(s.t('team'), icon: Icons.school_rounded),
          const _TeamCard(),
          SectionTitle(s.t('how_it_works'), icon: Icons.account_tree_rounded),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final k in ['how_1', 'how_2', 'how_3', 'how_4', 'how_5'])
                  Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(s.t(k), style: const TextStyle(height: 1.45))),
              ],
            ),
          ),
          SectionTitle(s.t('message_model'), icon: Icons.sms_rounded),
          _MetricsCard(
            subtitle: '${s.t('m_trained_on')}: ${_n(msg['train_size'])} • ${s.t('m_features')}: ${_n(info.messageVocabulary)}',
            sections: [
              (s.t('m_test_internal'), (msg['binary'] as Map?)?.cast<String, dynamic>()),
              (s.t('m_test_external'), (msg['external_uci'] as Map?)?.cast<String, dynamic>()),
            ],
          ),
          SectionTitle(s.t('url_model'), icon: Icons.link_rounded),
          _MetricsCard(
            subtitle: '${s.t('m_trained_on')}: ${_n(url['train_size'])} • ${s.t('m_features')}: ${_n(info.urlVocabulary)} + 25',
            sections: [
              (s.t('m_test_internal'), (url['test'] as Map?)?.cast<String, dynamic>()),
              ('${s.t('m_test_external')} — Hannousse 2021', (url['external_hannousse'] as Map?)?.cast<String, dynamic>()),
              ('${s.t('m_test_external')} — PhiUSIIL 2024', (url['external_phiusiil'] as Map?)?.cast<String, dynamic>()),
            ],
          ),
          if (cat.isNotEmpty) ...[
            SectionTitle(s.t('category_model'), icon: Icons.category_rounded),
            AppCard(
              child: Row(
                children: [
                  _MetricChip(label: s.t('m_accuracy'), value: cat['accuracy']),
                  _MetricChip(label: s.t('m_f1'), value: cat['weighted_f1']),
                ],
              ),
            ),
          ],
          SectionTitle(s.t('datasets_credit'), icon: Icons.dataset_rounded),
          const AppCard(
            child: Text(
              '• Scam Shield v2 — 48k SMS/e-mail/chat messages (CC-BY-4.0)\n'
              '• UCI SMS Spam Collection — Almeida & Hidalgo, 2011\n'
              '• Phishing & Benign URLs dataset — 886k URLs (CC-BY-SA-4.0)\n'
              '• Web page phishing dataset — Hannousse & Yahiouche, 2021 (CC-BY-4.0)\n'
              '• PhiUSIIL Phishing URL dataset — Prasad & Chandra, UCI 2024',
              textDirection: TextDirection.ltr,
              style: TextStyle(height: 1.6, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  static String _n(Object? v) {
    if (v is! num) return '-';
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({required this.subtitle, required this.sections});

  final String subtitle;
  final List<(String, Map<String, dynamic>?)> sections;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5)),
          for (final (title, data) in sections)
            if (data != null) ...[
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricChip(label: s.t('m_accuracy'), value: data['accuracy']),
                  _MetricChip(label: s.t('m_precision'), value: data['precision']),
                  _MetricChip(label: s.t('m_recall'), value: data['recall']),
                  _MetricChip(label: s.t('m_f1'), value: data['f1']),
                  _MetricChip(label: s.t('m_auc'), value: data['roc_auc']),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final v = value is num ? '${((value as num) * 100).toStringAsFixed(1)}%' : '-';
    return Container(
      width: 98,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      margin: const EdgeInsetsDirectional.only(end: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(v, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Theme.of(context).colorScheme.primary)),
          Text(label, style: const TextStyle(fontSize: 11.5), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final lang = s.lang;
    // Noto Sans Arabic covers the Kurdish letters used in some names (ە, ڤ).
    final nameStyle = TextStyle(
      fontFamily: lang == 'ar' ? 'NotoSansArabic' : null,
      fontWeight: FontWeight.w700,
      fontSize: 15,
    );
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.account_balance_rounded, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ProjectInfo.university.of(lang),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    Text(ProjectInfo.college.of(lang), style: muted),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(ProjectInfo.department.of(lang), style: muted),
          Text('${s.t('academic_year')}: ${ProjectInfo.year}', style: muted),
          const Divider(height: 24),
          Text(s.t('students'), style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          for (var i = 0; i < ProjectInfo.team.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                    child: Text('${i + 1}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(ProjectInfo.team[i].of(lang), style: nameStyle)),
                ],
              ),
            ),
          const Divider(height: 24),
          Row(
            children: [
              Icon(Icons.workspace_premium_rounded, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Text('${s.t('supervisor')}: ', style: const TextStyle(fontWeight: FontWeight.w800)),
              Expanded(child: Text(ProjectInfo.supervisor.of(lang), style: nameStyle)),
            ],
          ),
        ],
      ),
    );
  }
}
