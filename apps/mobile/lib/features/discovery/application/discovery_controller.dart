import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/map_adapter.dart';
import '../../../core/services/device_location_service.dart';
import '../../../core/widgets/maplibre_map_adapter.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/auth_state.dart';
import '../data/api_discovery_repository.dart';
import '../data/osm_overpass_discovery_repository.dart';
import '../domain/discovery_models.dart';

/// Optional release style URL passed via `--dart-define=MAP_STYLE_URL=...`.
const _configuredMapStyleUrl = String.fromEnvironment('MAP_STYLE_URL');

/// Overridden ONLY by lib/main_dev.dart with DevStationDiscoveryRepository.
final stationDiscoveryRepositoryProvider = Provider<StationDiscoveryRepository>(
  (ref) => ApiStationDiscoveryRepository(ref.watch(apiClientProvider)),
);

/// Map adapter sits cleanly behind a Riverpod provider (no vendor lock-in).
final mapProviderAdapterProvider = Provider<MapProviderAdapter>(
  (_) => _configuredMapStyleUrl.isNotEmpty
      ? const MapLibreMapAdapter(styleUrl: _configuredMapStyleUrl)
      : const SandboxMapAdapter(),
);

@immutable
class DiscoveryViewState {
  const DiscoveryViewState({
    this.query = const DiscoveryQuery(),
    this.dataState = ScreenDataState.loading,
    this.result = const DiscoveryResult(stations: [], pins: []),
    this.showListOnly = false,
    this.isRetrying = false,
    this.isLocating = false,
    this.lastLocationStatus,
  });

  final DiscoveryQuery query;
  final ScreenDataState dataState;
  final DiscoveryResult result;
  final bool showListOnly;
  final bool isRetrying;
  final bool isLocating;
  final LocationStatus? lastLocationStatus;

  DiscoveryViewState copyWith({
    DiscoveryQuery? query,
    ScreenDataState? dataState,
    DiscoveryResult? result,
    bool? showListOnly,
    bool? isRetrying,
    bool? isLocating,
    LocationStatus? lastLocationStatus,
  }) {
    return DiscoveryViewState(
      query: query ?? this.query,
      dataState: dataState ?? this.dataState,
      result: result ?? this.result,
      showListOnly: showListOnly ?? this.showListOnly,
      isRetrying: isRetrying ?? this.isRetrying,
      isLocating: isLocating ?? this.isLocating,
      lastLocationStatus: lastLocationStatus ?? this.lastLocationStatus,
    );
  }
}

class DiscoveryController extends Notifier<DiscoveryViewState> {
  bool _disposed = false;
  StreamSubscription<DeviceCoords>? _positionSub;

