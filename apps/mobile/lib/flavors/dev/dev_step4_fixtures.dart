import '../../features/auth/domain/auth_models.dart';
import '../../features/garage/domain/garage_models.dart';
import '../../features/garage/domain/vehicle_models.dart';

/// DEV-FLAVOR ONLY fake Auth & Garage repositories for Step 4.
/// Rules:
///   - Sandbox OTP clearly marked isSandbox: true (NO real SMS sent).
///   - Fictional vehicles tagged DEV_SEED_UNVERIFIED with isVerified: false ("Unverified").
///   - NEVER imported by release code (lib/main.dart, lib/core/, lib/features/).

const _devTag = 'DEV_SEED_UNVERIFIED';

class DevAuthRepository implements AuthRepository {
  const DevAuthRepository();

  @override
  bool get isSandbox => true;

  @override
  Future<OtpRequestResult> requestOtp(String phoneE164) async {
    return const OtpRequestResult(sent: true, isSandbox: true);
  }

  @override
  Future<OtpVerifyResult> verifyOtp(String phoneE164, String code) async {
    if (code.length != 6) {
      return const OtpVerifyResult(verified: false, isSandbox: true);
    }
    return const OtpVerifyResult(
      verified: true,
      userId: 'dev-user-sandbox',
      isSandbox: true,
    );
  }

  @override
  Future<void> updateDisplayName(String name) async {}
}

class DevGarageRepository implements GarageRepository {
  DevGarageRepository()
      : _items = [
          const GarageVehicleEntry(
            isPrimary: true,
            vehicle: VehicleVariant(
              variantId: 'dev-vr-1',
              vehicleId: 'dev-veh-1',
              modelId: 'dev-md-1',
              makeName: 'Meridian Mobility (Sample)',
              modelName: 'Commuter Hatch',
              name: 'Long Range',
              modelYear: 2026,
              category: VehicleCategory.fourWheeler,
              isVerified: false,
              sourceTag: _devTag,
              connectorLabels: ['Sample AC Port', 'Sample DC Fast Port'],
              maxAcKw: 7.2,
              maxDcKw: 50,
            ),
          ),
          const GarageVehicleEntry(
            isPrimary: false,
            vehicle: VehicleVariant(
              variantId: 'dev-vr-2',
              vehicleId: 'dev-veh-2',
              modelId: 'dev-md-2',
              makeName: 'Vayu Electro (Sample)',
              modelName: 'City Scooter',
              name: 'Urban',
              modelYear: 2026,
              category: VehicleCategory.twoWheeler,
              isVerified: false,
              sourceTag: _devTag,
              connectorLabels: ['Sample Light EV Port'],
              maxAcKw: 1.5,
              maxDcKw: null,
            ),
          ),
          const GarageVehicleEntry(
            isPrimary: false,
            vehicle: VehicleVariant(
              variantId: 'dev-vr-3',
              vehicleId: 'dev-veh-3',
              modelId: 'dev-md-3',
              makeName: 'Kinetik Motors (Sample)',
              modelName: 'Metro Trike',
              name: 'Cargo',
              modelYear: 2025,
              category: VehicleCategory.threeWheeler,
              isVerified: false,
              sourceTag: _devTag,
              connectorLabels: ['Sample Light EV Port'],
              maxAcKw: 3.3,
              maxDcKw: null,
            ),
          ),
        ];

  List<GarageVehicleEntry> _items;

  @override
  Future<GarageResult> fetchGarage() async {
    return GarageResult(vehicles: _items, isSampleData: true);
  }

  @override
  Future<void> setPrimary(String vehicleId) async {
    _items = _items
        .map((e) => e.copyWith(isPrimary: e.vehicle.vehicleId == vehicleId))
        .toList();
  }

  @override
  Future<void> removeVehicle(String vehicleId) async {
    _items = _items.where((e) => e.vehicle.vehicleId != vehicleId).toList();
  }
}
