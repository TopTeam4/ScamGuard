import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/learn_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'qr_scan_screen.dart';
import 'result_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onShowHistory});

  final VoidCallback onShowHistory;

  Future<void> _pasteAndCheck(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return;
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('clipboard_empty'))));
      return;
    }
    final result = AppScope.read(context).analyze(text);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final history = app.history;
    final counts = app.levelCounts;
    final tip = scamTips[DateTime.now().day % scamTips.length];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _Header(),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.18,
            children: [
              _ActionTile(
                icon: Icons.sms_rounded,
                color: const Color(0xFF2563EB),
                title: s.t('action_scan_message'),
                subtitle: s.t('action_desc_message'),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ScanScreen(mode: ScanMode.message))),
              ),
              _ActionTile(
                icon: Icons.link_rounded,
                color: const Color(0xFF7C3AED),
                title: s.t('action_scan_link'),
                subtitle: s.t('action_desc_link'),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ScanScreen(mode: ScanMode.link))),
              ),
              _ActionTile(
                icon: Icons.qr_code_scanner_rounded,
                color: const Color(0xFF0891B2),
                title: s.t('action_scan_qr'),
                subtitle: s.t('action_desc_qr'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QrScanScreen())),
              ),
              _ActionTile(
                icon: Icons.content_paste_go_rounded,
                color: const Color(0xFFDB2777),
                title: s.t('action_paste'),
                subtitle: s.t('action_desc_paste'),
                onTap: () => _pasteAndCheck(context),
              ),
            ],
          ),
          SectionTitle(s.t('home_stats_title'), icon: Icons.insights_rounded),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    _Stat(value: history.length, label: s.t('stat_total'), color: Theme.of(context).colorScheme.primary),
                    _Stat(value: counts[RiskLevel.dangerous]!, label: s.t('stat_dangerous'), color: AppColors.dangerous),
                    _Stat(value: counts[RiskLevel.suspicious]!, label: s.t('stat_suspicious'), color: AppColors.suspicious),
                    _Stat(value: counts[RiskLevel.safe]!, label: s.t('stat_safe'), color: AppColors.safe),
                  ],
                ),
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _DistributionBar(counts: counts),
                ],
              ],
            ),
          ),
          SectionTitle(
            s.t('home_recent'),
            icon: Icons.history_rounded,
            trailing: history.isEmpty
                ? null
                : TextButton(onPressed: onShowHistory, child: Text(s.t('home_see_all'))),
          ),
          if (history.isEmpty)
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.travel_explore_rounded, color: Theme.of(context).colorScheme.outline, size: 34),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.t('home_empty'))),
                ],
              ),
            )
          else
            ...history.take(3).map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HistoryTile(result: r),
                )),
          SectionTitle(s.t('home_tip_title'), icon: Icons.lightbulb_rounded),
          AppCard(
            color: tip.color.withValues(alpha: 0.08),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: tip.color.withValues(alpha: 0.15),
                  child: Icon(tip.icon, color: tip.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tip.title.of(s.lang), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text(tip.protect.first.of(s.lang), style: const TextStyle(height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [AppColors.brandDark, AppColors.brand, Color(0xFF0E7490)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        boxShadow: [
          BoxShadow(color: AppColors.brand.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shield_rounded, color: AppColors.accent, size: 22),
                    const SizedBox(width: 6),
                    Text(s.t('app_name'),
                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(s.t('home_greeting'),
                    style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 6),
                Text(s.t('home_sub'), style: const TextStyle(color: Colors.white70, height: 1.45, fontSize: 13.5)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(s.t('protected_by'),
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const _ShieldArt(),
        ],
      ),
    );
  }
}

class _ShieldArt extends StatelessWidget {
  const _ShieldArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield_rounded, size: 96, color: Colors.white.withValues(alpha: 0.12)),
          const Icon(Icons.shield_rounded, size: 70, color: Colors.white),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Icon(Icons.check_rounded, size: 40, color: AppColors.brand),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.color, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          const SizedBox(height: 2),
          Text(subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _DistributionBar extends StatelessWidget {
  const _DistributionBar({required this.counts});

  final Map<RiskLevel, int> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (final l in [RiskLevel.dangerous, RiskLevel.suspicious, RiskLevel.safe])
              if (counts[l]! > 0) Expanded(flex: counts[l]!, child: ColoredBox(color: AppColors.level(l))),
          ],
        ),
      ),
    );
  }
}

/// Compact row used on the home and history screens.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final subtitle = [
      kindLabel(context, result.kind),
      if (result.category != null) s.category(result.category!),
      formatDate(context, result.createdAt),
    ].join(' • ');
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(result: result, fromHistory: true))),
      child: Row(
        children: [
          ScoreBubble(score: result.score, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(kindIcon(result.kind), size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        result.input.replaceAll('\n', ' '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: ScamAnalyzerDirection.of(result.input),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          LevelBadge(level: result.level, compact: true),
        ],
      ),
    );
  }
}

/// Picks LTR/RTL for user text based on its first strong character.
class ScamAnalyzerDirection {
  static TextDirection of(String text) {
    for (final r in text.runes) {
      if ((r >= 0x0600 && r <= 0x06FF) || (r >= 0x0750 && r <= 0x077F)) return TextDirection.rtl;
      if ((r >= 0x41 && r <= 0x5A) || (r >= 0x61 && r <= 0x7A)) return TextDirection.ltr;
    }
    return TextDirection.ltr;
  }
}
