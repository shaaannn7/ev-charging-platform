import '../../core/domain/charging_models.dart';
import '../../core/map_adapter.dart';
import '../../features/discovery/domain/discovery_models.dart';
import '../../features/garage/domain/vehicle_models.dart';
import '../../features/station_details/domain/station_detail_models.dart';

/// DEV-FLAVOR ONLY fake repositories for Step 2 & Step 3 discovery screens.
/// Rules:
///   - Fictional station, operator, connector & vehicle names ONLY.
///   - Tagged DEV_SEED_UNVERIFIED; vehicle specs marked isVerified: false ("Unverified").
///   - NEVER imported by release code (lib/main.dart, lib/core/, lib/features/).

const _devTag = 'DEV_SEED_UNVERIFIED';

const devSampleStations = <StationCardData>[
  StationCardData(
    id: 'dev-sample-1',
    name: 'Amber Ridge Plaza Hub',
    distanceKm: 1.4,
    verdict: CompatibilityVerdict.compatible,
    maxPowerKw: 50,
    chargerSpeedLabel: 'Fast charging (DC)',
    availability: AvailabilityKind.available,
    freshness: FreshnessKind.live,
    lastReportedAgeLabel: '2 min ago',
    pricePerKwhInr: 18,
    sourceTag: _devTag,
    operatorName: 'SampleGrid Energy',
    address: 'Plot 14, Sample Sector West',
    connectorLabels: ['Sample Fast Plug (DC)', 'Sample AC Port'],
    currentModes: {'AC', 'DC'},
  ),
  StationCardData(
    id: 'dev-sample-2',
    name: 'Banyan Square EV Point',
    distanceKm: 2.8,
    verdict: CompatibilityVerdict.conditional,
    maxPowerKw: 7.2,
    chargerSpeedLabel: 'Standard charging (AC)',
    availability: AvailabilityKind.available,
    freshness: FreshnessKind.outdated,
    lastReportedAgeLabel: '3 h ago',
    pricePerKwhInr: 14.5,
    sourceTag: _devTag,
    operatorName: 'CivicCharge (Sample)',
    address: 'Banyan Square Civic Lot',
    connectorLabels: ['Sample AC Port'],
    currentModes: {'AC'},
  ),
  StationCardData(
    id: 'dev-sample-3',
    name: 'Kaveri Tech Park Bay',
    distanceKm: 4.1,
    verdict: CompatibilityVerdict.incompatible,
    maxPowerKw: 120,
    chargerSpeedLabel: 'Fast charging (DC)',
    availability: AvailabilityKind.outOfOrder,
    freshness: FreshnessKind.live,
    lastReportedAgeLabel: '5 min ago',
    pricePerKwhInr: null, // Must render "Price not available", never ₹0 or blank
    sourceTag: _devTag,
    operatorName: 'Horizon Volt (Sample)',
    address: 'East Service Gate, Kaveri Park',
    connectorLabels: ['Sample Heavy DC Plug'],
    currentModes: {'DC'},
  ),
  StationCardData(
    id: 'dev-sample-4',
    name: 'Solstice Mall Parking',
    distanceKm: 5.6,
    verdict: CompatibilityVerdict.unknown,
    availability: AvailabilityKind.unknown,
    freshness: FreshnessKind.unverified,
    pricePerKwhInr: null,
    sourceTag: _devTag,
    operatorName: 'CivicCharge (Sample)',
    address: 'Basement Level 1, Solstice Mall',
    connectorLabels: ['Sample Light EV Port'],
    currentModes: {'AC'},
  ),
];

const _devPins = <MapStationPin>[
  MapStationPin(
    id: 'dev-sample-1',
    name: 'Amber Ridge Plaza Hub',
    latitude: 26.9154,
    longitude: 75.7892,
    distanceKm: 1.4,
    verdict: CompatibilityVerdict.compatible,
    availability: AvailabilityKind.available,
    availabilityFresh: true,
    maxPowerKw: 50,
    relativeX: 0.24,
    relativeY: 0.08,
  ),
  MapStationPin(
    id: 'dev-sample-4',
    name: 'Solstice Mall Parking',
    latitude: 26.9195,
    longitude: 75.8020,
    distanceKm: 5.6,
    verdict: CompatibilityVerdict.unknown,
    availability: AvailabilityKind.unknown,
    availabilityFresh: false,
    relativeX: 0.72,
    relativeY: 0.28,
  ),
  MapStationPin(
    id: 'dev-sample-2',
    name: 'Banyan Square EV Point',
    latitude: 26.9081,
    longitude: 75.7964,
    distanceKm: 2.8,
    verdict: CompatibilityVerdict.conditional,
    availability: AvailabilityKind.available,
    availabilityFresh: false,
    maxPowerKw: 7.2,
    relativeX: 0.26,
    relativeY: 0.50,
  ),
  MapStationPin(
    id: 'dev-sample-3',
    name: 'Kaveri Tech Park Bay',
    latitude: 26.9210,
    longitude: 75.7745,
    distanceKm: 4.1,
    verdict: CompatibilityVerdict.incompatible,
    availability: AvailabilityKind.outOfOrder,
    availabilityFresh: false,
    maxPowerKw: 120,
    relativeX: 0.66,
    relativeY: 0.72,
  ),
  MapStationPin(
    id: 'dev-cluster-1',
    name: 'Cluster preview',
    latitude: 26.9032,
    longitude: 75.7810,
    verdict: CompatibilityVerdict.compatible,
    availability: AvailabilityKind.unknown,
    availabilityFresh: false,
    clusterCount: 8,
    relativeX: 0.20,
    relativeY: 0.88,
  ),
];

