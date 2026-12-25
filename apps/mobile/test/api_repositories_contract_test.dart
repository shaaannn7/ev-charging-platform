import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ev_charging_mobile/core/api_client.dart';
import 'package:ev_charging_mobile/core/domain/charging_models.dart';
import 'package:ev_charging_mobile/features/auth/data/api_auth_repository.dart';
import 'package:ev_charging_mobile/features/discovery/data/api_discovery_repository.dart';
import 'package:ev_charging_mobile/features/discovery/domain/discovery_models.dart';
import 'package:ev_charging_mobile/features/garage/data/api_garage_repository.dart';
import 'package:ev_charging_mobile/features/reports/data/api_reports_repository.dart';
import 'package:ev_charging_mobile/features/reports/domain/report_models.dart';
import 'package:ev_charging_mobile/features/station_details/data/api_station_details_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemTokenStore extends SecureTokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<String?> readAccessToken() async => _access;

  @override
  Future<String?> readRefreshToken() async => _refresh;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _access = accessToken;
    _refresh = refreshToken;
  }

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

typedef _StubHandler = (int status, Map<String, dynamic> body) Function(
  RequestOptions options,
);

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);
  final _StubHandler handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

ApiClient _client(_StubHandler handler) {
  final c = ApiClient(
    baseUrl: 'http://127.0.0.1:4000/api/v1',
    tokenStore: _MemTokenStore(),
  );
  c.dio.httpClientAdapter = _StubAdapter(handler);
  return c;
}

