import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analysis/analysis_models.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'result_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  static const _shareChannel = MethodChannel('scamguard/share');
  int _index = 0;

  void selectTab(int i) => setState(() => _index = i);

  bool get _supportsShare => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    if (_supportsShare) {
      _shareChannel.setMethodCallHandler((call) async {
        if (call.method == 'sharedText' && call.arguments is String) {
          _openShared(call.arguments as String);
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkInitialShare());
    }
  }

  Future<void> _checkInitialShare() async {
    try {
      final text = await _shareChannel.invokeMethod<String>('getSharedText');
      if (text != null && text.trim().isNotEmpty) _openShared(text);
    } on PlatformException {
      // ignore
    } on MissingPluginException {
      // ignore
    }
  }

  void _openShared(String text) {
    if (!mounted) return;
    final app = AppScope.read(context);
    final result = app.analyze(text, kind: InputKind.message);
    Navigator.of(context).popUntil((r) => r.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('shared_received'))));
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ResultScreen(result: result)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onShowHistory: () => selectTab(1)),
      const HistoryScreen(),
      const LearnScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: selectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.shield_outlined),
            selectedIcon: const Icon(Icons.shield_rounded),
            label: context.tr('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded),
            selectedIcon: const Icon(Icons.history_toggle_off_rounded),
            label: context.tr('nav_history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school_rounded),
            label: context.tr('nav_learn'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: context.tr('nav_settings'),
          ),
        ],
      ),
    );
  }
}