class DevStationDiscoveryRepository implements StationDiscoveryRepository {
  const DevStationDiscoveryRepository();

  @override
  Future<DiscoveryResult> fetchNearby(DiscoveryQuery query) async {
    final q = query.searchText.trim().toLowerCase();
    final filtered = devSampleStations.where((s) {
      final matchesText = q.isEmpty ||
          s.name.toLowerCase().contains(q) ||
          (s.operatorName?.toLowerCase().contains(q) ?? false);
      return matchesText && query.filters.matches(s);
    }).toList();

    final ids = filtered.map((s) => s.id).toSet();
    final pins = _devPins
        .where((p) => p.isCluster || ids.contains(p.id))
        .toList();

    final allConnectors = <String>{
      for (final s in devSampleStations) ...s.connectorLabels,
    }.toList()
      ..sort();
    final allOperators = <String>{
      for (final s in devSampleStations)
        if (s.operatorName != null) s.operatorName!,
    }.toList()
      ..sort();

    return DiscoveryResult(
      stations: filtered,
      pins: pins,
      availableConnectors: allConnectors,
      availableOperators: allOperators,
      isSampleData: true,
    );
  }
}

class DevStationDetailsRepository implements StationDetailsRepository {
  const DevStationDetailsRepository();

  @override
  Future<StationDetailResult> fetchStationDetail(
    String stationId, {
    String? vehicleId,
  }) async {
    final match = devSampleStations
            .where((s) => s.id == stationId)
            .firstOrNull ??
        devSampleStations.first;

    return StationDetailResult(
      detail: StationDetailData(
        id: match.id,
        name: match.name,
        operatorName: match.operatorName ?? 'Sample Charge Network (Fictional)',
        distanceKm: match.distanceKm,
        address: 'Plot 14, Sample Sector West (Fictional address)',
        latitude: 26.9154,
        longitude: 75.7892,
        verdict: match.verdict,
        verdictReason: switch (match.verdict) {
          CompatibilityVerdict.compatible =>
            'Matches your EV fast-charging connector up to 50 kW.',
          CompatibilityVerdict.conditional =>
            "Works only with your vehicle's portable charger on standard AC.",
          CompatibilityVerdict.incompatible =>
            'Connector standard does not match your selected EV.',
          CompatibilityVerdict.unknown =>
            'Not enough verified connector data to confirm fit.',
        },
        availability: match.availability,
        freshness: match.freshness,
        lastReportedAgeLabel: match.lastReportedAgeLabel,
        priceBreakdown: [
          TariffLine(
            label: 'Energy charge',
            formattedValue: match.pricePerKwhInr != null
                ? '₹${match.pricePerKwhInr!.toStringAsFixed(match.pricePerKwhInr! % 1 == 0 ? 0 : 2)}/kWh'
                : null,
          ),
          const TariffLine(label: 'Parking fee', formattedValue: null, isFee: true),
          const TariffLine(label: 'Idle fee', formattedValue: null, isFee: true),
        ],
        connectors: [
          ConnectorDetail(
            id: '${match.id}-c1',
            standardLabel: 'Sample Fast Plug (DC)',
            speedLabel: 'Fast charging (DC)',
            maxPowerKw: 50,
            availability: match.availability,
            freshness: match.freshness,
            lastReportedAgeLabel: match.lastReportedAgeLabel,
            verdict: match.verdict,
          ),
          ConnectorDetail(
            id: '${match.id}-c2',
            standardLabel: 'Sample Standard Socket (AC)',
            speedLabel: 'Standard charging (AC)',
            maxPowerKw: 7.2,
            availability: AvailabilityKind.available,
            freshness: FreshnessKind.outdated,
            lastReportedAgeLabel: '3 h ago',
            verdict: CompatibilityVerdict.conditional,
            note: "Bring your vehicle's portable charger.",
          ),
          ConnectorDetail(
            id: '${match.id}-c3',
            standardLabel: 'Sample Light EV Socket (AC)',
            speedLabel: 'Standard charging (AC)',
            maxPowerKw: 3.3,
            availability: AvailabilityKind.unknown,
            freshness: FreshnessKind.unverified,
            verdict: CompatibilityVerdict.unknown,
          ),
        ],
        hoursText: 'Open 24 hours (sample)',
        accessText: 'Public access (sample)',
        parkingText: 'Surface bays, ground level (sample)',
        sourceName: 'Dev Preview Seed (Fictional)',
        sourceTag: _devTag,
        lastSyncedLabel: '3 h ago',
        reports: const [
          StationReportSummary(
            id: 'dev-rep-1',
            categoryLabel: 'Signage hard to spot from main road',
            submittedAtLabel: '2 days ago',
            statusLabel: 'Pending review',
          ),
        ],
        isSampleData: true,
        isPartial: match.pricePerKwhInr == null,
      ),
    );
  }
}

