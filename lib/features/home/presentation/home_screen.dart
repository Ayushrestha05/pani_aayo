import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.homeTitle)),
    body: const Center(child: CircularProgressIndicator()),
  );
}
