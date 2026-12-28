import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Official Pani Aayo! droplet brand mark from `assets/icon/app_icon.png`.
/// Sizes match `.stitch/DESIGN.md`: 32 (App Bar), 48 (About/Changelog), 72 (Onboarding).
class PaniBrandMark extends StatelessWidget {
  const PaniBrandMark({super.key, this.size = 32, this.borderRadius = 8});

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/icon/app_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'Pani Aayo!',
      ),
    );
  }
}

/// Top App Bar gear action (Direction B navigation pattern) opening `/settings`.
class SettingsActionButton extends StatelessWidget {
  const SettingsActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return IconButton(
      icon: const Icon(Icons.settings_outlined),
      tooltip: l.tabSettings,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: () => context.push('/settings'),
    );
  }
}
