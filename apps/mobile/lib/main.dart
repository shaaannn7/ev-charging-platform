import 'package:brand_config/brand_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

/// Release entrypoint — ZERO imports from lib/flavors/dev/ (no sample data).
void main() {
  runApp(const ProviderScope(child: EvPlatformApp()));
}

class EvPlatformApp extends ConsumerWidget {
  const EvPlatformApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const brand = BrandConfig();
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: brand.displayName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: buildAmoledDarkTheme(),
      darkTheme: buildAmoledDarkTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      routerConfig: router,
    );
  }
}
