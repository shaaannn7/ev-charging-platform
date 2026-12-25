import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/widgets/state_views.dart';
import 'package:ev_charging_mobile/features/auth/application/auth_controller.dart';
import 'package:ev_charging_mobile/features/auth/presentation/auth_screens.dart';
import 'package:ev_charging_mobile/features/garage/application/garage_controller.dart';
import 'package:ev_charging_mobile/features/garage/presentation/garage_list_screen.dart';
import 'package:ev_charging_mobile/features/garage/presentation/vehicle_detail_screen.dart';
import 'package:ev_charging_mobile/features/onboarding/presentation/intro_flow_screens.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step4_fixtures.dart';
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
      authRepositoryProvider.overrideWithValue(const DevAuthRepository()),
      garageRepositoryProvider.overrideWithValue(DevGarageRepository()),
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
  testWidgets('Onboarding splash, intro, and English-only language screen render cleanly at 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      SplashScreen(onContinue: () {}),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrap(
      IntroScreen(onDone: () {}),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Check if a charger fits your EV'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrap(
      const LanguageScreen(),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Fully translated'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Auth Login validates 10 digits and OTP displays sandbox banner', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const LoginScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid 10-digit Indian mobile number.'), findsOneWidget);

    await tester.pumpWidget(_wrap(
      OtpScreen(onVerified: () {}),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sandbox OTP mode'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Garage list supports Set as primary and renders all 9 states', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const GarageListScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Primary EV'), findsOneWidget);
    final listFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Metro Trike Cargo'),
      250,
      scrollable: listFinder,
    );
    expect(find.text('Set as primary'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('Set as primary').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Primary EV updated:'), findsOneWidget);

    for (final state in ScreenDataState.values) {
      await tester.pumpWidget(_wrap(
        GarageListScreen(debugStateOverride: state),
        textScale: 1.0,
        size: const Size(412, 915),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Garage failed on $state');
    }
  });

  testWidgets('Vehicle detail shows connectors and Unverified disclaimer at 200% text', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const VehicleDetailScreen(vehicleId: 'dev-veh-1'),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    final listFinder = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Unverified'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Unverified'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Supported connectors'),
      150,
      scrollable: listFinder,
    );
    expect(find.text('Supported connectors'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
