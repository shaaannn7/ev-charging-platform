import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/domain/charging_models.dart';
import '../../../core/domain/saved_stations_state.dart';
import '../../../core/widgets/state_views.dart';
import '../data/api_saved_stations_repository.dart';
import '../domain/saved_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevSavedStationsRepository.
final savedStationsRepositoryProvider = Provider<SavedStationsRepository>(
  (ref) => ApiSavedStationsRepository(ref.watch(apiClientProvider)),
);

@immutable
class SavedViewState {
  const SavedViewState({
    this.dataState = ScreenDataState.loading,
    this.stations = const [],
    this.isSampleData = false,
    this.requiresSignIn = false,
    this.notConfigured = false,
  });

  final ScreenDataState dataState;
  final List<StationCardData> stations;
  final bool isSampleData;
  final bool requiresSignIn;
  final bool notConfigured;
}

class SavedController extends Notifier<SavedViewState> {
  bool _disposed = false;

  @override
  SavedViewState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const SavedViewState();
  }

  Future<void> load({bool retrying = false}) async {
    if (_disposed) return;
    state = SavedViewState(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      stations: state.stations,
      isSampleData: state.isSampleData,
    );
    final repo = ref.read(savedStationsRepositoryProvider);
    try {
      final res = await repo.fetchSaved();
      if (_disposed) return;
      if (res.notConfigured) {
        state = const SavedViewState(
          dataState: ScreenDataState.error,
          notConfigured: true,
        );
      } else if (res.isOffline) {
        state = SavedViewState(
          dataState: ScreenDataState.offline,
          stations: res.stations,
          isSampleData: res.isSampleData,
        );
      } else if (res.requiresSignIn) {
        state = SavedViewState(
          dataState: ScreenDataState.partial,
          stations: res.stations,
          isSampleData: res.isSampleData,
          requiresSignIn: true,
        );
      } else if (res.stations.isEmpty) {
        state = SavedViewState(
          dataState: ScreenDataState.empty,
          stations: const [],
          isSampleData: res.isSampleData,
        );
      } else {
        // Keep shared savedStationIdsProvider synchronized in a single update.
        ref
            .read(savedStationIdsProvider.notifier)
            .addAll(res.stations.map((s) => s.id));
        state = SavedViewState(
          dataState:
              res.isPartial ? ScreenDataState.partial : ScreenDataState.success,
          stations: res.stations,
          isSampleData: res.isSampleData,
        );
      }
    } catch (_) {
      if (_disposed) return;
      state = const SavedViewState(dataState: ScreenDataState.error);
    }
  }

  Future<void> remove(StationCardData station) async {
    final prev = state.stations;
    final next = prev.where((s) => s.id != station.id).toList();
    state = SavedViewState(
      dataState: next.isEmpty ? ScreenDataState.empty : ScreenDataState.success,
      stations: next,
      isSampleData: state.isSampleData,
      requiresSignIn: state.requiresSignIn,
    );
    if (ref.read(savedStationIdsProvider).contains(station.id)) {
      ref.read(savedStationIdsProvider.notifier).toggle(station.id);
    }
    try {
      await ref.read(savedStationsRepositoryProvider).removeStation(station.id);
    } catch (_) {
      // Restore item on failure
      if (!_disposed) {
        state = SavedViewState(
          dataState: ScreenDataState.error,
          stations: prev,
          isSampleData: state.isSampleData,
        );
      }
    }
  }

  Future<void> restore(StationCardData station) async {
    final next = [station, ...state.stations.where((s) => s.id != station.id)];
    state = SavedViewState(
      dataState: ScreenDataState.success,
      stations: next,
      isSampleData: state.isSampleData,
      requiresSignIn: state.requiresSignIn,
    );
    if (!ref.read(savedStationIdsProvider).contains(station.id)) {
      ref.read(savedStationIdsProvider.notifier).toggle(station.id);
    }
    try {
      await ref.read(savedStationsRepositoryProvider).saveStation(station.id);
    } catch (_) {
      // Ignore silent failure on dev/guest session
    }
  }
}

final savedControllerProvider =
    NotifierProvider<SavedController, SavedViewState>(SavedController.new);
