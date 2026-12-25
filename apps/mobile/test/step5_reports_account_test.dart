import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/widgets/state_views.dart';
import 'package:ev_charging_mobile/features/account/application/account_controller.dart';
import 'package:ev_charging_mobile/features/account/presentation/account_screens.dart';
import 'package:ev_charging_mobile/features/account/presentation/support_screen.dart';
import 'package:ev_charging_mobile/features/reports/application/reports_controller.dart';
import 'package:ev_charging_mobile/features/reports/presentation/report_history_screen.dart';
import 'package:ev_charging_mobile/features/reports/presentation/submit_report_screen.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_step5_fixtures.dart';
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
  testWidgets('Submit report attaches photo evidence, submits, and shows confirmation', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      SubmitReportScreen(
        stationId: 'dev-sample-1',
        onViewHistory: () {},
        onBackToStation: () {},
      ),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Wrong price'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add photo'));
    await tester.tap(find.text('Add photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('dev_sample_charger_photo.jpg'), findsOneWidget);

    await tester.ensureVisible(find.text('Submit report'));
    await tester.tap(find.text('Submit report'));
    await tester.pumpAndSettle();
    // UI_V2 uses a single displaySmall confirmation headline without a duplicate AppBar title.
    expect(find.text('Report submitted'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Report history renders all 9 states cleanly', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final state in ScreenDataState.values) {
      await tester.pumpWidget(_wrap(
        ReportHistoryScreen(debugStateOverride: state),
        textScale: 2.0,
        size: const Size(320, 740),
      ));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Reports failed on $state');
    }
  });

  testWidgets('Terms shows TBD legal marker and Privacy screen renders at 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const TermsScreen(),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    expect(find.text('[TBD: REQUIRES HUMAN VERIFICATION]'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_wrap(
      const PrivacyLocationScreen(),
      textScale: 2.0,
      size: const Size(320, 740),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Request data export'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Request data export'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Support screen validates empty input and submits ticket', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(
      const SupportScreen(),
      textScale: 1.0,
      size: const Size(412, 915),
    ));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit ticket'));
    await tester.tap(find.text('Submit ticket'));
    await tester.pumpAndSettle();
    expect(find.text('Enter both a subject and a short message.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'App feedback');
    await tester.enterText(find.byType(TextField).at(1), 'Connector note mismatch');
    await tester.ensureVisible(find.text('Submit ticket'));
    await tester.tap(find.text('Submit ticket'));
    await tester.pumpAndSettle();
    expect(find.text('App feedback'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
