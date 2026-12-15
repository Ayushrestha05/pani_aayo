import 'package:dynamic_color/dynamic_color.dart';
import 'package:cupertino_ui/cupertino_ui.dart' as cui;
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/sync/sync_service.dart';
import 'core/storage/preferences_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';

class PaniAayoApp extends ConsumerWidget {
  const PaniAayoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(routerProvider);
    ref.watch(syncServiceProvider); // attach connectivity/lifecycle sync
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final useDynamic = settings.useDynamicColor;
        final light = useDynamic && lightDynamic != null
            ? lightDynamic.harmonized()
            : AppTheme.fallbackLight();
        final dark = useDynamic && darkDynamic != null
            ? darkDynamic.harmonized()
            : AppTheme.fallbackDark();
        return MaterialApp.router(
          title: 'Pani Aayo!',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(light),
          darkTheme: AppTheme.build(dark),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            fl.GlobalWidgetsLocalizations.delegate,
            cui.GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
        );
      },
    );
  }
}
