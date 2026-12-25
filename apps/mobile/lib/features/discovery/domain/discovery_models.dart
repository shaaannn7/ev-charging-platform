import 'package:flutter/foundation.dart';

import '../../../core/domain/charging_models.dart';
import '../../../core/map_adapter.dart';

/// Complete V1 filter state covering all 7 prompt filter dimensions.
/// Filters match values supplied by the backend/repository — UI never computes compatibility.
@immutable
class StationFilterState {
  const StationFilterState({
    this.compatibilities = const {},
    this.connectors = const {},
    this.currentModes = const {},
    this.minPowerKw,
    this.availabilities = const {},
    this.operators = const {},
    this.freshnessLevels = const {},
  });

  final Set<CompatibilityVerdict> compatibilities;
  final Set<String> connectors;

  /// Entries: 'AC' and/or 'DC'.
  final Set<String> currentModes;
  final double? minPowerKw;
  final Set<AvailabilityKind> availabilities;
  final Set<String> operators;
  final Set<FreshnessKind> freshnessLevels;

  int get activeCount =>
      compatibilities.length +
      connectors.length +
      currentModes.length +
      (minPowerKw != null ? 1 : 0) +
      availabilities.length +
      operators.length +
      freshnessLevels.length;

  bool get isEmpty => activeCount == 0;

  StationFilterState copyWith({
    Set<CompatibilityVerdict>? compatibilities,
    Set<String>? connectors,
    Set<String>? currentModes,
    double? minPowerKw,
    bool clearMinPower = false,
    Set<AvailabilityKind>? availabilities,
    Set<String>? operators,
    Set<FreshnessKind>? freshnessLevels,
  }) {
    return StationFilterState(
      compatibilities: compatibilities ?? this.compatibilities,
      connectors: connectors ?? this.connectors,
      currentModes: currentModes ?? this.currentModes,
      minPowerKw: clearMinPower ? null : (minPowerKw ?? this.minPowerKw),
      availabilities: availabilities ?? this.availabilities,
      operators: operators ?? this.operators,
      freshnessLevels: freshnessLevels ?? this.freshnessLevels,
    );
  }

  /// Pure display-side predicate matching fields already supplied by the repository.
  bool matches(StationCardData station) {
    if (compatibilities.isNotEmpty && !compatibilities.contains(station.verdict)) {
      return false;
    }
    if (connectors.isNotEmpty &&
        !station.connectorLabels.any((c) => connectors.contains(c))) {
      return false;
    }
    if (currentModes.isNotEmpty &&
        !station.currentModes.any((m) => currentModes.contains(m))) {
      return false;
    }
    if (minPowerKw != null &&
        (station.maxPowerKw == null || station.maxPowerKw! < minPowerKw!)) {
      return false;
    }
    if (availabilities.isNotEmpty && !availabilities.contains(station.availability)) {
      return false;
    }
    if (operators.isNotEmpty &&
        (station.operatorName == null || !operators.contains(station.operatorName))) {
      return false;
    }
    if (freshnessLevels.isNotEmpty && !freshnessLevels.contains(station.freshness)) {
      return false;
    }
    return true;
  }
}

@immutable
class DiscoveryQuery {
  const DiscoveryQuery({
    this.latitude = 26.9124,
    this.longitude = 75.7873,
    this.areaLabel,
    this.searchText = '',
    this.filters = const StationFilterState(),
    this.vehicleId,
  });

  final double latitude;
  final double longitude;
  final String? areaLabel;
  final String searchText;
  final StationFilterState filters;
  final String? vehicleId;

  int get activeFilterCount => filters.activeCount;

  DiscoveryQuery copyWith({
    double? latitude,
    double? longitude,
    String? areaLabel,
    bool clearArea = false,
    String? searchText,
    StationFilterState? filters,
    String? vehicleId,
    bool clearVehicle = false,
  }) {
    return DiscoveryQuery(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      areaLabel: clearArea ? null : (areaLabel ?? this.areaLabel),
      searchText: searchText ?? this.searchText,
      filters: filters ?? this.filters,
      vehicleId: clearVehicle ? null : (vehicleId ?? this.vehicleId),
    );
  }
}

@immutable
class DiscoveryResult {
  const DiscoveryResult({
    required this.stations,
    required this.pins,
    this.availableConnectors = const [],
    this.availableOperators = const [],
    this.isSampleData = false,
    this.isPartial = false,
    this.isOffline = false,
    this.notConfigured = false,
  });

  final List<StationCardData> stations;
  final List<MapStationPin> pins;
  final List<String> availableConnectors;
  final List<String> availableOperators;
  final bool isSampleData;
  final bool isPartial;
  final bool isOffline;
  final bool notConfigured;
}

/// Repository contract — Home & Search read data strictly through this interface.
/// Fake implementations live ONLY in lib/flavors/dev/.
abstract class StationDiscoveryRepository {
  Future<DiscoveryResult> fetchNearby(DiscoveryQuery query);
}
