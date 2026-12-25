import 'package:flutter/foundation.dart';

/// Shared charging domain models for presentation widgets and feature repositories.
/// Rule: UI DISPLAYS compatibility verdicts supplied by the backend/repository;
/// it NEVER computes compatibility locally.
enum CompatibilityVerdict {
  compatible,
  conditional,
  incompatible,
  unknown,
}

enum AvailabilityKind {
  available,
  occupied,
  outOfOrder,
  offline,
  unknown,
}

enum FreshnessKind {
  live,
  recentlyUpdated,
  outdated,
  userReported,
  unverified,
}

@immutable
class StationCardData {
  const StationCardData({
    required this.id,
    required this.name,
    required this.distanceKm,
    required this.verdict,
    required this.availability,
    required this.freshness,
    required this.sourceTag,
    this.maxPowerKw,
    this.pricePerKwhInr,
    this.lastReportedAgeLabel,
    this.chargerSpeedLabel,
    this.operatorName,
    this.address,
    this.connectorLabels = const [],
    this.currentModes = const {},
  });

  final String id;
  final String name;
  final double distanceKm;
  final CompatibilityVerdict verdict;
  final AvailabilityKind availability;
  final FreshnessKind freshness;
  final String sourceTag;
  final double? maxPowerKw;
  final double? pricePerKwhInr;
  final String? lastReportedAgeLabel;
  final String? chargerSpeedLabel;
  final String? operatorName;
  final String? address;
  final List<String> connectorLabels;

  /// Expected entries: 'AC' and/or 'DC'.
  final Set<String> currentModes;

  /// Fresh availability is only green when LIVE AND AVAILABLE.
  bool get isAvailableNow =>
      availability == AvailabilityKind.available && freshness == FreshnessKind.live;
}
