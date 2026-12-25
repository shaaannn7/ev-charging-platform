import 'package:flutter/foundation.dart';

import 'vehicle_models.dart';

@immutable
class GarageVehicleEntry {
  const GarageVehicleEntry({
    required this.vehicle,
    this.isPrimary = false,
  });

  final VehicleVariant vehicle;
  final bool isPrimary;

  GarageVehicleEntry copyWith({bool? isPrimary}) => GarageVehicleEntry(
        vehicle: vehicle,
        isPrimary: isPrimary ?? this.isPrimary,
      );
}

@immutable
class GarageResult {
  const GarageResult({
    required this.vehicles,
    this.isSampleData = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.requiresSignIn = false,
    this.isPartial = false,
  });

  final List<GarageVehicleEntry> vehicles;
  final bool isSampleData;
  final bool isOffline;
  final bool notConfigured;
  final bool requiresSignIn;
  final bool isPartial;
}

/// Repository contract — Garage list/details read strictly through this interface.
abstract class GarageRepository {
  Future<GarageResult> fetchGarage();
  Future<void> setPrimary(String vehicleId);
  Future<void> removeVehicle(String vehicleId);
}
