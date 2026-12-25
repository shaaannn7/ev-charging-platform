import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/auth_state.dart';
import '../data/api_station_details_repository.dart';
import '../domain/station_detail_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevStationDetailsRepository.
final stationDetailsRepositoryProvider = Provider<StationDetailsRepository>(
  (ref) => ApiStationDetailsRepository(ref.watch(apiClientProvider)),
);

@immutable
class StationDetailViewState {
  const StationDetailViewState({
    this.dataState = ScreenDataState.loading,
    this.detail,
    this.notConfigured = false,
  });

  final ScreenDataState dataState;
  final StationDetailData? detail;
  final bool notConfigured;
}

class StationDetailController extends Notifier<StationDetailViewState> {
  StationDetailController(this.stationId);

  final String stationId;
  bool _disposed = false;

  @override
  StationDetailViewState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const StationDetailViewState();
  }

  Future<void> load({bool retrying = false}) async {
    if (_disposed) return;
    state = StationDetailViewState(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      detail: state.detail,
    );
    final repo = ref.read(stationDetailsRepositoryProvider);
    final vehicleId = ref.read(sessionProvider).primaryVehicleId;
    try {
      final res = await repo.fetchStationDetail(stationId, vehicleId: vehicleId);
      if (_disposed) return;
      if (res.notConfigured) {
        state = const StationDetailViewState(
          dataState: ScreenDataState.error,
          notConfigured: true,
        );
      } else if (res.isOffline) {
        state = const StationDetailViewState(dataState: ScreenDataState.offline);
      } else if (res.detail == null) {
        state = const StationDetailViewState(dataState: ScreenDataState.empty);
      } else if (res.detail!.isPartial) {
        state = StationDetailViewState(
          dataState: ScreenDataState.partial,
          detail: res.detail,
        );
      } else {
        state = StationDetailViewState(
          dataState: ScreenDataState.success,
          detail: res.detail,
        );
      }
    } catch (_) {
      if (_disposed) return;
      state = const StationDetailViewState(dataState: ScreenDataState.error);
    }
  }
}

final stationDetailControllerProvider = NotifierProvider.family<
    StationDetailController, StationDetailViewState, String>(
  StationDetailController.new,
);
