import 'package:flutter/foundation.dart';

import '../../../core/domain/charging_models.dart';

@immutable
class ConnectorDetail {
  const ConnectorDetail({
    required this.id,
    required this.standardLabel,
    required this.speedLabel,
    required this.availability,
    required this.freshness,
    required this.verdict,
    this.maxPowerKw,
    this.lastReportedAgeLabel,
    this.note,
  });

  final String id;
  final String standardLabel;
  final String speedLabel;
  final AvailabilityKind availability;
  final FreshnessKind freshness;
  final CompatibilityVerdict verdict;
  final double? maxPowerKw;
  final String? lastReportedAgeLabel;
  final String? note;
}

@immutable
class TariffLine {
  const TariffLine({
    required this.label,
    this.formattedValue,
    this.isFee = false,
  });

  final String label;

  /// Null means missing price — UI renders "Price not available" (energy) or
  /// "Not available" (fees like parking/idle). Never ₹0 or blank.
  final String? formattedValue;
  final bool isFee;
}

@immutable
class StationReportSummary {
  const StationReportSummary({
    required this.id,
    required this.categoryLabel,
    required this.submittedAtLabel,
    required this.statusLabel,
  });

  final String id;
  final String categoryLabel;
  final String submittedAtLabel;
  final String statusLabel;
}

@immutable
class StationDetailData {
  const StationDetailData({
    required this.id,
    required this.name,
    required this.operatorName,
    required this.distanceKm,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.verdict,
    required this.verdictReason,
    required this.availability,
    required this.freshness,
    required this.priceBreakdown,
    required this.connectors,
    required this.hoursText,
    required this.accessText,
    required this.parkingText,
    required this.sourceName,
    required this.sourceTag,
    required this.lastSyncedLabel,
    required this.reports,
    this.lastReportedAgeLabel,
    this.isSampleData = false,
    this.isPartial = false,
  });

  final String id;
  final String name;
  final String operatorName;
  final double distanceKm;
  final String address;
  final double latitude;
  final double longitude;
  final CompatibilityVerdict verdict;
  final String verdictReason;
  final AvailabilityKind availability;
  final FreshnessKind freshness;
  final String? lastReportedAgeLabel;
  final List<TariffLine> priceBreakdown;
  final List<ConnectorDetail> connectors;
  final String hoursText;
  final String accessText;
  final String parkingText;
  final String sourceName;
  final String sourceTag;
  final String lastSyncedLabel;
  final List<StationReportSummary> reports;
  final bool isSampleData;
  final bool isPartial;
}

@immutable
class StationDetailResult {
  const StationDetailResult({
    this.detail,
    this.isOffline = false,
    this.notConfigured = false,
  });

  final StationDetailData? detail;
  final bool isOffline;
  final bool notConfigured;
}

/// Repository contract — Station details reads strictly through this interface.
abstract class StationDetailsRepository {
  Future<StationDetailResult> fetchStationDetail(
    String stationId, {
    String? vehicleId,
  });
}
