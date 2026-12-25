import 'dart:io';

import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/features/account/application/account_controller.dart';
import 'package:ev_charging_mobile/features/account/presentation/account_screens.dart';
import 'package:ev_charging_mobile/features/auth/auth_state.dart';
import 'package:ev_charging_mobile/features/auth/presentation/auth_screens.dart';
import 'package:ev_charging_mobile/features/discovery/application/discovery_controller.dart';
import 'package:ev_charging_mobile/features/discovery/presentation/home_screen.dart';
import 'package:ev_charging_mobile/features/discovery/presentation/search_screen.dart';
import 'package:ev_charging_mobile/features/gallery/presentation/component_gallery_screen.dart';
import 'package:ev_charging_mobile/features/garage/application/add_vehicle_controller.dart';
import 'package:ev_charging_mobile/features/garage/application/garage_controller.dart';
import 'package:ev_charging_mobile/features/garage/presentation/add_vehicle_screen.dart';
import 'package:ev_charging_mobile/features/garage/presentation/garage_list_screen.dart';
import 'package:ev_charging_mobile/features/garage/presentation/vehicle_detail_screen.dart';
import 'package:ev_charging_mobile/features/onboarding/presentation/intro_flow_screens.dart';
import 'package:ev_charging_mobile/features/reports/application/reports_controller.dart';
import 'package:ev_charging_mobile/features/reports/presentation/submit_report_screen.dart';
import 'package:ev_charging_mobile/features/saved/application/saved_controller.dart';
import 'package:ev_charging_mobile/features/saved/presentation/saved_screen.dart';
import 'package:ev_charging_mobile/features/station_details/application/station_details_controller.dart';
import 'package:ev_charging_mobile/features/station_details/presentation/station_details_screen.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_gallery_fixtures.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step2_fixtures.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step3_fixtures.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step4_fixtures.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step5_fixtures.dart';
import 'package:ev_charging_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _PresetVehicleSession extends SessionNotifier {
  @override
  SessionState build() => const SessionState(
        isGuest: true,
        isAuthenticated: false,
        primaryVehicleId: 'dev-veh-1',
        primaryVehicleLabel: 'Sample EV (4W)',
        primaryVehicleIsUnverified: true,
      );
}

