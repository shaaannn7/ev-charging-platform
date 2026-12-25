import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/auth_state.dart';
import '../data/api_vehicle_catalog_repository.dart';
import '../domain/vehicle_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevVehicleCatalogRepository.
final vehicleCatalogRepositoryProvider = Provider<VehicleCatalogRepository>(
  (ref) => ApiVehicleCatalogRepository(ref.watch(apiClientProvider)),
);

@immutable
class AddVehicleState {
  const AddVehicleState({
    this.step = AddVehicleStep.make,
    this.dataState = ScreenDataState.loading,
    this.searchQuery = '',
    this.makes = const [],
    this.models = const [],
    this.variants = const [],
    this.selectedMake,
    this.selectedModel,
    this.selectedVariant,
    this.isSampleData = false,
    this.notConfigured = false,
  });

  final AddVehicleStep step;
  final ScreenDataState dataState;
  final String searchQuery;
  final List<VehicleMake> makes;
  final List<VehicleModel> models;
  final List<VehicleVariant> variants;
  final VehicleMake? selectedMake;
  final VehicleModel? selectedModel;
  final VehicleVariant? selectedVariant;
  final bool isSampleData;
  final bool notConfigured;

  AddVehicleState copyWith({
    AddVehicleStep? step,
    ScreenDataState? dataState,
    String? searchQuery,
    List<VehicleMake>? makes,
    List<VehicleModel>? models,
    List<VehicleVariant>? variants,
    VehicleMake? selectedMake,
    VehicleModel? selectedModel,
    VehicleVariant? selectedVariant,
    bool clearSelectedModel = false,
    bool clearSelectedVariant = false,
    bool? isSampleData,
    bool? notConfigured,
  }) {
    return AddVehicleState(
      step: step ?? this.step,
      dataState: dataState ?? this.dataState,
      searchQuery: searchQuery ?? this.searchQuery,
      makes: makes ?? this.makes,
      models: models ?? this.models,
      variants: variants ?? this.variants,
      selectedMake: selectedMake ?? this.selectedMake,
      selectedModel:
          clearSelectedModel ? null : (selectedModel ?? this.selectedModel),
      selectedVariant: clearSelectedVariant
          ? null
          : (selectedVariant ?? this.selectedVariant),
      isSampleData: isSampleData ?? this.isSampleData,
      notConfigured: notConfigured ?? this.notConfigured,
    );
  }
}

class AddVehicleController extends Notifier<AddVehicleState> {
  bool _disposed = false;

  @override
  AddVehicleState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(loadCurrentStep);
    return const AddVehicleState();
  }

  Future<void> loadCurrentStep({bool retrying = false}) async {
    if (_disposed) return;
    if (state.step == AddVehicleStep.confirm) {
      state = state.copyWith(dataState: ScreenDataState.success);
      return;
    }

    state = state.copyWith(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      notConfigured: false,
    );
    final repo = ref.read(vehicleCatalogRepositoryProvider);

    try {
      switch (state.step) {
        case AddVehicleStep.make:
          final res = await repo.fetchMakes(search: state.searchQuery);
          if (_disposed) return;
          _applyCatalogState(
            isOffline: res.isOffline,
            notConfigured: res.notConfigured,
            isEmpty: res.items.isEmpty,
            isPartial: res.isPartial,
            isSampleData: res.isSampleData,
            onSuccess: (ds) => state = state.copyWith(
              makes: res.items,
              dataState: ds,
              isSampleData: res.isSampleData,
              notConfigured: res.notConfigured,
            ),
          );
        case AddVehicleStep.model:
          final make = state.selectedMake;
          if (make == null) return;
          final res = await repo.fetchModels(
            makeId: make.id,
            search: state.searchQuery,
          );
          if (_disposed) return;
          _applyCatalogState(
            isOffline: res.isOffline,
            notConfigured: res.notConfigured,
            isEmpty: res.items.isEmpty,
            isPartial: res.isPartial,
            isSampleData: res.isSampleData,
            onSuccess: (ds) => state = state.copyWith(
              models: res.items,
              dataState: ds,
              isSampleData: res.isSampleData,
              notConfigured: res.notConfigured,
            ),
          );
        case AddVehicleStep.variant:
          final model = state.selectedModel;
          if (model == null) return;
          final res = await repo.fetchVariants(
            modelId: model.id,
            search: state.searchQuery,
          );
          if (_disposed) return;
          _applyCatalogState(
            isOffline: res.isOffline,
            notConfigured: res.notConfigured,
            isEmpty: res.items.isEmpty,
            isPartial: res.isPartial,
            isSampleData: res.isSampleData,
            onSuccess: (ds) => state = state.copyWith(
              variants: res.items,
              dataState: ds,
              isSampleData: res.isSampleData,
              notConfigured: res.notConfigured,
            ),
          );
        case AddVehicleStep.confirm:
          break;
      }
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(dataState: ScreenDataState.error);
    }
  }

  void _applyCatalogState({
    required bool isOffline,
    required bool notConfigured,
    required bool isEmpty,
    required bool isPartial,
    required bool isSampleData,
    required void Function(ScreenDataState) onSuccess,
  }) {
    if (notConfigured) {
      onSuccess(ScreenDataState.error);
    } else if (isOffline) {
      onSuccess(ScreenDataState.offline);
    } else if (isEmpty) {
      onSuccess(ScreenDataState.empty);
    } else if (isPartial) {
      onSuccess(ScreenDataState.partial);
    } else {
      onSuccess(ScreenDataState.success);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    loadCurrentStep();
  }

  void selectMake(VehicleMake make) {
    state = state.copyWith(
      selectedMake: make,
      step: AddVehicleStep.model,
      searchQuery: '',
      clearSelectedModel: true,
      clearSelectedVariant: true,
    );
    loadCurrentStep();
  }

  void selectModel(VehicleModel model) {
    state = state.copyWith(
      selectedModel: model,
      step: AddVehicleStep.variant,
      searchQuery: '',
      clearSelectedVariant: true,
    );
    loadCurrentStep();
  }

  void selectVariant(VehicleVariant variant) {
    state = state.copyWith(
      selectedVariant: variant,
      step: AddVehicleStep.confirm,
      searchQuery: '',
      dataState: ScreenDataState.success,
    );
  }

  /// Returns true if wizard handled back internally; false to pop route.
  bool goBack() {
    switch (state.step) {
      case AddVehicleStep.make:
        return false;
      case AddVehicleStep.model:
        state = state.copyWith(
          step: AddVehicleStep.make,
          searchQuery: '',
          clearSelectedModel: true,
          clearSelectedVariant: true,
        );
        loadCurrentStep();
        return true;
      case AddVehicleStep.variant:
        state = state.copyWith(
          step: AddVehicleStep.model,
          searchQuery: '',
          clearSelectedVariant: true,
        );
        loadCurrentStep();
        return true;
      case AddVehicleStep.confirm:
        state = state.copyWith(
          step: AddVehicleStep.variant,
          searchQuery: '',
        );
        loadCurrentStep();
        return true;
    }
  }

  VehicleVariant? confirmSelection() {
    final variant = state.selectedVariant;
    if (variant == null) return null;
    ref.read(sessionProvider.notifier).setPrimaryVehicle(
          variant.displayLabel,
          vehicleId: variant.vehicleId,
          isUnverified: !variant.isVerified,
        );
    return variant;
  }
}

final addVehicleControllerProvider =
    NotifierProvider<AddVehicleController, AddVehicleState>(
  AddVehicleController.new,
);
