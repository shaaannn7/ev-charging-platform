import 'package:brand_config/brand_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/services/device_location_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/maplibre_map_adapter.dart';
import 'features/account/application/account_controller.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/discovery/application/discovery_controller.dart';
import 'features/discovery/data/osm_overpass_discovery_repository.dart';
import 'features/garage/application/add_vehicle_controller.dart';
import 'features/garage/application/garage_controller.dart';
import 'features/reports/application/reports_controller.dart';
import 'features/saved/application/saved_controller.dart';
import 'features/station_details/application/station_details_controller.dart';
import 'flavors/dev/dev_router.dart';
import 'flavors/dev/dev_step2_fixtures.dart';
import 'flavors/dev/dev_step3_fixtures.dart';
import 'flavors/dev/dev_step4_fixtures.dart';
import 'flavors/dev/dev_step5_fixtures.dart';
import 'l10n/app_localizations.dart';

/// DEV FLAVOR entrypoint (Step 1 Gallery + Steps 2–5 screens with Sample data banner).
/// NEVER build release APKs/AABs from this entrypoint.
void main() {
  final overpassStore = OsmOverpassStationStore();
  runApp(
    ProviderScope(
      overrides: [
        deviceLocationServiceProvider.overrideWithValue(
          const GeolocatorLocationService(),
        ),
        mapProviderAdapterProvider.overrideWithValue(
          const MapLibreMapAdapter(
            styleUrl: String.fromEnvironment(
              'MAP_STYLE_URL',
              defaultValue: kOpenFreeMapDarkStyleUrl,
            ),
          ),
        ),
        authRepositoryProvider.overrideWithValue(const DevAuthRepository()),
        stationDiscoveryRepositoryProvider.overrideWithValue(
          OsmOverpassDiscoveryRepository(overpassStore),
        ),
        stationDetailsRepositoryProvider.overrideWithValue(
          OsmOverpassDetailsRepository(overpassStore),
        ),
        vehicleCatalogRepositoryProvider.overrideWithValue(
          const DevVehicleCatalogRepository(),
        ),
        garageRepositoryProvider.overrideWithValue(DevGarageRepository()),
        savedStationsRepositoryProvider.overrideWithValue(
          DevSavedStationsRepository(),
        ),
        reportsRepositoryProvider.overrideWithValue(DevReportsRepository()),
        photoEvidencePickerProvider.overrideWithValue(
          const DevPhotoEvidencePicker(),
        ),
        accountRepositoryProvider.overrideWithValue(DevAccountRepository()),
      ],
      child: const _DevEvApp(),
    ),
  );
}

class _DevEvApp extends ConsumerWidget {
  const _DevEvApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const brand = BrandConfig();
    final router = ref.watch(devRouterProvider);

    return MaterialApp.router(
      title: '${brand.displayName} (Dev)',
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