Future<void> _loadBundledFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final bytes = await File(p).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await loadFamily('Manrope', const [
    'assets/fonts/Manrope-Regular.ttf',
    'assets/fonts/Manrope-Medium.ttf',
    'assets/fonts/Manrope-SemiBold.ttf',
    'assets/fonts/Manrope-Bold.ttf',
  ]);
  await loadFamily('Noto Sans', const [
    'assets/fonts/NotoSans-Regular.ttf',
    'assets/fonts/NotoSans-Medium.ttf',
    'assets/fonts/NotoSans-SemiBold.ttf',
    'assets/fonts/NotoSans-Bold.ttf',
  ]);
  await loadFamily('Noto Sans Devanagari', const [
    'assets/fonts/NotoSansDevanagari-Regular.ttf',
    'assets/fonts/NotoSansDevanagari-Medium.ttf',
    'assets/fonts/NotoSansDevanagari-SemiBold.ttf',
    'assets/fonts/NotoSansDevanagari-Bold.ttf',
  ]);
  final home = Platform.environment['HOME'] ?? '';
  final iconsFile = File(
    '$home/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (await iconsFile.exists()) {
    final loader = FontLoader('MaterialIcons');
    final bytes = await iconsFile.readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

Widget _appShell(
  Widget child, {
  required Size size,
  required double textScale,
  bool withVehicle = false,
}) {
  return ProviderScope(
    overrides: [
      if (withVehicle)
        sessionProvider.overrideWith(_PresetVehicleSession.new),
      stationDiscoveryRepositoryProvider.overrideWithValue(
        const DevStationDiscoveryRepository(),
      ),
      stationDetailsRepositoryProvider.overrideWithValue(
        const DevStationDetailsRepository(),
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
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAmoledDarkTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: child,
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBundledFonts();
  });

  Future<void> snap(
    WidgetTester tester,
    Widget child,
    String fileName, {
    required Size size,
    required double textScale,
    bool withVehicle = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _appShell(
        child,
        size: size,
        textScale: textScale,
        withVehicle: withVehicle,
      ),
    );
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(MaterialApp));
    await tester.runAsync(() async {
      for (final p in const [
        'assets/images/ev_compact.png',
        'assets/images/ev_scooter.png',
        'assets/images/ev_rickshaw.png',
        'assets/images/ev_charger.png',
      ]) {
        await precacheImage(AssetImage(p), ctx);
      }
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$fileName'),
    );
  }

  testWidgets('golden gallery 100%', (tester) async {
    await snap(
      tester,
      const ComponentGalleryScreen(repository: DevGalleryPreviewRepository()),
      'gallery_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden home no vehicle 100%', (tester) async {
    await snap(
      tester,
      const HomeScreen(),
      'home_no_vehicle_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden home with vehicle 100%', (tester) async {
    await snap(
      tester,
      const HomeScreen(),
      'home_with_vehicle_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden home no vehicle 200% 320dp', (tester) async {
    await snap(
      tester,
      const HomeScreen(),
      'home_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
    );
  });

  testWidgets('golden station details no vehicle 100%', (tester) async {
    await snap(
      tester,
      const StationDetailsScreen(stationId: 'dev-sample-1'),
      'station_details_no_vehicle_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden station details with vehicle 100%', (tester) async {
    await snap(
      tester,
      const StationDetailsScreen(stationId: 'dev-sample-1'),
      'station_details_with_vehicle_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden station details with vehicle 200% 320dp', (tester) async {
    await snap(
      tester,
      const StationDetailsScreen(stationId: 'dev-sample-2'),
      'station_details_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
      withVehicle: true,
    );
  });

  testWidgets('golden add vehicle 100%', (tester) async {
    await snap(
      tester,
      const AddVehicleScreen(),
      'add_vehicle_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden add vehicle 200% 320dp', (tester) async {
    await snap(
      tester,
      const AddVehicleScreen(),
      'add_vehicle_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
    );
  });

  testWidgets('golden home preview open with vehicle 100%', (tester) async {
    await snap(
      tester,
      const HomeScreen(initialSelectedStationId: 'dev-sample-1'),
      'home_preview_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden home preview open with vehicle 200% 320dp', (tester) async {
    await snap(
      tester,
      const HomeScreen(initialSelectedStationId: 'dev-sample-1'),
      'home_preview_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
      withVehicle: true,
    );
  });

  testWidgets('golden garage 100%', (tester) async {
    await snap(
      tester,
      const GarageListScreen(),
      'garage_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden garage 200% 320dp', (tester) async {
    await snap(
      tester,
      const GarageListScreen(),
      'garage_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
      withVehicle: true,
    );
  });

  testWidgets('golden vehicle detail 100%', (tester) async {
    await snap(
      tester,
      const VehicleDetailScreen(vehicleId: 'dev-veh-1'),
      'vehicle_detail_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden saved 100%', (tester) async {
    await snap(
      tester,
      const SavedStationsScreen(),
      'saved_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden saved 200% 320dp', (tester) async {
    await snap(
      tester,
      const SavedStationsScreen(),
      'saved_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
      withVehicle: true,
    );
  });

  testWidgets('golden search 100%', (tester) async {
    await snap(
      tester,
      const SearchScreen(),
      'search_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden profile 100%', (tester) async {
    await snap(
      tester,
      const ProfileScreen(),
      'profile_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden submit report 100%', (tester) async {
    await snap(
      tester,
      const SubmitReportScreen(stationId: 'dev-sample-1'),
      'submit_report_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
      withVehicle: true,
    );
  });

  testWidgets('golden login 100%', (tester) async {
    await snap(
      tester,
      const LoginScreen(),
      'login_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden splash 100%', (tester) async {
    await snap(
      tester,
      const SplashScreen(),
      'splash_100.png',
      size: const Size(412, 915),
      textScale: 1.0,
    );
  });

  testWidgets('golden intro 200% 320dp', (tester) async {
    await snap(
      tester,
      const IntroScreen(),
      'intro_200_320dp.png',
      size: const Size(320, 740),
      textScale: 2.0,
    );
  });
}
