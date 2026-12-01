import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/learn_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart' show ScamAnalyzerDirection;
import 'result_screen.dart';

enum ScanMode { message, link }

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.mode, this.initialText});

  final ScanMode mode;
  final String? initialText;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialText);
  bool _busy = false;
  TextDirection _direction = TextDirection.ltr;

  bool get _isLink => widget.mode == ScanMode.link;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final d = ScamAnalyzerDirection.of(_controller.text);
      if (d != _direction) setState(() => _direction = d);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null) {
      _controller.text = text;
      _controller.selection = TextSelection.collapsed(offset: text.length);
    }
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('scan_empty_error'))));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    // Small delay so the progress animation is visible; analysis itself takes a few ms.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final result = AppScope.read(context).analyze(text, kind: _isLink ? InputKind.url : InputKind.message);
    setState(() => _busy = false);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final examples = _isLink ? linkExamples : messageExamples.map((e) => e.of(s.lang)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.t(_isLink ? 'scan_title_link' : 'scan_title_message'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            TextField(
              controller: _controller,
              autofocus: widget.initialText == null,
              minLines: _isLink ? 2 : 6,
              maxLines: _isLink ? 4 : 12,
              textDirection: _direction,
              keyboardType: _isLink ? TextInputType.url : TextInputType.multiline,
              style: const TextStyle(fontSize: 16, height: 1.5),
              decoration: InputDecoration(
                hintText: s.t(_isLink ? 'scan_hint_link' : 'scan_hint_message'),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(bottom: 0),
                  child: Icon(_isLink ? Icons.link_rounded : Icons.sms_outlined),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _paste,
                    icon: const Icon(Icons.content_paste_rounded, size: 20),
                    label: Text(s.t('scan_paste')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _controller.clear(),
                    icon: const Icon(Icons.clear_rounded, size: 20),
                    label: Text(s.t('scan_clear')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _analyze,
              icon: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : const Icon(Icons.manage_search_rounded),
              label: Text(s.t(_busy ? 'analyzing' : 'scan_button')),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.lock_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(s.t('scan_privacy'),
                      style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
              ],
            ),
            SectionTitle(s.t('scan_examples'), icon: Icons.science_rounded),
            ...examples.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () {
                    _controller.text = e;
                    _controller.selection = TextSelection.collapsed(offset: e.length);
                  },
                  child: Row(
                    children: [
                      Icon(Icons.touch_app_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(e,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textDirection: ScamAnalyzerDirection.of(e),
                            style: const TextStyle(fontSize: 13.5, height: 1.4)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
