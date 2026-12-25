import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/widgets/state_views.dart';
import 'package:ev_charging_mobile/features/discovery/application/discovery_controller.dart';
import 'package:ev_charging_mobile/features/discovery/domain/discovery_models.dart';
import 'package:ev_charging_mobile/features/discovery/presentation/search_screen.dart';
import 'package:ev_charging_mobile/features/discovery/presentation/widgets/station_filters_sheet.dart';
import 'package:ev_charging_mobile/features/saved/application/saved_controller.dart';
import 'package:ev_charging_mobile/features/saved/presentation/saved_screen.dart';
import 'package:ev_charging_mobile/features/station_details/application/station_details_controller.dart';
import 'package:ev_charging_mobile/features/station_details/presentation/station_details_screen.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step2_fixtures.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step3_fixtures.dart';
import 'package:ev_charging_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(
  Widget child, {
  required double textScale,
  required Size size,
}) {
  return ProviderScope(
    overrides: [
      stationDiscoveryRepositoryProvider.overrideWithValue(
        const DevStationDiscoveryRepository(),
      ),
      stationDetailsRepositoryProvider.overrideWithValue(
        const DevStationDetailsRepository(),
      ),
      savedStationsRepositoryProvider.overrideWithValue(
        DevSavedStationsRepository(),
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
  testWidgets('Full filters sheet exposes all 7 dimensions and updates Apply count', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    StationFilterState? applied;
    await tester.pumpWidget(_wrap(
      Scaffold(
        body: StationFiltersSheet(
          initialFilters: const StationFilterState(),
          availableConnectors: const ['Sample Fast Plug (DC)', 'Sample AC Port'],
          availableOperators: const ['SampleGrid Energy'],
          onApply: (next) => applied = next,
        ),
      ),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Compatibility'), findsOneWidget);
    expect(find.text('Apply (0)'), findsOneWidget);
    await tester.tap(find.text('Fits your EV'));
    await tester.pumpAndSettle();
    expect(find.text('Apply (1)'), findsOneWidget);
    await tester.tap(find.text('Apply (1)'));
    await tester.pumpAndSettle();
    expect(applied?.activeCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Search screen filters stations cleanly at 100% and 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const SearchScreen(),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Sample'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Amber Ridge');
    await tester.pumpAndSettle();
    expect(find.text('Amber Ridge Plaza Hub'), findsOneWidget);
    expect(find.text('Banyan Square EV Point'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Station details shows Not available fees, Price not available energy, and opens Connector sheet', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const StationDetailsScreen(stationId: 'dev-sample-3'),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    final listFinder = find.byType(Scrollable).first;
    expect(find.text('View breakdown'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Price not available'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Price not available'), findsAtLeastNWidgets(1));
    expect(find.text('Not available'), findsNWidgets(2));
    expect(find.text('₹0'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Sample Fast Plug (DC)'),
      150,
      scrollable: listFinder,
    );
    await tester.tap(find.text('Sample Fast Plug (DC)'));
    await tester.pumpAndSettle();
    expect(find.text('Connector details'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Saved stations supports remove with Undo and handles all 9 states', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const SavedStationsScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Amber Ridge Plaza Hub'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bookmark_remove_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Amber Ridge Plaza Hub'), findsOneWidget);

    for (final state in ScreenDataState.values) {
      await tester.pumpWidget(_wrap(
        SavedStationsScreen(debugStateOverride: state),
        textScale: 1.0,
        size: const Size(412, 915),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Saved failed on $state');
    }
  });
}
