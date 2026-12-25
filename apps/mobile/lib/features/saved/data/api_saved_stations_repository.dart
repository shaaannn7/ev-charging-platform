import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../../../core/domain/charging_models.dart';
import '../domain/saved_models.dart';

/// Release repository backed by GET/POST/DELETE /api/v1/saved-stations.
/// Contains ZERO fake fixtures.
class ApiSavedStationsRepository implements SavedStationsRepository {
  const ApiSavedStationsRepository(this._client);

  final ApiClient? _client;

  @override
  Future<SavedStationsResult> fetchSaved() async {
    final client = _client;
    if (client == null) {
      return const SavedStationsResult(stations: [], notConfigured: true);
    }

    try {
      final res = await client.dio.get<Map<String, dynamic>>('/saved-stations');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      bool hasPartial = false;
      final items = raw.map((e) {
        final item = e as Map<String, dynamic>;
        final price = _toDouble(item['price_per_kwh_inr']);
        if (price == null) hasPartial = true;
        return StationCardData(
          id: item['id'] as String? ?? '',
          name: item['name'] as String? ?? '',
          distanceKm: _toDouble(item['distance_km']) ?? 0,
          verdict: _parseVerdict(item['compatibility_status'] as String?),
          availability:
              _parseAvailability(item['availability_status'] as String?),
          freshness: _parseFreshness(item['freshness_status'] as String?),
          sourceTag: item['source_type'] as String? ?? 'UNKNOWN',
          maxPowerKw: _toDouble(item['max_power_kw']),
          pricePerKwhInr: price,
          lastReportedAgeLabel: item['last_reported_age'] as String?,
          chargerSpeedLabel: item['charger_speed_label'] as String?,
        );
      }).toList();
      return SavedStationsResult(stations: items, isPartial: hasPartial);
    } on DioException catch (err) {
      if (err.response?.statusCode == 401) {
        return const SavedStationsResult(stations: [], requiresSignIn: true);
      }
      if (err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout) {
        return const SavedStationsResult(stations: [], isOffline: true);
      }
      rethrow;
    }
  }

  @override
  Future<void> saveStation(String stationId) async {
    final client = _client;
    if (client == null) return;
    await client.dio.post<void>('/saved-stations/$stationId');
  }

  @override
  Future<void> removeStation(String stationId) async {
    final client = _client;
    if (client == null) return;
    await client.dio.delete<void>('/saved-stations/$stationId');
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
