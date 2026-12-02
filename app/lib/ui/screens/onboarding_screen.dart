import 'package:material_ui/material_ui.dart';

import '../../config/project_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/storage/app_state.dart';
import '../theme.dart';
import 'home_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    (Icons.manage_search_rounded, 'ob1_t', 'ob1_d', Color(0xFF06B6D4)),
    (Icons.auto_awesome, 'ob2_t', 'ob2_d', Color(0xFFA78BFA)),
    (Icons.lock_rounded, 'ob3_t', 'ob3_d', Color(0xFF34D399)),
  ];

  void _finish() {
    final app = AppScope.read(context);
    app.onboardingDone = true;
    if (widget.replay) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final last = _page == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.brandDark,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => app.languageCode = s.isArabic ? 'en' : 'ar',
                    child: Text(s.isArabic ? 'English' : 'العربية', style: const TextStyle(color: Colors.white)),
                  ),
                  const Spacer(),
                  TextButton(onPressed: _finish, child: Text(s.t('ob_skip'), style: const TextStyle(color: Colors.white70))),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final (icon, title, desc, color) = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: color.withValues(alpha: 0.14),
                            border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
                          ),
                          child: Icon(icon, size: 84, color: color),
                        ),
                        const SizedBox(height: 36),
                        if (i == 0) ...[
                          Text(s.t('app_name'),
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(s.t('graduation_project', {'university': ProjectInfo.university.of(s.lang)}),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white54, fontSize: 13)),
                          const SizedBox(height: 8),
                        ],
                        Text(s.t(title),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 14),
                        Text(s.t(desc),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.55)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _page ? 26 : 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.accent : Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.brandDark),
                onPressed: last
                    ? _finish
                    : () => _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
                child: Text(s.t(last ? 'ob_start' : 'ob_next')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
