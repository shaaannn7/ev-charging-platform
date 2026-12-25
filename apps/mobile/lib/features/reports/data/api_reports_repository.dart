import 'package:dio/dio.dart';

import '../../../core/api_client.dart';
import '../domain/report_models.dart';

/// Release repository backed by /api/v1/chargers/{id}/reports & /users/me/reports.
/// Contains ZERO fake fixtures.
class ApiReportsRepository implements ReportsRepository {
  const ApiReportsRepository(this._client);

  final ApiClient? _client;

  @override
  Future<ReportSubmissionResult> submitReport({
    required String stationId,
    required ReportCategory category,
    String? note,
    PhotoEvidenceAttachment? evidence,
  }) async {
    final client = _client;
    if (client == null) {
      return const ReportSubmissionResult(notConfigured: true);
    }

    try {
      final res = await client.dio.post<Map<String, dynamic>>(
        '/chargers/$stationId/reports',
        data: {
          'category': _encodeCategory(category),
          if (note != null && note.trim().isNotEmpty) 'description': note.trim(),
        },
      );
      final data = res.data?['data'] as Map<String, dynamic>?;
      final reportId = data?['id'] as String?;
      return ReportSubmissionResult(reportId: reportId);
    } on DioException catch (err) {
      if (err.response?.statusCode == 401) {
        return const ReportSubmissionResult(requiresSignIn: true);
      }
      if (_isOffline(err)) {
        return const ReportSubmissionResult(isOffline: true);
      }
      return ReportSubmissionResult(errorMessage: err.message);
    }
  }

  @override
  Future<ReportsHistoryResult> fetchMyReports() async {
    final client = _client;
    if (client == null) {
      return const ReportsHistoryResult(items: [], notConfigured: true);
    }

    try {
      final res =
          await client.dio.get<Map<String, dynamic>>('/users/me/reports');
      final raw = (res.data?['data'] as List<dynamic>?) ?? const [];
      final items = raw.map((entry) {
        final r = entry as Map<String, dynamic>;
        return ReportHistoryItem(
          id: r['id'] as String? ?? '',
          stationId: r['station_id'] as String? ?? '',
          stationName: r['station_name'] as String? ?? '',
          category: _parseCategory(r['category'] as String?),
          submittedAtLabel: r['created_at'] as String? ?? '',
          statusLabel: r['status'] as String? ?? 'Pending review',
          note: (r['description'] as String?) ?? (r['note'] as String?),
          hasPhotoEvidence: r['has_evidence'] == true,
        );
      }).toList();
      return ReportsHistoryResult(items: items);
    } on DioException catch (err) {
      if (err.response?.statusCode == 401) {
        return const ReportsHistoryResult(items: [], requiresSignIn: true);
      }
      if (_isOffline(err)) {
        return const ReportsHistoryResult(items: [], isOffline: true);
      }
      rethrow;
    }
  }

  String _encodeCategory(ReportCategory category) => switch (category) {
        ReportCategory.notWorking => 'NOT_WORKING',
        ReportCategory.wrongPrice => 'WRONG_TARIFF',
        ReportCategory.wrongConnector => 'WRONG_CONNECTOR',
        ReportCategory.closedOrBlocked => 'ACCESS_RESTRICTED',
        ReportCategory.wrongLocation => 'WRONG_LOCATION',
        ReportCategory.other => 'OTHER',
      };

  ReportCategory _parseCategory(String? raw) => switch (raw?.toUpperCase()) {
        'NOT_WORKING' || 'NOTWORKING' => ReportCategory.notWorking,
        'WRONG_TARIFF' || 'WRONG_PRICE' || 'WRONGPRICE' =>
          ReportCategory.wrongPrice,
        'WRONG_CONNECTOR' || 'WRONGCONNECTOR' => ReportCategory.wrongConnector,
        'ACCESS_RESTRICTED' || 'CLOSED_OR_BLOCKED' || 'CLOSEDORBLOCKED' =>
          ReportCategory.closedOrBlocked,
        'WRONG_LOCATION' || 'WRONGLOCATION' => ReportCategory.wrongLocation,
        _ => ReportCategory.other,
      };

  bool _isOffline(DioException err) =>
      err.type == DioExceptionType.connectionError ||
      err.type == DioExceptionType.connectionTimeout;
}
