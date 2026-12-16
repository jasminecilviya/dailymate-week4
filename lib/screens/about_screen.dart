import 'package:material_ui/material_ui.dart';

import '../app_info.dart';
import '../theme/app_theme.dart';

/// Screen 6: what DailyMate is, who built it, and how to get in touch.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 17),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 68,
                    height: 68,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                const SizedBox(height: 14),
                Text(AppInfo.name, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  AppInfo.tagline,
                  style: textTheme.bodyMedium?.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Version ${AppInfo.version}',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                AppInfo.description,
                style: textTheme.bodyMedium?.copyWith(height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.code_rounded,
                        size: 18,
                        color: palette.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Developed by',
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              AppInfo.developer,
                              style: textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.mail_outline_rounded,
                        size: 18,
                        color: palette.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Questions or feedback?',
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                              ),
                            ),
                            const SizedBox(height: 3),
                            SelectableText(
                              AppInfo.contactEmail,
                              style: textTheme.titleSmall?.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => _showLegal(context, _privacyPolicy),
                child: Text(
                  'Privacy policy',
                  style: TextStyle(color: palette.primary),
                ),
              ),
              Text('·', style: TextStyle(color: palette.muted)),
              TextButton(
                onPressed: () => _showLegal(context, _termsOfUse),
                child: Text(
                  'Terms of use',
                  style: TextStyle(color: palette.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '© 2026 DailyMate. All rights reserved.',
              style: textTheme.labelSmall?.copyWith(color: palette.muted),
            ),
          ),
        ],
      ),
    );
  }

  void _showLegal(BuildContext context, List<String> paragraphs) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(paragraphs.first),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final paragraph in paragraphs.skip(1))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    paragraph,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

const _privacyPolicy = [
  'Privacy policy',
  'DailyMate keeps your tasks on this device only. Nothing is uploaded, and '
      'there is no account to create.',
  'Reminders are scheduled by Android itself. No analytics, no advertising and '
      'no third-party tracking are included in the app.',
  'Deleting the app also deletes everything DailyMate stored.',
];

const _termsOfUse = [
  'Terms of use',
  'DailyMate is a study project provided as-is, without warranty. Use it to '
      'plan your day, and keep your own copy of anything critical.',
  'Notification delivery depends on the device and its battery settings, so '
      'treat reminders as a helpful nudge rather than a guarantee.',
];
