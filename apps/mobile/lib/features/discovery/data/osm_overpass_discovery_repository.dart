import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../../core/domain/charging_models.dart';
import '../../../core/map_adapter.dart';
import '../../station_details/domain/station_detail_models.dart';
import '../domain/discovery_models.dart';

/// Shared in-memory cache mapping fetched OSM station IDs to real detail objects
/// so tapping a real nearby charger displays its real tags (never fictional fixtures).
class OsmOverpassStationStore {
  final Map<String, StationDetailData> _details = {};

  void put(StationDetailData detail) => _details[detail.id] = detail;
  StationDetailData? get(String id) => _details[id];
  void clear() => _details.clear();
}

/// Real nearby EV charger discovery backed by OpenStreetMap Overpass API.
/// Free, zero API key, ODbL attributed (`© OpenStreetMap contributors`).
/// Honesty invariants:
///  - OSM has NO live bay feed -> ALWAYS `AvailabilityKind.unknown` ("Status unknown")
///  - Freshness -> ALWAYS `FreshnessKind.unverified` ("Unverified")
///  - Missing prices -> ALWAYS `null` ("Price not available")
///  - Compatibility -> ALWAYS `CompatibilityVerdict.unknown` ("Not verified")
/// Optional single-shot area geocoder implemented by [OsmOverpassDiscoveryRepository].
abstract class AreaGeocoder {
  Future<(double, double)?> geocodeArea(String area);
}

