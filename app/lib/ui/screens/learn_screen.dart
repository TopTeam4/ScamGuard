import 'package:material_ui/material_ui.dart';

import '../../core/l10n/learn_content.dart';
import '../../core/l10n/strings.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show ScamAnalyzerDirection;
import 'scan_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('learn_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(s.t('learn_sub'), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 14),
          // Quiz card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF2563EB)]),
            ),
            child: Row(
              children: [
                const Icon(Icons.quiz_rounded, color: Colors.white, size: 46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.t('quiz_title'),
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(s.t('quiz_desc'), style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 10),
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuizScreen())),
                        child: Text(s.t('quiz_start')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(s.t('tips_title'), icon: Icons.menu_book_rounded),
          for (final tip in scamTips) Padding(padding: const EdgeInsets.only(bottom: 10), child: _TipCard(tip: tip)),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.tip});

  final ScamTip tip;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final example = tip.example.of(s.lang);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(backgroundColor: tip.color.withValues(alpha: 0.14), child: Icon(tip.icon, color: tip.color)),
          title: Text(tip.title.of(s.lang), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tip.description.of(s.lang), style: const TextStyle(height: 1.5)),
            const SizedBox(height: 12),
            Text(s.t('example'), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerous.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.dangerous.withValues(alpha: 0.25)),
              ),
              child: Text(example, textDirection: ScamAnalyzerDirection.of(example), style: const TextStyle(height: 1.5)),
            ),
            const SizedBox(height: 12),
            Text(s.t('how_to_protect'), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            for (final p in tip.protect)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_rounded, size: 18, color: AppColors.safe),
                    const SizedBox(width: 6),
                    Expanded(child: Text(p.of(s.lang), style: const TextStyle(height: 1.4))),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ScanScreen(mode: ScanMode.message, initialText: example),
              )),
              icon: const Icon(Icons.manage_search_rounded),
              label: Text(s.t('try_in_scanner')),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int _score = 0;
  bool? _answer;
  bool _finished = false;

  void _choose(bool saysScam) {
    if (_answer != null) return;
    setState(() {
      _answer = saysScam;
      if (saysScam == quizItems[_index].isScam) _score++;
    });
  }

  void _next() {
    setState(() {
      if (_index == quizItems.length - 1) {
        _finished = true;
      } else {
        _index++;
        _answer = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('quiz_title'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _finished ? _result(s) : _question(s),
        ),
      ),
    );
  }

  Widget _result(S s) {
    final great = _score >= quizItems.length - 2;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(great ? Icons.emoji_events_rounded : Icons.school_rounded,
              size: 90, color: great ? AppColors.suspicious : Theme.of(context).colorScheme.primary),
          const SizedBox(height: 14),
          Text(s.t('quiz_score', {'score': '$_score', 'total': '${quizItems.length}'}),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(s.t(great ? 'quiz_great' : 'quiz_ok'), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => setState(() {
              _index = 0;
              _score = 0;
              _answer = null;
              _finished = false;
            }),
            icon: const Icon(Icons.replay_rounded),
            label: Text(s.t('quiz_retry')),
          ),
        ],
      ),
    );
  }

  Widget _question(S s) {
    final item = quizItems[_index];
    final text = item.text.of(s.lang);
    final answered = _answer != null;
    final correct = answered && _answer == item.isScam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.t('quiz_question_n', {'n': '${_index + 1}', 'total': '${quizItems.length}'}),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        LinearProgressIndicator(value: (_index + (answered ? 1 : 0)) / quizItems.length, borderRadius: BorderRadius.circular(8)),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.sms_rounded, color: Color(0xFF2563EB)),
              const SizedBox(height: 8),
              Text(text, textDirection: ScamAnalyzerDirection.of(text), style: const TextStyle(fontSize: 16, height: 1.55)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(s.t('quiz_q'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.dangerous),
                onPressed: answered ? null : () => _choose(true),
                icon: const Icon(Icons.gpp_bad_rounded),
                label: Text(s.t('quiz_scam')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.safe),
                onPressed: answered ? null : () => _choose(false),
                icon: const Icon(Icons.verified_user_rounded),
                label: Text(s.t('quiz_legit')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (answered)
          AppCard(
            color: (correct ? AppColors.safe : AppColors.dangerous).withValues(alpha: 0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: correct ? AppColors.safe : AppColors.dangerous),
                  const SizedBox(width: 8),
                  Text(s.t(correct ? 'quiz_correct' : 'quiz_wrong'),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ]),
                const SizedBox(height: 6),
                Text(item.explanation.of(s.lang), style: const TextStyle(height: 1.45)),
              ],
            ),
          ),
        const Spacer(),
        if (answered)
          FilledButton(
            onPressed: _next,
            child: Text(s.t(_index == quizItems.length - 1 ? 'quiz_finish' : 'quiz_next')),
          ),
      ],
    );
  }
}
