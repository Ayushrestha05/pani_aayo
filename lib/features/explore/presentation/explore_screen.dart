import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.exploreTitle)),
    body: const Center(child: CircularProgressIndicator()),
  );
}