class DevVehicleCatalogRepository implements VehicleCatalogRepository {
  const DevVehicleCatalogRepository();

  static const _makes = <VehicleMake>[
    VehicleMake(id: 'dev-mk-1', name: 'Meridian Mobility (Sample)'),
    VehicleMake(id: 'dev-mk-2', name: 'Vayu Electro (Sample)'),
    VehicleMake(id: 'dev-mk-3', name: 'Kinetik Motors (Sample)'),
  ];

  static const _models = <VehicleModel>[
    VehicleModel(
      id: 'dev-md-1',
      makeId: 'dev-mk-1',
      makeName: 'Meridian Mobility (Sample)',
      name: 'Commuter Hatch',
      category: VehicleCategory.fourWheeler,
    ),
    VehicleModel(
      id: 'dev-md-2',
      makeId: 'dev-mk-2',
      makeName: 'Vayu Electro (Sample)',
      name: 'City Scooter',
      category: VehicleCategory.twoWheeler,
    ),
    VehicleModel(
      id: 'dev-md-3',
      makeId: 'dev-mk-3',
      makeName: 'Kinetik Motors (Sample)',
      name: 'Metro Trike',
      category: VehicleCategory.threeWheeler,
    ),
  ];

  static const _variants = <VehicleVariant>[
    VehicleVariant(
      variantId: 'dev-vr-1',
      vehicleId: 'dev-veh-1',
      modelId: 'dev-md-1',
      makeName: 'Meridian Mobility (Sample)',
      modelName: 'Commuter Hatch',
      name: 'Long Range',
      modelYear: 2026,
      category: VehicleCategory.fourWheeler,
      isVerified: false,
      sourceTag: _devTag,
      connectorLabels: ['Sample AC Port', 'Sample DC Fast Port'],
      maxAcKw: 7.2,
      maxDcKw: 50,
    ),
    VehicleVariant(
      variantId: 'dev-vr-2',
      vehicleId: 'dev-veh-2',
      modelId: 'dev-md-2',
      makeName: 'Vayu Electro (Sample)',
      modelName: 'City Scooter',
      name: 'Urban',
      modelYear: 2026,
      category: VehicleCategory.twoWheeler,
      isVerified: false,
      sourceTag: _devTag,
      connectorLabels: ['Sample Light EV Port'],
      maxAcKw: 1.5,
      maxDcKw: null,
    ),
    VehicleVariant(
      variantId: 'dev-vr-3',
      vehicleId: 'dev-veh-3',
      modelId: 'dev-md-3',
      makeName: 'Kinetik Motors (Sample)',
      modelName: 'Metro Trike',
      name: 'Cargo',
      modelYear: 2025,
      category: VehicleCategory.threeWheeler,
      isVerified: false,
      sourceTag: _devTag,
      connectorLabels: ['Sample Light EV Port'],
      maxAcKw: 3.3,
      maxDcKw: null,
    ),
  ];

  @override
  Future<CatalogResult<VehicleMake>> fetchMakes({String search = ''}) async {
    final q = search.trim().toLowerCase();
    return CatalogResult(
      items: _makes
          .where((m) => q.isEmpty || m.name.toLowerCase().contains(q))
          .toList(),
      isSampleData: true,
    );
  }

  @override
  Future<CatalogResult<VehicleModel>> fetchModels({
    required String makeId,
    String search = '',
  }) async {
    final q = search.trim().toLowerCase();
    return CatalogResult(
      items: _models
          .where(
            (m) =>
                m.makeId == makeId &&
                (q.isEmpty || m.name.toLowerCase().contains(q)),
          )
          .toList(),
      isSampleData: true,
    );
  }

  @override
  Future<CatalogResult<VehicleVariant>> fetchVariants({
    required String modelId,
    String search = '',
  }) async {
    final q = search.trim().toLowerCase();
    return CatalogResult(
      items: _variants
          .where(
            (v) =>
                v.modelId == modelId &&
                (q.isEmpty || v.name.toLowerCase().contains(q)),
          )
          .toList(),
      isSampleData: true,
    );
  }
}
