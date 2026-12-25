import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/auth_state.dart';
import '../data/api_garage_repository.dart';
import '../domain/garage_models.dart';
import '../domain/vehicle_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevGarageRepository.
final garageRepositoryProvider = Provider<GarageRepository>(
  (ref) => ApiGarageRepository(ref.watch(apiClientProvider)),
);

@immutable
class GarageViewState {
  const GarageViewState({
    this.dataState = ScreenDataState.loading,
    this.vehicles = const [],
    this.isSampleData = false,
    this.requiresSignIn = false,
    this.notConfigured = false,
  });

  final ScreenDataState dataState;
  final List<GarageVehicleEntry> vehicles;
  final bool isSampleData;
  final bool requiresSignIn;
  final bool notConfigured;
}

class GarageController extends Notifier<GarageViewState> {
  bool _disposed = false;

  @override
  GarageViewState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const GarageViewState();
  }

  Future<void> load({bool retrying = false}) async {
    if (_disposed) return;
    state = GarageViewState(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      vehicles: state.vehicles,
      isSampleData: state.isSampleData,
    );
    final repo = ref.read(garageRepositoryProvider);
    try {
      final res = await repo.fetchGarage();
      if (_disposed) return;
      if (res.notConfigured) {
        state = const GarageViewState(
          dataState: ScreenDataState.error,
          notConfigured: true,
        );
      } else if (res.isOffline) {
        state = GarageViewState(
          dataState: ScreenDataState.offline,
          vehicles: res.vehicles,
          isSampleData: res.isSampleData,
        );
      } else if (res.requiresSignIn) {
        state = GarageViewState(
          dataState: ScreenDataState.partial,
          vehicles: res.vehicles,
          isSampleData: res.isSampleData,
          requiresSignIn: true,
        );
      } else if (res.vehicles.isEmpty) {
        state = GarageViewState(
          dataState: ScreenDataState.empty,
          vehicles: const [],
          isSampleData: res.isSampleData,
        );
      } else {
        state = GarageViewState(
          dataState:
              res.isPartial ? ScreenDataState.partial : ScreenDataState.success,
          vehicles: res.vehicles,
          isSampleData: res.isSampleData,
        );
      }
    } catch (_) {
      if (_disposed) return;
      state = const GarageViewState(dataState: ScreenDataState.error);
    }
  }

  void addConfirmedVariant(VehicleVariant variant) {
    final others = state.vehicles
        .where((e) => e.vehicle.vehicleId != variant.vehicleId)
        .map((e) => e.copyWith(isPrimary: false));
    state = GarageViewState(
      dataState: ScreenDataState.success,
      vehicles: [
        GarageVehicleEntry(vehicle: variant, isPrimary: true),
        ...others,
      ],
      isSampleData: state.isSampleData,
      requiresSignIn: state.requiresSignIn,
    );
  }

  Future<GarageVehicleEntry?> setPrimary(String vehicleId) async {
    GarageVehicleEntry? target;
    final next = state.vehicles.map((e) {
      final isMatch = e.vehicle.vehicleId == vehicleId;
      final updated = e.copyWith(isPrimary: isMatch);
      if (isMatch) target = updated;
      return updated;
    }).toList();
    if (target == null) return null;

    state = GarageViewState(
      dataState: ScreenDataState.success,
      vehicles: next,
      isSampleData: state.isSampleData,
      requiresSignIn: state.requiresSignIn,
    );
    ref.read(sessionProvider.notifier).setPrimaryVehicle(
          target!.vehicle.displayLabel,
          vehicleId: target!.vehicle.vehicleId,
          isUnverified: !target!.vehicle.isVerified,
        );
    try {
      await ref.read(garageRepositoryProvider).setPrimary(vehicleId);
    } catch (_) {
      // Keep optimistic selection locally during session if offline.
    }
    return target;
  }

  Future<void> removeVehicle(String vehicleId) async {
    final next = state.vehicles
        .where((e) => e.vehicle.vehicleId != vehicleId)
        .toList();
    final removedWasPrimary = state.vehicles
        .any((e) => e.vehicle.vehicleId == vehicleId && e.isPrimary);
    state = GarageViewState(
      dataState: next.isEmpty ? ScreenDataState.empty : ScreenDataState.success,
      vehicles: next,
      isSampleData: state.isSampleData,
      requiresSignIn: state.requiresSignIn,
    );
    if (removedWasPrimary) {
      ref.read(sessionProvider.notifier).clearPrimaryVehicle();
    }
    try {
      await ref.read(garageRepositoryProvider).removeVehicle(vehicleId);
    } catch (_) {
      // Keep removal in session on offline/dev flows.
    }
  }
}

final garageControllerProvider =
    NotifierProvider<GarageController, GarageViewState>(GarageController.new);
