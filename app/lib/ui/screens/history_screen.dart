import 'package:material_ui/material_ui.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show HistoryTile;

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  RiskLevel? _filter;
  String _query = '';

  Future<void> _confirmClear(BuildContext context) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('history_clear')),
        content: Text(s.t('history_clear_confirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('delete'))),
        ],
      ),
    );
    if (ok == true && context.mounted) AppScope.read(context).clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final all = app.history;
    final items = all.where((r) {
      if (_filter != null && r.level != _filter) return false;
      if (_query.isNotEmpty && !r.input.toLowerCase().contains(_query.toLowerCase())) return false;
      return true;
    }).toList();
    final counts = app.levelCounts;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('history_title')),
        actions: [
          if (all.isNotEmpty)
            IconButton(
              tooltip: s.t('history_clear'),
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: all.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.manage_history_rounded, size: 72, color: Theme.of(context).colorScheme.outlineVariant),
                  const SizedBox(height: 12),
                  Text(s.t('history_empty')),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('chart_title'), style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      _BarChart(counts: counts),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: s.t('history_search'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(label: s.t('filter_all'), selected: _filter == null, onTap: () => setState(() => _filter = null)),
                      for (final l in [RiskLevel.dangerous, RiskLevel.suspicious, RiskLevel.safe])
                        _FilterChip(
                          label: '${levelLabel(context, l)} (${counts[l]})',
                          color: AppColors.level(l),
                          selected: _filter == l,
                          onTap: () => setState(() => _filter = l),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final r in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Dismissible(
                      key: ValueKey(r.id),
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(color: AppColors.dangerous, borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.delete_rounded, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        final index = app.history.indexWhere((h) => h.id == r.id);
                        app.remove(r.id);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(s.t('history_deleted')),
                          action: SnackBarAction(label: s.t('undo'), onPressed: () => app.insertAt(index, r)),
                        ));
                      },
                      child: HistoryTile(result: r),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        avatar: color == null ? null : CircleAvatar(backgroundColor: color, radius: 5),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.counts});

  final Map<RiskLevel, int> counts;

  @override
  Widget build(BuildContext context) {
    final max = counts.values.fold<int>(1, (a, b) => b > a ? b : a);
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final l in [RiskLevel.dangerous, RiskLevel.suspicious, RiskLevel.safe])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${counts[l]}', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.level(l))),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: counts[l]! / max),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => Container(
                        height: 4 + 86 * v,
                        decoration: BoxDecoration(
                          color: AppColors.level(l),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(levelLabel(context, l), style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
