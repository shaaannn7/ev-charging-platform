import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/widgets/expandable_nav_bar.dart';
import 'package:ev_charging_mobile/core/widgets/state_views.dart';
import 'package:ev_charging_mobile/features/auth/auth_state.dart';
import 'package:ev_charging_mobile/features/discovery/application/discovery_controller.dart';
import 'package:ev_charging_mobile/features/discovery/presentation/home_screen.dart';
import 'package:ev_charging_mobile/features/garage/application/add_vehicle_controller.dart';
import 'package:ev_charging_mobile/features/garage/presentation/add_vehicle_screen.dart';
import 'package:ev_charging_mobile/features/station_details/application/station_details_controller.dart';
import 'package:ev_charging_mobile/features/station_details/presentation/station_details_screen.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step2_fixtures.dart';
import 'package:ev_charging_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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

Widget _wrapScreen(
  Widget child, {
  required double textScale,
  required Size size,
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
    ],
    child: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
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
  testWidgets('Home with NO vehicle hides compatibility badges/vehicle kW and shows Station max kW + freshness', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      const HomeScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Sample'), findsOneWidget);
    expect(find.text('Set location'), findsOneWidget);
    expect(find.text('Manual area'), findsNothing);
    expect(find.text('Add your EV to check fit'), findsOneWidget);
    expect(find.text('Search chargers'), findsNothing);
    expect(find.text('Configure provider'), findsNothing);
    expect(find.text('Map preview unavailable'), findsOneWidget);

    // P0 #1: NO compatibility verdicts when no EV is selected
    expect(find.text('Fits your EV'), findsNothing);
    expect(find.text('Check conditions'), findsNothing);
    expect(find.text("Won't fit"), findsNothing);

    // UI_V2 starts with collapsed "nearby chargers" sheet — drag up to inspect cards
    await tester.drag(
      find.text('4 nearby chargers'),
      const Offset(0, -480),
    );
    await tester.pumpAndSettle();
    expect(find.text('Station max 50 kW'), findsOneWidget);
    // P0 #2: Always show update time with availability
    expect(find.text('Available · updated 2 min ago'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.descendant(
        of: find.byType(DraggableScrollableSheet),
        matching: find.text('Kaveri Tech Park Bay'),
      ),
      200,
      scrollable: find
          .descendant(
            of: find.byType(DraggableScrollableSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Price not available'), findsAtLeastNWidgets(1));
    expect(find.text('Last reported available, 3 h ago'), findsAtLeastNWidgets(1));
    expect(find.text('₹0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home has zero overflow at 200% text scale and 320 dp width', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      const HomeScreen(),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();

    expect(find.text('4 nearby chargers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tapping a map callout opens StationPreviewCard with name, distance, max kW, freshness, price, and Navigate', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Without EV: no verdict badge, Station max kW label shown
    await tester.pumpWidget(_wrapScreen(
      const HomeScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    final callout = find.bySemanticsLabel(
      'Amber Ridge Plaza Hub, 1.4 km, Station max 50 kW',
    );
    expect(callout, findsOneWidget);
    await tester.tap(callout);
    await tester.pumpAndSettle();

    expect(find.text('Navigate'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('₹18/kWh'), findsOneWidget);
    expect(find.text('Available · updated 2 min ago'), findsOneWidget);
    expect(find.text('Station max 50 kW'), findsOneWidget);
    expect(find.text('Fits your EV'), findsNothing);

    // Close preview returns sheet
    await tester.tap(find.byTooltip('Close station preview'));
    await tester.pumpAndSettle();
    expect(find.text('4 nearby chargers'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ExpandableNavBar expands and collapses quick active EV panel', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      const HomeScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
      withVehicle: true,
    ));
    await tester.pumpAndSettle();

    expect(find.text('Active EV'), findsNothing);
    await tester.tap(find.byTooltip('Expand quick actions'));
    await tester.pumpAndSettle();
    expect(find.text('Active EV'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ExpandableNavBar),
        matching: find.text('Sample EV (4W)'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Collapse quick actions'));
    await tester.pumpAndSettle();
    expect(find.text('Active EV'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Station details with NO vehicle hides verdicts, shows Status unknown & Not available fees', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      const StationDetailsScreen(stationId: 'dev-sample-1'),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    // P0 #1: no vehicle verdict shown
    expect(find.text('Add your EV to check if these connectors fit.'), findsOneWidget);
    expect(find.text('Fits your EV'), findsNothing);
    expect(find.text('Check conditions'), findsNothing);
    final listFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Connector max 50 kW'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Connector max 50 kW'), findsOneWidget);
    // P0 #2 & #3: live update time + unknown connector status
    expect(find.text('Available · updated 2 min ago'), findsAtLeastNWidgets(1));
    await tester.scrollUntilVisible(
      find.text('Status unknown'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Status unknown'), findsOneWidget);
    // P2 #8: missing fees read "Not available" and no redundant "View breakdown"
    await tester.scrollUntilVisible(
      find.text('Price breakdown'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Not available'), findsNWidgets(2));
    expect(find.text('View breakdown'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Station details renders ordered sections and single-row compact actions at 200% / 320 dp', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      const StationDetailsScreen(stationId: 'dev-sample-2'),
      textScale: 2.0,
      size: const Size(320, 740),
      withVehicle: true,
    ));
    await tester.pumpAndSettle();

    final listFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text("Works only with your vehicle's portable charger on standard AC."),
      120,
      scrollable: listFinder,
    );
    expect(find.text("Works only with your vehicle's portable charger on standard AC."), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Price breakdown'), 120, scrollable: listFinder);
    expect(find.text('Price breakdown'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Connectors'), 120, scrollable: listFinder);
    expect(find.text('Connectors'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Hours & access'), 120, scrollable: listFinder);
    expect(find.text('Hours & access'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Source & reports'), 120, scrollable: listFinder);
    expect(find.text('Source & reports'), findsOneWidget);
    expect(find.text('Navigate'), findsOneWidget);
    expect(find.byTooltip('Save'), findsOneWidget);
    expect(find.byTooltip('Report'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add vehicle wizard walks Make -> Model -> Variant -> Confirm with Unverified badge', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrapScreen(
      AddVehicleScreen(onVehicleConfirmed: (_) {}),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Meridian Mobility (Sample)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commuter Hatch'));
    await tester.pumpAndSettle();
    expect(find.text('Unverified'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('Long Range (2026)'));
    await tester.pumpAndSettle();
    expect(find.text('Use this EV'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('All 9 ScreenDataState values render cleanly on Home', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final state in ScreenDataState.values) {
      await tester.pumpWidget(_wrapScreen(
        HomeScreen(debugStateOverride: state),
        textScale: 1.0,
        size: const Size(412, 915),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Failed on state $state');
    }
  });
}
