import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/presentation/account_screens.dart';
import '../../features/account/presentation/support_screen.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/discovery/presentation/home_screen.dart';
import '../../features/discovery/presentation/search_screen.dart';
import '../../features/garage/presentation/add_vehicle_screen.dart';
import '../../features/garage/presentation/garage_list_screen.dart';
import '../../features/garage/presentation/vehicle_detail_screen.dart';
import '../../features/onboarding/presentation/intro_flow_screens.dart';
import '../../features/reports/presentation/report_history_screen.dart';
import '../../features/reports/presentation/submit_report_screen.dart';
import '../../features/saved/presentation/saved_screen.dart';
import '../../features/station_details/presentation/station_details_screen.dart';

/// Release router — contains NO imports from lib/flavors/dev/.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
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
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(path: '/garage', builder: (_, __) => const GarageListScreen()),
      GoRoute(path: '/garage/add', builder: (_, __) => const AddVehicleScreen()),
      GoRoute(
        path: '/garage/:id',
        builder: (_, state) =>
            VehicleDetailScreen(vehicleId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(path: '/saved', builder: (_, __) => const SavedStationsScreen()),
      GoRoute(path: '/reports', builder: (_, __) => const ReportHistoryScreen()),
      GoRoute(
        path: '/stations/:id',
        builder: (_, state) =>
            StationDetailsScreen(stationId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/stations/:id/report',
        builder: (_, state) =>
            SubmitReportScreen(stationId: state.pathParameters['id'] ?? ''),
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
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
    ],
  );
});
