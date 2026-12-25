import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ev_charging_mobile/core/domain/charging_models.dart';
import 'package:ev_charging_mobile/features/discovery/data/osm_overpass_discovery_repository.dart';
import 'package:ev_charging_mobile/features/discovery/domain/discovery_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeOverpassAdapter implements HttpClientAdapter {
  _FakeOverpassAdapter(this._payload);

  final Map<String, dynamic> _payload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(_payload),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('OsmOverpassDiscoveryRepository sorts nearest-first and enforces honest unknown/unverified states', () async {
    final dio = Dio();
    dio.httpClientAdapter = _FakeOverpassAdapter({
      'elements': [
        {
          'type': 'node',
          'id': 200,
          'lat': 28.6500,
          'lon': 77.2500,
          'tags': {
            'name': 'Farther Hub',
            'operator': 'EESL',
            'socket:type2_combo': '2',
            'socket:type2_combo:output': '60 kW',
            'opening_hours': '24/7',
          },
        },
        {
          'type': 'node',
          'id': 100,
          'lat': 28.6150,
          'lon': 77.2100,
          'tags': {
            'operator': 'Ather Energy',
            'socket:type2': 'yes',
            'socket:type2:output': '7.4 kW',
          },
        },
      ],
    });

    final store = OsmOverpassStationStore();
    final repo = OsmOverpassDiscoveryRepository(store, dio: dio);
    final res = await repo.fetchNearby(
      const DiscoveryQuery(latitude: 28.6139, longitude: 77.2090),
    );

    expect(res.isSampleData, isFalse);
    expect(res.stations.length, 2);
    // Nearest-first sort
    expect(res.stations[0].id, 'node-100');
    expect(res.stations[0].name, 'Ather Energy Charger');
    expect(res.stations[0].distanceKm, lessThan(res.stations[1].distanceKm));
    expect(res.stations[0].maxPowerKw, 7.4);

    // Honesty invariants: NEVER fabricate live availability, freshness, fit, or price
    for (final s in res.stations) {
      expect(s.availability, AvailabilityKind.unknown);
      expect(s.freshness, FreshnessKind.unverified);
      expect(s.verdict, CompatibilityVerdict.unknown);
      expect(s.pricePerKwhInr, isNull);
      expect(s.sourceTag, 'OSM_OVERPASS_UNVERIFIED');
    }

    // Details repository serves real parsed OSM data
    final detailsRepo = OsmOverpassDetailsRepository(store);
    final detail = (await detailsRepo.fetchStationDetail('node-200')).detail!;
    expect(detail.name, 'Farther Hub');
    expect(detail.operatorName, 'EESL');
    expect(detail.hoursText, '24/7');
    expect(detail.connectors.first.standardLabel, 'CCS2 (DC)');
    expect(detail.connectors.first.maxPowerKw, 60);
    expect(detail.connectors.first.availability, AvailabilityKind.unknown);
  });
}