  @override
  DiscoveryViewState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _positionSub?.cancel();
      _positionSub = null;
    });
    final vehicleId = ref.watch(sessionProvider.select((s) => s.primaryVehicleId));
    final initialQuery = DiscoveryQuery(vehicleId: vehicleId);
    Future.microtask(() {
      if (!_disposed) load(overrideQuery: initialQuery);
    });
    return DiscoveryViewState(query: initialQuery);
  }

  /// Requests foreground GPS location and reloads nearby chargers around the real fix.
  /// Automatically cancels foreground tracking on dispose (zero background tracking).
  Future<LocationStatus> locateAndRefresh({
    bool requestPermission = true,
  }) async {
    if (_disposed) return LocationStatus.unavailable;
    final locService = ref.read(deviceLocationServiceProvider);
    state = state.copyWith(isLocating: true);

    final res = await locService.getCurrentLocation(
      requestPermission: requestPermission,
    );
    if (_disposed) return res.status;

    if (res.status == LocationStatus.granted && res.coords != null) {
      final coords = res.coords!;
      ref.read(sessionProvider.notifier).setLocationGranted(true);
      state = state.copyWith(
        isLocating: false,
        lastLocationStatus: LocationStatus.granted,
      );
      _startForegroundStream(locService);
      await load(
        overrideQuery: state.query.copyWith(
          latitude: coords.latitude,
          longitude: coords.longitude,
          areaLabel: 'Near you',
        ),
      );
      return res.status;
    }

    if (res.status == LocationStatus.denied ||
        res.status == LocationStatus.deniedForever) {
      ref.read(sessionProvider.notifier).setLocationGranted(false);
    }
    state = state.copyWith(
      isLocating: false,
      lastLocationStatus: res.status,
    );
    return res.status;
  }

  void _startForegroundStream(DeviceLocationService locService) {
    _positionSub?.cancel();
    _positionSub = locService.watchForegroundPosition().listen(
      (coords) {
        if (_disposed) return;
        final dLat = (coords.latitude - state.query.latitude).abs();
        final dLng = (coords.longitude - state.query.longitude).abs();
        if (dLat > 0.002 || dLng > 0.002) {
          load(
            overrideQuery: state.query.copyWith(
              latitude: coords.latitude,
              longitude: coords.longitude,
              areaLabel: 'Near you',
            ),
          );
        } else {
          state = state.copyWith(
            query: state.query.copyWith(
              latitude: coords.latitude,
              longitude: coords.longitude,
            ),
          );
        }
      },
      onError: (_) {},
    );
  }

  Future<void> load({DiscoveryQuery? overrideQuery, bool retrying = false}) async {
    if (_disposed) return;
    final nextQuery = overrideQuery ?? state.query;
    state = state.copyWith(
      query: nextQuery,
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      isRetrying: retrying,
    );

    final repo = ref.read(stationDiscoveryRepositoryProvider);
    final locationGranted = ref.read(sessionProvider).locationPermissionGranted;

    try {
      final res = await repo.fetchNearby(nextQuery);
      if (_disposed) return;
      if (res.notConfigured) {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.error,
          isRetrying: false,
        );
      } else if (res.isOffline) {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.offline,
          isRetrying: false,
        );
      } else if ((state.lastLocationStatus == LocationStatus.denied ||
              state.lastLocationStatus == LocationStatus.deniedForever ||
              state.lastLocationStatus == LocationStatus.serviceDisabled) &&
          !locationGranted &&
          nextQuery.searchText.trim().isEmpty &&
          res.stations.isEmpty) {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.permissionDenied,
          isRetrying: false,
        );
      } else if (res.stations.isEmpty) {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.empty,
          isRetrying: false,
        );
      } else if (res.isPartial) {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.partial,
          isRetrying: false,
        );
      } else {
        state = state.copyWith(
          result: res,
          dataState: ScreenDataState.success,
          isRetrying: false,
        );
      }
    } catch (_) {
      state = state.copyWith(
        dataState: ScreenDataState.error,
        isRetrying: false,
      );
    }
  }

  void setSearchText(String value) {
    load(overrideQuery: state.query.copyWith(searchText: value));
  }

  Future<void> setAreaLabel(String? area) async {
    final trimmed = area?.trim() ?? '';
    if (trimmed.isEmpty) {
      await load(overrideQuery: state.query.copyWith(clearArea: true));
      return;
    }
    final repo = ref.read(stationDiscoveryRepositoryProvider);
    if (repo is AreaGeocoder) {
      final coords = await (repo as AreaGeocoder).geocodeArea(trimmed);
      if (_disposed) return;
      if (coords != null) {
        await load(
          overrideQuery: state.query.copyWith(
            latitude: coords.$1,
            longitude: coords.$2,
            areaLabel: trimmed,
          ),
        );
        return;
      }
    }
    await load(overrideQuery: state.query.copyWith(areaLabel: trimmed));
  }

  void applyFilters(StationFilterState filters) {
    load(overrideQuery: state.query.copyWith(filters: filters));
  }

  void clearFilters() {
    load(
      overrideQuery: state.query.copyWith(filters: const StationFilterState()),
    );
  }

  void toggleListMode() {
    state = state.copyWith(showListOnly: !state.showListOnly);
  }
}

/// Recent in-memory search queries (zero hardcoded fake history in release).
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void addQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    final next = [
      trimmed,
      ...state.where((q) => q.toLowerCase() != trimmed.toLowerCase()),
    ];
    state = next.take(6).toList();
  }

  void clear() => state = const [];
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

final discoveryControllerProvider =
    NotifierProvider<DiscoveryController, DiscoveryViewState>(
  DiscoveryController.new,
);
