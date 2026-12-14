import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context)!.noticesTitle)),
    body: const Center(child: CircularProgressIndicator()),
  );
}