void main() {
  test('ApiStationDiscoveryRepository maps distance_meters, connector objects, and minKw', () async {
    RequestOptions? captured;
    final repo = ApiStationDiscoveryRepository(
      _client((opts) {
        captured = opts;
        return (
          200,
          {
            'data': [
              {
                'id': 'st-1',
                'name': 'Live Test Hub',
                'address': '12 Connaught Place',
                'latitude': 28.63,
                'longitude': 77.22,
                'distance_meters': 2400,
                'source_type': 'CPO_API',
                'freshness_status': 'LIVE',
                'operator_name': 'Demo CPO',
                'connectors': [
                  {
                    'connectorId': 'c-1',
                    'standard': 'CCS2',
                    'mode': 'DC',
                    'maxPowerKw': 60,
                    'status': 'AVAILABLE',
                    'freshnessStatus': 'LIVE',
                  },
                ],
              },
              {
                'id': 'st-2',
                'name': 'Unknown Fixture',
                'latitude': 28.61,
                'longitude': 77.21,
                'distance_meters': 0,
                'source_type': 'DEV_SEED_UNVERIFIED',
                'freshness_status': 'UNVERIFIED',
                'connectors': [
                  {
                    'connectorId': null,
                    'standard': null,
                    'mode': null,
                    'maxPowerKw': null,
                    'status': 'UNKNOWN',
                    'freshnessStatus': 'UNVERIFIED',
                  },
                ],
              },
            ],
          },
        );
      }),
    );

    final res = await repo.fetchNearby(
      const DiscoveryQuery(
        latitude: 28.6139,
        longitude: 77.209,
        filters: StationFilterState(minPowerKw: 30),
      ),
    );

    expect(captured?.queryParameters['minKw'], 30);
    expect(captured?.queryParameters.containsKey('minPowerKw'), isFalse);
    expect(res.stations, hasLength(1));
    final first = res.stations.first;
    expect(first.distanceKm, closeTo(2.4, 0.001));
    expect(first.address, '12 Connaught Place');
    expect(first.connectorLabels, ['CCS2']);
    expect(first.currentModes, {'DC'});
    expect(first.maxPowerKw, 60);
    expect(first.availability, AvailabilityKind.available);
    expect(res.pins.first.availabilityFresh, isTrue);
  });

  test('ApiStationDiscoveryRepository never marks stale/unknown connector green or leaks map toString', () async {
    final repo = ApiStationDiscoveryRepository(
      _client((_) => (
            200,
            {
              'data': [
                {
                  'id': 'st-unk',
                  'name': 'Unverified Hub',
                  'latitude': 28.61,
                  'longitude': 77.21,
                  'distance_meters': 1500,
                  'source_type': 'DEV_SEED_UNVERIFIED',
                  'freshness_status': 'UNVERIFIED',
                  'connectors': [
                    {
                      'connectorId': null,
                      'standard': null,
                      'mode': null,
                      'maxPowerKw': null,
                      'status': 'UNKNOWN',
                      'freshnessStatus': 'UNVERIFIED',
                    },
                  ],
                },
              ],
            },
          )),
    );

    final res = await repo.fetchNearby(
      const DiscoveryQuery(latitude: 28.61, longitude: 77.21),
    );
    expect(res.stations.single.connectorLabels, isEmpty);
    expect(res.stations.single.availability, AvailabilityKind.unknown);
    expect(res.pins.single.availabilityFresh, isFalse);
  });

  test('ApiStationDetailsRepository joins availability by evse_id and parses tariff components', () async {
    final repo = ApiStationDetailsRepository(
      _client((opts) {
        if (opts.path == '/chargers/st-1') {
          return (
            200,
            {
              'data': {
                'id': 'st-1',
                'name': 'Live Test Hub',
                'operator_name': 'Demo CPO',
                'address': 'Plot 1',
                'latitude': 28.63,
                'longitude': 77.22,
                'access_type': 'PUBLIC',
                'source_name': 'CPO Feed',
                'source_type': 'CPO_API',
                'freshness_status': 'LIVE',
                'operatingHours': [
                  {'is_24x7': true},
                ],
              },
            },
          );
        }
        if (opts.path == '/chargers/st-1/connectors') {
          return (
            200,
            {
              'data': [
                {
                  'evse_id': 'evse-1',
                  'connector_id': 'conn-1',
                  'display_name': 'CCS2',
                  'mode': 'DC',
                  'max_power_kw': 50,
                  'freshness_status': 'LIVE',
                },
              ],
            },
          );
        }
        if (opts.path == '/chargers/st-1/availability') {
          return (
            200,
            {
              'data': [
                {
                  'evse_id': 'evse-1',
                  'status': 'AVAILABLE',
                  'freshness_status': 'LIVE',
                  'provider_updated_at': '2026-12-26T06:00:00Z',
                },
              ],
            },
          );
        }
        return (
          200,
          {
            'data': [
              {
                'id': 't-1',
                'components': [
                  {'type': 'ENERGY', 'price': 18},
                  {'type': 'PARKING', 'price': 20},
                ],
              },
            ],
          },
        );
      }),
    );

    final res = await repo.fetchStationDetail('st-1');
    final detail = res.detail!;
    expect(detail.hoursText, 'Open 24×7');
    expect(detail.availability, AvailabilityKind.available);
    expect(detail.connectors.single.id, 'conn-1');
    expect(detail.connectors.single.availability, AvailabilityKind.available);
    expect(detail.priceBreakdown.map((t) => '${t.label}:${t.formattedValue}'), [
      'Energy rate:₹18/kWh',
      'Parking fee:₹20',
    ]);
  });

  test('ApiAuthRepository matches backend {phone, code} and {fullName} schemas', () async {
    final seen = <String, dynamic>{};
    final repo = ApiAuthRepository(
      _client((opts) {
        seen[opts.path] = opts.data;
        if (opts.path == '/auth/otp/verify') {
          return (
            200,
            {
              'data': {
                'accessToken': 'tok-a',
                'refreshToken': 'tok-r',
                'user': {'id': 'u-1'},
              },
            },
          );
        }
        return (200, {'data': {'ok': true}});
      }),
    );

    expect((await repo.requestOtp('+919876543210')).sent, isTrue);
    expect(seen['/auth/otp/request'], {'phone': '+919876543210'});
    expect((await repo.verifyOtp('+919876543210', '123456')).verified, isTrue);
    expect(seen['/auth/otp/verify'], {'phone': '+919876543210', 'code': '123456'});
    await repo.updateDisplayName('Asha');
    expect(seen['/users/me'], {'fullName': 'Asha'});
  });

  test('ApiReportsRepository encodes backend category enums and description field', () async {
    Map<String, dynamic>? sent;
    final repo = ApiReportsRepository(
      _client((opts) {
        if (opts.method == 'POST') {
          sent = opts.data as Map<String, dynamic>;
          return (201, {'data': {'id': 'rep-1'}});
        }
        return (
          200,
          {
            'data': [
              {
                'id': 'rep-1',
                'station_id': 'st-1',
                'station_name': 'Live Test Hub',
                'category': 'WRONG_TARIFF',
                'description': 'Shows ₹22 on board',
                'status': 'PENDING',
                'created_at': '2026-12-26T06:00:00Z',
              },
            ],
          },
        );
      }),
    );

    final submit = await repo.submitReport(
      stationId: 'st-1',
      category: ReportCategory.wrongPrice,
      note: 'Shows ₹22 on board',
    );
    expect(submit.reportId, 'rep-1');
    expect(sent, {'category': 'WRONG_TARIFF', 'description': 'Shows ₹22 on board'});

    final hist = await repo.fetchMyReports();
    expect(hist.items.single.category, ReportCategory.wrongPrice);
    expect(hist.items.single.note, 'Shows ₹22 on board');
  });

  test('ApiGarageRepository maps uv.id for PATCH/DELETE and fetches vehicle connectors', () async {
    final paths = <String>[];
    final repo = ApiGarageRepository(
      _client((opts) {
        paths.add('${opts.method} ${opts.path}');
        if (opts.path == '/users/me/vehicles' && opts.method == 'GET') {
          return (
            200,
            {
              'data': [
                {
                  'id': 'garage-item-99',
                  'vehicle_id': 'veh-42',
                  'is_primary': false,
                  'category': '4W',
                  'spec_status': 'UNVERIFIED',
                  'manufacturer_name': 'Demo',
                  'model_name': 'Hatch',
                  'variant_name': 'Standard',
                },
              ],
            },
          );
        }
        if (opts.path == '/vehicles/veh-42/connectors') {
          return (
            200,
            {
              'data': [
                {'display_name': 'CCS2', 'mode': 'DC', 'max_power_kw': 50},
              ],
            },
          );
        }
        return (200, {'data': {'ok': true}});
      }),
    );

    final res = await repo.fetchGarage();
    expect(res.vehicles.single.vehicle.vehicleId, 'veh-42');
    expect(res.vehicles.single.vehicle.connectorLabels, ['CCS2']);
    expect(res.vehicles.single.vehicle.maxDcKw, 50);

    await repo.setPrimary('veh-42');
    await repo.removeVehicle('veh-42');
    expect(paths, contains('PATCH /users/me/vehicles/garage-item-99'));
    expect(paths, contains('DELETE /users/me/vehicles/garage-item-99'));
  });
}
