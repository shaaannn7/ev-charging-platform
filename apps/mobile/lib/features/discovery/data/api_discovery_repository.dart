import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../../../core/domain/charging_models.dart';
import '../../../core/map_adapter.dart';
import '../domain/discovery_models.dart';

/// Release repository backed by GET /api/v1/chargers/nearby (and /search).
/// Contains ZERO fake fixtures. Returns notConfigured when API_BASE_URL is unset.
class ApiStationDiscoveryRepository implements StationDiscoveryRepository {
  const ApiStationDiscoveryRepository(this._client);

  final ApiClient? _client;

  @override
  Future<DiscoveryResult> fetchNearby(DiscoveryQuery query) async {
    final client = _client;
    if (client == null) {
      return const DiscoveryResult(
        stations: [],
        pins: [],
        notConfigured: true,
      );
    }

    final useSearch = query.searchText.trim().isNotEmpty;
    final endpoint = useSearch ? '/chargers/search' : '/chargers/nearby';
    final f = query.filters;
    final params = <String, dynamic>{
      if (useSearch) 'q': query.searchText.trim(),
      'lat': query.latitude,
      'lng': query.longitude,
      if (query.vehicleId != null) 'vehicleId': query.vehicleId,
      if (f.compatibilities.isNotEmpty)
        'compatibility': f.compatibilities.map((v) => v.name.toUpperCase()).join(','),
      if (f.connectors.isNotEmpty) 'connector': f.connectors.join(','),
      if (f.currentModes.isNotEmpty) 'mode': f.currentModes.join(','),
      if (f.minPowerKw != null) 'minKw': f.minPowerKw,
      if (f.availabilities.isNotEmpty)
        'availability': f.availabilities.map((a) => a.name.toUpperCase()).join(','),
      if (f.operators.isNotEmpty) 'operator': f.operators.join(','),
      if (f.freshnessLevels.isNotEmpty)
        'freshness': f.freshnessLevels.map((fr) => fr.name.toUpperCase()).join(','),
    };

    try {
      final response = await client.dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: params,
      );
      final rawList = (response.data?['data'] as List<dynamic>?) ?? const [];
      final stations = <StationCardData>[];
      final pins = <MapStationPin>[];
      final connectorSet = <String>{};
      final operatorSet = <String>{};
      bool hasMissingDetails = false;

      for (int i = 0; i < rawList.length; i++) {
        final item = rawList[i] as Map<String, dynamic>;
        final verdict = _parseVerdict(item['compatibility_status'] as String?);
        final operatorName = item['operator_name'] as String?;

        final rawConnectors =
            (item['connectors'] as List<dynamic>?) ?? const [];
        final connectors = <String>[];
        final modes = <String>{};
        double? maxKw = _toDouble(item['max_power_kw']);
        AvailabilityKind? derivedAvailability;
        FreshnessKind? derivedFreshness;

        for (final entry in rawConnectors) {
          if (entry is Map) {
            final std = (entry['standard'] as String?)?.trim();
            if (std != null && std.isNotEmpty) connectors.add(std);
            final mode = (entry['mode'] as String?)?.trim().toUpperCase();
            if (mode != null && mode.isNotEmpty) modes.add(mode);
            final kw = _toDouble(entry['maxPowerKw'] ?? entry['max_power_kw']);
            if (kw != null && (maxKw == null || kw > maxKw)) {
              maxKw = kw;
            }
            final st = _parseAvailability(entry['status'] as String?);
            if (derivedAvailability == null ||
                (derivedAvailability == AvailabilityKind.unknown &&
                    st != AvailabilityKind.unknown)) {
              derivedAvailability = st;
            } else if (st == AvailabilityKind.available) {
              derivedAvailability = AvailabilityKind.available;
            }
            final fr = _parseFreshness(
              (entry['freshnessStatus'] ?? entry['freshness_status'])
                  as String?,
            );
            if (derivedFreshness == null ||
                (derivedFreshness == FreshnessKind.unverified &&
                    fr != FreshnessKind.unverified)) {
              derivedFreshness = fr;
            }
          } else if (entry is String && entry.trim().isNotEmpty) {
            connectors.add(entry.trim());
          }
        }

        final rawModes = (item['modes'] as List<dynamic>?) ?? const [];
        for (final entry in rawModes) {
          final m = entry.toString().trim().toUpperCase();
          if (m.isNotEmpty) modes.add(m);
        }

        final availability = item['availability_status'] != null
            ? _parseAvailability(item['availability_status'] as String?)
            : (derivedAvailability ?? AvailabilityKind.unknown);
        final topFreshness = _parseFreshness(item['freshness_status'] as String?);
        final freshness = topFreshness != FreshnessKind.unverified
            ? topFreshness
            : (derivedFreshness ?? FreshnessKind.unverified);
        final price = _toDouble(item['price_per_kwh_inr']);
        if (operatorName != null && operatorName.isNotEmpty) {
          operatorSet.add(operatorName);
        }
        connectorSet.addAll(connectors);
        if (price == null || maxKw == null) hasMissingDetails = true;

        final id = item['id'] as String? ?? 'station-$i';
        final name = item['name'] as String? ?? '';
        final lat = _toDouble(item['latitude']) ?? query.latitude;
        final lng = _toDouble(item['longitude']) ?? query.longitude;
        final distanceMeters = _toDouble(item['distance_meters']);
        final distanceKm = _toDouble(item['distance_km']) ??
            (distanceMeters != null ? distanceMeters / 1000.0 : 0.0);
        final speedLabel = (item['charger_speed_label'] as String?) ??
            (modes.contains('DC')
                ? 'Fast charging (DC)'
                : (modes.contains('AC') ? 'Standard charging (AC)' : null));

        final card = StationCardData(
          id: id,
          name: name,
          address: item['address'] as String?,
          distanceKm: distanceKm,
          verdict: verdict,
          availability: availability,
          freshness: freshness,
          sourceTag: item['source_type'] as String? ?? 'UNKNOWN',
          maxPowerKw: maxKw,
          pricePerKwhInr: price,
          lastReportedAgeLabel: item['last_reported_age'] as String?,
          chargerSpeedLabel: speedLabel,
          operatorName: operatorName,
          connectorLabels: connectors.toSet().toList(),
          currentModes: modes,
        );

        if (!f.matches(card)) continue;

        stations.add(card);
        pins.add(
          MapStationPin(
            id: id,
            name: name,
            latitude: lat,
            longitude: lng,
            distanceKm: distanceKm,
            verdict: verdict,
            availability: availability,
            availabilityFresh: availability == AvailabilityKind.available &&
                freshness == FreshnessKind.live,
            maxPowerKw: maxKw,
          ),
        );
      }

      return DiscoveryResult(
        stations: stations,
        pins: pins,
        availableConnectors: connectorSet.toList()..sort(),
        availableOperators: operatorSet.toList()..sort(),
        isPartial: hasMissingDetails,
      );
    } on DioException catch (err) {
      final isOffline = err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout;
      if (isOffline) {
        return const DiscoveryResult(
          stations: [],
          pins: [],
          isOffline: true,
        );
      }
      rethrow;
    }
  }

  CompatibilityVerdict _parseVerdict(String? raw) => switch (raw?.toUpperCase()) {
        'COMPATIBLE' => CompatibilityVerdict.compatible,
        'CONDITIONAL' => CompatibilityVerdict.conditional,
        'INCOMPATIBLE' => CompatibilityVerdict.incompatible,
        _ => CompatibilityVerdict.unknown,
      };

  AvailabilityKind _parseAvailability(String? raw) =>
      switch (raw?.toUpperCase()) {
        'AVAILABLE' => AvailabilityKind.available,
        'OCCUPIED' || 'CHARGING' => AvailabilityKind.occupied,
        'OUT_OF_ORDER' || 'FAULTED' => AvailabilityKind.outOfOrder,
        'OFFLINE' => AvailabilityKind.offline,
        _ => AvailabilityKind.unknown,
      };

  FreshnessKind _parseFreshness(String? raw) => switch (raw?.toUpperCase()) {
        'LIVE' => FreshnessKind.live,
        'RECENTLY_UPDATED' => FreshnessKind.recentlyUpdated,
        'OUTDATED' => FreshnessKind.outdated,
        'USER_REPORTED' => FreshnessKind.userReported,
        _ => FreshnessKind.unverified,
      };

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
