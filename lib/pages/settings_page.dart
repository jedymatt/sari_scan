import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentMode = MyApp.themeMode(context);
    final currentLocale = MyApp.locale(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        children: [
          _SettingsSection(
            title: l10n.language,
            child: RadioGroup<Locale?>(
              groupValue: currentLocale,
              onChanged: (locale) {
                MyApp.setLocale(context, locale);
              },
              child: Column(
                children: [
                  RadioListTile<Locale?>(
                    title: Text(l10n.systemDefault),
                    value: null,
                  ),
                  RadioListTile<Locale?>(
                    title: Text(l10n.english),
                    value: const Locale('en'),
                  ),
                  RadioListTile<Locale?>(
                    title: Text(l10n.cebuano),
                    value: const Locale('ceb'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SettingsSection(
            title: l10n.appearance,
            child: RadioGroup<ThemeMode>(
              groupValue: currentMode,
              onChanged: (mode) {
                if (mode != null) MyApp.setThemeMode(context, mode);
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.systemDefault),
                    value: ThemeMode.system,
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.light),
                    value: ThemeMode.light,
                  ),
                  RadioListTile<ThemeMode>(
                    title: Text(l10n.dark),
                    value: ThemeMode.dark,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SettingsSection(
            title: l10n.yourData,
            child: ListTile(
              leading: const Icon(Icons.phone_android_outlined),
              title: Text(l10n.savedOnPhone),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Card(child: child),
      ],
    );
  }
}
