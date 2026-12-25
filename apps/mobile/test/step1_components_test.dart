import 'package:ev_charging_mobile/core/theme/app_theme.dart';
import 'package:ev_charging_mobile/core/theme/app_tokens.dart';
import 'package:ev_charging_mobile/core/widgets/state_views.dart';
import 'package:ev_charging_mobile/features/gallery/presentation/component_gallery_screen.dart';
import 'package:ev_charging_mobile/flavors/dev/dev_gallery_fixtures.dart';
import 'package:ev_charging_mobile/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapGallery({required double textScale, required Size size}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      theme: buildEvV2DarkTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: const ComponentGalleryScreen(
        repository: DevGalleryPreviewRepository(),
      ),
    ),
  );
}

void main() {
  testWidgets(
      'Gallery renders Sample chip, renders, all 4 verdicts, stale & missing price copy at 100% (412 dp)',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrapGallery(textScale: 1.0, size: const Size(412, 915)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample'), findsAtLeastNWidgets(1));
    expect(find.text('DEV_SEED_UNVERIFIED'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Fits your EV'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Fits your EV'), findsAtLeastNWidgets(1));
    expect(find.text('Check conditions'), findsAtLeastNWidgets(1));
    expect(find.text("Won't fit"), findsAtLeastNWidgets(1));
    expect(find.text('Not verified'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Last reported available, 3 h ago'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Last reported available, 3 h ago'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Price not available'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Price not available'), findsAtLeastNWidgets(1));
    expect(find.text('₹0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gallery has zero overflow at 200% text scale and 320 dp narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrapGallery(textScale: 2.0, size: const Size(320, 740)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Component Gallery'), findsOneWidget);
  });

  test('Theme enforces UI_V2 tonal colors and zero grey outlines', () {
    final theme = buildEvV2DarkTheme();
    final c = theme.extension<EvSemanticColors>()!;
    expect(c.bg, const Color(0xFF0E1012));
    expect(c.card, const Color(0xFF1A1D20));
    expect(c.raised, const Color(0xFF23272B));
    expect(c.accent, const Color(0xFF3DF07A));
    expect(c.onAccent, const Color(0xFF07130B));
    expect(c.decorativeBorder, Colors.transparent);
  });

  test('All 9 ScreenDataState values exist', () {
    expect(ScreenDataState.values.length, 9);
  });
}