class OsmOverpassDiscoveryRepository
    implements StationDiscoveryRepository, AreaGeocoder {
  OsmOverpassDiscoveryRepository(
    this._store, {
    Dio? dio,
    this.endpointUrl = 'https://overpass-api.de/api/interpreter',
    this.radiusMeters = 25000,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 18),
                headers: const {
                  'User-Agent': 'EvChargingPlatform/0.1 (foreground-nearby-lookup)',
                  'Accept': 'application/json',
                },
              ),
            );

  final OsmOverpassStationStore _store;
  final Dio _dio;
  final String endpointUrl;
  final int radiusMeters;

  @override
  Future<(double, double)?> geocodeArea(String area) async {
    try {
      final res = await _dio.get<List<dynamic>>(
        'https://nominatim.openstreetmap.org/search',
        queryParameters: {
          'format': 'json',
          'limit': 1,
          'q': area,
        },
      );
      final first = res.data?.firstOrNull;
      if (first is! Map<String, dynamic>) return null;
      final lat = _toDouble(first['lat']);
      final lon = _toDouble(first['lon']);
      if (lat == null || lon == null) return null;
      return (lat, lon);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<DiscoveryResult> fetchNearby(DiscoveryQuery query) async {
    final ql =
        '[out:json][timeout:14];(node["amenity"="charging_station"](around:$radiusMeters,${query.latitude},${query.longitude});way["amenity"="charging_station"](around:$radiusMeters,${query.latitude},${query.longitude}););out center 50;';

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        endpointUrl,
        data: {'data': ql},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final elements = (res.data?['elements'] as List<dynamic>?) ?? const [];

      final rawItems = <(StationCardData, MapStationPin, StationDetailData)>[];
      final connectorSet = <String>{};
      final operatorSet = <String>{};

      for (final item in elements) {
        if (item is! Map<String, dynamic>) continue;
        final tags = (item['tags'] as Map<String, dynamic>?) ?? const {};
        final center = item['center'] as Map<String, dynamic>?;
        final lat = _toDouble(item['lat'] ?? center?['lat']);
        final lng = _toDouble(item['lon'] ?? center?['lon']);
        if (lat == null || lng == null) continue;

        final osmId = '${item['type'] ?? 'node'}-${item['id']}';
        final operatorName = _nonEmpty(
          tags['operator'] ?? tags['brand'] ?? tags['network'],
        );
        final rawName = _nonEmpty(tags['name']);
        final name = rawName ??
            (operatorName != null ? '$operatorName Charger' : 'EV charging station');
        final distanceKm = _haversineKm(query.latitude, query.longitude, lat, lng);

        final parsedConnectors = _parseConnectors(tags);
        final connectorLabels =
            parsedConnectors.map((c) => c.standardLabel).toSet().toList();
        final maxKw = _maxPower(parsedConnectors, tags);
        final modes = _parseModes(parsedConnectors);
        final priceInr = _parseInrPrice(tags['charge']);
        final openingHours = _nonEmpty(tags['opening_hours']) ?? 'Not available';
        final access = _nonEmpty(tags['access']) ?? 'Public / unverified';
        final feeText = _nonEmpty(tags['fee']);
        final addressParts = [
          _nonEmpty(tags['addr:street']),
          _nonEmpty(tags['addr:suburb']),
          _nonEmpty(tags['addr:city']),
        ].whereType<String>().toList();
        final address = addressParts.isNotEmpty
            ? addressParts.join(', ')
            : '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';

        final speedLabel = maxKw != null
            ? (maxKw >= 22 ? 'Fast charging (DC)' : 'Standard charging (AC)')
            : null;

        final card = StationCardData(
          id: osmId,
          name: name,
          distanceKm: distanceKm,
          verdict: CompatibilityVerdict.unknown,
          maxPowerKw: maxKw,
          chargerSpeedLabel: speedLabel,
          availability: AvailabilityKind.unknown,
          freshness: FreshnessKind.unverified,
          pricePerKwhInr: priceInr,
          sourceTag: 'OSM_OVERPASS_UNVERIFIED',
          operatorName: operatorName,
          address: addressParts.isNotEmpty ? addressParts.join(', ') : null,
          connectorLabels: connectorLabels,
          currentModes: modes,
        );

        final pin = MapStationPin(
          id: osmId,
          name: name,
          latitude: lat,
          longitude: lng,
          distanceKm: distanceKm,
          verdict: CompatibilityVerdict.unknown,
          availability: AvailabilityKind.unknown,
          availabilityFresh: false,
          maxPowerKw: maxKw,
        );

        final detail = StationDetailData(
          id: osmId,
          name: name,
          operatorName: operatorName ?? 'Operator not listed',
          distanceKm: distanceKm,
          address: address,
          latitude: lat,
          longitude: lng,
          verdict: CompatibilityVerdict.unknown,
          verdictReason:
              'Community map data does not verify plug compatibility with your EV. Confirm at the station.',
          availability: AvailabilityKind.unknown,
          freshness: FreshnessKind.unverified,
          priceBreakdown: [
            TariffLine(
              label: 'Energy charge',
              formattedValue: priceInr != null
                  ? '₹${priceInr.toStringAsFixed(priceInr % 1 == 0 ? 0 : 2)}/kWh'
                  : null,
            ),
            TariffLine(
              label: 'Parking / access fee',
              formattedValue: feeText,
              isFee: true,
            ),
            const TariffLine(label: 'Idle fee', formattedValue: null, isFee: true),
          ],
          connectors: parsedConnectors.isEmpty
              ? [
                  ConnectorDetail(
                    id: '$osmId-unknown',
                    standardLabel: 'Connector not listed',
                    speedLabel: 'Unverified',
                    maxPowerKw: maxKw,
                    availability: AvailabilityKind.unknown,
                    freshness: FreshnessKind.unverified,
                    verdict: CompatibilityVerdict.unknown,
                  ),
                ]
              : parsedConnectors,
          hoursText: openingHours,
          accessText: access,
          parkingText: _nonEmpty(tags['parking:fee']) ?? 'Not available',
          sourceName: 'OpenStreetMap contributors (ODbL)',
          sourceTag: 'OSM_OVERPASS_UNVERIFIED',
          lastSyncedLabel: 'Live lookup (status unverified)',
          reports: const [],
          isSampleData: false,
          isPartial: true,
        );

        _store.put(detail);
        if (operatorName != null) operatorSet.add(operatorName);
        connectorSet.addAll(connectorLabels);
        rawItems.add((card, pin, detail));
      }

      rawItems.sort((a, b) => a.$1.distanceKm.compareTo(b.$1.distanceKm));

      final q = query.searchText.trim().toLowerCase();
      final filtered = rawItems.where((tuple) {
        final s = tuple.$1;
        final matchesText = q.isEmpty ||
            s.name.toLowerCase().contains(q) ||
            (s.operatorName?.toLowerCase().contains(q) ?? false) ||
            tuple.$3.address.toLowerCase().contains(q);
        return matchesText && query.filters.matches(s);
      }).toList();

      return DiscoveryResult(
        stations: filtered.map((e) => e.$1).toList(),
        pins: filtered.map((e) => e.$2).toList(),
        availableConnectors: connectorSet.toList()..sort(),
        availableOperators: operatorSet.toList()..sort(),
        isSampleData: false,
        isPartial: filtered.isNotEmpty,
      );
    } on DioException catch (err) {
      final isOffline = err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout;
      return DiscoveryResult(
        stations: const [],
        pins: const [],
        isOffline: isOffline,
        isSampleData: false,
      );
    } catch (_) {
      return const DiscoveryResult(
        stations: [],
        pins: [],
        isOffline: true,
        isSampleData: false,
      );
    }
  }

  List<ConnectorDetail> _parseConnectors(Map<String, dynamic> tags) {
    final labels = <String, String>{
      'type2_combo': 'CCS2 (DC)',
      'ccs': 'CCS (DC)',
      'chademo': 'CHAdeMO (DC)',
      'type2': 'Type 2 (AC)',
      'type1': 'Type 1 (AC)',
      'gb_dc': 'GB/T (DC)',
      'gb_ac': 'GB/T (AC)',
      'domestic': 'Wall Socket (AC)',
      'schuko': 'Schuko Socket (AC)',
      'bharat_ac_001': 'Bharat AC-001',
      'bharat_dc_001': 'Bharat DC-001',
    };
    final out = <ConnectorDetail>[];
    for (final entry in tags.entries) {
      if (!entry.key.startsWith('socket:')) continue;
      final parts = entry.key.split(':');
      if (parts.length != 2) continue;
      final key = parts[1].toLowerCase();
      final val = entry.value?.toString().trim().toLowerCase() ?? '';
      if (val == 'no' || val == '0') continue;
      final power = _parseKw(tags['socket:$key:output']?.toString());
      final isDc = key.contains('combo') ||
          key == 'ccs' ||
          key == 'chademo' ||
          key.contains('dc');
      out.add(
        ConnectorDetail(
          id: 'osm-$key',
          standardLabel: labels[key] ?? key.replaceAll('_', ' ').toUpperCase(),
          speedLabel: isDc ? 'Fast charging (DC)' : 'Standard charging (AC)',
          maxPowerKw: power,
          availability: AvailabilityKind.unknown,
          freshness: FreshnessKind.unverified,
          verdict: CompatibilityVerdict.unknown,
          note: val != 'yes' && val.isNotEmpty ? 'Count: $val' : null,
        ),
      );
    }
    return out;
  }

  double? _maxPower(List<ConnectorDetail> connectors, Map<String, dynamic> tags) {
    double? best = _parseKw(tags['output']?.toString());
    for (final c in connectors) {
      if (c.maxPowerKw != null && (best == null || c.maxPowerKw! > best)) {
        best = c.maxPowerKw;
      }
    }
    return best;
  }

  Set<String> _parseModes(List<ConnectorDetail> connectors) {
    final modes = <String>{};
    for (final c in connectors) {
      modes.add(c.speedLabel.contains('(DC)') ? 'DC' : 'AC');
    }
    return modes;
  }

  double? _parseKw(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final m = RegExp(r'(\d+(?:\.\d+)?)\s*(kW|W)?', caseSensitive: false).firstMatch(raw);
    if (m == null) return null;
    final val = double.tryParse(m.group(1) ?? '');
    if (val == null) return null;
    final unit = (m.group(2) ?? 'kW').toLowerCase();
    return unit == 'w' ? val / 1000.0 : val;
  }

  double? _parseInrPrice(dynamic raw) {
    if (raw == null) return null;
    final text = raw.toString();
    final m = RegExp(r'(?:INR|₹|Rs\.?)\s*(\d+(?:\.\d+)?)', caseSensitive: false)
        .firstMatch(text);
    return m != null ? double.tryParse(m.group(1) ?? '') : null;
  }

  String? _nonEmpty(dynamic v) {
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? null : s;
  }

  double? _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  double _rad(double deg) => deg * (math.pi / 180.0);
}

/// Real station-details repository paired with [OsmOverpassDiscoveryRepository].
class OsmOverpassDetailsRepository implements StationDetailsRepository {
  const OsmOverpassDetailsRepository(this._store);

  final OsmOverpassStationStore _store;

  @override
  Future<StationDetailResult> fetchStationDetail(
    String stationId, {
    String? vehicleId,
  }) async {
    return StationDetailResult(detail: _store.get(stationId));
  }
}
