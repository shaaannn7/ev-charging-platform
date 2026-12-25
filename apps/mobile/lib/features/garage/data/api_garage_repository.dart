import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../domain/garage_models.dart';
import '../domain/vehicle_models.dart';

/// Release repository wired to GET/PATCH/DELETE /api/v1/users/me/vehicles.
/// Contains ZERO fake fixtures.
class ApiGarageRepository implements GarageRepository {
  ApiGarageRepository(this._client);

  final ApiClient? _client;
  final Map<String, String> _garageIdByVehicleId = <String, String>{};

  @override
  Future<GarageResult> fetchGarage() async {
    final client = _client;
    if (client == null) {
      return const GarageResult(vehicles: [], notConfigured: true);
    }

    try {
      final res =
          await client.dio.get<Map<String, dynamic>>('/users/me/vehicles');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      bool hasPartial = false;
      final items = <GarageVehicleEntry>[];
      _garageIdByVehicleId.clear();

      for (final entry in raw) {
        final r = entry as Map<String, dynamic>;
        final garageId = r['id'] as String?;
        final vehicleId = (r['vehicle_id'] as String?) ?? garageId ?? '';
        if (garageId != null && garageId.isNotEmpty && vehicleId.isNotEmpty) {
          _garageIdByVehicleId[vehicleId] = garageId;
        }

        final inlineConnectors =
            ((r['connectors'] as List<dynamic>?) ?? const [])
                .map((e) => e is Map
                    ? ((e['display_name'] ?? e['code'] ?? '') as String)
                    : e.toString())
                .where((e) => e.isNotEmpty)
                .toList();
        var maxAcKw = _toDouble(r['max_ac_kw']);
        var maxDcKw = _toDouble(r['max_dc_kw']);
        final connectors = List<String>.from(inlineConnectors);

        if (connectors.isEmpty && vehicleId.isNotEmpty) {
          try {
            final cRes = await client.dio
                .get<Map<String, dynamic>>('/vehicles/$vehicleId/connectors');
            final cRows = (cRes.data?['data'] as List<dynamic>?) ?? const [];
            for (final ce in cRows) {
              final c = ce as Map<String, dynamic>;
              final label =
                  (c['display_name'] ?? c['code'] ?? '') as String;
              if (label.isNotEmpty) connectors.add(label);
              final mode = (c['mode'] as String? ?? '').toUpperCase();
              final kw = _toDouble(c['max_power_kw']);
              if (mode == 'AC' &&
                  kw != null &&
                  (maxAcKw == null || kw > maxAcKw)) {
                maxAcKw = kw;
              }
              if (mode == 'DC' &&
                  kw != null &&
                  (maxDcKw == null || kw > maxDcKw)) {
                maxDcKw = kw;
              }
            }
          } catch (_) {
            // Leave empty and mark partial if connector lookup fails.
          }
        }
        if (connectors.isEmpty) hasPartial = true;
        final specStatus = (r['spec_status'] as String? ?? '').toUpperCase();
        items.add(
          GarageVehicleEntry(
            isPrimary: r['is_primary'] == true,
            vehicle: VehicleVariant(
              variantId: r['variant_id'] as String? ?? '',
              vehicleId: vehicleId,
              modelId: r['model_id'] as String? ?? '',
              makeName: r['manufacturer_name'] as String? ?? '',
              modelName: r['model_name'] as String? ?? '',
              name: r['variant_name'] as String? ?? '',
              modelYear: (r['model_year'] as num?)?.toInt(),
              category: _parseCategory(r['category'] as String?),
              isVerified: specStatus == 'VERIFIED',
              sourceTag: r['source_type'] as String? ?? 'UNKNOWN',
              connectorLabels: connectors,
              maxAcKw: maxAcKw,
              maxDcKw: maxDcKw,
            ),
          ),
        );
      }
      return GarageResult(vehicles: items, isPartial: hasPartial);
    } on DioException catch (err) {
      if (err.response?.statusCode == 401) {
        return const GarageResult(vehicles: [], requiresSignIn: true);
      }
      if (err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout) {
        return const GarageResult(vehicles: [], isOffline: true);
      }
      rethrow;
    }
  }

  @override
  Future<void> setPrimary(String vehicleId) async {
    final client = _client;
    if (client == null) return;
    final targetId = _garageIdByVehicleId[vehicleId] ?? vehicleId;
    await client.dio.patch<void>(
      '/users/me/vehicles/$targetId',
      data: {'isPrimary': true},
    );
  }

  @override
  Future<void> removeVehicle(String vehicleId) async {
    final client = _client;
    if (client == null) return;
    final targetId = _garageIdByVehicleId[vehicleId] ?? vehicleId;
    await client.dio.delete<void>('/users/me/vehicles/$targetId');
    _garageIdByVehicleId.remove(vehicleId);
  }

  VehicleCategory _parseCategory(String? raw) => switch (raw?.toUpperCase()) {
        '2W' || 'TWO_WHEELER' => VehicleCategory.twoWheeler,
        '3W' || 'THREE_WHEELER' => VehicleCategory.threeWheeler,
        _ => VehicleCategory.fourWheeler,
      };

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
