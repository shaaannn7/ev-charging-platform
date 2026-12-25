import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared in-memory saved station IDs for V1 UI interactions.
/// Persists across Home / Station Details / Saved until backend sync is wired.
class SavedStationIdsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  bool toggle(String stationId) {
    final next = Set<String>.from(state);
    final added = next.add(stationId);
    if (!added) next.remove(stationId);
    state = next;
    return added;
  }

  void addAll(Iterable<String> stationIds) {
    final next = Set<String>.from(state)..addAll(stationIds);
    if (next.length != state.length) state = next;
  }
}

final savedStationIdsProvider =
    NotifierProvider<SavedStationIdsNotifier, Set<String>>(
  SavedStationIdsNotifier.new,
);
