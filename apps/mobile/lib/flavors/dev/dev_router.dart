import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screens.dart';
import '../../features/account/presentation/support_screen.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/discovery/presentation/home_screen.dart';
import '../../features/discovery/presentation/search_screen.dart';
import '../../features/gallery/presentation/component_gallery_screen.dart';
import '../../features/garage/presentation/add_vehicle_screen.dart';
import '../../features/garage/presentation/garage_list_screen.dart';
import '../../features/garage/presentation/vehicle_detail_screen.dart';
import '../../features/onboarding/presentation/intro_flow_screens.dart';
import '../../features/reports/presentation/report_history_screen.dart';
import '../../features/reports/presentation/submit_report_screen.dart';
import '../../features/saved/presentation/saved_screen.dart';
import '../../features/station_details/presentation/station_details_screen.dart';
import 'dev_gallery_fixtures.dart';
import 'dev_state_switcher.dart';

/// DEV-FLAVOR ONLY router exposing Step 1 gallery + Steps 2–5 screens
/// wrapped with the dev state switcher (previewing all 9 ScreenDataState values).
final devRouterProvider = Provider<GoRouter>((ref) {
  const initialRoute = String.fromEnvironment(
    'INITIAL_ROUTE',
    defaultValue: '/home',
  );
  return GoRouter(
    initialLocation: initialRoute,
    routes: [
      GoRoute(
        path: '/gallery',
        builder: (_, __) => const ComponentGalleryScreen(
          repository: DevGalleryPreviewRepository(),
        ),
      ),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/intro', builder: (_, __) => const IntroScreen()),
      GoRoute(path: '/language', builder: (_, __) => const LanguageScreen()),
      GoRoute(
        path: '/location-rationale',
        builder: (_, __) => const LocationRationaleScreen(),
      ),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/otp', builder: (_, __) => const OtpScreen()),
      GoRoute(
        path: '/profile-setup',
        builder: (_, __) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => DevStateSwitcherFrame(
          showVehicleToggle: true,
          builder: (_, override) => HomeScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(
        path: '/search',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) => SearchScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(
        path: '/stations/:id',
        builder: (_, state) => DevStateSwitcherFrame(
          builder: (_, override) => StationDetailsScreen(
            stationId: state.pathParameters['id'] ?? 'dev-sample-1',
            debugStateOverride: override,
          ),
        ),
      ),
      GoRoute(
        path: '/stations/:id/report',
        builder: (_, state) => SubmitReportScreen(
          stationId: state.pathParameters['id'] ?? 'dev-sample-1',
        ),
      ),
      GoRoute(
        path: '/reports',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) =>
              ReportHistoryScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(
        path: '/garage',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) =>
              GarageListScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(
        path: '/garage/add',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) =>
              AddVehicleScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(
        path: '/garage/:id',
        builder: (_, state) => DevStateSwitcherFrame(
          builder: (_, override) => VehicleDetailScreen(
            vehicleId: state.pathParameters['id'] ?? 'dev-veh-1',
            debugStateOverride: override,
          ),
        ),
      ),
      GoRoute(
        path: '/saved',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) =>
              SavedStationsScreen(debugStateOverride: override),
        ),
      ),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(
        path: '/privacy',
        builder: (_, __) => const PrivacyLocationScreen(),
      ),
      GoRoute(path: '/terms', builder: (_, __) => const TermsScreen()),
      GoRoute(
        path: '/delete-account',
        builder: (_, __) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (_, __) => DevStateSwitcherFrame(
          builder: (_, override) => SupportScreen(debugStateOverride: override),
        ),
      ),
    ],
  );
});
