import 'package:flutter/foundation.dart';

enum ReportCategory {
  notWorking,
  wrongPrice,
  wrongConnector,
  closedOrBlocked,
  wrongLocation,
  other,
}

@immutable
class PhotoEvidenceAttachment {
  const PhotoEvidenceAttachment({
    required this.fileName,
    required this.sizeBytes,
    this.isPlaceholder = false,
  });

  final String fileName;
  final int sizeBytes;
  final bool isPlaceholder;
}

@immutable
class ReportHistoryItem {
  const ReportHistoryItem({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.category,
    required this.submittedAtLabel,
    required this.statusLabel,
    this.note,
    this.hasPhotoEvidence = false,
  });

  final String id;
  final String stationId;
  final String stationName;
  final ReportCategory category;
  final String submittedAtLabel;
  final String statusLabel;
  final String? note;
  final bool hasPhotoEvidence;
}

@immutable
class ReportSubmissionResult {
  const ReportSubmissionResult({
    this.reportId,
    this.isSampleData = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.requiresSignIn = false,
    this.errorMessage,
  });

  final String? reportId;
  final bool isSampleData;
  final bool isOffline;
  final bool notConfigured;
  final bool requiresSignIn;
  final String? errorMessage;

  bool get ok => reportId != null;
}

@immutable
class ReportsHistoryResult {
  const ReportsHistoryResult({
    required this.items,
    this.isSampleData = false,
    this.isOffline = false,
    this.notConfigured = false,
    this.requiresSignIn = false,
  });

  final List<ReportHistoryItem> items;
  final bool isSampleData;
  final bool isOffline;
  final bool notConfigured;
  final bool requiresSignIn;
}

/// Swappable photo picker interface (avoids unverified image_picker dep before pub get).
abstract class PhotoEvidencePicker {
  bool get isPlaceholder;
  Future<PhotoEvidenceAttachment?> pickPhoto();
}

/// Honest release default until native image picker plugin is added & verified.
class UnconfiguredPhotoEvidencePicker implements PhotoEvidencePicker {
  const UnconfiguredPhotoEvidencePicker();

  @override
  bool get isPlaceholder => true;

  @override
  Future<PhotoEvidenceAttachment?> pickPhoto() async => null;
}

/// Repository contract — Community report screens read/submit strictly here.
abstract class ReportsRepository {
  Future<ReportSubmissionResult> submitReport({
    required String stationId,
    required ReportCategory category,
    String? note,
    PhotoEvidenceAttachment? evidence,
  });

  Future<ReportsHistoryResult> fetchMyReports();
}
