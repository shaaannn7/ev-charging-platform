import '../../features/saved/domain/saved_models.dart';
import 'dev_step2_fixtures.dart';

/// DEV-FLAVOR ONLY in-memory Saved Stations repository.
/// Uses strictly fictional DEV_SEED_UNVERIFIED stations. Never imported in release.
class DevSavedStationsRepository implements SavedStationsRepository {
  DevSavedStationsRepository()
      : _savedIds = {devSampleStations.first.id, devSampleStations[1].id};

  final Set<String> _savedIds;

  @override
  Future<SavedStationsResult> fetchSaved() async {
    final items = devSampleStations
        .where((s) => _savedIds.contains(s.id))
        .toList();
    return SavedStationsResult(stations: items, isSampleData: true);
  }

  @override
  Future<void> saveStation(String stationId) async {
    _savedIds.add(stationId);
  }

  @override
  Future<void> removeStation(String stationId) async {
    _savedIds.remove(stationId);
  }
}
