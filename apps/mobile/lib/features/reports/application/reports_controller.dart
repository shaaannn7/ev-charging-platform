import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_client.dart';
import '../../../core/widgets/state_views.dart';
import '../data/api_reports_repository.dart';
import '../domain/report_models.dart';

/// Overridden ONLY by lib/main_dev.dart with DevReportsRepository.
final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ApiReportsRepository(ref.watch(apiClientProvider)),
);

/// Overridden ONLY by lib/main_dev.dart with DevPhotoEvidencePicker.
final photoEvidencePickerProvider = Provider<PhotoEvidencePicker>(
  (_) => const UnconfiguredPhotoEvidencePicker(),
);

@immutable
class ReportsHistoryState {
  const ReportsHistoryState({
    this.dataState = ScreenDataState.loading,
    this.items = const [],
    this.isSampleData = false,
    this.requiresSignIn = false,
    this.notConfigured = false,
  });

  final ScreenDataState dataState;
  final List<ReportHistoryItem> items;
  final bool isSampleData;
  final bool requiresSignIn;
  final bool notConfigured;
}

class ReportsHistoryController extends Notifier<ReportsHistoryState> {
  bool _disposed = false;

  @override
  ReportsHistoryState build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    Future.microtask(load);
    return const ReportsHistoryState();
  }

  Future<void> load({bool retrying = false}) async {
    if (_disposed) return;
    state = ReportsHistoryState(
      dataState: retrying ? ScreenDataState.retrying : ScreenDataState.skeleton,
      items: state.items,
      isSampleData: state.isSampleData,
    );
    try {
      final res = await ref.read(reportsRepositoryProvider).fetchMyReports();
      if (_disposed) return;
      if (res.notConfigured) {
        state = const ReportsHistoryState(
          dataState: ScreenDataState.error,
          notConfigured: true,
        );
      } else if (res.isOffline) {
        state = ReportsHistoryState(
          dataState: ScreenDataState.offline,
          items: res.items,
          isSampleData: res.isSampleData,
        );
      } else if (res.requiresSignIn) {
        state = ReportsHistoryState(
          dataState: ScreenDataState.partial,
          items: res.items,
          requiresSignIn: true,
        );
      } else if (res.items.isEmpty) {
        state = ReportsHistoryState(
          dataState: ScreenDataState.empty,
          items: const [],
          isSampleData: res.isSampleData,
        );
      } else {
        state = ReportsHistoryState(
          dataState: ScreenDataState.success,
          items: res.items,
          isSampleData: res.isSampleData,
        );
      }
    } catch (_) {
      if (_disposed) return;
      state = const ReportsHistoryState(dataState: ScreenDataState.error);
    }
  }
}

final reportsHistoryControllerProvider =
    NotifierProvider<ReportsHistoryController, ReportsHistoryState>(
  ReportsHistoryController.new,
);
