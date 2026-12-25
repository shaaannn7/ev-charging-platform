import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../domain/vehicle_models.dart';

/// Release repository backed by GET /api/v1/vehicles/{manufacturers,models,variants}.
/// Contains ZERO fake fixtures.
class ApiVehicleCatalogRepository implements VehicleCatalogRepository {
  const ApiVehicleCatalogRepository(this._client);

  final ApiClient? _client;

  @override
  Future<CatalogResult<VehicleMake>> fetchMakes({String search = ''}) async {
    final client = _client;
    if (client == null) return const CatalogResult(items: [], notConfigured: true);

    try {
      final res =
          await client.dio.get<Map<String, dynamic>>('/vehicles/manufacturers');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      final q = search.trim().toLowerCase();
      final items = raw
          .map((e) => e as Map<String, dynamic>)
          .map(
            (m) => VehicleMake(
              id: m['id'] as String? ?? '',
              name: m['name'] as String? ?? '',
            ),
          )
          .where((m) => q.isEmpty || m.name.toLowerCase().contains(q))
          .toList();
      return CatalogResult(items: items);
    } on DioException catch (err) {
      if (_isOffline(err)) return const CatalogResult(items: [], isOffline: true);
      rethrow;
    }
  }

  @override
  Future<CatalogResult<VehicleModel>> fetchModels({
    required String makeId,
    String search = '',
  }) async {
    final client = _client;
    if (client == null) return const CatalogResult(items: [], notConfigured: true);

    try {
      final res = await client.dio.get<Map<String, dynamic>>(
        '/vehicles/models',
        queryParameters: {'manufacturerId': makeId},
      );
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      final q = search.trim().toLowerCase();
      final items = raw
          .map((e) => e as Map<String, dynamic>)
          .map(
            (m) => VehicleModel(
              id: m['id'] as String? ?? '',
              makeId: m['manufacturer_id'] as String? ?? makeId,
              makeName: m['manufacturer_name'] as String? ?? '',
              name: m['name'] as String? ?? '',
              category: _parseCategory(m['category'] as String?),
            ),
          )
          .where((m) => q.isEmpty || m.name.toLowerCase().contains(q))
          .toList();
      return CatalogResult(items: items);
    } on DioException catch (err) {
      if (_isOffline(err)) return const CatalogResult(items: [], isOffline: true);
      rethrow;
    }
  }

  @override
  Future<CatalogResult<VehicleVariant>> fetchVariants({
    required String modelId,
    String search = '',
  }) async {
    final client = _client;
    if (client == null) return const CatalogResult(items: [], notConfigured: true);

    try {
      final res = await client.dio.get<Map<String, dynamic>>(
        '/vehicles/variants',
        queryParameters: {'modelId': modelId},
      );
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      final q = search.trim().toLowerCase();
      final items = <VehicleVariant>[];
      bool hasMissingConnectors = false;

      for (final entry in raw) {
        final v = entry as Map<String, dynamic>;
        final vehicleId = v['vehicle_id'] as String? ?? '';
        final variantName = v['variant_name'] as String? ?? '';
        if (q.isNotEmpty && !variantName.toLowerCase().contains(q)) continue;

        final connectorLabels = <String>[];
        double? maxAcKw;
        double? maxDcKw;
        if (vehicleId.isNotEmpty) {
          final cRes = await client.dio
              .get<Map<String, dynamic>>('/vehicles/$vehicleId/connectors');
          final cRows = (cRes.data?['data'] as List<dynamic>?) ?? const [];
          for (final ce in cRows) {
            final c = ce as Map<String, dynamic>;
            final label = c['display_name'] as String? ?? c['code'] as String? ?? '';
            if (label.isNotEmpty) connectorLabels.add(label);
            final mode = (c['mode'] as String? ?? '').toUpperCase();
            final kw = _toDouble(c['max_power_kw']);
            if (mode == 'AC' && kw != null && (maxAcKw == null || kw > maxAcKw)) {
              maxAcKw = kw;
            }
            if (mode == 'DC' && kw != null && (maxDcKw == null || kw > maxDcKw)) {
              maxDcKw = kw;
            }
          }
        }
        if (connectorLabels.isEmpty) hasMissingConnectors = true;

        final specStatus = (v['spec_status'] as String? ?? '').toUpperCase();
        items.add(
          VehicleVariant(
            variantId: v['variant_id'] as String? ?? '',
            vehicleId: vehicleId,
            modelId: v['model_id'] as String? ?? modelId,
            makeName: v['manufacturer_name'] as String? ?? '',
            modelName: v['model_name'] as String? ?? '',
            name: variantName,
            modelYear: (v['model_year'] as num?)?.toInt(),
            category: _parseCategory(v['category'] as String?),
            isVerified: specStatus == 'VERIFIED',
            sourceTag: v['source_type'] as String? ?? 'UNKNOWN',
            connectorLabels: connectorLabels,
            maxAcKw: maxAcKw,
            maxDcKw: maxDcKw,
          ),
        );
      }
      return CatalogResult(items: items, isPartial: hasMissingConnectors);
    } on DioException catch (err) {
      if (_isOffline(err)) return const CatalogResult(items: [], isOffline: true);
      rethrow;
    }
  }

  VehicleCategory _parseCategory(String? raw) => switch (raw?.toUpperCase()) {
        '2W' || 'TWO_WHEELER' => VehicleCategory.twoWheeler,
        '3W' || 'THREE_WHEELER' => VehicleCategory.threeWheeler,
        _ => VehicleCategory.fourWheeler,
      };

  bool _isOffline(DioException err) =>
      err.type == DioExceptionType.connectionError ||
      err.type == DioExceptionType.connectionTimeout;

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
