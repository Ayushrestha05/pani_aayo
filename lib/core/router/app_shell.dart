import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/changelog/data/changelog_data.dart';
import '../../features/changelog/presentation/whats_new_modal.dart';
import '../../l10n/generated/app_localizations.dart';
import '../storage/preferences_service.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkWhatsNew());
  }

  Future<void> _checkWhatsNew() async {
    if (!mounted) return;
    if (!ref.read(appSettingsProvider).onboardingCompleted) return;
    final currentVersion = ref.read(currentAppVersionProvider);
    final lastSeen = ref.read(appSettingsProvider).lastSeenChangelogVersion;
    if (lastSeen == null) {
      await ref
          .read(appSettingsProvider.notifier)
          .setLastSeenChangelogVersion(currentVersion);
      return;
    }
    final unseen = ChangelogCatalog.unseenReleases(
      lastSeenVersion: lastSeen,
      currentVersion: currentVersion,
    );
    if (unseen.isEmpty || !mounted) return;
    await showWhatsNewModal(context, releases: unseen);
    if (!mounted) return;
    await ref
        .read(appSettingsProvider.notifier)
        .setLastSeenChangelogVersion(currentVersion);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final shell = widget.shell;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.map_outlined),
            selectedIcon: const Icon(Icons.map),
            label: l.tabExplore,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l.tabInsights,
          ),
          NavigationDestination(
            icon: const Icon(Icons.campaign_outlined),
            selectedIcon: const Icon(Icons.campaign),
            label: l.tabNotices,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.tabSettings,
          ),
        ],
      ),
    );
  }
}
