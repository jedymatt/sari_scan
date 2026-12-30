import 'package:material_ui/material_ui.dart';
import 'package:sari_scan/l10n/app_localizations.dart';
import 'package:sari_scan/pages/settings_page.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context)!.settings,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const SettingsPage()),
      ),
      icon: const Icon(Icons.settings),
    );
  }
}
