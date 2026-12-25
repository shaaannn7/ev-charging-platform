import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../../../core/domain/charging_models.dart';
import '../domain/station_detail_models.dart';

/// Release repository calling GET /api/v1/chargers/{id} (plus connectors/tariffs).
/// Contains ZERO fake fixtures.
class ApiStationDetailsRepository implements StationDetailsRepository {
  const ApiStationDetailsRepository(this._client);

  final ApiClient? _client;

  @override
  Future<StationDetailResult> fetchStationDetail(
    String stationId, {
    String? vehicleId,
  }) async {
    final client = _client;
    if (client == null) {
      return const StationDetailResult(notConfigured: true);
    }

    try {
      final results = await Future.wait([
        client.dio.get<Map<String, dynamic>>('/chargers/$stationId'),
        client.dio.get<Map<String, dynamic>>('/chargers/$stationId/connectors'),
        client.dio
            .get<Map<String, dynamic>>('/chargers/$stationId/availability'),
        client.dio.get<Map<String, dynamic>>('/chargers/$stationId/tariffs'),
      ]);
      final row = results[0].data?['data'] as Map<String, dynamic>?;
      if (row == null) return const StationDetailResult();

      final rawConnectors =
          (results[1].data?['data'] as List<dynamic>?) ?? const [];
      final rawAvailability =
          (results[2].data?['data'] as List<dynamic>?) ?? const [];
      final rawTariffs =
          (results[3].data?['data'] as List<dynamic>?) ?? const [];

      final availabilityByEvse = <String, Map<String, dynamic>>{};
      for (final entry in rawAvailability) {
        final a = entry as Map<String, dynamic>;
        final evseId = a['evse_id'] as String?;
        if (evseId != null && evseId.isNotEmpty) {
          availabilityByEvse[evseId] = a;
        }
      }

      AvailabilityKind stationAvailability =
          _parseAvailability(row['availability_status'] as String?);
      FreshnessKind stationFreshness =
          _parseFreshness(row['freshness_status'] as String?);
      String? stationAgeLabel = row['last_reported_age'] as String?;

      final connectors = rawConnectors.map((entry) {
        final c = entry as Map<String, dynamic>;
        final evseId = c['evse_id'] as String?;
        final availRow = evseId != null ? availabilityByEvse[evseId] : null;
        final mode = (c['mode'] as String? ?? '').toUpperCase();
        final connAvailability = _parseAvailability(
          (availRow?['status'] ?? c['availability_status']) as String?,
        );
        final connFreshness = _parseFreshness(
          (availRow?['freshness_status'] ?? c['freshness_status']) as String?,
        );
        final connAge = (availRow?['provider_updated_at'] ??
                availRow?['received_at'] ??
                availRow?['synced_at'] ??
                c['last_reported_age'])
            as String?;
        if (stationAvailability == AvailabilityKind.unknown &&
            connAvailability != AvailabilityKind.unknown) {
          stationAvailability = connAvailability;
        } else if (connAvailability == AvailabilityKind.available &&
            row['availability_status'] == null) {
          stationAvailability = AvailabilityKind.available;
        }
        if (stationFreshness == FreshnessKind.unverified &&
            connFreshness != FreshnessKind.unverified) {
          stationFreshness = connFreshness;
        }
        stationAgeLabel ??= connAge;
        return ConnectorDetail(
          id: (c['connector_id'] ?? c['id'] ?? evseId ?? '') as String,
          standardLabel:
              (c['display_name'] ?? c['code'] ?? c['standard'] ?? '') as String,
          speedLabel: mode == 'DC'
              ? 'Fast charging (DC)'
              : (mode == 'AC' ? 'Standard charging (AC)' : 'Charging'),
          maxPowerKw: _toDouble(c['max_power_kw']),
          availability: connAvailability,
          freshness: connFreshness,
          verdict: _parseVerdict(c['compatibility_status'] as String?),
          lastReportedAgeLabel: connAge,
          note: c['notes'] as String?,
        );
      }).toList();

      final tariffs = <TariffLine>[];
      for (final entry in rawTariffs) {
        final t = entry as Map<String, dynamic>;
        final components = (t['components'] as List<dynamic>?) ?? const [];
        if (components.isNotEmpty) {
          for (final ce in components) {
            final comp = ce as Map<String, dynamic>;
            final type = (comp['type'] as String? ?? 'ENERGY').toUpperCase();
            final price = _toDouble(comp['price']);
            final label = switch (type) {
              'ENERGY' => 'Energy rate',
              'TIME' => 'Time fee',
              'PARKING' => 'Parking fee',
              'FLAT' => 'Session fee',
              _ => type,
            };
            final suffix = switch (type) {
              'ENERGY' => '/kWh',
              'TIME' => '/min',
              _ => '',
            };
            final formatted = price != null
                ? '₹${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}$suffix'
                : null;
            tariffs.add(TariffLine(label: label, formattedValue: formatted));
          }
        } else {
          final price = _toDouble(t['price_per_kwh_inr']);
          tariffs.add(
            TariffLine(
              label: t['label'] as String? ?? 'Energy rate',
              formattedValue: price != null
                  ? '₹${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}/kWh'
                  : null,
            ),
          );
        }
      }

      final hoursText = _formatOperatingHours(row['operatingHours']) ??
          (row['opening_hours'] as String?) ??
          'Hours not listed';

      return StationDetailResult(
        detail: StationDetailData(
          id: row['id'] as String? ?? stationId,
          name: row['name'] as String? ?? '',
          operatorName: row['operator_name'] as String? ?? 'Unknown operator',
          distanceKm: _toDouble(row['distance_km']) ??
              ((_toDouble(row['distance_meters']) ?? 0) / 1000.0),
          address: row['address'] as String? ?? '',
          latitude: _toDouble(row['latitude']) ?? 0,
          longitude: _toDouble(row['longitude']) ?? 0,
          verdict: _parseVerdict(row['compatibility_status'] as String?),
          verdictReason: row['compatibility_reason'] as String? ??
              'Check connector fit before travelling.',
          availability: stationAvailability,
          freshness: stationFreshness,
          lastReportedAgeLabel: stationAgeLabel,
          priceBreakdown: tariffs.isEmpty
              ? const [TariffLine(label: 'Energy rate')]
              : tariffs,
          connectors: connectors,
          hoursText: hoursText,
          accessText: row['access_type'] as String? ?? 'Access not listed',
          parkingText: row['parking_info'] as String? ?? 'Parking info not listed',
          sourceName: row['source_name'] as String? ?? 'Unknown source',
          sourceTag: row['source_type'] as String? ?? 'UNKNOWN',
          lastSyncedLabel: row['updated_at'] as String? ?? 'Unknown',
          reports: const [],
          isPartial: tariffs.isEmpty || connectors.isEmpty,
        ),
      );
    } on DioException catch (err) {
      if (err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout) {
        return const StationDetailResult(isOffline: true);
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

  String? _formatOperatingHours(dynamic raw) {
    if (raw is! List || raw.isEmpty) return null;
    final rows = raw.whereType<Map<String, dynamic>>().toList();
    if (rows.isEmpty) return null;
    if (rows.every((r) => r['is_24x7'] == true)) return 'Open 24×7';
    final first = rows.first;
    final open = first['open_time'] as String?;
    final close = first['close_time'] as String?;
    if (open != null && close != null) return '$open – $close';
    return null;
  }

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
