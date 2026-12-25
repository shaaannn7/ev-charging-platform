import 'package:flutter/foundation.dart';

enum VehicleCategory {
  twoWheeler,
  threeWheeler,
  fourWheeler,
}

enum AddVehicleStep {
  make,
  model,
  variant,
  confirm,
}

@immutable
class VehicleMake {
  const VehicleMake({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

@immutable
class VehicleModel {
  const VehicleModel({
    required this.id,
    required this.makeId,
    required this.makeName,
    required this.name,
    required this.category,
  });

  final String id;
  final String makeId;
  final String makeName;
  final String name;
  final VehicleCategory category;
}

@immutable
class VehicleVariant {
  const VehicleVariant({
    required this.variantId,
    required this.vehicleId,
    required this.modelId,
    required this.makeName,
    required this.modelName,
    required this.name,
    required this.category,
    required this.isVerified,
    required this.sourceTag,
    required this.connectorLabels,
    this.modelYear,
    this.batteryKwh,
    this.maxAcKw,
    this.maxDcKw,
  });

  final String variantId;
  final String vehicleId;
  final String modelId;
  final String makeName;
  final String modelName;
  final String name;
  final int? modelYear;
  final VehicleCategory category;

  /// False for fixtures / unverified specs — UI MUST display "Unverified".
  final bool isVerified;
  final String sourceTag;
  final List<String> connectorLabels;

  /// Rated battery capacity in kWh when supplied by backend/catalog. Null renders "Not listed".
  final double? batteryKwh;
  final double? maxAcKw;
  final double? maxDcKw;

  String get displayLabel => modelYear != null
      ? '$makeName $modelName $name ($modelYear)'
      : '$makeName $modelName $name';
}

@immutable
class CatalogResult<T> {
  const CatalogResult({
    required this.items,
    this.isOffline = false,
    this.notConfigured = false,
    this.isSampleData = false,
    this.isPartial = false,
  });

  final List<T> items;
  final bool isOffline;
  final bool notConfigured;
  final bool isSampleData;
  final bool isPartial;
}

/// Repository contract — Add vehicle reads strictly through this interface.
abstract class VehicleCatalogRepository {
  Future<CatalogResult<VehicleMake>> fetchMakes({String search = ''});
  Future<CatalogResult<VehicleModel>> fetchModels({
    required String makeId,
    String search = '',
  });
  Future<CatalogResult<VehicleVariant>> fetchVariants({
    required String modelId,
    String search = '',
  });
}
