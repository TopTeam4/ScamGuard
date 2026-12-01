import 'dart:math' as math;

import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/strings.dart';
import '../theme.dart';

String levelLabel(BuildContext context, RiskLevel l) => context.tr(switch (l) {
      RiskLevel.safe => 'level_safe',
      RiskLevel.suspicious => 'level_suspicious',
      RiskLevel.dangerous => 'level_dangerous',
    });

String kindLabel(BuildContext context, InputKind k) => context.tr('kind_${k.name}');

IconData kindIcon(InputKind k) => switch (k) {
      InputKind.message => Icons.sms_rounded,
      InputKind.url => Icons.link_rounded,
      InputKind.qr => Icons.qr_code_2_rounded,
    };

String formatDate(BuildContext context, DateTime d) {
  final lang = S.of(context).lang;
  try {
    return intl.DateFormat('d MMM yyyy • HH:mm', lang).format(d);
  } catch (_) {
    return intl.DateFormat('yyyy-MM-dd HH:mm').format(d);
  }
}

/// Semi-circular animated gauge showing the 0-100 risk score.
class RiskGauge extends StatelessWidget {
  const RiskGauge({super.key, required this.score, this.size = 220});

  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final level = levelForScore(score);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score.toDouble()),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size * 0.62,
          child: CustomPaint(
            painter: _GaugePainter(value / 100, Theme.of(context).colorScheme.surfaceContainerHighest),
            child: Align(
              alignment: const Alignment(0, 0.75),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value.round().toString(),
                    style: TextStyle(
                      fontSize: size * 0.22,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      color: AppColors.level(levelForScore(value.round())),
                    ),
                  ),
                  Text(
                    context.tr('risk_score'),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: Semantics(label: '${context.tr('risk_score')} $score ${levelLabel(context, level)}'),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.fraction, this.trackColor);

  final double fraction;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.085;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - stroke / 2 - 4),
      radius: size.width / 2 - stroke / 2,
    );
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, math.pi, math.pi, false, track);
    final grad = Paint()
      ..shader = const SweepGradient(
        startAngle: math.pi,
        endAngle: 2 * math.pi,
        colors: [AppColors.safe, AppColors.suspicious, AppColors.dangerous],
        stops: [0.15, 0.5, 0.85],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    if (fraction > 0.001) {
      canvas.drawArc(rect, math.pi, math.pi * fraction.clamp(0, 1), false, grad);
    }
    // knob
    final angle = math.pi + math.pi * fraction.clamp(0, 1);
    final c = rect.center + Offset(math.cos(angle), math.sin(angle)) * rect.width / 2;
    canvas.drawCircle(c, stroke * 0.62, Paint()..color = Colors.white);
    canvas.drawCircle(
      c,
      stroke * 0.42,
      Paint()..color = AppColors.level(levelForScore((fraction * 100).round())),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.fraction != fraction || old.trackColor != trackColor;
}

class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.level, this.compact = false});

  final RiskLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.level(level);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: compact ? 3 : 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppColors.levelIcon(level), size: compact ? 14 : 18, color: color),
          const SizedBox(width: 4),
          Text(
            levelLabel(context, level),
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: compact ? 12 : 14),
          ),
        ],
      ),
    );
  }
}

class ScoreBubble extends StatelessWidget {
  const ScoreBubble({super.key, required this.score, this.size = 46});

  final int score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.level(levelForScore(score));
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color, width: 2.4),
      ),
      child: Text(
        '$score',
        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: size * 0.34),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.icon, this.trailing});

  final String text;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A reason behind the verdict.
class FindingTile extends StatelessWidget {
  const FindingTile({super.key, required this.finding});

  final Finding finding;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final color = AppColors.severity(finding.severity);
    final sourceKey = 'source_${finding.source}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(AppColors.severityIcon(finding.severity), color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.findingTitle(finding.code, finding.params),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _SourceChip(label: s.t(sourceKey), source: finding.source),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  s.findingDesc(finding.code, finding.params),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.4, fontSize: 13.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.label, required this.source});

  final String label;
  final String source;

  @override
  Widget build(BuildContext context) {
    final color = switch (source) {
      'ai' => const Color(0xFF7C3AED),
      'online' => const Color(0xFF0891B2),
      _ => Theme.of(context).colorScheme.outline,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.6))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (source == 'ai') Icon(Icons.auto_awesome, size: 11, color: color),
          if (source == 'ai') const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Shows the analysed text with the suspicious parts highlighted.
class HighlightedText extends StatelessWidget {
  const HighlightedText({super.key, required this.text, required this.highlights});

  final String text;
  final List<Highlight> highlights;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: 15, height: 1.6, color: Theme.of(context).colorScheme.onSurface);
    final sorted = [...highlights]..sort((a, b) => a.start.compareTo(b.start));
    final spans = <TextSpan>[];
    var pos = 0;
    for (final h in sorted) {
      final start = h.start.clamp(0, text.length);
      final end = h.end.clamp(0, text.length);
      if (start < pos || end <= start) continue;
      if (start > pos) spans.add(TextSpan(text: text.substring(pos, start)));
      final color = AppColors.severity(h.severity);
      spans.add(TextSpan(
        text: text.substring(start, end),
        style: TextStyle(
          backgroundColor: color.withValues(alpha: 0.22),
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationColor: color,
        ),
      ));
      pos = end;
    }
    if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
    return SelectableText.rich(TextSpan(style: base, children: spans));
  }
}

class ProbabilityBar extends StatelessWidget {
  const ProbabilityBar({super.key, required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 92, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 12,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text('${(value * 100).round().clamp(0, 99) == 99 && value > 0.99 ? '99+' : (value * 100).round()}%',
                textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}
