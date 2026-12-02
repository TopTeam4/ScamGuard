import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../config/project_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings_title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionTitle(s.t('language'), icon: Icons.translate_rounded),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'system', label: Text(s.t('lang_system'))),
              ButtonSegment(value: 'ar', label: Text(s.t('lang_ar'))),
              ButtonSegment(value: 'en', label: Text(s.t('lang_en'))),
            ],
            selected: {app.languageCode},
            onSelectionChanged: (v) => app.languageCode = v.first,
          ),
          SectionTitle(s.t('theme'), icon: Icons.palette_rounded),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'system', label: Text(s.t('theme_system')), icon: const Icon(Icons.brightness_auto_rounded)),
              ButtonSegment(value: 'light', label: Text(s.t('theme_light')), icon: const Icon(Icons.light_mode_rounded)),
              ButtonSegment(value: 'dark', label: Text(s.t('theme_dark')), icon: const Icon(Icons.dark_mode_rounded)),
            ],
            selected: {app.themeMode},
            onSelectionChanged: (v) => app.themeMode = v.first,
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.travel_explore_rounded),
                  title: Text(s.t('online_checks'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(s.t('online_checks_desc')),
                  value: app.onlineChecks,
                  onChanged: (v) => app.onlineChecks = v,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.history_rounded),
                  title: Text(s.t('save_history'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(s.t('save_history_desc')),
                  value: app.saveHistory,
                  onChanged: (v) => app.saveHistory = v,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: Text(s.t('history_clear')),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        content: Text(s.t('history_clear_confirm')),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.t('cancel'))),
                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(s.t('delete'))),
                        ],
                      ),
                    );
                    if (ok == true) app.clearHistory();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.auto_awesome),
                  title: Text(s.t('about_model')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.slideshow_rounded),
                  title: Text(s.t('show_intro')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const OnboardingScreen(replay: true))),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_rounded),
                  title: Text(s.t('privacy_title')),
                  subtitle: Text(s.t('privacy_text')),
                  isThreeLine: true,
                ),
              ],
            ),
          ),
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.ios_share_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.t('share_tip'), style: const TextStyle(height: 1.45))),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Center(
            child: Text('${s.t('app_name')} • ${s.t('version')} ${ProjectInfo.appVersion}',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              s.t('graduation_project', {'university': ProjectInfo.university.of(s.lang)}),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
