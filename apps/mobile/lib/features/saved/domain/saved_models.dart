import 'package:flutter/foundation.dart';

import '../../../core/domain/charging_models.dart';

@immutable
class SavedStationsResult {
  const SavedStationsResult({
    required this.stations,
    this.isSampleData = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.isPartial = false,
    this.requiresSignIn = false,
  });

  final List<StationCardData> stations;
  final bool isSampleData;
  final bool isOffline;
  final bool notConfigured;
  final bool isPartial;
  final bool requiresSignIn;
}

/// Repository contract — Saved stations screen reads/mutates through this interface.
abstract class SavedStationsRepository {
  Future<SavedStationsResult> fetchSaved();
  Future<void> saveStation(String stationId);
  Future<void> removeStation(String stationId);
}
