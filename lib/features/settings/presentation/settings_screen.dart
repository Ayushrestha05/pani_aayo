import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.settingsTitle)),
    body: const Center(child: CircularProgressIndicator()),
  );
}
